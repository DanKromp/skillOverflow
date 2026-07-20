---
name: cap-security
description: >
  Run a CAP authorization security audit on the provided CDS service or entity definitions.
  Checks @requires, @restrict syntax, xs-security.json, and privilege escalation risks.
  Usage: /cap-security [paste CDS or describe your service]
---

Run a comprehensive CAP authorization security audit using the `security-reviewer` agent.

## Audit scope

Check the provided service/entity definitions for:

1. Missing `@requires` on services
2. Wrong `@restrict` syntax (`grant:` not `operations:`, `to:` not `roles:`, `where:` as string)
3. Missing instance-based authorization on sensitive entities
4. xs-security.json role/scope alignment
5. Unprotected navigation paths

## Output format

```
## CAP Security Audit

### ❌ Security Issues (must fix before production)
### ⚠️  Recommendations (improve security posture)
### ✅ Correctly configured
### 🔧 Corrected configuration
```

Use the `security-reviewer` agent for detailed analysis.
