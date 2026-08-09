# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  s3_cms_dir   = find_in_parent_folders("s3/cms", "")
  s3_geoip_dir = find_in_parent_folders("${include.root.locals.services}/geoip/s3/geoip", "")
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
  enabled     = local.s3_cms_dir != ""
  config_path = local.s3_cms_dir
  mock_outputs = {
    bucket_arn = "arn:aws:s3:::example-cms-bucket"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "s3-geoip" {
  enabled     = local.s3_geoip_dir != ""
  config_path = local.s3_geoip_dir
  mock_outputs = {
    bucket_arn = "arn:aws:s3:::example-geoip"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/iam/roles/s3-irsa.git" }

inputs = {
  purpose              = try(values.purpose, basename(get_terragrunt_dir()))
  provider_url         = dependency.eks.outputs.oidc_provider
  bucket_arns          = concat([try(dependency.s3-cms.outputs.bucket_arn, "")], local.s3_geoip_dir != "" ? [dependency.s3-geoip.outputs.bucket_arn] : [])
  namespace            = try(values.namespace, "")
  namespace_patterns   = try(values.namespace_patterns, ["*-cms"])
  service_account_name = try(values.service_account_name, "cms")
  trusted_entities = try(values.trusted_entities, [
    "arn:aws:iam::${include.root.locals.account.id}:root"
  ])
}
