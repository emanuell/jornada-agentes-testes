---
artifact: generated-tests
agent: GERADOR
input: plan.md
status: GERADO
---

## TEST_ID: TC-API-001
PLAN_REF: REQ-001, AC-001
TYPE: API
COMMAND: npm test -- src/auth/login.generated.test.ts
TEST_FILE: src/auth/login.generated.test.ts
ASSERTIONS:
- Deve retornar sessao ativa.
CODE:
```text
assert active session
```
