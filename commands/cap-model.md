---
name: cap-model
description: >
  Design a CDS data model from a business description or review an existing schema.cds.
  Produces complete, copy-pasteable CDS files following SAP CAP best practices.
  Usage: /cap-model [describe your business domain or paste existing schema]
---

Design or review a CDS data model using the `cds-modeler` agent.

## What this does

Given a business description or existing schema, produce:

1. `db/schema.cds` — complete entity definitions with `cuid`, `managed`, associations, compositions
2. `srv/<service>.cds` — service with projections (never raw db entities)

## Rules always applied

- `entity Foo : cuid, managed { }` — never manual UUID keys
- `Composition of many` for owned children
- `Association to` for references
- `Currency` from `@sap/cds/common` for monetary amounts
- Explicit String lengths everywhere
- Service uses `as projection on db.Foo`

## Output

Complete, copy-pasteable CDS files with a brief explanation of key modeling decisions.
