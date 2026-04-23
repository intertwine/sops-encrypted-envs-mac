# How to migrate one repo from plaintext dotenv files to SOPS + age

<!-- IMAGE PROMPT: "A step-by-step terminal flow on macOS: audit repo, encrypt env file, validate with a smoke command, with clean typography and a subtle Keychain icon." -->

The right way to adopt a secrets workflow like this is not “encrypt every repo tonight.” It is one repo at a time, with one real runtime command that proves the migration actually works.

Here is the flow I recommend.

First, audit the repo. You want to know whether the project uses `.env`, `.env.local`, or other dotenv variants before touching anything. The repo’s audit script does that scan and intentionally skips example files.

Second, decide whether the encrypted file should stay `.env` or become `.env.sops`. If the framework eagerly reads `.env`, don’t encrypt `.env` in place and hope for the best. Prefer `.env.sops` and wrap the actual command boundary.

Third, encrypt the file and review the diff. This repo’s helper will create `.sops.yaml` when it is missing, but it will not pretend the migration is complete until you validate the runtime path.

That validation step is the one I care most about. A lot of secret-management walkthroughs stop at “SOPS can decrypt the file.” That is necessary, but it is not the same as proving the repo still starts, tests, or builds correctly. The `validate-repo` script in this repo requires a representative smoke command for exactly that reason.

If you have a coding agent installed with the included skill, the prompt gets much simpler. Instead of explaining the whole theory every time, you can say: migrate this repo to SOPS + age, prefer `.env.sops` if the framework auto-loads `.env`, and validate with `npm run test:raw`. The skill teaches the rest.

That combination is the real point of the repo: not just encrypted dotenv files, but a straightforward human-and-agent workflow that can be reused safely across real projects.
