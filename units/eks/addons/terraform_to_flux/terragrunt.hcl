include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  efs_dir   = find_in_parent_folders("efs/vpn", "")
  certs_dir = find_in_parent_folders("acme", "")

  rds_creds_dir = find_in_parent_folders("passwords/cms/rds/mysql", "")
  rds_dir       = find_in_parent_folders("rds/mysql/cms", "")

  rds_psql_dir       = find_in_parent_folders("rds/psql/cms", "")
  rds_psql_creds_dir = find_in_parent_folders("passwords/cms/rds/psql", "")

  rds_heimdall_dir       = find_in_parent_folders("rds/psql/heimdall", "")
  rds_heimdall_creds_dir = find_in_parent_folders("passwords/heimdall", "")

  documentdb_dir       = find_in_parent_folders("documentdb/cms", "")
  documentdb_creds_dir = find_in_parent_folders("passwords/cms/documentdb", "")

  redis_dir                     = find_in_parent_folders("redis/cms", "")
  rabbit_dir                    = find_in_parent_folders("rabbitmq/cms", "")
  sonarqube_dir                 = find_in_parent_folders("secrets/sonarqube-google-oidc", "")
  grafana_oauth_dir             = find_in_parent_folders("secrets/grafana-google-oauth", "")
  kibana_oauth_dir              = find_in_parent_folders("secrets/kibana-google-oidc", "")
  atlas_oauth_dir               = find_in_parent_folders("secrets/atlas-google-oauth", "")
  s3_lighthouse_dir             = find_in_parent_folders("s3/lighthouse", "")
  s3_cms_dir                    = find_in_parent_folders("s3/cms", "")
  s3_geoip_dir                  = find_in_parent_folders("${include.root.locals.services}/geoip/s3/geoip", "")
  s3_backup                     = find_in_parent_folders("s3/backup", "")
  s3_gitlab-cache               = find_in_parent_folders("s3/gitlab-cache", "")
  s3_gitlab-backup              = find_in_parent_folders("s3/gitlab-backup", "")
  alb_dir                       = find_in_parent_folders("edge/alb", "")
  geoip_role_dir                = find_in_parent_folders("geoip/iam/roles/geoip", "")
  cms_s3_role_dir               = find_in_parent_folders("iam/roles/cms-backup", "")
  flux_image_reflector_role_dir = find_in_parent_folders("iam/roles/flux_image_reflector", "")

  edge_ingress_name_suffix = "edge-stack"
  edge_ingress_group_name  = "${include.root.locals.vars.project}-${include.root.locals.env}-${local.edge_ingress_name_suffix}"
  _cms_env                 = lower(trimspace(include.root.locals.env))
  _is_shared_env           = contains(["dev", "test", "stg", "prod"], local._cms_env)
  cms_s3_base_directory = try(
    values.cms_s3_base_directory,
    local._is_shared_env ? local._cms_env : "feature/${local._cms_env}"
  )

}

