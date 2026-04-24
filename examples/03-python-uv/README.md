# Example 03: Python + uv

Use this when Python code or framework setup still reads `.env` from disk.

If the project calls `load_dotenv()`, uses Django dotenv integration, or otherwise expects a plaintext `.env` file at startup, encrypting `.env` in place will break the app. In that case, move to `.env.sops` and wrap the command boundary.

## Good fit

- `uv` projects with `pytest`
- Django/Flask apps that call `load_dotenv(".env")` in `settings.py` or `wsgi.py`
- Any project where `python-dotenv` shows up in `pyproject.toml` / `requirements.txt`

## Rename and encrypt

```bash
mv .env .env.sops
./scripts/encrypt-env /path/to/repo .env.sops
```

## Copy the wrapper pair

```bash
mkdir -p /path/to/repo/scripts
cp templates/sops-env /path/to/repo/scripts/sops-env
cp templates/read-age-key-from-keychain /path/to/repo/scripts/read-age-key-from-keychain
chmod +x /path/to/repo/scripts/sops-env /path/to/repo/scripts/read-age-key-from-keychain
```

## Wrapper pattern in a Makefile

```make
SOPS_ENV ?= .env.sops

.PHONY: test test-raw run run-raw

test:
	scripts/sops-env $(SOPS_ENV) -- $(MAKE) test-raw

test-raw:
	uv run pytest

run:
	scripts/sops-env $(SOPS_ENV) -- $(MAKE) run-raw

run-raw:
	uv run python -m yourapp
```

Same idea as the Node example. Public targets wrap. Raw targets run.

If you do not use a Makefile, calling `scripts/sops-env .env.sops -- uv run pytest` directly works just as well. The wrapper is the part that matters.

## Handle `load_dotenv()` if it is still in the code

After the rename, a leftover `load_dotenv(".env")` call usually means the app is still looking for a plaintext file. Two common fixes:

1. **Remove the call.** Once commands are wrapped, env values are already in `os.environ` when Python starts.
2. **Point it at a local-only fallback.** This is useful when developers want to override one or two values during debugging:
   ```python
   from dotenv import load_dotenv
   load_dotenv(".env.local", override=False)
   ```
   `.env.local` stays gitignored. `override=False` means it never trumps values that came from the wrapper.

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

## Validate

```bash
./scripts/validate-repo /path/to/repo .env.sops -- uv run pytest
```

If the public `make test` already wraps SOPS, validate the raw form such as `make test-raw` or `uv run pytest`, not the wrapped one.

## Daily use

Once this is wired, `make test`, `make run`, or your chosen wrapper command becomes the normal entry point. `validate-repo` is for the migration check.

## Common mistakes

- **Unconditional `load_dotenv(".env")` left in `settings.py`.** Strip it or scope it to `.env.local` as shown above.
- **Validated `make test` after wrapping it.** Double-wrap; passes but measures the wrong thing.
- **`.env.sops` re-ignored when someone refreshes `.gitignore` from a template.** Add a comment near the `!.env.sops` line so future edits don't lose it.
