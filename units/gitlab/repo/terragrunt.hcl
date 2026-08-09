prevent_destroy = true || include.root.locals.vars.env_prevent_destroy == false ? false : true

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform { source = "${include.root.locals.tf_module_path}/others/gitlab/projects" }

inputs = {
  gitlab_project_create = true
  gitlab_project        = values.gitlab_project
  namespace_id          = values.namespace_id
  gitlab_token          = values.gitlab_token
}
