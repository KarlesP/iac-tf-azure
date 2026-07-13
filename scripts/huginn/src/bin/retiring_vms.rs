//! Retiring-VM checker: lists every VM the identity can see (subscriptions
//! scanned in parallel threads), flags sizes from retiring series, writes
//! retiring_vms.csv + migration_options.csv (options scraped from the
//! Microsoft migration guide).
//!
//! Auth: the az CLI session (az account get-access-token) — CLI locally,
//! azure/login OIDC in Actions. No Azure SDK dependency.

use scraper::{Html, Selector};
use serde_json::Value;
use std::collections::BTreeSet;
use std::io::Write;
use std::process::Command;

const ARM: &str = "https://management.azure.com";
const MIGRATION_URL: &str = "https://learn.microsoft.com/en-us/azure/virtual-machines/migration/sizes/d-ds-dv2-dsv2-ls-series-migration-guide";

// Same list the Python/Go versions used. ponytail: hardcoded, update when
// Microsoft announces new retirements
const RETIRING_SERIES: &[&str] = &["F", "Fs", "Fsv2", "Lsv2", "G", "Gs", "Av2", "Amv2", "B"];

struct VmInfo {
    sub_name: String,
    sub_id: String,
    name: String,
    resource_group: String,
    size: String,
    location: String,
}

fn az_token() -> String {
    // Windows installs az as az.cmd, which Command does not resolve
    let az = if cfg!(windows) { "az.cmd" } else { "az" };
    let out = Command::new(az)
        .args(["account", "get-access-token", "--resource", ARM, "--query", "accessToken", "-o", "tsv"])
        .output()
        .expect("az CLI not found");
    if !out.status.success() {
        eprintln!("{}", String::from_utf8_lossy(&out.stderr));
        std::process::exit(1);
    }
    String::from_utf8_lossy(&out.stdout).trim().to_string()
}

/// GET an ARM list endpoint, following nextLink paging; returns all `value` items
fn arm_list(token: &str, first_url: &str) -> Result<Vec<Value>, ureq::Error> {
    let mut items = Vec::new();
    let mut url = first_url.to_string();
    loop {
        let body: Value = ureq::get(&url)
            .set("Authorization", &format!("Bearer {token}"))
            .call()?
            .into_json()?;
        items.extend(body["value"].as_array().cloned().unwrap_or_default());
        match body["nextLink"].as_str() {
            Some(next) => url = next.to_string(),
            None => return Ok(items),
        }
    }
}

fn is_retiring(size: &str) -> bool {
    let series_part = size.split_once('_').map(|(_, p)| p).unwrap_or(size);
    RETIRING_SERIES.iter().any(|p| size.starts_with(p) || series_part.starts_with(p))
}

fn resource_group_from_id(id: &str) -> String {
    let parts: Vec<&str> = id.split('/').collect();
    parts
        .iter()
        .position(|p| p.eq_ignore_ascii_case("resourceGroups"))
        .and_then(|i| parts.get(i + 1))
        .unwrap_or(&"")
        .to_string()
}

/// (series prefix, "opt1/opt2") pairs from the migration guide's tables
fn migration_options() -> Vec<(String, String)> {
    let html = match ureq::get(MIGRATION_URL).call().and_then(|r| Ok(r.into_string()?)) {
        Ok(h) => h,
        Err(e) => {
            eprintln!("warning: migration guide unavailable: {e}");
            return Vec::new();
        }
    };
    let doc = Html::parse_document(&html);
    let tr = Selector::parse("tr").unwrap();
    let td = Selector::parse("td").unwrap();
    let mut pairs = Vec::new();
    for row in doc.select(&tr) {
        let cells: Vec<_> = row.select(&td).collect();
        if cells.len() < 2 {
            continue;
        }
        let options = cells[1]
            .text()
            .map(str::trim)
            .filter(|t| !t.is_empty())
            .collect::<Vec<_>>()
            .join("/");
        for line in cells[0].text().map(str::trim).filter(|t| !t.is_empty()) {
            let prefix = line.split('-').next().unwrap_or(line).to_string();
            pairs.push((prefix, options.clone()));
        }
    }
    pairs
}

fn csv_field(s: &str) -> String {
    if s.contains(',') || s.contains('"') || s.contains('\n') {
        format!("\"{}\"", s.replace('"', "\"\""))
    } else {
        s.to_string()
    }
}

fn write_csv(path: &str, header: &[&str], rows: &[Vec<String>]) -> std::io::Result<()> {
    let mut f = std::fs::File::create(path)?;
    writeln!(f, "{}", header.join(","))?;
    for row in rows {
        writeln!(f, "{}", row.iter().map(|c| csv_field(c)).collect::<Vec<_>>().join(","))?;
    }
    Ok(())
}

