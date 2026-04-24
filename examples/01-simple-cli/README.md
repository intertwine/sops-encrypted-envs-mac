# Example 01: Simple CLI or service

Use this when the app reads environment variables from the shell and does not auto-load `.env` on its own.

In this case, you can keep the encrypted file named `.env`. You do not need to copy wrapper scripts into the target repo.

## Good fit

- Python tests run via `uv run pytest`
- Go binaries started from a shell or Makefile
- CLIs that read environment variables directly

## Basic flow

```bash
./scripts/encrypt-env /path/to/repo .env
./scripts/validate-repo /path/to/repo .env -- uv run pytest
```

That is the migration in one shot: encrypt the file, then prove the real command still works with env values injected at process start.

## `.gitignore` delta

The encrypted `.env` is meant to be committed. Most repos ignore it by default, so you need to loosen the rule:

```gitignore
# before
.env
.env.*

# after
.env.local
.env.development
.env.test
```

The exact lines vary by repo. The important part is that the encrypted `.env` stops being ignored, while plaintext fallback files stay ignored.

## Daily use

After the migration, use your normal command through `sops exec-env .env 'uv run pytest'` or hide that inside a Make target such as `make test`. `validate-repo` is for proving the migration once. It is not the thing you run every day.

## Common mistakes

- **Encrypted `.env` still gitignored.** `validate-repo` refuses to run; fix the ignore rule and re-run.
- **App actually does call `load_dotenv()`.** Switch to [example 03](../03-python-uv/README.md). Encrypted `.env` will be parsed as ciphertext at startup and break the app.
