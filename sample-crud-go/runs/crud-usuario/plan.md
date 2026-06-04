---
artifact: test-plan
agent: PLANEJADOR
input: spec_source, project_dir
project_dir: /Users/emanuellfaustino/dev/claudedeck/usuario-crud-go
spec_source: runs/crud-usuario/spec.md
test_language: go
test_framework: testing
test_runner: go test ./...
code_generation_rules: .agent/knowledge/code-generation/go-test.md
write_target: project_dir
test_output_dir: tests/generated
status: PLANEJADO
---

# Plano de Testes: CRUD de usuarios

## Contexto do Projeto

PROJECT_REF: README.md
PROJECT_REF: go.mod
PROJECT_REF: cmd/server/main.go
PROJECT_REF: internal/users/model.go
PROJECT_REF: internal/users/repository.go
PROJECT_REF: internal/users/server.go
PROJECT_REF: internal/users/server_test.go
PROJECT_REF: runs/crud-usuario/spec.md
LANGUAGE: go
TEST_FRAMEWORK: testing
TEST_RUNNER: go test ./...
CODE_GENERATION_RULES: .agent/knowledge/code-generation/go-test.md
WRITE_TARGET: project_dir
TEST_OUTPUT_DIR: tests/generated

## Leitura da Implementacao

A API HTTP e exposta pelo pacote `internal/users` via `users.NewServer`, com rotas `GET /health`, `GET /users`, `POST /users`, `GET /users/{id}`, `PUT /users/{id}` e `DELETE /users/{id}`. O armazenamento e feito por `users.NewMemoryRepository`, com normalizacao de email, validacao de nome e email, conflito para email duplicado e erros HTTP observaveis.

## Justificativa dos Tipos

Os casos principais sao do tipo API porque os criterios de aceite observam contrato HTTP, JSON, status code e rotas. O caso de seguridade cobre entradas invalidas e conflitos para provar que dados invalidos nao criam usuarios nem deixam estado inconsistente.

## Matriz de Rastreabilidade

| REQ | AC | Tipo | Test Case |
|---|---|---|---|
| REQ-001 | AC-001 | API | TC-API-001 |
| REQ-002 | AC-002 | API | TC-API-002 |
| REQ-003 | AC-003 | API | TC-API-003 |
| REQ-004 | AC-004 | API | TC-API-004 |
| REQ-005 | AC-005 | API | TC-API-005 |
| REQ-006 | AC-006 | API | TC-API-006 |
| REQ-007 | AC-007 | API | TC-API-007 |
| REQ-008 | AC-008 | SEGURIDADE | TC-SEGURIDADE-001 |

## Casos Planejados

### TC-API-001

Validar `GET /health` com status HTTP 200 e JSON `status: "ok"`.

### TC-API-002

Validar `POST /users` com `name` e `email` validos, status HTTP 201 e retorno do usuario com ID preenchido.

### TC-API-003

Validar rejeicao de email duplicado em caixa diferente, provando normalizacao para letras minusculas e status HTTP 409.

### TC-API-004

Validar `GET /users` apos criacao, garantindo que a lista contem o usuario cadastrado.

### TC-API-005

Validar `GET /users/{id}` para usuario existente, garantindo retorno dos dados criados.

### TC-API-006

Validar `PUT /users/{id}` para usuario existente, garantindo status HTTP 200, dados atualizados e mesmo ID.

### TC-API-007

Validar `DELETE /users/{id}` com status HTTP 204 e consulta posterior retornando status HTTP 404.

### TC-SEGURIDADE-001

Validar JSON invalido, nome vazio, email invalido, usuario inexistente e conflito de email, garantindo status HTTP 400, 404 ou 409 conforme o erro e sem criacao indevida.
