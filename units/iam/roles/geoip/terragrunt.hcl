# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "eks" {
  config_path = find_in_parent_folders("eks/${values.cluster}/cluster")
  mock_outputs = {
    oidc_provider = "https://oidc.eks.${include.root.locals.region}.amazonaws.com/id/EXAMPLEDUMMYID"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "s3-geoip" {
  config_path = find_in_parent_folders("${include.root.locals.services}/geoip/s3/geoip")
  mock_outputs = {
    bucket_arn          = "arn:aws:s3:::example-geoip"
    readonly_policy_arn = "arn:aws:iam::${include.root.locals.vars.service_accout.id}:policy/example-geoip-readonly"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/iam/roles/geoip-irsa.git" }

inputs = {
  purpose              = "geoip-irsa"
  provider_url         = dependency.eks.outputs.oidc_provider
  bucket_arn           = dependency.s3-geoip.outputs.bucket_arn
  namespace            = try(values.namespace, "${include.root.locals.env}-cms")
  namespace_patterns   = try(values.namespace_patterns, ["*"])
  service_account_name = try(values.service_account_name, "cms")
}
