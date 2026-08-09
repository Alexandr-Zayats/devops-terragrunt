# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  terraform_to_flux_dir = find_in_parent_folders("terraform_to_flux", "")
  route53_dir           = find_in_parent_folders("route53", "")
  acme_dir              = find_in_parent_folders("acme", "")
  alb_dir               = find_in_parent_folders("alb", "")
  s3_cms_dir            = find_in_parent_folders("s3/cms", "")

  aliases     = try(values.aliases, include.root.locals.ext_roots)
  primary_dns = try(local.aliases[0], "")

  explicit_acm_certificate_arn = try(values.acm_certificate_arn, "")
  explicit_valid_certificate_arn = can(
    regex(
      "^arn:aws:acm:us-east-1:[0-9]{12}:certificate/[0-9a-fA-F-]{36}$",
      local.explicit_acm_certificate_arn
    )
  )
}

dependency "certs" {
  enabled     = local.acme_dir != "" && local.primary_dns != ""
  config_path = local.acme_dir
  mock_outputs = {
    cloudfront_cert_arns = {}
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "apply", "destroy"]
}

dependency "route53" {
  enabled     = local.route53_dir != "" && local.primary_dns != ""
  config_path = local.route53_dir
  mock_outputs = {
    zone_ids = {
      "demo-platform.ca" = "Z00000000000000000000"
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "apply", "destroy"]
}

dependency "terraform_to_flux" {
  enabled     = local.terraform_to_flux_dir != ""
  config_path = local.terraform_to_flux_dir
  mock_outputs = {
    vars = {}
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "apply", "destroy"]
}

dependency "alb" {
  enabled     = local.alb_dir != ""
  config_path = local.alb_dir
  mock_outputs = {
    dns_name = "${include.root.locals.vars.project}-${include.root.locals.env}-edge-stack.us-east-1.elb.amazonaws.com"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "apply", "destroy"]
}

dependency "s3_cms" {
  enabled     = local.s3_cms_dir != ""
  config_path = local.s3_cms_dir
  mock_outputs = {
    bucket_id                   = "demo-platform-dev-cms"
    bucket_arn                  = "arn:aws:s3:::demo-platform-dev-cms"
    bucket_regional_domain_name = "demo-platform-dev-cms.s3.us-east-1.amazonaws.com"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "apply", "destroy"]
}

terraform { source = try(values.terraform_source, "${include.root.locals.tf_module_path}/aws/cloudfront.git") }

inputs = {
  purpose = try(values.purpose, "static")

  create_static_bucket = try(values.create_static_bucket, local.s3_cms_dir == "")
  bucket_name          = try(values.bucket_name, "")

  retain_unused_static_cache_policies        = try(values.retain_unused_static_cache_policies, false)
  retain_unused_static_origin_access_control = try(values.retain_unused_static_origin_access_control, false)

  existing_static_bucket_name = try(
    values.existing_static_bucket_name,
    local.s3_cms_dir != "" ? dependency.s3_cms.outputs.bucket_id : ""
  )
  existing_static_bucket_arn = try(
    values.existing_static_bucket_arn,
    local.s3_cms_dir != "" ? dependency.s3_cms.outputs.bucket_arn : ""
  )
  existing_static_bucket_regional_domain_name = try(
    values.existing_static_bucket_regional_domain_name,
    local.s3_cms_dir != "" ? dependency.s3_cms.outputs.bucket_regional_domain_name : ""
  )
  static_origin_path = try(values.static_origin_path, "")

  aliases = try(values.aliases, local.aliases)
  acm_certificate_arn = local.explicit_valid_certificate_arn ? local.explicit_acm_certificate_arn : (
    try(lookup(try(dependency.certs.outputs.cloudfront_cert_arns, {}), local.primary_dns, ""), "")
  )

  create_dynamic_origin                  = try(values.create_dynamic_origin, true)
  enable_dynamic_viewer_request_function = try(values.enable_dynamic_viewer_request_function, true)

  dynamic_origin_domain_name = try(
    values.dynamic_origin_domain_name,
    try(dependency.alb.outputs.dns_name, ""),
    try(dependency.terraform_to_flux.outputs.vars.dynamic_origin_domain_name, ""),
    ""
  )
  dynamic_origin_protocol_policy = try(values.dynamic_origin_protocol_policy, "https-only")
  dynamic_origin_http_port       = try(values.dynamic_origin_http_port, 80)
  dynamic_origin_https_port      = try(values.dynamic_origin_https_port, 443)
  dynamic_origin_keepalive_timeout_seconds = try(
    values.dynamic_origin_keepalive_timeout_seconds,
    5
  )
  dynamic_origin_shield_enabled          = try(values.dynamic_origin_shield_enabled, false)
  dynamic_origin_shield_region           = try(values.dynamic_origin_shield_region, "")
  trusted_client_ip_function_name_suffix = try(values.trusted_client_ip_function_name_suffix, "")
  enable_static_cors_function            = try(values.enable_static_cors_function, false)
  enable_static_error_response_lambda    = try(values.enable_static_error_response_lambda, false)
  static_cors_path_patterns              = try(values.static_cors_path_patterns, ["/static/*"])
  static_cors_allowed_origin_regex       = try(values.static_cors_allowed_origin_regex, "^https?://([a-z0-9-]+\\.)?(kan-[0-9]+\\.)?((test|dev|prod|stg)\\.)?(demo-platform|feature|features)\\.(ca|int)$")
  enable_storage_root_404_function       = try(values.enable_storage_root_404_function, false)

  enable_viewer_ip_allowlist = try(
    values.enable_viewer_ip_allowlist,
    length(try(values.viewer_ip_allowlist_ipv4_cidrs, try(include.root.locals.vars.cloudfront_viewer_ip_allowlist_ipv4_cidrs, []))) > 0 ||
    length(try(values.viewer_ip_allowlist_ipv6_cidrs, try(include.root.locals.vars.cloudfront_viewer_ip_allowlist_ipv6_cidrs, []))) > 0 ||
    try(values.viewer_ip_allowlist_web_acl_arn, try(include.root.locals.vars.cloudfront_viewer_ip_allowlist_web_acl_arn, "")) != ""
  )
  viewer_ip_allowlist_ipv4_cidrs  = try(values.viewer_ip_allowlist_ipv4_cidrs, try(include.root.locals.vars.cloudfront_viewer_ip_allowlist_ipv4_cidrs, []))
  viewer_ip_allowlist_ipv6_cidrs  = try(values.viewer_ip_allowlist_ipv6_cidrs, try(include.root.locals.vars.cloudfront_viewer_ip_allowlist_ipv6_cidrs, []))
  viewer_ip_allowlist_web_acl_arn = try(values.viewer_ip_allowlist_web_acl_arn, try(include.root.locals.vars.cloudfront_viewer_ip_allowlist_web_acl_arn, ""))

  static_path_patterns                         = try(values.static_path_patterns, ["/static/*", "/storage/*"])
  dynamic_path_patterns                        = try(values.dynamic_path_patterns, [])
  dynamic_minimal_origin_request_path_patterns = try(values.dynamic_minimal_origin_request_path_patterns, [])
  dynamic_minimal_origin_request_cookie_names  = try(values.dynamic_minimal_origin_request_cookie_names, ["PHPSESSID", "_identity", "csrf_parameter", "i18n_redirected", "nuxt-session", "pid"])
  dynamic_minimal_origin_request_header_names  = try(values.dynamic_minimal_origin_request_header_names, ["Accept", "Accept-Language", "Host", "User-Agent"])
  enable_dynamic_html_cache                    = try(values.enable_dynamic_html_cache, false)
  dynamic_html_cache_default_ttl_seconds       = try(values.dynamic_html_cache_default_ttl_seconds, 30)
  dynamic_html_cache_min_ttl_seconds           = try(values.dynamic_html_cache_min_ttl_seconds, 0)
  dynamic_html_cache_max_ttl_seconds           = try(values.dynamic_html_cache_max_ttl_seconds, 90)
  dynamic_html_cache_cookie_names              = try(values.dynamic_html_cache_cookie_names, ["nuxt-session"])
  dynamic_html_cache_header_names              = try(values.dynamic_html_cache_header_names, ["Host"])
  dynamic_html_origin_request_header_names     = try(values.dynamic_html_origin_request_header_names, ["Host", "Accept", "Accept-Language", "User-Agent"])
  production_static_path_patterns              = try(values.production_static_path_patterns, [])
  feature_static_path_patterns                 = try(values.feature_static_path_patterns, [])
  versioned_feature_static_path_patterns       = try(values.versioned_feature_static_path_patterns, [])
  production_static_cache_ttl_seconds          = try(values.production_static_cache_ttl_seconds, 31536000)
  production_static_cache_min_ttl_seconds      = try(values.production_static_cache_min_ttl_seconds, 86400)
  production_static_cache_max_ttl_seconds      = try(values.production_static_cache_max_ttl_seconds, 31536000)
  feature_static_cache_ttl_seconds             = try(values.feature_static_cache_ttl_seconds, 60)
  feature_static_cache_min_ttl_seconds         = try(values.feature_static_cache_min_ttl_seconds, 0)
  feature_static_cache_max_ttl_seconds         = try(values.feature_static_cache_max_ttl_seconds, 60)
  enable_versioned_feature_assets_immutable    = try(values.enable_versioned_feature_assets_immutable, false)
  versioned_feature_cache_control_value        = try(values.versioned_feature_cache_control_value, "public, max-age=31536000, immutable")
  price_class                                  = try(values.price_class, "PriceClass_100")

  create_route53_alias_records = try(
    values.create_route53_alias_records,
    (local.explicit_valid_certificate_arn ? local.explicit_acm_certificate_arn : try(lookup(try(dependency.certs.outputs.cloudfront_cert_arns, {}), local.primary_dns, "")) != "") && local.primary_dns != ""
  )
  route53_zone_id = try(
    values.route53_zone_id,
    lookup(try(dependency.route53.outputs.zone_ids, {}), try(include.root.locals.zones.ext[0], ""), ""),
    ""
  )
}
