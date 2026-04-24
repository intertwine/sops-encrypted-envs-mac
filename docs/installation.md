# Installation

This repo is intentionally **macOS only**. The default local-key path uses the macOS Keychain via the `security` CLI.

## Prerequisites

Install SOPS and age:

```bash
brew install sops age
```

You also need:

- a macOS login keychain you can write to
- a terminal session with access to `security`
- a repo clone of this toolkit

## 1. Clone the repo

```bash
git clone https://github.com/intertwine/sops-encrypted-envs-mac
cd sops-encrypted-envs-mac
```

## 2. Create the Keychain-backed age identity

```bash
./scripts/setup-age-keychain
```

That does three things:

1. generates a new age private identity
2. stores the private identity in macOS Keychain
3. writes the public recipient to `age-recipient.txt`

The private identity is **not** written into the repo.

The first decrypting command may trigger a macOS Keychain approval dialog for `/usr/bin/security`. Click `Always Allow` if you want local development commands to stop prompting. If you mainly work over SSH or another headless session, approve the dialog once from a local GUI login before relying on `sops decrypt` or wrapped test commands remotely.

## 3. Install the agent skill

### Both Codex and Claude

```bash
./scripts/install.sh
```

By default this creates symlinks into:

- `~/.codex/skills/`
- `~/.claude/skills/`

Useful variants:

```bash
./scripts/install.sh --copy
./scripts/install.sh --codex-only
./scripts/install.sh --claude-only
./scripts/install.sh --uninstall
./scripts/install.sh --dry-run
```

### Legacy installer

If you already use the older script name, this still works:

```bash
./scripts/install-agent-skill --codex --claude
```

## 4. Validate the local machine state

```bash
./scripts/validate-local
```

This checks:

- `sops`, `age-keygen`, `security`, and `cmp` exist
- the Keychain identity matches the local public recipient
- the wrapper scripts and copyable templates have not drifted apart
- a sample dotenv can be encrypted and decrypted
- `sops exec-env` can load the decrypted values into a process

## Optional: use SOPS outside this toolkit

The toolkit scripts auto-set `SOPS_AGE_KEY_CMD` to the bundled Keychain helper when it is unset. If you also want plain `sops ...` commands outside this repo to use the same Keychain-backed identity, add this to your shell profile:

```bash
REPO=/path/to/sops-encrypted-envs-mac
export SOPS_KEYCHAIN_ACCOUNT="$USER"
export SOPS_KEYCHAIN_SERVICE="sops-age-key"
export SOPS_AGE_KEY_CMD="$REPO/scripts/read-age-key-from-keychain"
```

## Next steps

- [Usage](usage.md) for one-repo migration flows
- [Security](security.md) for caveats and hardening options
- [Examples](../examples/README.md) for before/after patterns
