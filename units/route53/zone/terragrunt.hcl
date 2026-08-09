# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    vpc_id = "vpc-00000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/route53/zone.git" }

inputs = {
  zone_name = join(".",
    [
      include.root.locals.env,
      values.private ?
      include.root.locals.vars.domains.int :
      include.root.locals.vars.domains.main
    ]
  )
  vpc_id  = dependency.vpc.outputs.vpc_id
  private = values.private
}
