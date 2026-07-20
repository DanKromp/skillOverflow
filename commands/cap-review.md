---
name: cap-review
description: >
  Run a full CAP code review on the provided handler or CDS file.
  Checks for anti-patterns, N+1 queries, security issues, and style violations.
  Usage: /cap-review [paste code or file path]
---

Run a comprehensive CAP code review using the `code-review` skill standards.

## What to review

Analyze the provided code for:

1. **Critical issues** (🔴) — N+1 queries, `cds.connect.to` inside handlers, `throw new Error`, security bypasses
2. **Major issues** (🟠) — legacy patterns (`cds.service.impl`), missing `return super.init()`, unprotected services
3. **Minor issues** (🟡) — missing column projections, inconsistent error codes, poor naming
4. **Suggestions** (🔵) — missing tests, documentation, performance improvements

## Output format

```
## CAP Code Review
**File**: [filename]
**Reviewed against**: capire (cap.cloud.sap/docs), CAP Node.js @sap/cds 9.x

### 🔴 Critical
### 🟠 Major  
### 🟡 Minor
### 🔵 Suggestions
### ✅ What's correct
```

Use the `handler-reviewer` agent for service handlers and `cds-modeler` agent for CDS schema files.
