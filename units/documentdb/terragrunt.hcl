include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    database_subnets = [
      "subnet-00000000000000000",
      "subnet-11111111111111111",
      "subnet-22222222222222222",
    ]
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
  config_path = find_in_parent_folders(format("passwords/%s", try(values.secret, "cms/documentdb")))
  mock_outputs = {
    user_name = "mock-docdb-user"
    password  = "mock-docdb-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/documentdb.git?ref=main" }

inputs = {
  identifier = join("-", [include.root.locals.env, basename(get_terragrunt_dir())])

  engine_version = try(values.engine_version, "5.0")
  instance_class = try(values.instance_class, "db.t4g.medium")
  instance_count = try(values.instance_count, 3)

  master_username = dependency.creds.outputs.user_name
  master_password = dependency.creds.outputs.password

  subnet_ids             = dependency.vpc.outputs.database_subnets
  vpc_security_group_ids = [dependency.security_groups.outputs.rds_sg_id]

  backup_retention_period      = try(values.backup_retention_period, 7)
  preferred_backup_window      = try(values.preferred_backup_window, "03:00-04:00")
  preferred_maintenance_window = try(values.preferred_maintenance_window, "sun:04:00-sun:05:00")
  enabled_cloudwatch_logs_exports = try(
    values.enabled_cloudwatch_logs_exports,
    ["audit", "profiler"]
  )

  performance_insights_enabled = try(values.performance_insights_enabled, true)
  deletion_protection          = try(values.deletion_protection, true)
  skip_final_snapshot          = try(values.skip_final_snapshot, false)
  apply_immediately            = try(values.apply_immediately, false)
}
