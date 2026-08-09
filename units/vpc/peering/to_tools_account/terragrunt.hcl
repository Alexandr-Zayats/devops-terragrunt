include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "role" {
  config_path = find_in_parent_folders("global/.terragrunt-stack/iam/roles/terragrunt")
  mock_outputs = {
    arn = "arn:aws:iam::${include.root.locals.account.id}:role/mock-role"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "vpc" {
  config_path = find_in_parent_folders("vpc")
  mock_outputs = {
    vpc_id = "vpc-00000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "accepter_vpc" {
  config_path = find_in_parent_folders("${include.root.locals.services}/network/vpc")
  mock_outputs = {
    vpc_id = "vpc-11111111111111111"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/vpc/peering.git" }

inputs = {
  requester_aws_assume_role_arn = dependency.role.outputs.arn
  requester_aws_profile         = include.root.locals.account.name
  requester_vpc_id              = dependency.vpc.outputs.vpc_id
  requester_region              = include.root.locals.region
  accepter_aws_assume_role_arn  = "arn:aws:iam::${include.root.locals.vars.service_accout.id}:role/terragrunt"
  accepter_aws_profile          = "demo-platform-services"
  accepter_vpc_id               = dependency.accepter_vpc.outputs.vpc_id
  accepter_region               = include.root.locals.region
}
