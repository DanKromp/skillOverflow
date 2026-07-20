# Security & Auth — Quick Reference

> Source: https://cap.cloud.sap/docs/guides/authorization

## @requires — service level

```cds
// Authenticated users only
service OrderService @(requires: 'authenticated-user') { ... }

// Multiple roles (any of these)
service AdminService @(requires: ['admin', 'support']) { ... }
```

## @restrict — entity level

```cds
entity Orders @(restrict: [
  { grant: 'READ',   to: 'authenticated-user' },
  { grant: 'CREATE', to: 'editor' },
  { grant: 'UPDATE', to: 'editor', where: 'createdBy = $user' },
  { grant: 'DELETE', to: 'admin' }
]) { ... }
```

## Key syntax rules

| Field | ✅ Correct | ❌ Wrong |
|-------|-----------|---------|
| Permission | `grant:` | `operations:` |
| Role | `to:` | `roles:` |
| Condition | `where: 'createdBy = $user'` (string) | `where: ['createdBy = $user']` (array) |

## xs-security.json — role template pattern

```json
{
  "scopes": [{ "name": "$XSAPPNAME.editor", "description": "Editor role" }],
  "role-templates": [{
    "name": "Editor",
    "description": "Can create and update",
    "scope-references": ["$XSAPPNAME.editor"]
  }],
  "role-collections": [{
    "name": "OrderEditor",
    "role-template-references": ["$XSAPPNAME.Editor"]
  }]
}
```

## Testing auth

```js
// Test as specific user
const { GET, DELETE } = cds.test('.').as('alice')  // alice has 'admin' role
```
