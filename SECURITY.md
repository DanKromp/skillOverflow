# Security Policy

## Reporting Security Vulnerabilities

If you discover a security vulnerability in SkillOverflow, please **do not** open a public GitHub issue. Instead, report it privately via GitHub Security Advisories:

**[github.com/DanKromp/skillOverflow/security/advisories/new](https://github.com/DanKromp/skillOverflow/security/advisories/new)**

Please include:
- Description of the vulnerability
- Steps to reproduce (if applicable)
- Potential impact
- Suggested fix (if you have one)

We take security seriously and will investigate all reports promptly.

## Scope of Vulnerabilities

Security reports should relate to:
- Setup script (`setup.sh`) — privilege escalation, symlink attacks, arbitrary code execution
- Installation mechanism — unsafe paths, permission issues
- Instruction files — code that could compromise agent behavior
- Skill content — if a skill instructs developers to use insecure patterns against SAP security best practices

## Out of Scope

The following are **not** security vulnerabilities:
- Outdated SAP documentation links (report as regular issues)
- Disagreements about security recommendations in skills
- General feature requests or suggestions

## Security Updates

Once a security vulnerability is confirmed and fixed:
1. We will create a patch release (vX.Y.Z+1)
2. Security advisories will be posted to GitHub Releases
3. Users will be notified via the [skill-map.md](docs/skill-map.md) deprecation framework if skills need updating

## Supported Versions

| Version | Status | Security Updates |
|---|---|---|
| 1.0.x | Current | ✅ Yes |

## Best Practices for Users

To keep SkillOverflow secure:
1. **Keep it updated**: `cd ~/skillOverflow && git pull && bash setup.sh --update`
2. **Verify symlinks**: `bash ~/skillOverflow/tests/smoke-test.sh` checks installation integrity
3. **Review skills** before using them — they're guidelines, not gospel
4. **Report suspicious behavior** — if a skill produces obviously unsafe code, report it

## Dependencies

SkillOverflow has **zero runtime dependencies**. It's pure Bash and Markdown.

The only requirement is:
- Git (to clone and update)
- Bash 4.0+ (for setup.sh)
- VS Code + an AI agent (Claude Code, GitHub Copilot, etc.)

No npm packages, no external services, no telemetry.

---

**Last Updated:** 2026-06-30
