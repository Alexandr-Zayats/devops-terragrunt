# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform { source = "${include.root.locals.tf_module_path}/aws/ssh.git" }

inputs = {
  purpose   = basename(get_terragrunt_dir())
  algorithm = "RSA"
  rsa_bits  = 4096
}
