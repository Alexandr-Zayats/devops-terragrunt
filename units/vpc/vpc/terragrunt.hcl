# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  cluster_name = "${include.root.locals.cluster_name}-${include.root.locals.active_cluster_index}"
}

terraform { source = "${include.root.locals.tf_module_path}/aws/vpc/vpc.git?ref=main" }

inputs = {
  create_database_subnets    = try(values.create_database_subnets, false)
  create_elasticache_subnets = try(values.create_elasticache_subnets, false)
  create_redshift_subnets    = try(values.create_redshift_subnets, false)

  public_subnet_tags = {
    "kubernetes.io/role/elb" : "1",
    "kubernetes.io/cluster/${local.cluster_name}" : "shared"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" : "1",
    "karpenter.sh/private-subnet" : "true",
    "karpenter.sh/discovery" : "${local.cluster_name}",
    "kubernetes.io/cluster/${local.cluster_name}" : "shared"
  }

  infra_subnet_tags = {
    "kubernetes.io/role/internal-elb" : "1",
    "karpenter.sh/infra-subnet" : "true",
    "kubernetes.io/cluster/${local.cluster_name}" : "shared",
    "karpenter.sh/discovery" : "${local.cluster_name}"
  }

  database_subnet_tags = {
    "kubernetes.io/role/internal-elb" : "1",
    "karpenter.sh/infra-subnet" : "true",
    "kubernetes.io/cluster/${local.cluster_name}" : "shared",
    "karpenter.sh/discovery" : "${local.cluster_name}"
  }

  elasticache_subnet_tags = {
    "kubernetes.io/role/internal-elb" : "1",
    "karpenter.sh/infra-subnet" : "true",
    "kubernetes.io/cluster/${local.cluster_name}" : "shared",
    "karpenter.sh/discovery" : "${local.cluster_name}"
  }

  redshift_subnet_tags = {
    "kubernetes.io/role/internal-elb" : "1",
    "karpenter.sh/infra-subnet" : "true",
    "kubernetes.io/cluster/${local.cluster_name}" : "shared",
    "karpenter.sh/discovery" : "${local.cluster_name}"
  }
}

