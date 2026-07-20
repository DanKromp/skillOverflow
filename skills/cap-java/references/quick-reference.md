# CAP Java — Quick Reference

> Source: https://cap.cloud.sap/docs/java/event-handlers/

## Event handler annotations

| Annotation | When runs | Use for |
|------------|-----------|---------|
| `@Before` | Before default processing | Validation, input enrichment |
| `@On` | Replaces default processing | Full custom logic, remote delegation |
| `@After` | After default processing | Side effects, notifications |

## Handler method argument options

```java
// Option A: typed entity list (most common)
@Before(event = CqnService.EVENT_CREATE, entity = Orders_.CDS_NAME)
public void beforeCreate(List<Orders> orders) { }

// Option B: event-specific context
@Before(event = CqnService.EVENT_READ, entity = Orders_.CDS_NAME)
public void beforeRead(CdsReadEventContext context) { }

// Option C: CAP infers event from context type (no event= needed)
@Before
public void beforeCreate(CdsCreateEventContext context, List<Orders> orders) { }
```

## Key EventContext methods

| Method | Purpose |
|--------|---------|
| `context.getCqn()` | Get the CQN query |
| `context.setResult(result)` | Set the response data |
| `context.setCompleted()` | Stop further processing |
| `context.getUserInfo()` | Get authenticated user |
| `context.getParameterInfo()` | Get request parameters |

## CQL quick reference

```java
// Read
Select.from(Orders_.class).where(o -> o.status().eq("Open"))
// Insert
Insert.into(Orders_.class).entry(newOrder)
// Update
Update.entity(Orders_.class).data("status", "X").where(o -> o.id().eq(id))
// Delete
Delete.from(Orders_.class).where(o -> o.id().eq(id))
```

## Error statuses

```java
ErrorStatuses.BAD_REQUEST      // 400
ErrorStatuses.UNAUTHORIZED     // 401
ErrorStatuses.FORBIDDEN        // 403
ErrorStatuses.NOT_FOUND        // 404
ErrorStatuses.CONFLICT         // 409
ErrorStatuses.INTERNAL_ERROR   // 500
```
