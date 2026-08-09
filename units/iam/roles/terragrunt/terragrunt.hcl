prevent_destroy = true || include.root.locals.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  root_dir = get_parent_terragrunt_dir()

  account_files = [
    for f in split("\n", trimspace(
      run_cmd(
        "bash", "-c",
        "find ${local.root_dir} -type f -name 'account.hcl'"
      )
    )) :
    f
  ]

  account_ids = [
    for f in local.account_files :
    tostring(read_terragrunt_config(f).locals.account.id)
    if can(read_terragrunt_config(f).locals.account.id)
  ]

  root_account = tostring(include.root.locals.account.id)
}

inputs = {
  account_ids = concat([local.root_account], local.account_ids)
}

terraform { source = "${include.root.locals.tf_module_path}/aws/iam/roles/terragrunt.git" }

