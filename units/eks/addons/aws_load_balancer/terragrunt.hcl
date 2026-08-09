# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "eks" {
  config_path = find_in_parent_folders("eks/cluster")
  mock_outputs = {
    cluster_name      = "dummy_cluster_name"
    auth_role_arn     = "arn:aws:iam::${include.root.locals.account.id}:role/dummy-auth-role"
    oidc_provider_arn = "arn:aws:iam::${include.root.locals.account.id}:oidc-provider/oidc.eks.${include.root.locals.region}.amazonaws.com/id/EXAMPLEDUMMYID"
    vpc_id            = "vpc-00000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/k8s/alb.git?ref=main" }

inputs = {
  eks_cluster_name      = dependency.eks.outputs.cluster_name
  auth_role_arn         = dependency.eks.outputs.auth_role_arn
  eks_oidc_provider_arn = dependency.eks.outputs.oidc_provider_arn
  vpc_id                = dependency.eks.outputs.vpc_id
  deploy_helm_release   = false

}
