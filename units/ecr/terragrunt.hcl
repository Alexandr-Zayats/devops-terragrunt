# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.env_prevent_destroy == false ? false : true
include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  # those locals vars automaticaly discover account ids in all account`s folders
  raw_paths_to_account_files   = fileset("../../../../../*/", "account.hcl")
  moded_paths_to_account_files = [for raw_path in local.raw_paths_to_account_files : replace(raw_path, "../", "../../../../../")]
  accounts_ids_list            = [for moded_path in local.moded_paths_to_account_files : read_terragrunt_config(moded_path).locals.account.id]

  iam_account_arns = [for account_id in local.accounts_ids_list : "arn:aws:iam::${account_id}:root"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/ecr" }

inputs = {
  source_account_ids   = local.accounts_ids_list
  private_repositories = read_terragrunt_config("private_repositories_list.hcl").locals.private_repositories
  public_repositories  = read_terragrunt_config("public_repositories_list.hcl").locals.public_repositories

  # replication rules for this registry(i.e. if we want replicate images from this registry to some others)
  registry_replication_rules = read_terragrunt_config("registry_replication_rules.hcl").locals.registry_replication_rules

  enable_common_private_repositories_lifecycle_policy = true
  private_repositories_common_lifecycle_policy        = read_terragrunt_config("private_repositories_common_lifecycle_policy.hcl").locals.private_repositories_common_lifecycle_policy

  # source registry so we do not create registry policy(
  create_registry_policy   = false
  create_repository_policy = false

  # we want images being scanned as this is source registry - at the replicated registries we do not use scans
  registry_scan_type = "BASIC"
  registry_scan_rules = [
    {
      scan_frequency = "SCAN_ON_PUSH"
      filter = [
        {
          filter      = "*"
          filter_type = "WILDCARD"
        }
      ]
    }
  ]

  extra_lifecycle_policies = {
    "kaniko-cache" = read_terragrunt_config("private_repositories_common_lifecycle_policy.hcl").locals.kaniko_cache_lifecycle_policy
  }

  common_private_repos_read_access_arns = local.iam_account_arns
}
