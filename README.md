# Terragrunt platform stacks

Composable Terragrunt stacks and units for assembling multi-environment cloud platforms.

The `stacks/` directory describes higher-level compositions; `units/` contains reusable deployment units and dependencies. Environment values, credentials and state backends must be supplied by the caller.

## Safe workflow

1. Prepare a separate values file outside version control.
2. Run `terragrunt hcl fmt` and `terragrunt validate`.
3. Review the generated dependency graph and plan.
4. Apply only from an approved environment with remote state and locking enabled.

This public edition is sanitized and is not a turnkey production deployment.
