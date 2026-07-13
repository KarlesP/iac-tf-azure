
locals {
  service_unit_b64 = base64encode(replace(file("${path.module}/gh_sh_runner.service"), "\r\n", "\n"))
  cloud_init = templatefile("${path.module}/cloud-init.yaml", {
    service_unit                   = local.service_unit_b64
    runner_file                    = var.runner_file
    gh_token                       = var.gh_token
    ORG                            = var.organization
    REPO                           = var.repository
    username                       = var.admin_username
  })
}
