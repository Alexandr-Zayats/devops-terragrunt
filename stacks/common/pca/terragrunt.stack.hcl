unit "pca" {
  source                  = "${get_repo_root()}/units/pca"
  path                    = "pca"
  no_dot_terragrunt_stack = true
}

unit "ram" {
  source                  = "${get_repo_root()}/units/ram"
  path                    = "ram"
  no_dot_terragrunt_stack = true
}

