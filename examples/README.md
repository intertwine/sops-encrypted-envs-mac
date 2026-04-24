# Examples

These are small migration patterns, not full demo apps. Pick the one that matches your stack, then copy the shape into a real project.

In every example, SOPS is the tool that encrypts and decrypts the dotenv file. age provides the key pair. The macOS Keychain helper keeps the private age identity out of the repo and out of a normal dotfile.

## How to choose

Does the framework read `.env` from disk before your code runs?

- **Yes** (Vite, Next.js, Rails with `dotenv-rails`, Python calling `load_dotenv()`): use `.env.sops` and a wrapper. See [02](02-node-vite/README.md) for Node projects and [03](03-python-uv/README.md) for Python.
- **No** (CLIs, Go binaries, services that read `process.env` or `os.environ` directly): keep `.env` as the encrypted filename. See [01](01-simple-cli/README.md).

If you are not sure, search the repo for `dotenv`, `python-dotenv`, or `godotenv`. If anything matches, treat it as a "yes."

## What each example shows

| Example | Encrypted file | Wrapper boundary |
|---|---|---|
| [01-simple-cli](01-simple-cli/README.md) | `.env` | `sops exec-env` or a Make target (no copy needed) |
| [02-node-vite](02-node-vite/README.md) | `.env.sops` | `scripts/sops-env` copied into target repo, called from `package.json` |
| [03-python-uv](03-python-uv/README.md) | `.env.sops` | `scripts/sops-env` called from `Makefile` or directly |

Every example ends with the `validate-repo` command that proves the migration worked.
