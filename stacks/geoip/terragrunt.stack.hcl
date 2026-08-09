unit "geoip_role" {
  source                  = "${get_repo_root()}/units/iam/roles/geoip"
  path                    = "iam/roles/geoip"
  no_dot_terragrunt_stack = true
  values = merge(
    {
      cluster              = try(values.cluster, "1")
      service_account_name = try(values.service_account_name, "cms")
    },
    try(values.namespace, "") != "" ? {
      namespace = values.namespace
    } : {}
  )
}
