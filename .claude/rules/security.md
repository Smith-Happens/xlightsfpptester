---
paths:
  - "*auth*"
  - "*secret*"
  - "*credential*"
  - "*password*"
  - "*token*"
  - "*key*"
  - src/auth/*
  - src/security/*
---
# Security Rules

## Never Commit

- `.env` files
- API keys
- Passwords
- Private keys
- Credentials
- Tokens

## Input Validation

All external input MUST be validated:

```typescript
// GOOD
const userId = validateUUID(req.params.id);

// BAD
const userId = req.params.id; // Unvalidated!
```

## SQL Injection Prevention

Always use parameterized queries:

```typescript
// GOOD
db.query('SELECT * FROM users WHERE id = ?', [userId]);

// BAD
db.query(`SELECT * FROM users WHERE id = ${userId}`);
```

## Authentication

- Use secure session management
- Implement rate limiting
- Hash passwords with bcrypt/argon2
- Use HTTPS everywhere

## Authorization

- Check permissions on every request
- Use least-privilege principle
- Validate ownership before mutations

## Sensitive Data

- Never log sensitive data
- Encrypt at rest
- Use secure comparison for tokens
- Clear sensitive vars after use

## Security Headers

```typescript
app.use(helmet());
// Sets X-Frame-Options, X-XSS-Protection, etc.
```

## Dependency Security

- Pin exact versions
- Audit regularly: `npm audit`
- Update promptly for CVEs

## OWASP Top 10

Protect against:
1. Injection
2. Broken Authentication
3. Sensitive Data Exposure
4. XXE
5. Broken Access Control
6. Security Misconfiguration
7. XSS
8. Insecure Deserialization
9. Using Components with Known Vulnerabilities
10. Insufficient Logging
