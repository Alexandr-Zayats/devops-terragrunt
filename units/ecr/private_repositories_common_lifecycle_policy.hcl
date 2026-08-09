locals {
  kaniko_cache_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Expire all cache images after 3 days",
        selection = {
          tagStatus   = "any",
          countType   = "sinceImagePushed",
          countUnit   = "days",
          countNumber = 3
        },
        action = {
          type = "expire"
        }
      }
    ]
  })
  private_repositories_common_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Delete all untagged images",
        selection = {
          tagStatus   = "untagged",
          countType   = "sinceImagePushed",
          countUnit   = "days",
          countNumber = 1
        },
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2,
        description  = "Delete kan-* images older than 14 days",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["kan-"],
          countType     = "sinceImagePushed",
          countUnit     = "days",
          countNumber   = 14
        },
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 3,
        description  = "Keep only last 3 test-* images",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["test-"],
          countType     = "imageCountMoreThan",
          countNumber   = 3
        },
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 4,
        description  = "Keep only last 3 dev-* images",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["dev-"],
          countType     = "imageCountMoreThan",
          countNumber   = 3
        },
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 5,
        description  = "Keep only last 3 prod-* images",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["prod-"],
          countType     = "imageCountMoreThan",
          countNumber   = 3
        },
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 6,
        description  = "Keep only last 3 stg-* images",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["stg-"],
          countType     = "imageCountMoreThan",
          countNumber   = 3
        },
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 7,
        description  = "Keep only last 3 tools-* images",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["tools-"],
          countType     = "imageCountMoreThan",
          countNumber   = 3
        },
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 8,
        description  = "Keep only last 3 service-* images",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["service-"],
          countType     = "imageCountMoreThan",
          countNumber   = 3
        },
        action = {
          type = "expire"
        }
      }
    ]
  })
}

