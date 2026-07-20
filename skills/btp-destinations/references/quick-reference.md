# BTP Destinations — Quick Reference

> Source: https://help.sap.com/docs/btp/btp-admin-guide/destination-authentication-methods

## Auth type decision table

| Scenario | Auth type | Notes |
|----------|-----------|-------|
| System-to-system, no user | `OAuth2ClientCredentials` | Most common for APIs |
| User propagation, same subaccount | `OAuth2JWTBearer` | ✅ Preferred |
| User propagation, cross-subaccount | `OAuth2SAMLBearerAssertion` | When JWTBearer not available |
| On-premise + user | `PrincipalPropagation` | Requires Cloud Connector |
| Dev/test only | `BasicAuthentication` | ❌ Never production |
| Public API | `NoAuthentication` | Only truly public endpoints |

## Destination properties template

```
Name:            MY_DESTINATION
Type:            HTTP
URL:             https://api.example.com
ProxyType:       Internet
Authentication:  OAuth2ClientCredentials
clientId:        <client-id>
clientSecret:    <client-secret>
tokenServiceURL: https://auth.example.com/oauth/token
```

## CAP package.json — environment profiles

```json
{
  "cds": {
    "requires": {
      "MyService": {
        "[development]": {
          "kind": "rest",
          "credentials": { "url": "https://sandbox.example.com" }
        },
        "[production]": {
          "kind": "rest",
          "credentials": { "destination": "MY_DESTINATION" }
        }
      }
    }
  }
}
```

## On-premise — required services in mta.yaml

```yaml
requires:
  - name: my-app-destination   # ← both needed for on-premise
  - name: my-app-connectivity  # ← mandatory for Cloud Connector
```
