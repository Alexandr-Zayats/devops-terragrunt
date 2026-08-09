# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "ca" {
  config_path = find_in_parent_folders("${include.root.locals.root_common}/pca/pca")
  mock_outputs = {
    private_ca_arn = "arn:aws:acm-pca:${include.root.locals.region}:${include.root.locals.account.id}:certificate-authority/00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/iam/policys/pca.git" }

inputs = {
  purpose = basename(get_terragrunt_dir())
  pca_arn = [dependency.ca.outputs.private_ca_arn]
}
