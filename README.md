# Terragrunt platform stacks

[![CI](https://github.com/Alexandr-Zayats/devops-terragrunt/actions/workflows/ci.yml/badge.svg)](https://github.com/Alexandr-Zayats/devops-terragrunt/actions/workflows/ci.yml)
[![Terragrunt](https://img.shields.io/badge/Terragrunt-1.0-4A90E2)](https://terragrunt.gruntwork.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Composable Terragrunt units and stacks for dependency-aware, multi-environment cloud platforms. The repository separates reusable infrastructure intent from environment values, credentials and remote-state configuration.

## Project profile

The composition layer above Terraform modules: units provide reusable intent,
while stacks express dependency-aware platform topology. Run plans from a
dedicated environment repository that owns state and provider configuration.

## What is included

| Layer | Examples |
|---|---|
| Foundation | VPC, endpoints, Route 53, KMS, Private CA and security groups |
| Platform | EKS clusters and add-ons, ECR, shared storage and cross-account RAM |
| Data services | RDS, Redis, RabbitMQ and DocumentDB |
| Delivery | GitLab repository integration, certificates, CloudFront and ALB |
| Compositions | VPC, EKS, edge, services, GeoIP and static CloudFront stacks |

## Layout

```text
units/    Reusable Terragrunt units that reference Terraform modules
stacks/   Higher-level compositions and stack-specific values
```

## Safe workflow

```bash
terragrunt hcl fmt --check
terragrunt stack generate
terragrunt run --all -- init
terragrunt run --all -- plan
```

Run commands from a dedicated environment repository that supplies root configuration, remote state, provider identity and environment values. Review the dependency graph and plan before applying.

## Composition model

```mermaid
flowchart LR
    Env["Environment values"] --> Stack["Terragrunt stack"]
    Stack --> Units["Reusable units"]
    Units --> Modules["Terraform modules"]
    Modules --> Cloud["AWS platform resources"]
    State["Remote state and locking"] --> Stack
    Identity["Short-lived provider identity"] --> Modules
```

Pin Terraform module sources to immutable revisions. Keep state, credentials, account identifiers and production values outside this repository. See [SECURITY.md](SECURITY.md) for reporting guidance.

Contributions should be formatted and accompanied by a generated plan from a non-production test environment; see [CONTRIBUTING.md](CONTRIBUTING.md). Licensed under the [MIT License](LICENSE).
