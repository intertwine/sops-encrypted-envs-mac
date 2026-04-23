# Example 01: Simple CLI or service

Use this pattern when the app already expects environment variables from the shell and does **not** auto-load `.env` on its own.

## Good fit

- Python test runners
- Go services started from a shell or Makefile
- command-line tools that read `os.environ`, `process.env`, or equivalent

## Migration shape

### Before

- plaintext `.env`
- `.gitignore` contains `.env`
- command like `uv run pytest`

### After

```bash
./scripts/encrypt-env /path/to/repo .env
./scripts/validate-repo /path/to/repo .env -- uv run pytest
```

### `.gitignore` delta

```gitignore
# before
.env
.env.*

# after
.env.local
.env.development
.env.test
```

## Why `.env` is okay here

Because the command path is already driven by shell environment, the encrypted file only needs to exist as ciphertext on disk. `validate-repo` and `run-with-env` call `sops exec-env` at the outer boundary and the app receives the decrypted values through process env.

## Common mistake

Keeping `.env` ignored after encryption. That leaves the encrypted file uncommitted and defeats the point of the migration.
