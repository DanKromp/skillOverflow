# Skill Dependency Map 🗺️

Visual guide to how skills connect. Use this to chain skills intentionally and understand which skills to load together for complex tasks.

---

## Workflow Patterns

Common development workflows and which skills activate together:

### 🚀 "Build a new CAP service from scratch"

```
┌─────────────────────────────────────────────────────────────┐
│ Workflow: New Service Development                           │
└─────────────────────────────────────────────────────────────┘

1. Design data model
   └─→ cds-modeling (entities, associations, compositions)
       └─→ localization (add i18n support)

2. Implement business logic
   └─→ service-handlers (before/on/after handlers)
       ├─→ error-handling (proper error responses)
       ├─→ performance (optimize queries, avoid N+1)
       └─→ testing (write integration tests)

3. Add authorization
   └─→ security-auth (@requires, @restrict, roles)
       ├─→ btp-deployment (configure XSUAA binding)
       └─→ multitenancy (if SaaS multi-tenant)

4. Integrate with other systems
   └─→ remote-services (S/4HANA OData, REST)
       └─→ btp-destinations (BTP Destination Service, OAuth)

5. Add notifications & events
   └─→ messaging (SAP Event Mesh, CloudEvents)
       └─→ observability-telemetry (track event flows)

6. Deploy to SAP BTP
   └─→ btp-deployment (mta.yaml, HDI containers)
       └─→ ci-cd (GitHub Actions, SAP CI/CD service)

RELATED SKILLS (may activate):
- cap-plugins (change-tracking, audit-logging)
- status-transitions (state machine workflows)
- cap-llm-plugin (if adding AI features)
```

### 🎨 "Create a Fiori Elements UI for existing data"

```
┌─────────────────────────────────────────────────────────────┐
│ Workflow: Fiori UI Development                              │
└─────────────────────────────────────────────────────────────┘

1. Choose floorplan & structure
   └─→ fiori-elements-floorplans (List Report, Object Page, ALP)

2. Add UI annotations to service
   └─→ fiori-annotations (UI.LineItem, UI.Facets, ValueList)
       ├─→ localization (localized UI labels)
       └─→ fiori-draft (if edit/create support needed)

3. Setup navigation & routing
   └─→ fiori-navigation (intent-based nav, FCL, deep links)

4. Extend with custom logic
   └─→ fiori-flexible-programming (custom sections, actions)
       └─→ fiori-tools (Application Generator, Page Editor)

5. Test and deploy
   └─→ testing (UI5 OPA5, wdi5, QUnit tests)
       └─→ btp-workzone (deploy to Build Work Zone)

RELATED SKILLS (may activate):
- error-handling (proper error messages in UI)
- security-auth (authorization in service layer)
- performance (optimize list load times)
```

### 🔒 "Harden a production service for security & performance"

```
┌─────────────────────────────────────────────────────────────┐
│ Workflow: Production Hardening                              │
└─────────────────────────────────────────────────────────────┘

1. Audit & fix authorization
   └─→ security-auth (review @requires, @restrict, roles)
       ├─→ multitenancy (if multi-tenant, check tenant isolation)
       └─→ service-handlers (check req.user in handlers)

2. Optimize queries
   └─→ performance (N+1, SELECT projections, streaming)
       └─→ cds-modeling (associations vs compositions impact)

3. Add error handling & messages
   └─→ error-handling (HTTP codes, i18n, field targets)
       └─→ security-auth (don't leak sensitive info in errors)

4. Add logging & observability
   └─→ observability-telemetry (cds.log, @cap-js/telemetry)
       └─→ ci-cd (logging in CI/CD pipelines)

5. Check for deprecated patterns
   └─→ cds9-migration (if upgrading CDS versions)
       └─→ code-review (anti-pattern detection)

6. Test everything
   └─→ testing (integration tests, auth scenarios)

RELATED SKILLS (may activate):
- remote-services (external service timeouts, error handling)
- btp-deployment (environment config, secrets)
```

---

## Skill Dependency Graph

Read as: **Skill A → Skill B** means "working with Skill A often requires knowledge of Skill B"

### CAP Core Skills

