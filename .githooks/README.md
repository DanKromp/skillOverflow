# Pre-Commit Hooks

SkillOverflow includes a pre-commit hook template to prevent broken commits.

## Setup

```bash
# One-time setup per developer
cd ~/skillOverflow
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit
```

## What It Checks

- ✅ Smoke test passes (all skills valid)
- ✅ No editor backup files (*.swp, *.swo, ~)
- ✅ No secrets/credentials in commit

The hook runs automatically before each `git commit`. If any check fails, your commit is blocked until you fix the issue.

## Bypass (Not Recommended)

```bash
git commit --no-verify  # skip hooks (NOT recommended)
```

## Troubleshooting

If the hook fails:

1. **Smoke test errors**: Run `bash tests/smoke-test.sh` to see full details
2. **Backup files**: Delete `.swp`, `.swo`, or `~` files
3. **Credentials**: Remove any passwords/tokens from your changes

## Adding More Checks

Edit `.githooks/pre-commit` to add custom checks for your team (e.g., linting, specific naming conventions).
