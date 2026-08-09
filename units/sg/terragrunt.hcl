# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")

  mock_outputs = {
    vpc_id         = "vpc-00000000000000000"
    vpc_cidr_block = "10.0.0.0/16"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "git::https://github.com/terraform-aws-modules/terraform-aws-security-group.git?ref=v5.3.1" }

inputs = {
  name   = values.name
  vpc_id = dependency.vpc.outputs.vpc_id

  ingress_cidr_blocks = [dependency.vpc.outputs.vpc_cidr_block]
  description         = try(values.description, "[Terragrant managed]")
  ingress_rules       = try(values.ingress_rules, ["https-443-tcp"])
}
