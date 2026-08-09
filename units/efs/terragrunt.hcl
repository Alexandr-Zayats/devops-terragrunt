include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "vpc" { config_path = find_in_parent_folders("network/vpc") }
dependency "security_groups" { config_path = find_in_parent_folders("security_groups") }

terraform { source = "${include.root.locals.tf_module_path}/aws/efs" }

inputs = {
  purpose = basename(get_terragrunt_dir())

  lifecycle_policy = {
    transition_to_ia = "AFTER_30_DAYS"
  }

  vpc_private_subnets = dependency.vpc.outputs.private_subnets
  security_group_id   = dependency.security_groups.outputs.efs_sg_id
}

