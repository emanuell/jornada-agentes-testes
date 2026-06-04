---
artifact: generated-tests
agent: GERADOR
input: plan.md
status: GERADO
---

# Codigo Gerado

## TEST_ID: TC-API-001
PLAN_REF: REQ-001, AC-001
TYPE: API
COMMAND: npm test -- tests/api/login-success.test.ts
TEST_FILE: tests/generated/tc-api-001.test.ts
ASSERTIONS:
- Deve retornar status autenticado para credenciais validas.
CODE:
```text
request login with valid credentials and assert authenticated status
```

## TEST_ID: TC-E2E-001
PLAN_REF: REQ-001, AC-001
TYPE: E2E
COMMAND: npm test -- tests/e2e/login-success.spec.ts
TEST_FILE: tests/generated/tc-e2e-001.test.ts
ASSERTIONS:
- Deve autenticar pela interface com email e senha validos.
CODE:
```text
navigate to login, fill valid credentials and assert session state
```

## TEST_ID: TC-SECURIDADE-001
PLAN_REF: REQ-002, AC-002
TYPE: SECURIDADE
COMMAND: npm test -- tests/security/login-lockout.test.ts
TEST_FILE: tests/generated/tc-securidade-001.test.ts
ASSERTIONS:
- Deve negar a sexta tentativa apos cinco senhas invalidas.
CODE:
```text
submit five invalid passwords and assert lockout on sixth attempt
```
