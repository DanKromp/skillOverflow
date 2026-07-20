# CDS Modeling — Quick Reference

> Source: https://cap.cloud.sap/docs/cds/cdl | https://cap.cloud.sap/docs/cds/common

## Aspects from @sap/cds/common

| Aspect | What it adds | When to use |
|--------|-------------|-------------|
| `cuid` | `key ID : UUID` auto-generated | Always — primary key |
| `managed` | `createdAt/By`, `modifiedAt/By` | Always — audit trail |
| `temporal` | `validFrom`, `validTo` | Time-variant data only |
| `localized` | `_texts` table + i18n | Translatable content |

## Type quick reference

| CDS type | SQL | Notes |
|----------|-----|-------|
| `String(111)` | NVARCHAR(111) | Always specify length |
| `Integer` | INTEGER | Whole numbers |
| `Decimal(9,2)` | DECIMAL(9,2) | Money: use Currency association |
| `Boolean` | BOOLEAN | True/false |
| `Date` | DATE | Calendar date |
| `Timestamp` | TIMESTAMP | Date + time |
| `UUID` | NVARCHAR(36) | Only for non-key fields |
| `LargeBinary` | BLOB | Files/attachments |

## Association vs Composition

```cds
// Association — independent lifecycle
author : Association to Authors;

// Composition — child owned by parent (cascades)
items  : Composition of many OrderItems on items.order = $self;
```

## Reuse types from @sap/cds/common

```cds
// Currency + Amount pattern (always use together)
amount   : Decimal(9,2);
currency : Currency;  // Association to sap.common.Currencies

// Country, Language codes
country  : Country;   // Association to sap.common.Countries
language : Language;  // Association to sap.common.Languages
```

## Service projection patterns

```cds
// ✅ Always project — never expose db entities directly
service OrderService {
  entity Orders    as projection on db.Orders;
  entity Customers as projection on db.Customers excluding { internalScore };
}
```
