prevent_destroy = try(include.root.locals.vars.env_prevent_destroy, true)

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  purpose      = basename(get_terragrunt_dir())
  handler_src  = "${get_repo_root()}/units/lambda/maintenance_switcher/src"
  create_sg    = try(values.create_security_group, false)
  external_sgs = try(values.lambda_security_group_ids, [])
  vpc_attach   = local.create_sg || length(local.external_sgs) > 0
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    vpc_id          = "vpc-00000000000000000"
    private_subnets = ["subnet-00000000000000000", "subnet-00000000000000001"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "eks" {
  config_path = find_in_parent_folders("cluster")
  mock_outputs = {
    cluster_name                       = "dummy_cluster_name"
    cluster_endpoint                   = "https://mock.eks.amazonaws.com"
    cluster_certificate_authority_data = "mock"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

generate "k8s_provider" {
  path      = "k8s_provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "kubernetes" {
      host                   = "${dependency.eks.outputs.cluster_endpoint}"
      cluster_ca_certificate = base64decode("${dependency.eks.outputs.cluster_certificate_authority_data}")
      exec {
        api_version = "client.authentication.k8s.io/v1beta1"
        command     = "aws"
        args        = ["eks", "get-token", "--cluster-name", "${dependency.eks.outputs.cluster_name}", "--role-arn", "arn:aws:iam::${include.root.locals.account.id}:role/terragrunt", "--profile", "${include.root.locals.account.name}"]
      }
    }
  EOF
}

terraform { source = "${include.root.locals.tf_module_path}/aws/lambda.git?ref=main" }

inputs = {
  name        = try(values.name, replace(local.purpose, "_", "-"))
  description = try(values.description, "Maintenance toggle — probes services, patches ALB ingress and suspends HelmRelease")

  source_path = local.handler_src
  handler     = try(values.handler, "handler.lambda_handler")
  runtime     = try(values.runtime, "python3.12")
  timeout     = try(values.timeout, 60)
  memory_size = try(values.memory_size, 256)

  log_retention_days = try(values.log_retention_days, 14)
  schedule           = try(values.schedule, "rate(1 minute)")

  create_security_group  = local.create_sg
  vpc_id                 = local.create_sg ? dependency.vpc.outputs.vpc_id : null
  vpc_subnet_ids         = local.vpc_attach ? dependency.vpc.outputs.private_subnets : []
  vpc_security_group_ids = local.create_sg ? [] : local.external_sgs

  eks_cluster_name         = dependency.eks.outputs.cluster_name
  eks_namespaces           = try(values.eks_namespaces, [])
  eks_kubernetes_groups    = try(values.eks_kubernetes_groups, [])
  enable_ingress_discovery = try(values.enable_ingress_discovery, false)

  environment_variables = merge(
    {
      EKS_CLUSTER_NAME      = dependency.eks.outputs.cluster_name
      EKS_ENDPOINT          = dependency.eks.outputs.cluster_endpoint
      EKS_CA_DATA           = dependency.eks.outputs.cluster_certificate_authority_data
      FAILURE_THRESHOLD     = "1"
      RECOVERY_THRESHOLD    = "3"
      PROBE_SAMPLES         = "10"
      PROBE_ERROR_THRESHOLD = "50"
      MAINTENANCE_HOST      = "maintenance.${try(include.root.locals.int_roots[0], "")}"
      SSM_STATE_PATH        = "/maintenance-switcher/${include.root.locals.env}/state"
    },
    try(values.environment_variables, {})
  )

  policy_statements = merge(
    {
      ssm_state = {
        effect    = "Allow"
        actions   = ["ssm:GetParameter", "ssm:PutParameter"]
        resources = ["arn:aws:ssm:${include.root.locals.region}:${include.root.locals.account.id}:parameter/maintenance-switcher/*"]
      }
    },
    try(values.policy_statements, {})
  )

  k8s_rbac_rules = [
    {
      api_groups     = ["networking.k8s.io"]
      resources      = ["ingresses"]
      resource_names = ["maintenance-page-int"]
      verbs          = ["get", "patch", "update"]
    },
    {
      api_groups     = ["helm.toolkit.fluxcd.io"]
      resources      = ["helmreleases"]
      resource_names = ["maintenance-page"]
      verbs          = ["get", "patch", "update"]
    },
  ]

  tags = merge(
    try(values.tags, {}),
    { Purpose = local.purpose }
  )
}
