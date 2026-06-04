package generated

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"usuario-crud-go/internal/users"
)

type apiUser struct {
	ID    int64  `json:"id"`
	Name  string `json:"name"`
	Email string `json:"email"`
}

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

// TEST_ID: TC-API-002
func TestTCAPI002CreateUserReturnsCreatedUserWithID(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())

	response := performRequest(t, server, http.MethodPost, "/users", users.UserInput{
		Name:  "Ana Silva",
		Email: "ana@example.com",
	})

	assertStatus(t, response, http.StatusCreated)
	var created apiUser
	decodeResponse(t, response, &created)
	if created.ID == 0 {
		t.Fatalf("created ID = %d, want non-zero ID", created.ID)
	}
	if created.Name != "Ana Silva" || created.Email != "ana@example.com" {
		t.Fatalf("created user = %+v, want Ana Silva ana@example.com", created)
	}
}

// TEST_ID: TC-API-003
func TestTCAPI003RejectsDuplicateEmailCaseInsensitive(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	createUser(t, server, users.UserInput{Name: "Ana", Email: "ANA@example.com"})

	response := performRequest(t, server, http.MethodPost, "/users", users.UserInput{
		Name:  "Outra Ana",
		Email: "ana@example.com",
	})

	assertStatus(t, response, http.StatusConflict)
	assertErrorResponse(t, response)
}

// TEST_ID: TC-API-004
func TestTCAPI004ListUsersIncludesCreatedUser(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	created := createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})

	response := performRequest(t, server, http.MethodGet, "/users", nil)

	assertStatus(t, response, http.StatusOK)
	var listed []apiUser
	decodeResponse(t, response, &listed)
	if len(listed) != 1 {
		t.Fatalf("listed users length = %d, want 1", len(listed))
	}
	if listed[0] != created {
		t.Fatalf("listed user = %+v, want %+v", listed[0], created)
	}
}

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

// TEST_ID: TC-API-006
func TestTCAPI006UpdateUserKeepsSameID(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	created := createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})

	response := performRequest(t, server, http.MethodPut, "/users/1", users.UserInput{
		Name:  "Ana Maria",
		Email: "ana.maria@example.com",
	})

	assertStatus(t, response, http.StatusOK)
	var updated apiUser
	decodeResponse(t, response, &updated)
	if updated.ID != created.ID {
		t.Fatalf("updated ID = %d, want %d", updated.ID, created.ID)
	}
	if updated.Name != "Ana Maria" || updated.Email != "ana.maria@example.com" {
		t.Fatalf("updated user = %+v, want Ana Maria ana.maria@example.com", updated)
	}
}

// TEST_ID: TC-API-007
func TestTCAPI007DeleteUserRemovesIt(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())
	createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})

	deleteResponse := performRequest(t, server, http.MethodDelete, "/users/1", nil)
	getResponse := performRequest(t, server, http.MethodGet, "/users/1", nil)

	assertStatus(t, deleteResponse, http.StatusNoContent)
	assertStatus(t, getResponse, http.StatusNotFound)
	assertErrorResponse(t, getResponse)
}

// TEST_ID: TC-SEGURIDADE-001
func TestTCSEGURIDADE001InvalidInputsReturnObservableErrorsWithoutMutation(t *testing.T) {
	server := users.NewServer(users.NewMemoryRepository())

	invalidJSON := httptest.NewRequest(http.MethodPost, "/users", bytes.NewBufferString("{invalid"))
	invalidJSON.Header.Set("Content-Type", "application/json")
	invalidJSONResponse := httptest.NewRecorder()
	server.ServeHTTP(invalidJSONResponse, invalidJSON)
	assertStatus(t, invalidJSONResponse, http.StatusBadRequest)
	assertErrorResponse(t, invalidJSONResponse)

	missingName := performRequest(t, server, http.MethodPost, "/users", users.UserInput{
		Name:  "",
		Email: "ana@example.com",
	})
	assertStatus(t, missingName, http.StatusBadRequest)
	assertErrorResponse(t, missingName)

	invalidEmail := performRequest(t, server, http.MethodPost, "/users", users.UserInput{
		Name:  "Ana",
		Email: "ana.example.com",
	})
	assertStatus(t, invalidEmail, http.StatusBadRequest)
	assertErrorResponse(t, invalidEmail)

	notFound := performRequest(t, server, http.MethodGet, "/users/999", nil)
	assertStatus(t, notFound, http.StatusNotFound)
	assertErrorResponse(t, notFound)

	created := createUser(t, server, users.UserInput{Name: "Ana", Email: "ana@example.com"})
	conflict := performRequest(t, server, http.MethodPut, "/users/1", users.UserInput{
		Name:  "Ana",
		Email: "ANA@example.com",
	})
	assertStatus(t, conflict, http.StatusOK)

	duplicate := performRequest(t, server, http.MethodPost, "/users", users.UserInput{
		Name:  "Outra Ana",
		Email: "ANA@example.com",
	})
	assertStatus(t, duplicate, http.StatusConflict)
	assertErrorResponse(t, duplicate)

	listResponse := performRequest(t, server, http.MethodGet, "/users", nil)
	assertStatus(t, listResponse, http.StatusOK)
	var listed []apiUser
	decodeResponse(t, listResponse, &listed)
	if len(listed) != 1 || listed[0].ID != created.ID {
		t.Fatalf("listed users after invalid requests = %+v, want only created user ID %d", listed, created.ID)
	}
}

func createUser(t *testing.T, server http.Handler, input users.UserInput) apiUser {
	t.Helper()

	response := performRequest(t, server, http.MethodPost, "/users", input)
	assertStatus(t, response, http.StatusCreated)
	var created apiUser
	decodeResponse(t, response, &created)
	return created
}

func performRequest(t *testing.T, server http.Handler, method string, path string, payload any) *httptest.ResponseRecorder {
	t.Helper()

	var body bytes.Buffer
	if payload != nil {
		if err := json.NewEncoder(&body).Encode(payload); err != nil {
			t.Fatalf("Encode() error = %v", err)
		}
	}

	request := httptest.NewRequest(method, path, &body)
	request.Header.Set("Content-Type", "application/json")
	response := httptest.NewRecorder()
	server.ServeHTTP(response, request)
	return response
}

func assertStatus(t *testing.T, response *httptest.ResponseRecorder, want int) {
	t.Helper()

	if response.Code != want {
		t.Fatalf("status = %d, want %d; body = %s", response.Code, want, response.Body.String())
	}
}

func decodeResponse(t *testing.T, response *httptest.ResponseRecorder, target any) {
	t.Helper()

	if err := json.Unmarshal(response.Body.Bytes(), target); err != nil {
		t.Fatalf("Unmarshal() error = %v; body = %s", err, response.Body.String())
	}
}

func assertErrorResponse(t *testing.T, response *httptest.ResponseRecorder) {
	t.Helper()

	var payload map[string]string
	decodeResponse(t, response, &payload)
	if payload["error"] == "" {
		t.Fatalf("error payload = %v, want non-empty error", payload)
	}
}
