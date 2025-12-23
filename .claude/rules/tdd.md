---
paths:
  - src/*
  - lib/*
  - skills/tdd-implementer/*
---
# TDD Rules

## Test-First Development

1. Write failing test
2. Write minimal code to pass
3. Refactor
4. Repeat

## Test Structure

```
tests/
├── unit/           # L0-L2 tests
├── integration/    # L3-L4 tests
└── e2e/           # Full workflow tests
```

## Naming Convention

```
[component].[method].test.[ext]
user-service.create.test.ts
```

## Coverage Requirements

| Type | Minimum |
|------|---------|
| Unit | 80% |
| Integration | 70% |
| E2E | Critical paths |

## Mock Policy

- Unit tests: Mock external dependencies
- Integration tests: Real services, mock externals
- E2E tests: NO MOCKS (real everything)

The anti-mock-enforcer hook validates this.

## Test Patterns

```typescript
describe('UserService', () => {
  describe('create', () => {
    it('should create user with valid data', async () => {
      // Arrange
      const userData = { name: 'Test', email: 'test@example.com' };

      // Act
      const result = await userService.create(userData);

      // Assert
      expect(result.id).toBeDefined();
      expect(result.name).toBe('Test');
    });

    it('should reject invalid email', async () => {
      // Test error cases
    });
  });
});
```

## Phase 7 Completion

Requires:
- All tests passing
- Coverage thresholds met
- No skipped tests
- No console.log in production code
