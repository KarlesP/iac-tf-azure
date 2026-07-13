//! Pre-flight Azure Policy check for a Terraform plan.
//!
//! Usage: policy-preflight <plan.json> <assignments.json> <definitions.json> <set_definitions.json>
//!
//! Maps the plan's created resource types to ARM types and scans every policy
//! assignment in scope (initiatives expanded) for rules targeting those types.
//! Markdown report on stdout. Exit 1 = Deny-effect conflict found.
//!
//! ponytail: structural scan for `field: type` conditions, not a full policy
//! evaluator; complex rules surface as warnings, apply-time errors are the net.

use serde_json::Value;
use std::collections::{BTreeMap, BTreeSet};
use std::fs;

const TF_TO_ARM: &[(&str, &str)] = &[
    ("azurerm_key_vault", "Microsoft.KeyVault/vaults"),
    ("azurerm_storage_account", "Microsoft.Storage/storageAccounts"),
    ("azurerm_storage_table", "Microsoft.Storage/storageAccounts/tableServices/tables"),
    ("azurerm_windows_web_app", "Microsoft.Web/sites"),
    ("azurerm_linux_function_app", "Microsoft.Web/sites"),
    ("azurerm_windows_function_app", "Microsoft.Web/sites"),
    ("azurerm_service_plan", "Microsoft.Web/serverfarms"),
    ("azurerm_static_web_app", "Microsoft.Web/staticSites"),
    ("azurerm_application_gateway", "Microsoft.Network/applicationGateways"),
    ("azurerm_public_ip", "Microsoft.Network/publicIPAddresses"),
    ("azurerm_virtual_network", "Microsoft.Network/virtualNetworks"),
    ("azurerm_subnet", "Microsoft.Network/virtualNetworks/subnets"),
    ("azurerm_network_interface", "Microsoft.Network/networkInterfaces"),
    ("azurerm_network_security_group", "Microsoft.Network/networkSecurityGroups"),
    ("azurerm_mssql_server", "Microsoft.Sql/servers"),
    ("azurerm_mssql_database", "Microsoft.Sql/servers/databases"),
    ("azurerm_mssql_managed_instance", "Microsoft.Sql/managedInstances"),
    ("azurerm_cosmosdb_account", "Microsoft.DocumentDB/databaseAccounts"),
    ("azurerm_linux_virtual_machine", "Microsoft.Compute/virtualMachines"),
    ("azurerm_windows_virtual_machine", "Microsoft.Compute/virtualMachines"),
    ("azurerm_windows_virtual_machine_scale_set", "Microsoft.Compute/virtualMachineScaleSets"),
    ("azurerm_container_registry", "Microsoft.ContainerRegistry/registries"),
    ("azurerm_container_group", "Microsoft.ContainerInstance/containerGroups"),
    ("azurerm_container_app", "Microsoft.App/containerApps"),
    ("azurerm_container_app_environment", "Microsoft.App/managedEnvironments"),
    ("azurerm_virtual_desktop_host_pool", "Microsoft.DesktopVirtualization/hostPools"),
    ("azurerm_application_insights", "Microsoft.Insights/components"),
    ("azurerm_resource_group", "Microsoft.Resources/subscriptions/resourceGroups"),
];

fn load(path: &str) -> Value {
    serde_json::from_str(&fs::read_to_string(path).unwrap_or_else(|e| panic!("{path}: {e}")))
        .unwrap_or_else(|e| panic!("{path}: {e}"))
}

fn arr(v: &Value) -> &[Value] {
    v.as_array().map(Vec::as_slice).unwrap_or(&[])
}

fn s(v: &Value) -> String {
    v.as_str().map(str::to_string).unwrap_or_else(|| v.to_string())
}

/// (lowercase arm type -> display arm type) for created resources, plus unmapped tf types
fn planned_arm_types(plan: &Value) -> (BTreeMap<String, String>, Vec<String>) {
    let mut tf_types = BTreeSet::new();
    for rc in arr(&plan["resource_changes"]) {
        if arr(&rc["change"]["actions"]).iter().any(|a| a == "create") {
            if let Some(t) = rc["type"].as_str() {
                tf_types.insert(t.to_string());
            }
        }
    }
    let mut arm = BTreeMap::new();
    let mut unmapped = Vec::new();
    for t in tf_types {
        match TF_TO_ARM.iter().find(|(tf, _)| *tf == t) {
            Some((_, a)) => {
                arm.insert(a.to_lowercase(), a.to_string());
            }
            None => unmapped.push(t),
        }
    }
    (arm, unmapped)
}

/// Collect every value used in a `field: type` condition inside a policy rule
fn type_conditions(node: &Value, found: &mut BTreeSet<String>) {
    match node {
        Value::Object(map) => {
            if map.get("field").and_then(Value::as_str).map(str::to_lowercase) == Some("type".into()) {
                for key in ["equals", "like"] {
                    if let Some(v) = map.get(key) {
                        found.insert(s(v).to_lowercase());
                    }
                }
                for key in ["in", "notIn"] {
                    for v in arr(map.get(key).unwrap_or(&Value::Null)) {
                        found.insert(s(v).to_lowercase());
                    }
                }
            }
            for v in map.values() {
                type_conditions(v, found);
            }
        }
        Value::Array(items) => items.iter().for_each(|v| type_conditions(v, found)),
        _ => {}
    }
}

