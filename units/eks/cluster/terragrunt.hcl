# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    vpc_id          = "vpc-00000000000000000"
    vpc_cidr_block  = "10.0.0.0/16"
    private_subnets = ["subnet-00000000000000000", "subnet-00000000000000001"]
    infra_subnets   = ["subnet-11111111111111110", "subnet-11111111111111111"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "security_groups" {
  config_path = find_in_parent_folders("security_groups")
  mock_outputs = {
    eks_main_additional_sg_id = "XXXXXXXXXXXX"
    eks_main_node_sg_id       = "XXXXXXXXXXXX"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "gitlab" {
  config_path = find_in_parent_folders("${include.root.locals.root_global}/gitlab/repo/fluxcd")
  mock_outputs = {
    gitlab_project_path = "XXXXXXXXXXXX"
    gitlab_token        = "XXXXXXXXXXXX"
    gitlab_user         = "XXXXXXXXXXXX"
    gitlab_project_id   = "XXXXXXXXXXXX"
    deploy_key          = "XXXXXXXXXXXX"
    private_key_pem     = "XXXXXXXXXXXX"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "pca_policy" {
  config_path = find_in_parent_folders("global/.terragrunt-stack/iam/policy/pca")
  mock_outputs = {
    arn        = "arn:aws:iam::${include.root.locals.account.id}:policy/mock-pca-policy"
    pca_policy = "mock-pca-policy"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/eks.git?ref=main" }

generate "karpenter_node_cms_s3_assume" {
  path      = "karpenter_node_cms_s3_assume.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
data "aws_iam_policy_document" "karpenter_node_cms_s3_assume" {
  statement {
    sid    = "AllowCmsS3AssumeRole"
    effect = "Allow"

    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
    ]

    resources = [
      "arn:aws:iam::${include.root.locals.account.id}:role/${include.root.locals.vars.project}-${include.root.locals.env}-cms-s3-irsa",
    ]
  }
}

resource "aws_iam_role_policy" "karpenter_node_cms_s3_assume" {
  name   = "${include.root.locals.vars.project}-${include.root.locals.env}-cms-s3-assume"
  role   = module.karpenter.node_iam_role_name
  policy = data.aws_iam_policy_document.karpenter_node_cms_s3_assume.json
}
EOF
}

inputs = {
  cluster_name          = join("-", [include.root.locals.cluster_name, basename(dirname(get_terragrunt_dir()))])
  short_cluster_name    = join("-", [include.root.locals.env, basename(dirname(get_terragrunt_dir()))])
  vpc_id                = dependency.vpc.outputs.vpc_id
  vpc_cidr              = dependency.vpc.outputs.vpc_cidr_block
  subnet_ids            = dependency.vpc.outputs.private_subnets
  control_plane_subnets = dependency.vpc.outputs.infra_subnets

  eks_managed_node_groups = jsondecode(templatefile(
    "${get_repo_root()}/templates/eks_node_group.tmpl.hcl", {
      cluster_name = include.root.locals.cluster_name
    }
  ))

  cluster_security_group_id = dependency.security_groups.outputs.eks_main_additional_sg_id
  node_security_group_id    = dependency.security_groups.outputs.eks_main_node_sg_id

  aws_vpc_cni_driver_enable_prefix_delegation = values.aws_vpc_cni_driver_enable_prefix_delegation
  enable_cluster_creator_admin_permissions    = values.enable_cluster_creator_admin_permissions
  cluster_endpoint_public_access_enabled      = values.cluster_endpoint_public_access_enabled

  # GitLAb
  # keep backward compatibility with older dep interfaces that exposed path_with_namespace
  gitlab_project_path = try(dependency.gitlab.outputs.gitlab_project_path, dependency.gitlab.outputs.path_with_namespace)
  private_key_pem     = dependency.gitlab.outputs.private_key_pem
  gitlab_token        = dependency.gitlab.outputs.gitlab_token
  gitlab_user         = dependency.gitlab.outputs.gitlab_user

  pca_policy = dependency.pca_policy.outputs.arn
}
