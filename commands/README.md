# Specialized Agent Commands 🎯

Three powerful slash commands for complex CAP tasks. These invoke specialized agent modes with the right skills pre-loaded.

---

## Available Commands

### `/cap-model` — Design or review a CDS data model

**When to use:**
- Building a new application and need a complete CDS schema
- Refactoring an existing data model
- Getting a code review on your schema design

**What it does:**
- Loads the `cds-modeler` agent with security, performance, and annotation skills
- Produces complete, copy-pasteable `db/schema.cds` files
- Includes service projections with proper authorization

**Example:**
```
User: /cap-model Design a booking system with customers, orders, and items

Agent response:
- db/schema.cds (entities with cuid, managed, associations, compositions)
- srv/BookingService.cds (service with projections and authorization)
- Explanation of design decisions
```

**Docs:** [cap-model.md](cap-model.md)

---

### `/cap-security` — Full authorization audit

**When to use:**
- Adding authorization to an existing service
- Reviewing authorization rules for security gaps
- Multi-tenant or row-level security scenarios
- XSUAA or IAS configuration questions

**What it does:**
- Loads the `security-reviewer` agent with handler, deployment, and multitenancy skills
- Reviews all authorization annotations
- Suggests role-based access patterns
- Checks for data leakage

**Example:**
```
User: /cap-security Review the authorization in my Orders service for row-level security

Agent response:
- @restrict annotations for entity and service
- req.user checks in handlers
- XSUAA scopes in xs-security.json
- Multitenancy check (if applicable)
```

**Docs:** [cap-security.md](cap-security.md)

---

### `/cap-review` — Code review all CAP files

**When to use:**
- Pre-commit review of your CDS models and handlers
- Checking for anti-patterns before shipping to production
- Ensuring team conventions are followed
- After upgrading CAP versions (breaking changes)

**What it does:**
- Loads the `code-review` agent with all CAP skills
- Checks CDS modeling patterns
- Reviews service handlers
- Audits error handling
- Detects deprecated patterns from CDS 8.x → 9.x

**Example:**
```
User: /cap-review Paste my db/schema.cds, srv/service.js, and annotations

Agent response:
- ✓ Correct patterns found (e.g., "using cuid, managed correctly")
- ⚠ Warnings (e.g., "SELECT columns not projected")
- ❌ Failures (e.g., "@restrict missing on sensitive entity")
- Suggestions for improvement
```

**Docs:** [cap-review.md](cap-review.md)

---

## How to Use

### In Claude Code or GitHub Copilot

Simply type the command with your task:

```
/cap-model Design a blog with posts, comments, and authors
/cap-security Add authorization so only post authors can edit
/cap-review Paste my schema and handlers for review
```

### In VS Code with Keyboard Shortcut (Optional)

Set up quick access via VS Code snippets or command palette:

#### **Option A: User Snippets** (Simple, Recommended)

1. Open VS Code: `Ctrl+Shift+P` (or `Cmd+Shift+P`)
2. Type `Preferences: Configure User Snippets`
3. Choose `markdown` or `plaintext`
4. Add these snippets:

```json
{
  "Insert /cap-model command": {
    "prefix": "capmodel",
    "body": "/cap-model $1",
    "description": "Design or review a CDS data model"
  },
  "Insert /cap-security command": {
    "prefix": "capsecurity",
    "body": "/cap-security $1",
    "description": "Full authorization audit"
  },
  "Insert /cap-review command": {
    "prefix": "capreview",
    "body": "/cap-review $1",
    "description": "Code review CAP files"
  }
}
```

Now type `capmodel` + `Tab` → `/cap-model ` appears instantly.

#### **Option B: Keyboard Shortcuts** (Advanced)

1. Open VS Code: `Ctrl+Shift+P` → `Preferences: Open Keyboard Shortcuts (JSON)`
2. Add these key bindings:

```json
[
  {
    "key": "ctrl+shift+alt+m",
    "command": "editor.action.insertSnippet",
    "args": { "snippet": "/cap-model $1" },
    "when": "editorTextFocus"
  },
  {
    "key": "ctrl+shift+alt+s",
    "command": "editor.action.insertSnippet",
    "args": { "snippet": "/cap-security $1" },
    "when": "editorTextFocus"
  },
  {
    "key": "ctrl+shift+alt+r",
    "command": "editor.action.insertSnippet",
    "args": { "snippet": "/cap-review $1" },
    "when": "editorTextFocus"
  }
]
```

Now:
- `Ctrl+Shift+Alt+M` → inserts `/cap-model `
- `Ctrl+Shift+Alt+S` → inserts `/cap-security `
- `Ctrl+Shift+Alt+R` → inserts `/cap-review `

---

## Command Chaining (Advanced)

For complex workflows, combine commands:

```
# Step 1: Design the model
/cap-model A blog platform with posts, comments, and user subscriptions

# Step 2: Add authorization
/cap-security Only allow authors to edit their own posts, admins can delete any post

# Step 3: Review everything
/cap-review [paste db/schema.cds and srv/BlogService.js]
```

Each command loads the right agent for that step. Skills auto-activate for related tasks.

---

## When NOT to Use Slash Commands

Commands are for **complex, architecture-level work**. For everyday tasks, ask naturally:

```
GOOD (regular questions):
"Add a field to my Orders entity"
"Write a handler for the createOrder action"
"Explain @restrict syntax"

GOOD (slash commands):
"/cap-model Design my entire data model"
"/cap-security Review my multi-tenant authorization"
"/cap-review Full code audit before shipping"
```

---

## Troubleshooting

### Commands not appearing?

1. **Claude Code**: Ensure `~/.claude/CLAUDE.md` exists from setup.sh
2. **GitHub Copilot**: Ensure `~/.copilot/copilot-instructions.md` exists from setup.sh
3. **Run setup again**: `bash ~/skillOverflow/setup.sh --update`

### Skills not loading in command?

Commands load specialized agents, but skills still activate via description matching. If a skill doesn't load:
- Explicitly mention the skill: "Using the security-auth skill, add authorization..."
- Check [skill-map.md](../docs/skill-map.md) for related skills

### Command too slow?

Commands load multiple skills at once. This is normal for the first use (agent reasons about all skills). Subsequent messages in the same chat are faster.

---

## Technical Details

### How Commands Work

Each command is defined in a markdown file with YAML frontmatter:

| Command | Agent | Skills Invoked | File |
|---|---|---|---|
| `/cap-model` | cds-modeler | cds-modeling, service-handlers, security-auth, fiori-annotations | [cap-model.md](cap-model.md) |
| `/cap-security` | security-reviewer | security-auth, service-handlers, btp-deployment, multitenancy | [cap-security.md](cap-security.md) |
| `/cap-review` | code-review | code-review, cds-modeling, service-handlers, all CAP skills | [cap-review.md](cap-review.md) |

### Agent Specifications

Agents are defined in each skill's `agents/` folder:
- `skills/cds-modeling/agents/cds-modeler.md`
- `skills/security-auth/agents/security-reviewer.md`
- `skills/service-handlers/agents/handler-reviewer.md`

See the [Skill Map](../docs/skill-map.md) to understand how skills connect and which ones load together.

---

## What's Next?

- **Learn skill relationships**: [Skill Dependency Map](../docs/skill-map.md)
- **Check if setup worked**: `bash ~/skillOverflow/tests/smoke-test.sh`
- **Run skill quality tests**: Open `~/skillOverflow/tests/skill-test-checklist.html` in your browser
