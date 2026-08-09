unit "eks_addons_custom_pod_identity" {
  source                  = "${get_repo_root()}/units/eks/addons/custom_pod_identity"
  path                    = "lighthouse"
  no_dot_terragrunt_stack = true
  values = {
    custom_name         = "flux-image-reflector"
    custom_policy_jsons = ["s3"]
    custom_associations = {
      common = {
        cluster_name    = "demo-platform-tools-${values.eks.index}"
        namespace       = "service-lighthouse"
        service_account = "lighthouse"
      }
    }
  }
}

unit "eks_addons_custom_pod_identity_yace" {
  source                  = "${get_repo_root()}/units/eks/addons/custom_pod_identity"
  path                    = "yace"
  no_dot_terragrunt_stack = true
  values = {
    custom_name         = "yace"
    custom_policy_jsons = ["yace"]
    custom_associations = {
      yace = {
        cluster_name    = "demo-platform-tools-${values.eks.index}"
        namespace       = "monitoring"
        service_account = "prometheus-yace"
      }
    }
  }
}

unit "eks_addons_custom_pod_identity_gitlab" {
  source                  = "${get_repo_root()}/units/eks/addons/custom_pod_identity"
  path                    = "gitlab/runner"
  no_dot_terragrunt_stack = true
  values = {
    custom_name         = "gitlab-runner"
    custom_policy_jsons = ["ecr", "s3", "gitlab-runner"]
    custom_associations = {
      arm64 = {
        cluster_name    = "demo-platform-tools-${values.eks.index}"
        namespace       = "gitlab-runner"
        service_account = "gitlab-runner-arm64"
      }
      amd64 = {
        cluster_name    = "demo-platform-tools-${values.eks.index}"
        namespace       = "gitlab-runner"
        service_account = "gitlab-runner-amd64"
      }
    }
  }
}
