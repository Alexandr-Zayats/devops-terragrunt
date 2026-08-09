# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "eks" {
  config_path = find_in_parent_folders("cluster")
  mock_outputs = {
    cluster_name = "dummy_cluster_name"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "route_53" {
  config_path = find_in_parent_folders("route53")
  mock_outputs = {
    zone_arns = ["arn:aws:route53:::hostedzone/Z00000000000000000000"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/oidc.git" }

inputs = {
  eks_cluster_name = dependency.eks.outputs.cluster_name

  alb = {
    enabled = true
  }

  efs_csi = {
    enabled = true
  }

}
