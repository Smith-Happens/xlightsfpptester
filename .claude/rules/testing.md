---
paths:
  - tests/*
  - "*.test.*"
  - "*.spec.*"
  - skills/*-validator/*
---
# Testing Rules

## Test Phases

| Phase | Type | Validator |
|-------|------|-----------|
| 7 | Unit/Integration | test-quality-validator |
| 9 | Integration | integration-validator |
| 10 | E2E | e2e-validator |

## Integration Testing (Phase 9)

Tests real service interactions:

```typescript
describe('API Integration', () => {
  it('should authenticate and fetch user', async () => {
    const token = await authService.login(credentials);
    const user = await userService.get(userId, token);
    expect(user).toBeDefined();
  });
});
```

## E2E Testing (Phase 10)

Full user workflows with real infrastructure:

```typescript
describe('User Registration Flow', () => {
  it('should complete full registration', async () => {
    await page.goto('/register');
    await page.fill('[name="email"]', 'test@example.com');
    await page.fill('[name="password"]', 'SecurePass123');
    await page.click('button[type="submit"]');
    await expect(page).toHaveURL('/dashboard');
  });
});
```

## Validation Checklist

- [ ] No mocks in E2E tests
- [ ] No skipped tests
- [ ] No .only() in commits
- [ ] Error paths tested
- [ ] Edge cases covered
- [ ] Performance assertions where needed

## Test Data

- Use factories, not fixtures
- Clean up after tests
- Isolate test state

## Flaky Test Policy

Flaky tests must be:
1. Quarantined immediately
2. Fixed within 24 hours
3. Or removed if not critical
