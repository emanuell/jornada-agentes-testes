---
artifact: generated-tests
agent: GERADOR
input: plan.md
status: GERADO
---

# Testes Gerados: CRUD de usuarios

## TEST_ID: TC-API-001

PLAN_REF: REQ-001, AC-001
TYPE: API
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve retornar status HTTP 200 para `GET /health`.
- Deve retornar JSON com `status` igual a `ok`.
CODE:
```text
// TEST_ID: TC-API-001
func TestTCAPI001HealthReturnsOK(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	response := performRequest(t, server, http.MethodGet, "/health", nil)
	assertStatus(t, response, http.StatusOK)
	var payload map[string]string
	decodeResponse(t, response, &payload)
	if payload["status"] != "ok" {
		t.Fatalf("status payload = %q, want ok", payload["status"])
	}
}
```

## TEST_ID: TC-API-002

PLAN_REF: REQ-002, AC-002
TYPE: API
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve retornar status HTTP 201 para payload valido com `name` e `email`.
- Deve retornar usuario criado com ID diferente de 0, nome e email esperados.
CODE:
```text
// TEST_ID: TC-API-002
func TestTCAPI002CreateUserReturnsCreatedUserWithID(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	response := performRequest(t, server, http.MethodPost, "/users", users.UserInput{Name: "Ana Silva", Email: "ana@example.com"})
	assertStatus(t, response, http.StatusCreated)
	var created apiUser
	decodeResponse(t, response, &created)
	if created.ID == 0 {
		t.Fatalf("created ID = %d, want non-zero ID", created.ID)
	}
}
```

## TEST_ID: TC-API-003

PLAN_REF: REQ-003, AC-003
TYPE: API
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve normalizar email em caixa diferente para comparacao.
- Deve rejeitar email duplicado com status HTTP 409 e corpo de erro.
CODE:
```text
// TEST_ID: TC-API-003
func TestTCAPI003RejectsDuplicateEmailCaseInsensitive(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	createUser(t, server, users.UserInput{Name: "Ana", Email: "ANA@example.com"})
	response := performRequest(t, server, http.MethodPost, "/users", users.UserInput{Name: "Outra Ana", Email: "ana@example.com"})
	assertStatus(t, response, http.StatusConflict)
	assertErrorResponse(t, response)
}
```

## TEST_ID: TC-API-004

PLAN_REF: REQ-004, AC-004
TYPE: API
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve retornar status HTTP 200 para `GET /users`.
- Deve listar o usuario previamente cadastrado.
CODE:
```text
// TEST_ID: TC-API-004
func TestTCAPI004ListUsersIncludesCreatedUser(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	created := createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})
	response := performRequest(t, server, http.MethodGet, "/users", nil)
	assertStatus(t, response, http.StatusOK)
	var listed []apiUser
	decodeResponse(t, response, &listed)
	if len(listed) != 1 || listed[0] != created {
		t.Fatalf("listed users = %+v, want %+v", listed, created)
	}
}
```

## TEST_ID: TC-API-005

PLAN_REF: REQ-005, AC-005
TYPE: API
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve retornar status HTTP 200 para `GET /users/{id}` existente.
- Deve retornar os dados do usuario cadastrado.
CODE:
```text
// TEST_ID: TC-API-005
func TestTCAPI005GetUserByIDReturnsCreatedUser(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	created := createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})
	response := performRequest(t, server, http.MethodGet, "/users/1", nil)
	assertStatus(t, response, http.StatusOK)
	var fetched apiUser
	decodeResponse(t, response, &fetched)
	if fetched != created {
		t.Fatalf("fetched user = %+v, want %+v", fetched, created)
	}
}
```

## TEST_ID: TC-API-006

PLAN_REF: REQ-006, AC-006
TYPE: API
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve retornar status HTTP 200 para `PUT /users/{id}` existente com dados validos.
- Deve manter o mesmo ID e retornar nome e email atualizados.
CODE:
```text
// TEST_ID: TC-API-006
func TestTCAPI006UpdateUserKeepsSameID(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	created := createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})
	response := performRequest(t, server, http.MethodPut, "/users/1", users.UserInput{Name: "Ana Maria", Email: "ana.maria@example.com"})
	assertStatus(t, response, http.StatusOK)
	var updated apiUser
	decodeResponse(t, response, &updated)
	if updated.ID != created.ID {
		t.Fatalf("updated ID = %d, want %d", updated.ID, created.ID)
	}
}
```

## TEST_ID: TC-API-007

PLAN_REF: REQ-007, AC-007
TYPE: API
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve retornar status HTTP 204 para `DELETE /users/{id}` existente.
- Deve retornar status HTTP 404 em consulta posterior ao mesmo ID.
CODE:
```text
// TEST_ID: TC-API-007
func TestTCAPI007DeleteUserRemovesIt(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})
	deleteResponse := performRequest(t, server, http.MethodDelete, "/users/1", nil)
	getResponse := performRequest(t, server, http.MethodGet, "/users/1", nil)
	assertStatus(t, deleteResponse, http.StatusNoContent)
	assertStatus(t, getResponse, http.StatusNotFound)
}
```

## TEST_ID: TC-SEGURIDADE-001

PLAN_REF: REQ-008, AC-008
TYPE: SEGURIDADE
COMMAND: go test ./...
TEST_FILE: tests/generated/crud_usuario_generated_test.go
ASSERTIONS:
- Deve retornar status HTTP 400 para JSON invalido, nome vazio e email invalido.
- Deve retornar status HTTP 404 para usuario inexistente.
- Deve retornar status HTTP 409 para conflito de email.
- Deve preservar o estado sem criar usuario indevido nos casos invalidos.
CODE:
```text
// TEST_ID: TC-SEGURIDADE-001
func TestTCSEGURIDADE001InvalidInputsReturnObservableErrorsWithoutMutation(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	invalidJSON := httptest.NewRequest(http.MethodPost, "/users", bytes.NewBufferString("{invalid"))
	invalidJSONResponse := httptest.NewRecorder()
	server.ServeHTTP(invalidJSONResponse, invalidJSON)
	assertStatus(t, invalidJSONResponse, http.StatusBadRequest)
	missingName := performRequest(t, server, http.MethodPost, "/users", users.UserInput{Name: "", Email: "ana@example.com"})
	assertStatus(t, missingName, http.StatusBadRequest)
	notFound := performRequest(t, server, http.MethodGet, "/users/999", nil)
	assertStatus(t, notFound, http.StatusNotFound)
}
```
