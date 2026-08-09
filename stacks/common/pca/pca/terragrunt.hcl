# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  raw_paths_to_account_files   = fileset("../../../../*/", "account.hcl")
  moded_paths_to_account_files = [for raw_path in local.raw_paths_to_account_files : replace(raw_path, "../", "../../../../")]
  accounts_ids_list            = [for moded_path in local.moded_paths_to_account_files : read_terragrunt_config(moded_path).locals.account.id]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/pc_authority.git" }

inputs = {
  cross_account_ids   = local.accounts_ids_list
  ca_common_name      = "Corp Root CA"
  organization        = "demo-platform"
  organizational_unit = "Security"
  country             = "CA"
  state               = "Toronto"
  locality            = "Toronto"
  ca_validity_years   = 5
}