dependency "ca" {
  config_path = find_in_parent_folders("${include.root.locals.root_common}/pca/pca")
  mock_outputs = {
    private_ca_arn = "arn:aws:acm-pca:${include.root.locals.region}:${include.root.locals.account.id}:certificate-authority/00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "route53_externaldns_role" {
  config_path = find_in_parent_folders("${include.root.locals.services}/iam/roles/route53")
  mock_outputs = {
    arn = "arn:aws:iam::${include.root.locals.account.id}:role/external-dns-role"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "s3-backup" {
  enabled     = local.s3_backup != ""
  config_path = local.s3_backup
  mock_outputs = {
    bucket_id = "cms-bucket-id"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "s3-gitlab-cache" {
  enabled     = local.s3_gitlab-cache != ""
  config_path = local.s3_gitlab-cache
  mock_outputs = {
    bucket_id = "cms-bucket-id"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "s3-gitlab-backup" {
  enabled     = local.s3_gitlab-backup != ""
  config_path = local.s3_gitlab-backup
  mock_outputs = {
    bucket_id = "cms-bucket-id"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "s3-cms" {
  enabled     = local.s3_cms_dir != ""
  config_path = local.s3_cms_dir
  mock_outputs = {
    bucket_id = "cms-bucket-id"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "s3-lighthouse" {
  enabled     = local.s3_lighthouse_dir != ""
  config_path = local.s3_lighthouse_dir
  mock_outputs = {
    bucket_id = "mock-bucket-id"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "s3-geoip" {
  enabled     = local.s3_geoip_dir != ""
  config_path = local.s3_geoip_dir
  mock_outputs = {
    bucket_name = "mock-geoip-bucket"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "geoip_role" {
  enabled     = local.geoip_role_dir != ""
  config_path = local.geoip_role_dir
  mock_outputs = {
    arn = "arn:aws:iam::${include.root.locals.account.id}:role/${include.root.locals.vars.project}-${include.root.locals.env}-geoip-irsa"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "cms_s3_role" {
  enabled     = local.cms_s3_role_dir != ""
  config_path = local.cms_s3_role_dir
  mock_outputs = {
    arn = "arn:aws:iam::${include.root.locals.account.id}:role/${include.root.locals.vars.project}-${include.root.locals.env}-cms-s3-irsa"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "flux_image_reflector_role" {
  enabled     = local.flux_image_reflector_role_dir != ""
  config_path = local.flux_image_reflector_role_dir
  mock_outputs = {
    arn = ""
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "alb" {
  enabled     = local.alb_dir != ""
  config_path = local.alb_dir
  mock_outputs = {
    dns_name                         = "${include.root.locals.vars.project}-${include.root.locals.env}-${local.edge_ingress_name_suffix}.us-east-1.elb.amazonaws.com"
    target_group_arn                 = "arn:aws:elasticloadbalancing:${include.root.locals.region}:${include.root.locals.account.id}:targetgroup/mock/0000000000000000"
    backend_security_group_id        = "sg-00000000000000000"
    ingress_group_name               = local.edge_ingress_group_name
    ingress_scheme                   = "internet-facing"
    ingress_load_balancer_name       = local.edge_ingress_group_name
    ingress_security_groups          = "sg-11111111111111111"
    ingress_load_balancer_attributes = "routing.http.xff_header_processing.mode=remove"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    vpc_id = "vpc-00000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "eks" {
  config_path = find_in_parent_folders("cluster")
  mock_outputs = {
    cluster_certificate_authority_data = "LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURCVENDQWUyZ0F3SUJBZ0lJRXhJRlJkRTVVcFF3RFFZSktvWklodmNOQVFFTEJRQXdGVEVUTUJFR0ExVUUKQXhNS2EzVmlaWEp1WlhSbGN6QWVGdzB5TlRFeU1ERXlNelUyTkRsYUZ3MHpOVEV4TXpBd01EQXhORGxhTUJVeApFekFSQmdOVkJBTVRDbXQxWW1WeWJtVjBaWE13Z2dFaU1BMEdDU3FHU0liM0RRRUJBUVVBQTRJQkR3QXdnZ0VLCkFvSUJBUUM0RFdRQkkyMmR3aEJJVGN6Z0xnQk82bzFEZFVWM0dCNFVoOHpwNDVBaGtVM3lpVWJHb3pGTXFsSVgKUnZCWkFEaGNGN0kwMW1FSmlDTUlROEdmNnZtbDBpdEw5MnhwY01BNHdzaUREbFB3T1RacTc3YS83UlFEYmdVZgp3VStXcS9EeU9wZjFycURFNVNwMWczZXdpeGRsc2JVaTE0T0ljcit0S0JHVkFBdUN5bTUzZG5OWmlFbmZqSXFSCkIxL2dFZXV5RU9JMlA0ZjNFZzdqcWxtbnU1dmMwNlg5RmpzM3JvamV3alA0UTYxdkJPWGZmNmJxaFF3dXNHeFUKWmhUd0k4VUlOK1ROMklBRTJtbk9IekVCUkROOHZOb0M2TVBDZytybmROMjd5ZGtCb3hKNWlZNXVyZjEvTXU5NApNMGVlUkg3MldXQ29uVW9jWUhVWkVlRUZ3Z2MvQWdNQkFBR2pXVEJYTUE0R0ExVWREd0VCL3dRRUF3SUNwREFQCkJnTlZIUk1CQWY4RUJUQURBUUgvTUIwR0ExVWREZ1FXQkJURnc0TmFGalY5WjEvNnBzTmttUlRjTFFyQ3JqQVYKQmdOVkhSRUVEakFNZ2dwcmRXSmxjbTVsZEdWek1BMEdDU3FHU0liM0RRRUJDd1VBQTRJQkFRQVdkUndkTHVjMApFaWptdERaZ0luNXE1UTQ4T1ZSUEJka095MFZqazJrUFpTdDVVT0kvNzhRYjBpUmtNTEVIUHhhYWxmZTlGaHFrCm1kbmE3WlFBdXFRQjFqUHdVSW1WeHErZ2tLNXhDSlpHbHp5ODNGYWxwMkk3V25zelo1Q2VBT0JFS2xBVU9YWTAKc2VYQVdlejJhWlcrRkloYnFzbTNTTmVZSnoveWtqMkdYWkh5RlY5TGszenRmbXJIdGE0cm5VdXZZMXA2Wk11OApodzA2bkZmMGtNeXdDZmpka0M5Q0M5RGlTNHFzOUswK3Q1Y1Q2V0xZYTBqYi84aVV1MU5wNUQySWozYUVmbVA3CkV6NU54d2NKejQ3OHdwZ1p2OEk1bitvT2plM3VneUhzR0V4L1FNc3VDTHpuUGNSSEgwUU8xUEdFZmtpb1d6ZTgKb1dwelk1MUV3cU1OCi0tLS0tRU5EIENFUlRJRklDQVRFLS0tLS0K"

    cluster_name                 = "dummy_cluster_name"
    auth_role_arn                = "arn:aws:iam::${include.root.locals.account.id}:role/dummy-auth-role"
    cluster_endpoint             = "https://dummy-endpoint.eks.${include.root.locals.region}.amazonaws.com"
    karpenter_node_iam_role_name = "karpenter-node-role"
    karpenter_iam_role_arn       = "arn:aws:iam::${include.root.locals.account.id}:role/karpenter-iam-role"
    karpenter_security_group_id  = "sg-22222222222222222"
    karpenter_subnets_ids        = "subnet-22222222222222222"
    karpenter_namespace          = "karpenter"
    karpenter_queue_name         = "karpenter-queue"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "external_secrets" {
  config_path = find_in_parent_folders("external_secrets")
  mock_outputs = {
    iam_role_arn = "arn:aws:iam::${include.root.locals.account.id}:role/external-secrets-role"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "pod_identity" {
  config_path = find_in_parent_folders("pod_identity")
  mock_outputs = {
    alb_iam_role_arn     = "arn:aws:iam::${include.root.locals.account.id}:role/aws-lb-controller-role"
    efs_csi_iam_role_arn = "arn:aws:iam::${include.root.locals.account.id}:role/efs-csi-role"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "common_role" {
  config_path = find_in_parent_folders("iam/roles/common")
  mock_outputs = {
    arn = "arn:aws:iam::${include.root.locals.account.id}:role/common"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "certs" {
  enabled     = local.certs_dir != ""
  config_path = local.certs_dir
  mock_outputs = {
    cert_arns_int = {
      "stg.tools.int" = "arn:aws:acm:us-east-1:000000000000:certificate/mock"
    }
    cert_arns_ext = {}
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "efs" {
  enabled     = local.efs_dir != ""
  config_path = local.efs_dir
}

dependency "ca" {
  config_path = find_in_parent_folders("${include.root.locals.root_common}/pca/pca")
  mock_outputs = {
    private_ca_arn = "arn:aws:acm-pca:${include.root.locals.region}:${include.root.locals.account.id}:certificate-authority/00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "rds" {
  enabled     = local.rds_dir != ""
  config_path = local.rds_dir
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "rds_psql" {
  enabled     = local.rds_psql_dir != ""
  config_path = local.rds_psql_dir
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "rds_heimdall" {
  enabled     = local.rds_heimdall_dir != ""
  config_path = local.rds_heimdall_dir
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "rds_heimdall_creds" {
  enabled     = local.rds_heimdall_creds_dir != ""
  config_path = local.rds_heimdall_creds_dir
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "documentdb" {
  enabled     = local.documentdb_dir != ""
  config_path = local.documentdb_dir
  mock_outputs = {
    cluster_endpoint = "mock-documentdb.cluster-000000000000.us-east-1.docdb.amazonaws.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "documentdb_creds" {
  enabled     = local.documentdb_creds_dir != ""
  config_path = local.documentdb_creds_dir
  mock_outputs = {
    user_name = "mock-docdb-user"
    password  = "mock-docdb-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "redis" {
  enabled     = local.redis_dir != ""
  config_path = local.redis_dir
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "mq" {
  enabled     = local.rabbit_dir != ""
  config_path = local.rabbit_dir
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "creds_cms_rds" {
  enabled     = local.rds_creds_dir != ""
  config_path = local.rds_creds_dir
  mock_outputs = {
    user_name = "mock-db-user"
    password  = "mock-db-password"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "sonarqube_oidc_secret" {
  enabled     = local.sonarqube_dir != ""
  config_path = local.sonarqube_dir
  mock_outputs = {
    secret_arn  = "arn:aws:secretsmanager:us-east-1:000000000000:secret:mock"
    secret_name = "/common/sonarqube/service/sonarqube-google-oidc"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "grafana_oauth_secret" {
  enabled     = local.grafana_oauth_dir != ""
  config_path = local.grafana_oauth_dir
  mock_outputs = {
    secret_arn  = "arn:aws:secretsmanager:us-east-1:000000000000:secret:mock"
    secret_name = "/common/monitoring/service/grafana-google-oauth"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "kibana_oauth_secret" {
  enabled     = local.kibana_oauth_dir != ""
  config_path = local.kibana_oauth_dir
  mock_outputs = {
    secret_arn  = "arn:aws:secretsmanager:us-east-1:000000000000:secret:mock"
    secret_name = "/common/eck/service/kibana-google-oidc"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "atlas_oauth_secret" {
  enabled     = local.atlas_oauth_dir != ""
  config_path = local.atlas_oauth_dir
  mock_outputs = {
    secret_arn  = "arn:aws:secretsmanager:us-east-1:000000000000:secret:mock"
    secret_name = "/common/atlas/service/atlas-google-oauth"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/k8s/tf_to_flux.git?ref=main" }

inputs = {
  eks_cluster_name = dependency.eks.outputs.cluster_name
  auth_role_arn    = dependency.eks.outputs.auth_role_arn

  terraform_to_flux_k8s_secret_name = "terraform-to-flux-bridge"
  cluster_ca_cert                   = dependency.eks.outputs.cluster_certificate_authority_data
  cluster_endpoint                  = dependency.eks.outputs.cluster_endpoint

  namespace = "flux-system"

  terraform_to_flux_k8s_secret_value = merge(
    {
      # EKS Cluster
      eks_cluster_name     = dependency.eks.outputs.cluster_name
      eks_cluster_index    = include.root.locals.vars.active_cluster_index
      eks_cluster_endpoint = dependency.eks.outputs.cluster_endpoint
      eks_cluster_suffix   = include.root.locals.account.name

      # Karpenter
      karpenter_iam_node_role_name = dependency.eks.outputs.karpenter_node_iam_role_name
      karpenter_sa_role_arn        = dependency.eks.outputs.karpenter_iam_role_arn
      karpenter_security_group_id  = dependency.eks.outputs.karpenter_security_group_id
      karpenter_subnets_ids        = dependency.eks.outputs.karpenter_subnets_ids
      karpenter_namespace          = dependency.eks.outputs.karpenter_namespace
      karpenter_queue_name         = dependency.eks.outputs.karpenter_queue_name

      # Common Parameters
      pca_arn         = dependency.ca.outputs.private_ca_arn
      public_domains  = jsonencode(include.root.locals.ext_roots)
      private_domains = jsonencode(include.root.locals.int_roots)
      private_zones   = jsonencode(include.root.locals.zones.int)
      public_domain   = try(include.root.locals.ext_roots[0], "")
      private_domain  = try(include.root.locals.int_roots[0], "")
      main_domain     = try(include.root.locals.ext_roots[0], include.root.locals.int_roots[0])

      env_dns_zone_name = try(include.root.locals.ext_roots[0], "")

      # Edge ingress defaults (CloudFront -> shared ALB -> services).
      edge_ingress_enabled                    = tostring(try(values.edge_ingress_enabled, false))
      edge_ingress_zone                       = try(include.root.locals.ext_roots[0], "")
      edge_ingress_certificate_arn            = try(lookup(dependency.certs.outputs.cert_arns_ext, try(include.root.locals.ext_roots[0], ""), ""), "")
      edge_ingress_class_name                 = "alb"
      edge_ingress_target_type                = "ip"
      edge_ingress_listen_ports               = "[{\"HTTPS\":443}]"
      edge_ingress_include_common_annotations = "false"

      account_id   = include.root.locals.account.id
      env          = include.root.locals.env
      region       = include.root.locals.region
      root_env     = include.root.locals.env
      vpc_id       = dependency.vpc.outputs.vpc_id
      ecr_endpoint = include.root.locals.common_ecr_endpoint

      # Service Account`s IAM roles ARNs
      aws_load_balancer_sa_role_arn = dependency.pod_identity.outputs.alb_iam_role_arn
      efs_csi_sa_role_arn           = dependency.pod_identity.outputs.efs_csi_iam_role_arn
      external_secrets_sa_role_arn  = dependency.external_secrets.outputs.iam_role_arn
      route53_role_assume           = "--aws-assume-role=${dependency.route53_externaldns_role.outputs.arn}"
    },
    try(dependency.flux_image_reflector_role.outputs.arn, "") != "" ? {
      flux_image_reflector_sa_role_arn = dependency.flux_image_reflector_role.outputs.arn
    } : {},

    {
      # Custom pod identity IAM role ARN
      common_role_arn             = dependency.common_role.outputs.arn
      s3_access_role_arn          = try(dependency.cms_s3_role.outputs.arn, dependency.common_role.outputs.arn)
      backup_role_arn             = try(dependency.cms_s3_role.outputs.arn, dependency.common_role.outputs.arn)
      backup_service_account_name = "cms"
      geoip_object_version        = try(values.geoip_object_version, "")
      geoip_checksum              = try(values.geoip_checksum, "")

      efs_id               = try(dependency.efs.outputs.efs_id, "")
      main_domain_cert_arn = lookup(dependency.certs.outputs.cert_arns_ext, try(include.root.locals.ext_roots[0], include.root.locals.int_roots[0]), null)
      tools_cert_arn       = lookup(dependency.certs.outputs.cert_arns_int, include.root.locals.int_roots[0], null)
      service_cert_arn     = lookup(dependency.certs.outputs.cert_arns_int, include.root.locals.int_roots[1], null)
      ssl_certs = jsonencode(merge(
        try(dependency.certs.outputs.cert_arns_ext, {}),
        try(dependency.certs.outputs.cert_arns_int, {})
      ))
    },
    local.s3_cms_dir != "" ? {
      cms_s3_bucket_id      = dependency.s3-cms.outputs.bucket_id
      backup_s3_bucket_id   = dependency.s3-cms.outputs.bucket_id
      cms_s3_base_directory = local.cms_s3_base_directory
    } : {},
    local.s3_lighthouse_dir != "" ? {
      lighthouse_s3_bucket_id = dependency.s3-lighthouse.outputs.bucket_id
    } : {},
    local.s3_geoip_dir != "" ? {
      geoip_s3_bucket_name = dependency.s3-geoip.outputs.bucket_name
    } : {},
    local.geoip_role_dir != "" ? {
      geoip_service_account_name = "cms"
      geoip_role_arn             = try(dependency.cms_s3_role.outputs.arn, dependency.geoip_role.outputs.arn)
    } : {},
    local.s3_gitlab-backup != "" ? {
      gitlab_backup_s3_id = dependency.s3-gitlab-backup.outputs.bucket_id
    } : {},
    local.s3_gitlab-cache != "" ? {
      gitlab_cache_s3_id = dependency.s3-gitlab-cache.outputs.bucket_id
    } : {},
    local.s3_backup != "" ? {
      backup_s3_id        = dependency.s3-backup.outputs.bucket_id
      backup_s3_bucket_id = dependency.s3-backup.outputs.bucket_id
    } : {},
    local.alb_dir != "" ? {
      alb_target_group_arn                  = dependency.alb.outputs.target_group_arn
      alb_backend_security_group_id         = dependency.alb.outputs.backend_security_group_id
      alb_dns_name                          = dependency.alb.outputs.dns_name
      dynamic_origin_domain_name            = dependency.alb.outputs.dns_name
      alb_ingress_group_name                = local.edge_ingress_group_name
      alb_ingress_scheme                    = dependency.alb.outputs.ingress_scheme
      alb_ingress_load_balancer_name        = local.edge_ingress_group_name
      alb_ingress_security_groups           = dependency.alb.outputs.ingress_security_groups
      alb_ingress_load_balancer_attributes  = dependency.alb.outputs.ingress_load_balancer_attributes
      edge_ingress_group_name               = local.edge_ingress_group_name
      edge_ingress_scheme                   = dependency.alb.outputs.ingress_scheme
      edge_ingress_load_balancer_name       = local.edge_ingress_group_name
      edge_ingress_security_groups          = dependency.alb.outputs.ingress_security_groups
      edge_ingress_load_balancer_attributes = dependency.alb.outputs.ingress_load_balancer_attributes
    } : {},
    # RDS inputs
    local.rds_creds_dir != "" && local.rds_dir != "" ? {
      DB_HOST        = try(dependency.rds.outputs.db_instance_address, "")
      DB_PORT        = try(dependency.rds.outputs.db_instance_port, "")
      MYSQL_USER     = try(dependency.creds_cms_rds.outputs.user_name, "")
      MYSQL_PASSWORD = try(dependency.creds_cms_rds.outputs.password, "")
    } : {},
    local.rds_psql_creds_dir != "" && local.rds_psql_dir != "" ? {
      PSQL_DB_HOST     = try(dependency.rds_psql.outputs.db_instance_address, "")
      PSQL_DB_PORT     = try(dependency.rds_psql.outputs.db_instance_port, "")
      PSQL_DB_USER     = try(dependency.creds_cms_psql_rds.outputs.user_name, "")
      PSQL_DB_PASSWORD = try(dependency.creds_cms_psql_rds.outputs.password, "")
    } : {},
    local.rds_heimdall_creds_dir != "" && local.rds_heimdall_dir != "" ? {
      HE_DATABASE_HOST     = try(dependency.rds_heimdall.outputs.db_instance_address, "")
      HE_DATABASE_PORT     = try(dependency.rds_heimdall.outputs.db_instance_port, "")
      HE_DATABASE_USER     = try(dependency.rds_heimdall_creds.outputs.user_name, "")
      HE_DATABASE_PASSWORD = try(dependency.rds_heimdall_creds.outputs.password, "")
    } : {},
    local.documentdb_creds_dir != "" && local.documentdb_dir != "" ? {
      MONGO_DB_HOST     = try(dependency.documentdb.outputs.cluster_endpoint, "")
      MONGO_DB_PORT     = "27017"
      MONGO_DB_USER     = try(dependency.documentdb_creds.outputs.user_name, "")
      MONGO_DB_PASSWORD = try(dependency.documentdb_creds.outputs.password, "")
      MONGO_DB_DSN = format(
        "mongodb://%s:%s@%s:27017/cms?tls=true&tlsCAFile=%s&replicaSet=rs0&readPreference=secondaryPreferred&retryWrites=false",
        urlencode(try(dependency.documentdb_creds.outputs.user_name, "")),
        urlencode(try(dependency.documentdb_creds.outputs.password, "")),
        try(dependency.documentdb.outputs.cluster_endpoint, ""),
        "%2Fetc%2Fssl%2Fdocumentdb%2Fglobal-bundle.pem"
      )
    } : {},
    # Redis inputs
    local.redis_dir != "" ? {
      REDIS_HOST     = try(dependency.redis.outputs.primary_endpoint, "")
      REDIS_PASSWORD = try(dependency.redis.outputs.password, "")
    } : {},

    # Rabbit
    local.rabbit_dir != "" ? {
      RABBIT_HOST     = try(dependency.mq.outputs.host, "")
      RABBIT_PORT     = try(dependency.mq.outputs.port, "")
      RABBIT_USERNAME = try(dependency.mq.outputs.username, "")
      RABBIT_PASSWORD = try(dependency.mq.outputs.password, "")
    } : {},

    # SonarQube
    local.sonarqube_dir != "" ? {
      sonar_aws_secret_path = dependency.sonarqube_oidc_secret.outputs.secret_name
    } : {},

    # Grafana
    local.grafana_oauth_dir != "" ? {
      grafana_aws_secret_path = dependency.grafana_oauth_secret.outputs.secret_name
    } : {},

    # Kibana OAuth2 Proxy
    local.kibana_oauth_dir != "" ? {
      kibana_aws_secret_path = dependency.kibana_oauth_secret.outputs.secret_name
    } : {},

    # Atlas Google OAuth
    local.atlas_oauth_dir != "" ? {
      atlas_aws_secret_path = dependency.atlas_oauth_secret.outputs.secret_name
    } : {}
  )
}
