unit "alb" {
  source                  = "${get_repo_root()}/units/alb"
  path                    = "alb"
  no_dot_terragrunt_stack = true
  values = {
    health_check_path = try(values.alb.health_check_path, "/healthz")
  }
}

unit "cloudfront" {
  source                  = "${get_repo_root()}/units/cloudfront"
  path                    = "cloudfront"
  no_dot_terragrunt_stack = true
  values                  = try(values.cloudfront, {})
}
