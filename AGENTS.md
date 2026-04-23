# Agent Instructions

This repository builds tooling and guidance for migrating local plaintext `.env` files to SOPS + age encrypted dotenv files.

Public-facing docs live in `README.md`, `docs/`, `examples/`, and `articles/`.
Internal planning notes live under `internal/` and are intentionally gitignored.

## Use The Skill

For any task that audits, migrates, validates, documents, or fixes a target repository's SOPS + age env setup, first read and follow:

`skills/sops-age-env-migration/SKILL.md`

Load the references only when relevant:

- `skills/sops-age-env-migration/references/language-patterns.md`
- `skills/sops-age-env-migration/references/validation-checklist.md`

## Local Toolkit

Primary scripts:

- `scripts/setup-age-keychain`
- `scripts/install.sh`
- `scripts/audit-envs`
- `scripts/encrypt-env`
- `scripts/run-with-env`
- `scripts/validate-local`
- `scripts/validate-repo`
- `scripts/install-agent-skill`

Use `shellcheck scripts/*` after editing shell scripts.

## Secret Handling Rules

- Never print decrypted secret values.
- Never write decrypted `.env` files as a steady-state solution.
- Never commit private age identities.
- Prefer `.env.sops` when a framework auto-loads `.env`.
- Validate runtime behavior through `sops exec-env`, not just encryption success.

## Optional Skill Install

To install the repo skill for Codex discovery:

```sh
scripts/install-agent-skill --codex
```

To also install into `~/.claude/skills` for Claude-style skill discovery:

```sh
scripts/install-agent-skill --codex --claude
```