fn main() {
    let mut out = "retiring_vms.csv".to_string();
    let mut mig_out = "migration_options.csv".to_string();
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--out" => out = args.next().expect("--out needs a value"),
            "--migration-out" => mig_out = args.next().expect("--migration-out needs a value"),
            other => {
                eprintln!("unknown flag {other}");
                std::process::exit(2);
            }
        }
    }

    let token = az_token();
    let subs = arm_list(&token, &format!("{ARM}/subscriptions?api-version=2022-12-01"))
        .expect("subscription listing failed");
    println!("Scanning {} subscription(s)...", subs.len());

    let handles: Vec<_> = subs
        .iter()
        .map(|s| {
            let (id, name, token) = (
                s["subscriptionId"].as_str().unwrap_or("").to_string(),
                s["displayName"].as_str().unwrap_or("").to_string(),
                token.clone(),
            );
            std::thread::spawn(move || -> Vec<VmInfo> {
                let url = format!(
                    "{ARM}/subscriptions/{id}/providers/Microsoft.Compute/virtualMachines?api-version=2024-07-01"
                );
                match arm_list(&token, &url) {
                    Ok(vms) => vms
                        .iter()
                        .map(|vm| VmInfo {
                            sub_name: name.clone(),
                            sub_id: id.clone(),
                            name: vm["name"].as_str().unwrap_or("").to_string(),
                            resource_group: resource_group_from_id(vm["id"].as_str().unwrap_or("")),
                            size: vm["properties"]["hardwareProfile"]["vmSize"].as_str().unwrap_or("").to_string(),
                            location: vm["location"].as_str().unwrap_or("").to_string(),
                        })
                        .collect(),
                    Err(e) => {
                        eprintln!("warning: {name}: {e}");
                        Vec::new()
                    }
                }
            })
        })
        .collect();

    let all: Vec<VmInfo> = handles.into_iter().flat_map(|h| h.join().unwrap_or_default()).collect();
    let retiring: Vec<&VmInfo> = all.iter().filter(|vm| is_retiring(&vm.size)).collect();

    let rows: Vec<Vec<String>> = retiring
        .iter()
        .map(|vm| {
            vec![
                vm.sub_name.clone(),
                vm.sub_id.clone(),
                vm.name.clone(),
                vm.resource_group.clone(),
                vm.size.clone(),
                vm.location.clone(),
            ]
        })
        .collect();
    write_csv(&out, &["subscription name", "subscription id", "vm name", "resource group", "size", "location"], &rows)
        .expect("write retiring csv");

    let sizes: BTreeSet<&str> = retiring.iter().map(|vm| vm.size.as_str()).collect();
    let pairs = migration_options();
    let mut mig_rows: Vec<Vec<String>> = Vec::new();
    for size in sizes {
        let series_part = size.split_once('_').map(|(_, p)| p).unwrap_or(size);
        for (prefix, options) in &pairs {
            if size.starts_with(prefix.as_str()) || series_part.starts_with(prefix.as_str()) {
                mig_rows.push(vec![size.to_string(), options.clone()]);
            }
        }
    }
    mig_rows.sort();
    write_csv(&mig_out, &["Retiring VM types", "Migration options"], &mig_rows).expect("write migration csv");

    println!("Checked {} VM(s); {} retiring.", all.len(), retiring.len());
    for vm in &retiring {
        println!("- {} (Size: {}, RG: {}, Location: {})", vm.name, vm.size, vm.resource_group, vm.location);
    }
    if retiring.is_empty() {
        println!("No retiring VMs found.");
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn retiring_match() {
        assert!(is_retiring("Standard_B2s"));
        assert!(is_retiring("Standard_F4s_v2"));
        assert!(is_retiring("Standard_G5"));
        assert!(!is_retiring("Standard_D2s_v3"));
        assert!(!is_retiring("Standard_E8ds_v5"));
        assert!(!is_retiring(""));
    }

    #[test]
    fn rg_from_id() {
        let id = "/subscriptions/x/resourceGroups/my-rg/providers/Microsoft.Compute/virtualMachines/vm1";
        assert_eq!(resource_group_from_id(id), "my-rg");
    }

    #[test]
    fn csv_escaping() {
        assert_eq!(csv_field("plain"), "plain");
        assert_eq!(csv_field("a,b"), "\"a,b\"");
        assert_eq!(csv_field("q\"q"), "\"q\"\"q\"");
    }
}
