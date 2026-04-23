# Why I built a local encrypted dotenv workflow for macOS

<!-- IMAGE PROMPT: "A macOS developer desk with a terminal window, a repo tree, and secret values fading from plaintext into ciphertext while an AI coding agent analyzes the codebase nearby." -->

Most local secret hygiene advice jumps straight from “don’t commit `.env`” to “set up Vault.” That leaves a big gap in the middle: the reality that many of us have dozens of local repos with plaintext dotenv files sitting on disk, gitignored but still broadly readable by backups, editor indexing, shell helpers, and coding agents doing repo-wide inspection.

That is the problem this repo is trying to solve.

The pattern is intentionally modest. Keep the private age identity outside the repo, store it in macOS Keychain, commit only encrypted dotenv files plus `.sops.yaml`, and decrypt into process environment at command start with SOPS. That does not turn local development into a zero-trust environment. It does, however, remove a surprising amount of quiet risk from the everyday developer workflow.

The “agent” angle matters too. More of us are letting Codex, Claude, and other coding agents inspect real repositories. That is useful, but it also makes it more important that a broad scan of the repo does not casually expose long-lived plaintext API keys. Encrypted dotenv files are not a silver bullet, but they are a much better default for agent-heavy local workflows than “just keep `.env` in `.gitignore` forever.”

I also wanted a workflow that a coding agent could help apply correctly. That means the repo ships not just shell scripts, but an agent skill that teaches the migration rules: when to keep `.env`, when to prefer `.env.sops`, how to wrap commands, and why a real smoke command matters more than “encryption succeeded.”

The scope is deliberately narrow. This is macOS-only tooling. It is not a production secret manager. It does not claim to stop an attacker already running as your user. It is a better local default for a real and common problem: too many plaintext dotenv files hanging around too long.
