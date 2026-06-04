---
artifact: generated-tests
agent: GERADOR
input: plan.md
status: GERADO
---

## TEST_ID: TC-API-001
PLAN_REF: REQ-001, AC-001
TYPE: API
COMMAND: npm test -- tests/api/login-success.test.ts
TEST_FILE: tests/generated/tc-api-001.test.ts
ASSERTIONS:
- Deve autenticar credenciais validas.
CODE:
```text
assert successful login
```
