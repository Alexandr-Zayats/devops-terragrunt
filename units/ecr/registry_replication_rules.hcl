### Attention! If you want to add a new rule. Add it at the end because all rules have their own number and changing their position in the array will lead to a redeploy

locals {
  registry_replication_rules = [
    {
      destinations = [
        {
          registry_id = "923541909120"
          region      = "eu-central-1"
        }
      ]

      repository_filters = []
    },
    {
      destinations = [
        {
          registry_id = "665717326108" # Do not touch while old envs not migrated to new approach
          region      = "us-east-2"
        }
      ]

      repository_filters = []
    },
    {
      destinations = [
        {
          registry_id = "240034273254" # Do not touch while old envs not migrated to new approach
          region      = "us-east-2"
        }
      ]

      repository_filters = []
    }
  ]
}