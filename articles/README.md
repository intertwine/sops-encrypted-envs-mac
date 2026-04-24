# Articles

Three public-facing drafts for blog posts, newsletter issues, or shorter social posts. The repo docs are the technical source of truth. These are lighter entry points for people meeting the project for the first time.

| # | Title | What it covers |
|---|---|---|
| [01](01-why-local-encrypted-dotenvs.md) | Why I built a local encrypted dotenv workflow for macOS | The motivation, why other tools did not fit, and what this is and is not |
| [02](02-migrate-one-repo-with-an-agent.md) | How to migrate one repo from plaintext dotenv files to SOPS + age | The actual commands for both `.env` and `.env.sops` paths, plus the failure modes |
| [03](03-security-boundaries-and-next-steps.md) | Where this pattern stops, and what to add when you need more | The boundary, the threat model, and the signs that it is time to move to a real secret manager |

If you adapt them for [Code & Context](https://codeandcontext.ai), X, or a longer tutorial post, keep the repo docs (`README.md`, `docs/`) as the canonical technical reference.
