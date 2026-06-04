package users

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestServerHealth(t *testing.T) {
	server := NewServer(NewMemoryRepository())

	request := httptest.NewRequest(http.MethodGet, "/health", nil)
	response := httptest.NewRecorder()

	server.ServeHTTP(response, request)

	if response.Code != http.StatusOK {
		t.Fatalf("status = %d, want %d", response.Code, http.StatusOK)
	}
}

func TestServerUserCRUD(t *testing.T) {
	server := NewServer(NewMemoryRepository())

	created := requestJSON(t, server, http.MethodPost, "/users", UserInput{
		Name:  "Ana Silva",
		Email: "ana@example.com",
	}, http.StatusCreated)

	var user User
	decodeJSON(t, created.Body.Bytes(), &user)
	if user.ID != 1 {
		t.Fatalf("created ID = %d, want 1", user.ID)
	}

	found := requestJSON(t, server, http.MethodGet, "/users/1", nil, http.StatusOK)
	var fetched User
	decodeJSON(t, found.Body.Bytes(), &fetched)
	if fetched.Email != "ana@example.com" {
		t.Fatalf("fetched Email = %q, want ana@example.com", fetched.Email)
	}

	updatedResponse := requestJSON(t, server, http.MethodPut, "/users/1", UserInput{
		Name:  "Ana Maria",
		Email: "ana.maria@example.com",
	}, http.StatusOK)
	var updated User
	decodeJSON(t, updatedResponse.Body.Bytes(), &updated)
	if updated.Name != "Ana Maria" {
		t.Fatalf("updated Name = %q, want Ana Maria", updated.Name)
	}

	listResponse := requestJSON(t, server, http.MethodGet, "/users", nil, http.StatusOK)
	var users []User
	decodeJSON(t, listResponse.Body.Bytes(), &users)
	if len(users) != 1 {
		t.Fatalf("users length = %d, want 1", len(users))
	}

	requestJSON(t, server, http.MethodDelete, "/users/1", nil, http.StatusNoContent)
	requestJSON(t, server, http.MethodGet, "/users/1", nil, http.StatusNotFound)
}

func TestServerReturnsValidationErrors(t *testing.T) {
	server := NewServer(NewMemoryRepository())

	requestJSON(t, server, http.MethodPost, "/users", UserInput{
		Name:  "",
		Email: "ana@example.com",
	}, http.StatusBadRequest)

	requestJSON(t, server, http.MethodPost, "/users", UserInput{
		Name:  "Ana",
		Email: "ana.example.com",
	}, http.StatusBadRequest)
}

func TestServerReturnsConflictForDuplicateEmail(t *testing.T) {
	server := NewServer(NewMemoryRepository())

	requestJSON(t, server, http.MethodPost, "/users", UserInput{
		Name:  "Ana",
		Email: "ana@example.com",
	}, http.StatusCreated)

	requestJSON(t, server, http.MethodPost, "/users", UserInput{
		Name:  "Outra Ana",
		Email: "ANA@example.com",
	}, http.StatusConflict)
}

func requestJSON(t *testing.T, server http.Handler, method string, path string, payload any, wantStatus int) *httptest.ResponseRecorder {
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

	if response.Code != wantStatus {
		t.Fatalf("%s %s status = %d, want %d; body = %s", method, path, response.Code, wantStatus, response.Body.String())
	}

	return response
}

func decodeJSON(t *testing.T, payload []byte, target any) {
	t.Helper()

	if err := json.Unmarshal(payload, target); err != nil {
		t.Fatalf("Unmarshal() error = %v; payload = %s", err, payload)
	}
}
