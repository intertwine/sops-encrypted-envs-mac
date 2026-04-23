# Claude Instructions

This repo is for SOPS + age encrypted dotenv migration tooling.

Public-facing docs live in `README.md`, `docs/`, `examples/`, and `articles/`.
Internal planning notes live under `internal/` and are intentionally gitignored.

Before modifying a target repo's env handling, read:

`skills/sops-age-env-migration/SKILL.md`

If the target repo uses Node/TypeScript, Python, Ruby/Rails, Go, Docker Compose, Make, or CI wrappers, also read:

`skills/sops-age-env-migration/references/language-patterns.md`

Before declaring work complete, read:

`skills/sops-age-env-migration/references/validation-checklist.md`

## Required Behavior

- Do not print secrets.
- Do not persist decrypted `.env` files.
- Do not assume encrypted `.env` is compatible with framework dotenv auto-loading.
- Prefer `.env.sops` plus `scripts/run-with-env` or copied `templates/sops-env` and `templates/read-age-key-from-keychain` helpers when a framework auto-loads `.env`.
- Audit `.env`, `.env.local`, and other `.env.*` files, not just a single `.env`.
- Run a real smoke test or project test through the wrapper.

## Optional Install

Run this from the repo root to install the skill for compatible agents:

```sh
scripts/install.sh
```
