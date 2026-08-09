include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "security_groups" {
  config_path = find_in_parent_folders("security_groups")
  mock_outputs = {
    eks_main_node_sg_id = "sg-00000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "creds" {
  config_path = find_in_parent_folders("passwords/cms/rabbitmq")
  mock_outputs = {
    user_name = "mock-user"
    password  = "mock-rabbitmq-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    database_subnets = ["subnet-00000000000000000"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/mq.git?ref=main" }

inputs = {
  identifier = join("-", [include.root.locals.env, basename(get_terragrunt_dir())])

  engine_version  = "3.13"
  instance_class  = try(values.instance_class, "mq.t3.micro")
  deployment_mode = try(values.deployment_mode, "SINGLE_INSTANCE")

  username = dependency.creds.outputs.user_name
  password = dependency.creds.outputs.password

  subnet_ids      = [dependency.vpc.outputs.database_subnets[0]]
  security_groups = [dependency.security_groups.outputs.eks_main_node_sg_id]
}
