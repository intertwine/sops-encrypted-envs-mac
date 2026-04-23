# Security

This repo helps with local secret hygiene. It is not a complete secret-management system.

## Threat model: what this repo helps with

The SOPS + age + Keychain pattern reduces risk from:

- plaintext `.env` files sitting in local repos for months
- accidental commits of plaintext secrets
- broad local search, indexing, or agent inspection over repo contents
- backups and sync tools sweeping up long-lived plaintext dotenv files
- clone workflows where developers need the repo but should not receive a copied private key file

## What it does not solve

This repo does **not** fully protect you from:

- malware or an attacker already running as your macOS user
- secrets leaking into logs, shell history, crash reports, or test output
- plaintext `.env` files that already exist in git history
- team-wide sharing, revocation, RBAC, or audit requirements
- production or CI secret delivery on its own

Once a command is running under `sops exec-env` or the wrapper, the secrets are in process environment space. That is better than a long-lived plaintext file on disk, but it is not the same thing as a hardware-backed or centrally governed secret-management system.

## Recommended baseline safeguards

If you adopt this repo publicly, pair it with:

- one recipient per person or per device where possible
- secret rotation after migration, especially if plaintext may have leaked before
- GitHub push protection or equivalent host-side secret scanning
- repo-by-repo validation instead of blind bulk rewrites
- explicit smoke commands in migration instructions

## Hardening options outside this repo

This repo intentionally stops before central secret management. When you need more than local workflow hardening, add one of these layers:

### Human secret stores

- **1Password** for friendlier human-facing secret storage and sharing
- macOS Keychain if you only need local single-user storage on one machine

### Team or production secret managers

- **HashiCorp Vault** for dynamic secrets, leases, and deeper policy control
- **Infisical** for a friendlier open-source team secret workflow
- **Doppler** for centralized developer and environment secret management
- **AWS Secrets Manager**, **GCP Secret Manager**, or **Azure Key Vault** for cloud-native delivery

### Git-host hardening

- GitHub secret scanning
- GitHub push protection
- organization rules or CI checks that reject committed plaintext dotenv files

## Scope boundary

Use this repo when you want:

- a macOS-friendly local workflow
- better defaults for repos that currently rely on plaintext dotenv files
- agent-assisted migration help
- a publishable, explainable pattern for one repo at a time

Use a central secret manager when you want:

- shared production access
- audited team onboarding and offboarding
- dynamic credentials
- environment-level rotation and policy
- service-to-service secret delivery