```
┌─ cds-modeling (data models)
│   ├─ service-handlers (implement on entities)
│   ├─ security-auth (entities need @restrict)
│   ├─ localization (entities support i18n)
│   ├─ fiori-annotations (entities get UI hints)
│   └─ performance (queries on entities)
│
├─ service-handlers (business logic)
│   ├─ error-handling (reject/warn in handlers)
│   ├─ security-auth (check req.user in handlers)
│   ├─ testing (test handler logic)
│   ├─ cds-modeling (implement on entities)
│   └─ performance (avoid N+1 in handlers)
│
├─ security-auth (authorization)
│   ├─ cds-modeling (where to add @restrict)
│   ├─ service-handlers (check roles in logic)
│   ├─ btp-deployment (XSUAA binding)
│   └─ multitenancy (tenant-aware auth)
│
├─ testing (integration tests)
│   ├─ service-handlers (test handlers)
│   ├─ security-auth (test authorization)
│   ├─ error-handling (test error paths)
│   └─ cds-modeling (test with real entities)
│
└─ code-review (audit codebase)
    ├─ cds-modeling (model design review)
    ├─ service-handlers (handler patterns)
    └─ security-auth (authorization review)
```

### Fiori UI Skills

```
┌─ fiori-elements-floorplans
│   ├─ fiori-annotations (annotations configure floorplan)
│   ├─ fiori-navigation (routing for pages)
│   └─ cds-modeling (entities in service)
│
├─ fiori-annotations
│   ├─ fiori-elements-floorplans (annotations render UI)
│   ├─ fiori-flexible-programming (extend annotated pages)
│   ├─ cds-modeling (annotate entities)
│   ├─ fiori-draft (draft annotations)
│   └─ localization (annotated labels)
│
├─ fiori-navigation
│   ├─ fiori-elements-floorplans (routing connects pages)
│   └─ manifest.json routing config
│
└─ fiori-tools
    ├─ fiori-elements-floorplans (generate boilerplate)
    ├─ fiori-annotations (Page Editor adds annotations)
    └─ fiori-flexible-programming (IDE support)
```

### BTP & Deployment Skills

```
┌─ btp-deployment (mta.yaml, Cloud Foundry)
│   ├─ security-auth (XSUAA bindings)
│   ├─ btp-service-bindings (service connectivity)
│   ├─ btp-destinations (external connectivity)
│   ├─ ci-cd (deployment automation)
│   └─ multitenancy (HDI per tenant)
│
├─ btp-service-bindings (VCAP_SERVICES)
│   ├─ btp-destinations (Destination service binding)
│   ├─ remote-services (connect to bound services)
│   └─ messaging (bind SAP Event Mesh)
│
├─ btp-destinations
│   ├─ remote-services (use destinations for OData)
│   ├─ btp-deployment (configure in mta.yaml)
│   └─ security-auth (OAuth patterns)
│
├─ btp-workzone
│   ├─ fiori-elements-floorplans (deploy Fiori apps)
│   └─ btp-deployment (HTML5 app deployment)
│
└─ ci-cd (automate everything)
    ├─ btp-deployment (deploy to BTP)
    ├─ testing (run tests in CI)
    └─ observability-telemetry (log CI runs)
```

### Advanced Skills

```
┌─ multitenancy
│   ├─ security-auth (tenant isolation)
│   ├─ cds-modeling (design for multi-tenant)
│   └─ btp-deployment (HDI containers per tenant)
│
├─ remote-services
│   ├─ btp-destinations (call external OData)
│   ├─ error-handling (handle remote errors)
│   └─ performance (cache external data)
│
├─ messaging
│   ├─ observability-telemetry (track events)
│   └─ btp-deployment (SAP Event Mesh binding)
│
├─ cap-llm-plugin
│   ├─ cap-mcp-server (MCP server discovery)
│   └─ observability-telemetry (monitor AI calls)
│
├─ status-transitions
│   ├─ service-handlers (implement transitions)
│   └─ cds-modeling (define status fields)
│
├─ cap-plugins
│   ├─ cds-modeling (entities + annotations)
│   └─ btp-deployment (plugin configuration)
│
├─ cap-mcp-server
│   ├─ cap-model (uses cds-modeler agent)
│   ├─ fiori-tools (uses fiori-mcp agent)
│   └─ cap-llm-plugin (MCP for AI features)
│
└─ cds9-migration
    ├─ all CAP skills (breaking changes)
    └─ code-review (anti-pattern detection)
```

### UI5 & Support Skills

