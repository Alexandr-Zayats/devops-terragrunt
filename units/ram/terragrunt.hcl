# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  all_files     = fileset("../../../../**/", "account.hcl")
  excluded_dirs = ["demo-platform"]
  filtered_files = [
    for f in local.all_files : f
    if alltrue([
      for dir in local.excluded_dirs : !can(regex("${dir}/", f))
    ])
  ]
  moded_paths_to_account_files = [for raw_path in local.filtered_files : replace(raw_path, "../", "../../../../")]
  accounts_ids_list            = [for moded_path in local.moded_paths_to_account_files : read_terragrunt_config(moded_path).locals.account.id]
}

dependency "pca" {
  config_path = find_in_parent_folders("pca")
  mock_outputs = {
    organization    = "mock-org"
    private_ca_arn  = "arn:aws:acm-pca:${include.root.locals.region}:${include.root.locals.vars.service_accout.id}:certificate-authority/00000000-0000-0000-0000-000000000000"
    private_key_pem = "mock-private-key-pem"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/ram.git" }

inputs = {
  resource_arns = [dependency.pca.outputs.private_ca_arn]
  account_ids   = local.accounts_ids_list
}
