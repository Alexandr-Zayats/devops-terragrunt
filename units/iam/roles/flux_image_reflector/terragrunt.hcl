# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  s3_cms_dir = find_in_parent_folders("s3/cms", "")
}

dependency "eks" {
  config_path = find_in_parent_folders("eks/${values.cluster}/cluster")
  mock_outputs = {
    oidc_provider = "https://oidc.eks.${include.root.locals.region}.amazonaws.com/id/EXAMPLEDUMMYID"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "s3-cms" {
  enabled     = local.s3_cms_dir != ""
  config_path = local.s3_cms_dir
  mock_outputs = {
    bucket_arn = "arn:aws:s3:::example-cms-bucket"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/iam/roles/s3-irsa.git" }

inputs = {
  purpose              = try(values.purpose, "flux-image-reflector-irsa")
  provider_url         = dependency.eks.outputs.oidc_provider
  bucket_arns          = [try(dependency.s3-cms.outputs.bucket_arn, "")]
  namespace            = "flux-system"
  service_account_name = "image-reflector-controller"
  enable_ecr_read      = true
}