```
┌─ ui5-data-binding (OData V4 binding)
│   └─ ui5-i18n (localized binding)
│
├─ ui5-custom-controls
│   └─ ui5-testing (test custom controls)
│
├─ ui5-i18n (i18n.properties, ResourceModel)
│   ├─ localization (same concepts in CAP)
│   └─ fiori-annotations (localized labels)
│
└─ ui5-testing (wdi5, OPA5, QUnit)
    ├─ fiori-elements-floorplans (test Fiori apps)
    └─ testing (integration test patterns)
```

### Meta Skills (Skill Authoring)

```
┌─ skill-creator (understand skill lifecycle)
├─ skill-contributor (automate skill creation)
├─ skill-reviewer (review skill PRs)
└─ skill-deprecator (remove/deprecate skills)
```

### Integration & HANA Skills

```
┌─ integration-suite (Cloud Integration iFlows)
│   ├─ messaging (SAP Event Mesh, event-driven integration)
│   ├─ remote-services (S/4HANA / external OData consumed from CAP)
│   ├─ btp-destinations (connectivity, Cloud Connector for on-premise)
│   └─ security-auth (OAuth, principal propagation for calls)
│
└─ hana-cloud-native (HDI, native artifacts)
    ├─ btp-deployment (HDI container binding in mta.yaml)
    ├─ performance (column-store query tuning on HANA)
    ├─ cds-modeling (how CAP CDS compiles to HANA tables)
    └─ multitenancy (one HDI container per tenant)
```

---

## Quick Lookup: "I'm working on X, which skills help?"

| **Task** | **Primary Skill** | **Related Skills** |
|---|---|---|
| Creating entities | cds-modeling | service-handlers, security-auth, fiori-annotations |
| Writing handlers | service-handlers | cds-modeling, error-handling, testing, security-auth |
| Authorization & roles | security-auth | cds-modeling, service-handlers, multitenancy, btp-deployment |
| Building Fiori UI | fiori-annotations | fiori-elements-floorplans, fiori-navigation, cds-modeling |
| Deploying to BTP | btp-deployment | security-auth, ci-cd, multitenancy, btp-service-bindings |
| Calling S/4HANA | remote-services | btp-destinations, error-handling, performance |
| Multi-tenant SaaS | multitenancy | security-auth, cds-modeling, btp-deployment |
| Optimize slow app | performance | cds-modeling, service-handlers, testing |
| Add AI features | cap-llm-plugin | cap-mcp-server, observability-telemetry |
| Setup CI/CD | ci-cd | btp-deployment, testing, code-review |
| Fix deprecated patterns | cds9-migration | all CAP skills, code-review |
| Add change tracking | cap-plugins | cds-modeling, security-auth |
| Build integration flows | integration-suite | messaging, remote-services, btp-destinations |
| Native HANA / HDI development | hana-cloud-native | btp-deployment, performance, cds-modeling |
| Testing everything | testing | service-handlers, security-auth, error-handling, ui5-testing |

---

## How to Read This Map

1. **For simple tasks** (e.g., "I need to add @requires to my service"):
   - Find your task in Quick Lookup
   - Load the Primary Skill
   - Auto-activation likely works

2. **For complex workflows** (e.g., "Build a multi-tenant app with Fiori UI"):
   - Find the workflow pattern above
   - Load skills in order — don't try to load all 40 at once
   - Explicitly mention earlier skills if later ones don't activate

3. **For architecture decisions** (e.g., "Should I use compositions or associations?"):
   - Start with cds-modeling (design decision)
   - Chain to service-handlers (implementation)
   - Chain to performance (optimization)
   - Chain to security-auth (access patterns)

4. **If a skill doesn't auto-activate:**
   - Explicitly mention it: "Using the security-auth skill, how do I..."
   - Use a slash command: `/cap-security [task]`
   - Check related skills in the dependency graph

---

## Skill Relationship Legend

```
┌─ Skill A
│  ├─ Skill B (implementer — B is built on top of A)
│  └─ Skill C (prerequisite — C needed before A makes sense)

→  Skill X → Skill Y (X depends on Y for context)
```

---

## Last Updated
- Version: v1.0.0 (2026-07-01)
- Skills: 40 total (21 CAP, 5 Fiori, 3 BTP, 4 UI5, 1 ABAP, 1 Integration, 1 HANA, 4 Meta)
- Dependencies: Auto-generated from skill frontmatter `related:` fields
