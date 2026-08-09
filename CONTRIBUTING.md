# Contributing

1. Keep reusable behavior in `units/` and composition-specific behavior in `stacks/`.
2. Pin external module sources to reviewed revisions.
3. Run `terragrunt hcl fmt --check` and generate the affected stack.
4. Include a redacted plan summary and dependency impact in the pull request.
5. Never commit backend credentials, state files, account exports or production values.
