# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  s3_dir            = find_in_parent_folders("s3/cms", "")
  s3_lighthouse_dir = find_in_parent_folders("s3/lighthouse", "")
}

dependency "eks" {
  config_path = find_in_parent_folders("eks/${values.cluster}/cluster")
  mock_outputs = {
    oidc_provider                = "https://oidc.eks.${include.root.locals.region}.amazonaws.com/id/EXAMPLEDUMMYID"
    karpenter_node_iam_role_name = "XXXXXXXX"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "s3-cms" {
  enabled     = local.s3_dir != ""
  config_path = local.s3_dir
  mock_outputs = {
    bucket_arn = "arn:aws:s3:::example-cms-bucket"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}


dependency "s3-lighthouse" {
  enabled     = local.s3_lighthouse_dir != ""
  config_path = local.s3_lighthouse_dir
  mock_outputs = {
    bucket_arn = "arn:aws:s3:::example-cms-bucket"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/iam/roles/s3?ref=main" }

inputs = {
  purpose      = basename(get_terragrunt_dir())
  provider_url = dependency.eks.outputs.oidc_provider
  s3_buckets_arns = [
    try(dependency.s3-cms.outputs.bucket_arn, ""),
    try(dependency.s3-lighthouse.outputs.bucket_arn, "")
  ]

  trusted_entities = ["arn:aws:iam::${include.root.locals.account.id}:role/${dependency.eks.outputs.karpenter_node_iam_role_name}"]
}
