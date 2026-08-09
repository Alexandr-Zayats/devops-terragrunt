prevent_destroy = true || include.root.locals.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform { source = join("/", [include.root.locals.tf_module_path, "aws/kms.git"]) }

inputs = {
  purpose        = basename(get_terragrunt_dir())
  description    = "Shared KMS key for ${include.root.locals.env} environment"
  key_owner_role = include.root.locals.deploy_role_arn
  key_users      = [include.root.locals.account.id]
  key_statements = [
    {
      sid = "Allow attachment of persistent resources"
      actions = [
        "kms:CreateGrant",
        "kms:ListGrants",
        "kms:RevokeGrant"
      ]
      resources = ["*"]
      principals = [
        {
          type = "AWS"
          identifiers = [
            join(":", ["arn:aws:iam:", include.root.locals.account.id, "root"])
          ]
        }
      ]
      conditions = [
        {
          test     = "Bool"
          variable = "kms:GrantIsForAWSResource"
          values   = [true]
        }
      ]
    }
  ]
}
