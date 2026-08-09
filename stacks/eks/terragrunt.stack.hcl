
unit "eks_cluster" {
  source                  = "${get_repo_root()}/units/eks/cluster"
  path                    = "cluster"
  no_dot_terragrunt_stack = true
  values = {
    aws_vpc_cni_driver_enable_prefix_delegation = values.eks.aws_vpc_cni_driver_enable_prefix_delegation
    enable_cluster_creator_admin_permissions    = values.eks.enable_cluster_creator_admin_permissions
    cluster_endpoint_public_access_enabled      = values.eks.cluster_endpoint_public_access_enabled
  }
}

unit "eks_addons_pod_identity" {
  source                  = "${get_repo_root()}/units/eks/addons/pod_identity"
  path                    = "addons/pod_identity"
  no_dot_terragrunt_stack = true
}

unit "eks_addons_external_secrets" {
  source                  = "${get_repo_root()}/units/eks/addons/external_secrets"
  path                    = "addons/external_secrets"
  no_dot_terragrunt_stack = true
}

unit "eks_addons_terraform_to_flux" {
  source                  = "${get_repo_root()}/units/eks/addons/terraform_to_flux"
  path                    = "addons/terraform_to_flux"
  no_dot_terragrunt_stack = true
}

unit "eks_addons_custom_pod_identity_externaldns" {
  source                  = "${get_repo_root()}/units/eks/addons/custom_pod_identity"
  path                    = "addons/externaldns"
  no_dot_terragrunt_stack = true
  values = {
    custom_name         = "externaldns"
    custom_policy_jsons = ["external-dns"]
    custom_associations = {
      externaldns = {
        cluster_name    = "demo-platform-${values.eks.env}-${values.eks.index}"
        namespace       = "kube-system"
        service_account = "external-dns-shared"
      }
    }
  }
}

unit "eks_addons_custom_pod_identity_cms" {
  source                  = "${get_repo_root()}/units/eks/addons/custom_pod_identity"
  path                    = "addons/cms"
  no_dot_terragrunt_stack = true
  values = {
    custom_name = "ecms"
    custom_policy_jsons = [
      "s3",
      jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "rds:DescribeDBInstances"
            ]
            Resource = "arn:aws:rds:*:*:db:${values.eks.env}-cms"
          },
          {
            Effect = "Allow"
            Action = [
              "rds:CreateDBSnapshot"
            ]
            Resource = [
              "arn:aws:rds:*:*:db:${values.eks.env}-cms",
              "arn:aws:rds:*:*:snapshot:rds-${values.eks.env}-cms-*"
            ]
          },
          {
            Effect = "Allow"
            Action = [
              "rds:DescribeDBSnapshots",
              "rds:DeleteDBSnapshot"
            ]
            Resource = [
              "arn:aws:rds:*:*:db:${values.eks.env}-cms",
              "arn:aws:rds:*:*:snapshot:rds-${values.eks.env}-cms-*"
            ]
          }
        ]
      })
    ]
    custom_associations = {
      externaldns = {
        cluster_name    = "demo-platform-${values.eks.env}-${values.eks.index}"
        namespace       = "${values.eks.env}-cms"
        service_account = "cms"
      }
    }
  }
}
