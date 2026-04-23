# Example 03: Python + uv

Use this pattern when a Python project uses `uv`, `pytest`, or a Makefile and may still have local dotenv-loading habits from `python-dotenv`.

## Recommended path

Prefer `.env.sops` if the codebase calls `load_dotenv(".env")` or another framework helper that auto-loads `.env`.

## Wrapper pattern

```make
SOPS_ENV ?= .env.sops

.PHONY: test test-raw
test:
	scripts/sops-env $(SOPS_ENV) -- $(MAKE) test-raw

test-raw:
	uv run pytest
```

## `.gitignore` delta

```gitignore
# before
.env
.env.*

# after
.env
.env.*
!.env.sops
```

## Validation

```bash
./scripts/validate-repo /path/to/repo .env.sops -- uv run pytest
```

If the public `make test` target already wraps SOPS, validate `test-raw` instead of the outer target.

## Common mistake

Leaving unconditional `load_dotenv(".env")` in place after renaming the encrypted file to `.env.sops`. That usually means the app still expects plaintext fallback behavior and has not fully migrated to process-env-first startup.
