# Examples

These examples are lightweight migration patterns rather than full demo applications. The goal is to show the shape of a good migration so humans and coding agents both have concrete targets to follow.

| Example | When to use it | Encrypted file |
|---|---|---|
| [01-simple-cli](01-simple-cli/README.md) | App does not auto-load `.env` | `.env` |
| [02-node-vite](02-node-vite/README.md) | Vite/Next-style frontend auto-loads `.env` | `.env.sops` |
| [03-python-uv](03-python-uv/README.md) | Python or `uv` project with tests and optional local fallback | `.env.sops` |

Each example shows:

- when to choose `.env` vs `.env.sops`
- the wrapper boundary
- the validation command
- the common failure mode to avoid
