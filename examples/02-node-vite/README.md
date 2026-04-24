# Example 02: Node + Vite or Next.js

Use this when the framework auto-loads `.env` and would try to parse ciphertext as configuration.

Vite, Next.js, and similar toolchains read `.env` before your code runs. If the file is encrypted in place, the dotenv loader will try to parse ciphertext as `KEY=VALUE` lines and the app will fail in messy ways. The fix is to use `.env.sops` and wrap the real command boundary.

## Good fit

- Vite
- Next.js
- similar frontend tooling that reads `.env` during dev or build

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

These two scripts need to live in the target repo because npm scripts call them by relative path.

## Split public and raw scripts

```json
{
  "scripts": {
    "dev":       "scripts/sops-env .env.sops -- npm run dev:raw",
    "dev:raw":   "vite",
    "build":     "scripts/sops-env .env.sops -- npm run build:raw",
    "build:raw": "vite build",
    "test":      "scripts/sops-env .env.sops -- npm run test:raw",
    "test:raw":  "vitest run"
  }
}
```

The `:raw` split prevents recursion. Public scripts wrap. Raw scripts run.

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

That `!.env.sops` line lets you commit the encrypted file while keeping plaintext `.env` variants ignored.

## Validate

```bash
./scripts/validate-repo /path/to/repo .env.sops -- npm run test:raw
```

Validate the raw command, not the public one. If you validate `npm run test`, you are measuring a double-wrapped path instead of the real script layout.

## Daily use

After this is wired, developers keep running `npm run dev`, `npm run test`, and `npm run build` as usual. Those public scripts now handle the decrypt step.

## Common mistakes

- **Validated `npm run test` instead of `npm run test:raw`.** Tests still pass, but you measured the wrapper, not the actual code path.
- **Forgot the `!.env.sops` line in `.gitignore`.** Validator catches this before your tests run.
- **`VITE_*` variables missing at runtime.** Vite only exposes vars prefixed with `VITE_` to client code. SOPS preserves names verbatim; the framework filtering is unrelated. Check that the original `.env` actually had the right prefixes.