/// Resolve the rule's effect through assignment params -> member params -> definition default
fn resolve_effect(rule: &Value, a_params: &Value, m_params: &Value, def: &Value) -> (String, bool) {
    let raw = s(&rule["then"]["effect"]);
    let name = match raw.strip_prefix("[parameters('").and_then(|r| r.strip_suffix("')]")) {
        Some(n) => n.to_string(),
        None => return (raw.to_lowercase(), true),
    };
    for params in [m_params, a_params] {
        let v = &params[&name]["value"];
        if !v.is_null() {
            return (s(v).to_lowercase(), true);
        }
    }
    let default = &def["parameters"][&name]["defaultValue"];
    if !default.is_null() {
        return (s(default).to_lowercase(), true);
    }
    (format!("parameter '{name}' (unresolved)"), false)
}

fn display_name<'a>(v: &'a Value) -> String {
    v["displayName"].as_str().or(v["name"].as_str()).unwrap_or("?").to_string()
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() < 5 {
        eprintln!("usage: policy-preflight <plan.json> <assignments.json> <definitions.json> <set_definitions.json>");
        std::process::exit(2);
    }
    let (plan, assignments, definitions, set_definitions) =
        (load(&args[1]), load(&args[2]), load(&args[3]), load(&args[4]));

    let (arm_types, unmapped) = planned_arm_types(&plan);
    let defs_by_id: BTreeMap<String, &Value> = arr(&definitions)
        .iter()
        .filter_map(|d| d["id"].as_str().map(|id| (id.to_lowercase(), d)))
        .collect();
    let sets_by_id: BTreeMap<String, &Value> = arr(&set_definitions)
        .iter()
        .filter_map(|d| d["id"].as_str().map(|id| (id.to_lowercase(), d)))
        .collect();

    let mut conflicts: Vec<[String; 5]> = Vec::new();
    let mut warnings: Vec<String> = Vec::new();
    let mut notices: Vec<String> = Vec::new();

    for a in arr(&assignments) {
        if s(&a["enforcementMode"]).eq_ignore_ascii_case("donotenforce") {
            continue;
        }
        let a_name = display_name(a);
        let target_id = s(&a["policyDefinitionId"]).to_lowercase();

        // (definition, member params)
        let mut members: Vec<(&Value, Value)> = Vec::new();
        if target_id.contains("/policysetdefinitions/") {
            if let Some(set) = sets_by_id.get(&target_id) {
                for r in arr(&set["policyDefinitions"]) {
                    if let Some(d) = defs_by_id.get(&s(&r["policyDefinitionId"]).to_lowercase()) {
                        members.push((d, r["parameters"].clone()));
                    }
                }
            }
        } else if let Some(d) = defs_by_id.get(&target_id) {
            members.push((d, Value::Null));
        } else {
            warnings.push(format!("assignment **{a_name}**: definition not found in scope listing"));
        }

        for (d, m_params) in members {
            let rule = &d["policyRule"];
            let mut targeted = BTreeSet::new();
            type_conditions(&rule["if"], &mut targeted);
            let hits: Vec<&String> =
                arm_types.iter().filter(|(k, _)| targeted.contains(*k)).map(|(_, v)| v).collect();
            if hits.is_empty() {
                continue;
            }
            let types = hits.iter().map(|h| h.as_str()).collect::<Vec<_>>().join(", ");
            let (effect, resolved) = resolve_effect(rule, &a["parameters"], &m_params, d);
            let p_name = display_name(d);
            if resolved && (effect == "deny" || effect == "denyaction") {
                conflicts.push([p_name, a_name.clone(), effect, types, s(&a["scope"])]);
            } else if !resolved {
                warnings.push(format!(
                    "**{p_name}** (assignment: {a_name}) targets {types} with effect {effect} — verify manually"
                ));
            } else {
                notices.push(format!("{p_name} (`{effect}`, assignment: {a_name})"));
            }
        }
    }

    println!("## Policy pre-flight\n");
    let type_list: Vec<&String> = arm_types.values().collect();
    println!(
        "Planned ARM types: {}\n",
        if type_list.is_empty() { "none mapped".into() } else { type_list.iter().map(|t| t.as_str()).collect::<Vec<_>>().join(", ") }
    );
    if !unmapped.is_empty() {
        println!("Unmapped Terraform types (not checked): `{}`\n", unmapped.join("`, `"));
    }
    if !conflicts.is_empty() {
        println!("### ❌ Conflicts — deployment blocked\n");
        println!("| Policy | Assignment | Effect | Resource types | Scope |");
        println!("|---|---|---|---|---|");
        for [p, a, e, t, sc] in &conflicts {
            println!("| {p} | {a} | `{e}` | {t} | `{sc}` |");
        }
        println!("\n**What to do:** adjust the deployment's tfvars to satisfy the policy, request an exemption for the target scope, or deploy to a scope where the assignment does not apply.\n");
    }
    if !warnings.is_empty() {
        println!("### ⚠️ Needs manual review\n");
        warnings.iter().for_each(|w| println!("- {w}"));
        println!();
    }
    if !notices.is_empty() {
        println!("### ℹ️ Non-blocking policies touching these types\n");
        notices.iter().for_each(|n| println!("- {n}"));
        println!();
    }
    if conflicts.is_empty() {
        println!("### ✅ No Deny-effect policies match the planned resource types\n");
        return;
    }
    std::process::exit(1);
}
