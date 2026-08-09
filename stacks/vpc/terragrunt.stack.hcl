unit "vpc" {
  source                  = "${get_repo_root()}/units/vpc/vpc"
  path                    = "vpc"
  no_dot_terragrunt_stack = true
  values = {
    create_database_subnets    = try(values.create_database_subnets, false)
    create_elasticache_subnets = try(values.create_elasticache_subnets, false)
    create_redshift_subnets    = try(values.create_redshift_subnets, false)
  }
}

unit "vpc_endpoints" {
  source                  = "${get_repo_root()}/units/vpc/endpoints"
  path                    = "endpoints"
  no_dot_terragrunt_stack = true
}
