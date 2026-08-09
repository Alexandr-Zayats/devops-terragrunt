# Attention! This is mechanism for preventing accidental execution `terragrunt destroy` and `terragrunt run-all destroy` commands. For destroying resources change first `false` to `true`
prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

#dependency "eks" {
#  config_path = find_in_parent_folders("cluster")
#  mock_outputs = {
#    karpenter_node_iam_role_name = "XXXXXXXXXXX"
#  }
#  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
#}

dependency "vpc_endpoints" {
  config_path = find_in_parent_folders("network/endpoints")

  mock_outputs = {
    vpc_endpoints = {
      s3 = {
        id = "vpce-mock-s3-endpoint"
      }
    }
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy"]
}

terraform { source = "${include.root.locals.tf_module_path}/aws/s3.git" }

inputs = {
  purpose = basename(get_terragrunt_dir())
  website = {
    index_document = "index.html"
    error_document = "error.html"
  }
  attach_policy   = true
  vpc_endpoint_id = dependency.vpc_endpoints.outputs.vpc_endpoints.s3.id

  aws_sdk_manager_role = [
    "arn:aws:iam::${include.root.locals.account.id}:root"
    # "arn:aws:iam::${include.root.locals.account.id}:role/${dependency.eks.outputs.karpenter_node_iam_role_name}"
  ]
  control_object_ownership = true
  object_ownership         = "ObjectWriter"

  custom_bucket_name                   = try(values.name, "")
  allow_cloudfront_origin_access       = try(values.allow_cloudfront_origin_access, false)
  cloudfront_distribution_arns         = try(values.cloudfront_distribution_arns, [])
  versioning                           = try(values.versioning, {})
  lifecycle_rule                       = try(values.lifecycle_rule, [])
  server_side_encryption_configuration = try(values.server_side_encryption_configuration, {})

  cors_rule = try(values.cors_rule, [
    {
      allowed_methods = ["GET", "HEAD"]
      allowed_origins = ["*"]
      allowed_headers = ["*"]
    }
  ])
}
