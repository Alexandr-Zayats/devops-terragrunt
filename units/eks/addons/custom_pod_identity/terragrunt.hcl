# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  policy_template_dir = "${get_terragrunt_dir()}/policy_templates"
  # values.custom_policy_jsons may contain raw JSON documents or template names.
  # If an entry is valid JSON, pass it through; otherwise treat it as a template name and load from policy_templates/<name>.json
  custom_policy_inputs = try(values.custom_policy_jsons, [])
  custom_policy_docs = [
    for entry in local.custom_policy_inputs :
    can(jsondecode(entry)) ? entry : file("${local.policy_template_dir}/${entry}.json")
  ]
}

dependency "eks" {
  config_path = find_in_parent_folders("cluster")
  mock_outputs = {
    cluster_name = "dummy_cluster_name"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/oidc.git" }

inputs = {
  eks_cluster_name    = dependency.eks.outputs.cluster_name
  custom_name         = try(values.custom_name, null)
  custom_policy_jsons = local.custom_policy_docs
  custom_associations = try(values.custom_associations, {})
}
