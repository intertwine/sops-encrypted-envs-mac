# Example 02: Node + Vite or Next.js

Use this pattern when the framework auto-loads `.env` and would otherwise try to parse ciphertext as configuration.

## Good fit

- Vite
- Next.js
- similar frontend tooling that eagerly reads `.env`

## Migration shape

### Rename the file

```bash
mv .env .env.sops
./scripts/encrypt-env /path/to/repo .env.sops
```

### Copy the wrapper pair

```bash
cp templates/sops-env /path/to/repo/scripts/sops-env
cp templates/read-age-key-from-keychain /path/to/repo/scripts/read-age-key-from-keychain
chmod +x /path/to/repo/scripts/sops-env /path/to/repo/scripts/read-age-key-from-keychain
```

### `.gitignore` delta

```gitignore
# before
.env
.env.*

# after
.env
.env.*
!.env.sops
```

### Split public and raw scripts

```json
{
  "scripts": {
    "dev": "scripts/sops-env .env.sops -- npm run dev:raw",
    "dev:raw": "vite",
    "build": "scripts/sops-env .env.sops -- npm run build:raw",
    "build:raw": "vite build",
    "test": "scripts/sops-env .env.sops -- npm run test:raw",
    "test:raw": "vitest run"
  }
}
```

### Validate

```bash
./scripts/validate-repo /path/to/repo .env.sops -- npm run test:raw
```

## Common mistake

Validating `npm run test` after you already wrapped `npm run test` with `scripts/sops-env`. That double-wraps the command and hides whether the raw command path is actually correct.
