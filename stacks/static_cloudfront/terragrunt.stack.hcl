unit "cloudfront" {
  source                  = "${get_repo_root()}/units/cloudfront"
  path                    = "cloudfront"
  no_dot_terragrunt_stack = true
  values                  = try(values.cloudfront, {})
}
