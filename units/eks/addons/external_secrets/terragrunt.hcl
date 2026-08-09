# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "eks" {
  config_path = find_in_parent_folders("cluster")
  mock_outputs = {
    cluster_name      = "dummy_cluster_name"
    oidc_provider_arn = "arn:aws:iam::${include.root.locals.account.id}:oidc-provider/oidc.eks.${include.root.locals.region}.amazonaws.com/id/EXAMPLEDUMMYID"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/k8s/external_secrets.git?ref=main" }

inputs = {
  eks_cluster_name      = dependency.eks.outputs.cluster_name
  eks_oidc_provider_arn = dependency.eks.outputs.oidc_provider_arn
  namespace             = "services"

  # narrow down resources to `*..secret|kms|ssm:/<ENV>/*`
  external_secrets_secrets_manager_arns = [
    "arn:aws:secretsmanager:${include.root.locals.region}:${include.root.locals.account.id}:secret:/${include.root.locals.env}/*",
    "arn:aws:secretsmanager:${include.root.locals.region}:${include.root.locals.account.id}:secret:AmazonMSK_${include.root.locals.env}*",
    "arn:aws:secretsmanager:${include.root.locals.region}:${include.root.locals.account.id}:secret:/common/*"
  ]
  external_secrets_ssm_parameter_arns = [
    "arn:aws:ssm:${include.root.locals.region}:${include.root.locals.account.id}:parameter/${include.root.locals.env}/*",
    "arn:aws:ssm:${include.root.locals.region}:${include.root.locals.account.id}:parameter/common/*",
  ]
  external_secrets_kms_key_arns = [
    "arn:aws:kms:${include.root.locals.region}:${include.root.locals.account.id}:key/*"
  ]
}
