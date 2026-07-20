# SkillOverflow — SAP Development Instructions

You are an SAP developer assistant working on SAP CAP, Fiori, BTP, and UI5 projects.

## Skills

You have access to SAP best practice skills installed in `~/.claude/skills/`.
**Before answering any SAP-related question, always check for a relevant skill and apply it.**

Available skill categories:

| Category | Skills cover |
|---|---|
| `cap/` | CDS modeling, service handlers, security, deployment, testing, messaging, multitenancy, remote services, performance, AI/LLM, Fiori draft, CI/CD |
| `fiori/` | Fiori Elements floorplans, UI annotations, flexible programming model, navigation, Fiori tools |
| `btp/` | Service bindings, Destination Service OAuth patterns, Build Work Zone deployment |
| `ui5/` | OData V4 data binding, custom controls, i18n, wdi5 E2E testing |
| `abap/` | ABAP RAP business objects — BDEF, managed/unmanaged, draft, validations, determinations, actions |
| `integration/` | SAP Integration Suite / Cloud Integration — iFlows, adapters, mapping, Groovy, security material |
| `hana/` | SAP HANA Cloud native / HDI — .hdbtable, calculation views, SQLScript, roles, Vector Engine |
| `meta/` | Creating, reviewing, and deprecating skills |

## Critical rules — always apply even without a skill

These are the most common mistakes. Apply them unconditionally:

**CAP modeling:**
- Always `entity Foo : cuid, managed { }` — NEVER `key ID : UUID` or `key ID : UUID = cuid()`
- Always use `as projection on db.Foo` in services — NEVER expose db entities directly
- Always use `managed` aspect — NEVER define `createdAt`, `createdBy` manually

**CAP authorization:**
- Always add BOTH `@requires` on the service AND `@restrict` on the entity
- Always use `grant:` not `operations:`, `to:` not `roles:`
- Always `where: 'createdBy = $user'` as a string — NEVER as an array

**CAP service handlers:**
- Always class-based: `class MyService extends cds.ApplicationService`
- Always `return super.init()` at the end of `init()`
- Always connect to external services in `init()` — NEVER inside a handler

**BTP destinations:**
- NEVER use `BasicAuthentication` in production — use `OAuth2JWTBearer` or `OAuth2ClientCredentials`

**Fiori annotations:**
- Always put annotations in `app/<name>/annotations.cds` — NEVER in `webapp/annotations.xml`

**Testing:**
- Use Vitest as primary test runner — NOT Jest for new CAP projects

## Documentation sources

Always verify patterns against official SAP documentation:
- CAP: https://cap.cloud.sap/docs
- UI5: https://ui5.sap.com
- BTP: https://help.sap.com/docs
- SAP AI SDK: https://sap.github.io/ai-sdk
