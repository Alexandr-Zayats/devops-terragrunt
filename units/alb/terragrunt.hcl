# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  acme_dir    = find_in_parent_folders("acme", "")
  route53_dir = find_in_parent_folders("route53", "")

  primary_public_domain = try(include.root.locals.ext_roots[0], "")
  public_zone_name      = try(include.root.locals.zones.ext[0], "")
}

dependency "vpc" {
  config_path = find_in_parent_folders("network/vpc")
  mock_outputs = {
    vpc_id         = "vpc-00000000000000000"
    public_subnets = ["subnet-33333333333333333", "subnet-44444444444444444", "subnet-55555555555555555"]
    vpc_cidr_block = "10.0.0.0/16"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "certs" {
  enabled     = local.acme_dir != ""
  config_path = local.acme_dir
  mock_outputs = {
    cert_arns_ext = {
      "dev.demo-platform.ca" = "arn:aws:acm:us-east-1:000000000000:certificate/mock"
    }
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

dependency "route53" {
  enabled     = local.route53_dir != ""
  config_path = local.route53_dir
  mock_outputs = {
    zone_ids = {
      "demo-platform.int" = "Z00000000000000000000"
    }
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/alb.git" }

inputs = {
  purpose = try(values.purpose, "edge")

  vpc_id = dependency.vpc.outputs.vpc_id
  subnet_ids = try(
    values.subnet_ids,
    dependency.vpc.outputs.public_subnets
  )

  use_cloudfront_origin_facing_prefix_list = try(values.use_cloudfront_origin_facing_prefix_list, true)
  cloudfront_origin_facing_prefix_list_name = try(
    values.cloudfront_origin_facing_prefix_list_name,
    "com.amazonaws.global.cloudfront.origin-facing"
  )
  ingress_cidr_blocks = try(values.ingress_cidr_blocks, [])

  xff_header_processing_mode = try(values.xff_header_processing_mode, "remove")

  listener_port     = try(values.listener_port, 443)
  listener_protocol = try(values.listener_protocol, "HTTPS")
  certificate_arn = try(
    values.certificate_arn,
    lookup(dependency.certs.outputs.cert_arns_ext, local.primary_public_domain, "")
  )
  ssl_policy = try(values.ssl_policy, "ELBSecurityPolicy-TLS13-1-2-2021-06")

  target_port          = try(values.target_port, 80)
  target_protocol      = try(values.target_protocol, "HTTP")
  target_type          = try(values.target_type, "ip")
  health_check_path    = try(values.health_check_path, "/healthz")
  health_check_matcher = try(values.health_check_matcher, "200-399")

  default_action_type                 = try(values.default_action_type, "fixed-response")
  default_fixed_response_status_code  = try(values.default_fixed_response_status_code, "503")
  default_fixed_response_content_type = try(values.default_fixed_response_content_type, "text/html")
  default_fixed_response_message_body = try(values.default_fixed_response_message_body, <<-EOT
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Under maintenance</title><style>body{margin:0;background:#f6f8fb;color:#172033;font-family:Arial,sans-serif}main{min-height:100vh;display:grid;place-items:center;padding:24px}.box{max-width:560px;background:#fff;border:1px solid #d9e0ea;border-radius:8px;padding:32px;box-shadow:0 16px 40px #1720331f}h1{margin:0 0 12px;font-size:28px}p{margin:0;color:#526071;font-size:16px;line-height:1.5}</style></head><body><main><section class="box"><h1>Under maintenance</h1><p>Please try again in 5 minutes.</p></section></main></body></html>
EOT
  )

  ingress_group_name         = try(values.ingress_group_name, "${include.root.locals.vars.project}-${include.root.locals.env}-edge")
  ingress_load_balancer_name = try(values.ingress_load_balancer_name, "${include.root.locals.vars.project}-${include.root.locals.env}-edge")

  aliases = try(values.aliases, local.primary_public_domain == "" ? [] : [
    local.primary_public_domain,
    "admin.${local.primary_public_domain}",
    "api.${local.primary_public_domain}",
    "rest.${local.primary_public_domain}",
    "storage.${local.primary_public_domain}"
  ])

  create_route53_alias_records = try(values.create_route53_alias_records, local.primary_public_domain != "")
  route53_zone_id = try(
    values.route53_zone_id,
    lookup(try(dependency.route53.outputs.zone_ids, {}), local.public_zone_name, ""),
    ""
  )
}
