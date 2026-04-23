# Validation Checklist

Run these checks before declaring a repo migrated.

## Required

- `git status --short` reviewed.
- `.sops.yaml` exists and contains only intended recipients.
- Encrypted dotenv file contains `ENC[AES256_GCM` and `sops_` metadata.
- Secret plaintext strings do not appear in the encrypted file.
- `sops decrypt --input-type dotenv --output-type dotenv ENV_FILE >/dev/null` succeeds.
- The encrypted dotenv file is not ignored by git.
- Plaintext `.env`, `.env.local`, and other `.env.*` fallback files remain ignored or absent unless intentionally retained.
- Normal dev/test/build commands run through `sops exec-env`, `scripts/sops-env`, `scripts/run-with-env`, or equivalent.
- At least one representative runtime command passes.
- Any built-in secret scan result is treated as a spot check, not a full scanner.

## Recommended Commands

```sh
scripts/audit-envs /path/to/repo
scripts/validate-repo /path/to/repo .env.sops -- your smoke command
```

or manually:

```sh
git check-ignore .env.sops && echo "wrong: encrypted file ignored"
sops decrypt --input-type dotenv --output-type dotenv .env.sops >/dev/null
scripts/sops-env .env.sops -- your smoke command
```

## Report Format

Final reports should include:

- Encrypted env file path.
- Runtime commands changed.
- Validation commands run.
- Any remaining plaintext env files and why they remain.
- Any rotation/history-remediation recommendations.
