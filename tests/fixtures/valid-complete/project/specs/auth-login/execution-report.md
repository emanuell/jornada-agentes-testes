---
artifact: execution-report
agent: EXECUTOR
input: generated-tests.md
status: EXECUTADO
---

# Relatorio de Execucao

| Test Case | Status | Command | Evidence |
|---|---|---|---|
| TC-API-001 | PASS | npm test -- tests/api/login-success.test.ts | evidence/tc-api-001.log |
| TC-E2E-001 | PASS | npm test -- tests/e2e/login-success.spec.ts | evidence/tc-e2e-001.log |
| TC-SECURIDADE-001 | PASS | npm test -- tests/security/login-lockout.test.ts | evidence/tc-securidade-001.log |
