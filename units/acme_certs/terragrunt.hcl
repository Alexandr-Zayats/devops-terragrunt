# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  raw_cloudfront_domains = distinct(compact(concat(
    try(include.root.locals.ext_roots, []),
    try(values.cloudfront_domains, [])
  )))

  public_int_zone_suffixes = [
    for z in try(include.root.locals.zones.int, []) :
    ".${trimspace(z)}"
    if trimspace(z) != "" && trimspace(z) != "*"
  ]

  # CloudFront in AWS requires public certificates in us-east-1.
  # Filter out internal/private domains explicitly ending with .int and anything
  # that matches internal zone suffixes to avoid creating unusable certs.
  filtered_cloudfront_domains = [
    for domain in local.raw_cloudfront_domains : trimspace(domain)
    if domain != "" && can(regex("[.]int$", domain)) == false && length([
      for suffix in local.public_int_zone_suffixes :
      suffix
      if endswith(trimspace(domain), suffix) || trimspace(domain) == trimspace(trimprefix(suffix, "."))
    ]) == 0
  ]
}

dependency "ca" {
  config_path = find_in_parent_folders("${include.root.locals.root_common}/pca/pca")
  mock_outputs = {
    private_ca_arn = "arn:aws:acm-pca:${include.root.locals.region}:${include.root.locals.account.id}:certificate-authority/00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/acme.git" }

inputs = {
  private_ca_arn     = dependency.ca.outputs.private_ca_arn
  cloudfront_domains = local.filtered_cloudfront_domains
}
