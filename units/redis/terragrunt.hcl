include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    database_subnet_group = "mock-db-subnet-group"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "sg" {
  config_path = find_in_parent_folders("security_groups")
  mock_outputs = {
    redis_sg_id = "sg-00000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "creds" {
  config_path = find_in_parent_folders("passwords/cms/redis")
  mock_outputs = {
    password = "mock-redis-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/elasticache.git?ref=main" }

inputs = {
  identifier           = join("-", [include.root.locals.env, basename(get_terragrunt_dir())])
  node_type            = try(values.node_type, "cache.t3.small")
  db_subnet_group_name = dependency.vpc.outputs.database_subnet_group
  security_group_ids   = [dependency.sg.outputs.redis_sg_id]
  password             = dependency.creds.outputs.password
}
