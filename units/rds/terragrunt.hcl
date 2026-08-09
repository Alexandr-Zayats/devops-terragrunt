include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    database_subnets      = ["subnet-00000000000000000"]
    database_subnet_group = "mock-db-subnet-group"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "security_groups" {
  config_path = find_in_parent_folders("security_groups")
  mock_outputs = {
    rds_sg_id = "sg-11111111111111111"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "creds" {
  config_path = find_in_parent_folders(format("passwords/%s", try(values.secret, "cms")))
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "git::https://github.com/terraform-aws-modules/terraform-aws-rds.git?ref=v6.3.0" }

inputs = {
  identifier = join("-", [include.root.locals.env, basename(get_terragrunt_dir())])

  engine               = try(values.engine, "mysql")
  engine_version       = try(values.engine_version, "8.4.5")
  major_engine_version = try(values.major_engine_version, "8.4")
  family               = try(values.family, "mysql8.4")


  instance_class              = try(var.instance_class, "db.t4g.micro")
  allocated_storage           = 20
  manage_master_user_password = false

  db_name  = try(values.name, "demo-platform")
  username = dependency.creds.outputs.user_name
  password = dependency.creds.outputs.password
  port     = try(values.port, "3306")

  vpc_security_group_ids = [dependency.security_groups.outputs.rds_sg_id]
  subnet_ids             = dependency.vpc.outputs.database_subnets
  db_subnet_group_name   = dependency.vpc.outputs.database_subnet_group

  publicly_accessible = false
  skip_final_snapshot = true
  skip_db_creation    = false
}
