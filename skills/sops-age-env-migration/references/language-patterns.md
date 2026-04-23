# Language and Framework Patterns

## Node and TypeScript

Inspect `package.json`, `.npmrc`, `vite.config.*`, `next.config.*`, `turbo.json`, `pnpm-workspace.yaml`, and test config.

Common migration:

1. Rename plaintext `.env` to `.env.sops` when the framework auto-loads `.env`.
2. Encrypt `.env.sops`.
3. Copy `templates/sops-env` and `templates/read-age-key-from-keychain` into the target repo as `scripts/sops-env` and `scripts/read-age-key-from-keychain`.
4. Replace public scripts with SOPS wrappers and add raw scripts.

Examples:

```json
{
  "scripts": {
    "dev": "scripts/sops-env .env.sops -- npm run dev:raw",
    "dev:raw": "next dev",
    "build": "scripts/sops-env .env.sops -- npm run build:raw",
    "build:raw": "next build",
    "test": "scripts/sops-env .env.sops -- npm run test:raw",
    "test:raw": "vitest run"
  }
}
```

If code calls `dotenv.config()`, either remove it once commands are wrapped, or keep it only for local plaintext fallback files such as `.env.local` that remain gitignored. Avoid allowing encrypted dotenv files to override already-decrypted process env values.

## Python

Inspect `pyproject.toml`, `requirements*.txt`, `manage.py`, `settings.py`, `config.py`, `alembic.ini`, and `Makefile`.

For `python-dotenv` or `load_dotenv()`:

- Prefer command wrappers such as `scripts/sops-env .env.sops -- uv run pytest`.
- Remove unconditional `load_dotenv(".env")` where possible.
- If local fallback remains useful, use a non-committed `.env.local` and do not point it at the encrypted file.

Examples:

```toml
[project.scripts]
app = "package.__main__:main"
```

Run with:

```sh
scripts/sops-env .env.sops -- uv run app
scripts/sops-env .env.sops -- uv run pytest
```

For Django:

```sh
scripts/sops-env .env.sops -- uv run python manage.py runserver
scripts/sops-env .env.sops -- uv run python manage.py test
```

## Ruby and Rails

Inspect `Gemfile`, `bin/rails`, `config/application.rb`, `config/environments/*`, `Procfile`, and `Makefile`.

Rails and dotenv gems may auto-load `.env`. Prefer `.env.sops` plus wrapped commands:

```sh
scripts/sops-env .env.sops -- bin/rails server
scripts/sops-env .env.sops -- bundle exec rspec
```

If `dotenv-rails` is present, ensure it does not read encrypted `.env` as application config. Keep plaintext `.env.local` ignored only if explicitly desired.

## Go

Inspect `go.mod`, `Makefile`, `Taskfile.yml`, `cmd/*`, and imports of `github.com/joho/godotenv`.

Prefer process-env wrappers:

```sh
scripts/sops-env .env.sops -- go test ./...
scripts/sops-env .env.sops -- go run ./cmd/server
```

Remove mandatory `godotenv.Load(".env")` from production paths. If a local fallback is kept, make it optional and ensure it does not override existing env.

## Docker Compose

Compose can read `env_file`, but it cannot decrypt SOPS itself. Avoid pointing `env_file` at encrypted files.

Options:

1. Wrap compose so variable interpolation uses decrypted process env:

```sh
scripts/sops-env .env.sops -- docker compose up
```

2. Convert `env_file` entries into explicit `environment:` keys that reference process env:

```yaml
services:
  app:
    environment:
      DATABASE_URL: ${DATABASE_URL}
      API_TOKEN: ${API_TOKEN}
```

Do not generate a decrypted env file for compose unless it is a temporary file with cleanup and never committed.

## Make, just, task, and npm scripts

Put SOPS wrappers at human-facing commands and keep raw/internal commands unwrapped. This prevents recursion and makes CI/local behavior obvious.

Good:

```make
serve:
	scripts/sops-env .env.sops -- $(MAKE) serve-raw

serve-raw:
	uv run python -m app
```

Bad:

```make
serve:
	scripts/sops-env .env.sops -- $(MAKE) serve
```

## CI

Do not assume CI can decrypt local age identities. For public repos, document local developer workflow separately from CI secret management.

If CI must decrypt SOPS files:

- Use a dedicated CI recipient or cloud KMS, not a developer's private identity.
- Store the identity in the CI secret manager.
- Restrict CI secret access to trusted branches and workflows.
- Add a check that plaintext `.env` is not committed.

Minimal GitHub Actions example:

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    env:
      SOPS_AGE_KEY: ${{ secrets.SOPS_AGE_KEY }}
    steps:
      - uses: actions/checkout@v4
      - run: sops exec-env .env -- uv run pytest
```

For `.env.sops`, call the wrapper boundary inside CI instead of the macOS Keychain helper:

```yaml
- run: scripts/sops-env .env.sops -- npm run test:raw
```
