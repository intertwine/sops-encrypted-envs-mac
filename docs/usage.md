# Usage

The workflow in this repo is intentionally simple:

1. audit for plaintext dotenv files
2. choose `.env` or `.env.sops`
3. encrypt the file
4. validate with a real smoke command

## Step 1: audit a repo tree

```bash
./scripts/audit-envs /path/to/repo
./scripts/audit-envs ~/code
```

The audit script scans `.env` plus `.env.*` variants such as:

- `.env.local`
- `.env.development`
- `.env.test`
- `.env.production`
- `.env.sops`

It skips common example/sample files such as `.env.example`.

## Step 2: choose the encrypted filename

### Keep `.env`

Use encrypted `.env` only when the app or test path does **not** auto-load `.env` as plaintext.

Good fit:

- CLI tools
- Makefile-driven commands
- Python test runners that read process env
- services that already rely on shell-exported env vars

### Prefer `.env.sops`

Use `.env.sops` when the framework eagerly reads `.env` on startup.

Good fit:

- Vite
- Next.js
- Rails with dotenv helpers
- Python CLIs or frameworks that call `load_dotenv(".env")`

## Step 3: encrypt one repo

### Standard `.env`

```bash
./scripts/encrypt-env /path/to/repo .env
```

If `.sops.yaml` is missing, the script creates one with a narrow `path_regex`.

After encryption, remove only the exact ignore rule that would keep the encrypted file out of git.

Concrete examples help here:

Standard `.env` path:

```gitignore
# before
.env
.env.*

# after
.env.local
.env.development
.env.test
```

`.env.sops` path:

```gitignore
# before
.env
.env.*

# after
.env
.env.*
!.env.sops
```

### `.env.sops`

For auto-loading frameworks, rename the plaintext file first and then encrypt it:

```bash
mv /path/to/repo/.env /path/to/repo/.env.sops
./scripts/encrypt-env /path/to/repo .env.sops
```

Copy the wrapper pair into the target repo:

```bash
mkdir -p /path/to/repo/scripts
cp templates/sops-env /path/to/repo/scripts/sops-env
cp templates/read-age-key-from-keychain /path/to/repo/scripts/read-age-key-from-keychain
chmod +x /path/to/repo/scripts/sops-env /path/to/repo/scripts/read-age-key-from-keychain
```

## Step 4: validate with a real command

`validate-repo` now requires a representative smoke command:

```bash
./scripts/validate-repo /path/to/repo .env -- uv run pytest
./scripts/validate-repo /path/to/repo .env.sops -- npm run test:raw
```

Pass the raw command that expects process env values.

Examples:

- `uv run pytest`
- `uv run python manage.py test`
- `npm run test:raw`
- `npm run build:raw`
- `go test ./...`

Do **not** validate with a public script that already wraps SOPS unless you explicitly want nested wrapping.

`validate-repo` is a migration and maintenance tool. It also performs a high-signal spot check for common secret prefixes outside encrypted env files, but it is not a full scanner and should not replace GitHub secret scanning or a dedicated secret-detection tool.

## Daily workflow after migration

After you migrate a repo, the goal is for developers to use the public wrapped commands normally:

- `npm run dev`
- `npm test`
- `make test`
- `uv run pytest`

or whatever commands the repo exposes after the wrapper update.

You do **not** run `validate-repo` every time you change code. Use it when:

- first migrating the repo
- changing the wrapper or startup commands
- rotating recipients
- double-checking that a repo still works after a secret-handling refactor

## Agent-assisted workflow

After installing the skill, a good prompt looks like this:

> Migrate this repo from plaintext dotenv files to SOPS + age, prefer `.env.sops` if the framework auto-loads `.env`, and validate with `npm run test:raw`.

That gives the agent the one thing it cannot guess reliably on its own: the runtime command that actually proves the repo still works.

## Common mistakes

- Encrypting `.env` for a framework that auto-loads `.env` as plaintext
- Validating only with `sops decrypt` and skipping the real runtime command
- Leaving the encrypted file ignored by git
- Keeping plaintext `.env.local` or `.env.development` files around without an explicit reason
- Treating this repo as a team secret distribution platform instead of a local developer workflow

## Rollback and uninstall

If you decide not to keep the migration in a target repo, back out intentionally:

1. Decrypt locally on your machine only.
2. Restore the original `.gitignore` rules.
3. Remove any copied wrapper scripts such as `scripts/sops-env` and `scripts/read-age-key-from-keychain`.
4. Do **not** commit the restored plaintext file.

Example for a local-only rollback:

```bash
sops decrypt --input-type dotenv --output-type dotenv .env.sops > .env
rm -f scripts/sops-env scripts/read-age-key-from-keychain
```

Treat that plaintext file as a temporary local rollback artifact, not a new steady-state default.

## Examples

- [01-simple-cli](../examples/01-simple-cli/README.md)
- [02-node-vite](../examples/02-node-vite/README.md)
- [03-python-uv](../examples/03-python-uv/README.md)
