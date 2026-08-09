# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

dependency "route_53" {
  config_path = find_in_parent_folders("route53")
  mock_outputs = {
    arns = ["arn:aws:route53:::hostedzone/Z00000000000000000000"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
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
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/k8s/external_dns.git?ref=main" }

inputs = {
  eks_cluster_name      = dependency.eks.outputs.cluster_name
  eks_oidc_provider_arn = dependency.eks.outputs.oidc_provider_arn
  auth_role_arn         = dependency.eks.outputs.auth_role_arn
  deploy_helm_release   = false

  zone_arns      = [for zone_name, zone_arn in try(dependency.route_53.outputs.arns, {}) : zone_arn]
  domain_filters = include.root.locals.zones.int
  tolerations = [
    {
      key      = "CriticalAddonsOnly"
      operator = "Exists"
    }
    #{
    #  key   = "pool"
    #  value = "infra"
    #}
  ]
}
