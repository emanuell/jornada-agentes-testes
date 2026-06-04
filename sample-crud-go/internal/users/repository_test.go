package users

import (
	"errors"
	"testing"
)

func TestMemoryRepositoryCreateAndGetUser(t *testing.T) {
	repository := NewMemoryRepository()

	user, err := repository.Create(UserInput{Name: " Ana Silva ", Email: " ANA@EXAMPLE.COM "})
	if err != nil {
		t.Fatalf("Create() error = %v", err)
	}

	if user.ID != 1 {
		t.Fatalf("Create() ID = %d, want 1", user.ID)
	}
	if user.Name != "Ana Silva" {
		t.Fatalf("Create() Name = %q, want Ana Silva", user.Name)
	}
	if user.Email != "ana@example.com" {
		t.Fatalf("Create() Email = %q, want ana@example.com", user.Email)
	}

	found, err := repository.Get(user.ID)
	if err != nil {
		t.Fatalf("Get() error = %v", err)
	}
	if found != user {
		t.Fatalf("Get() = %+v, want %+v", found, user)
	}
}

func TestMemoryRepositoryRejectsDuplicateEmail(t *testing.T) {
	repository := NewMemoryRepository()

	if _, err := repository.Create(UserInput{Name: "Ana", Email: "ana@example.com"}); err != nil {
		t.Fatalf("Create() error = %v", err)
	}

	_, err := repository.Create(UserInput{Name: "Outra Ana", Email: "ANA@example.com"})
	if !errors.Is(err, ErrEmailAlreadyIn) {
		t.Fatalf("Create() error = %v, want %v", err, ErrEmailAlreadyIn)
	}
}

func TestMemoryRepositoryUpdateAndDeleteUser(t *testing.T) {
	repository := NewMemoryRepository()

	user, err := repository.Create(UserInput{Name: "Ana", Email: "ana@example.com"})
	if err != nil {
		t.Fatalf("Create() error = %v", err)
	}

	updated, err := repository.Update(user.ID, UserInput{Name: "Ana Maria", Email: "ana.maria@example.com"})
	if err != nil {
		t.Fatalf("Update() error = %v", err)
	}
	if updated.Name != "Ana Maria" || updated.Email != "ana.maria@example.com" {
		t.Fatalf("Update() = %+v, want updated name and email", updated)
	}

	if err := repository.Delete(user.ID); err != nil {
		t.Fatalf("Delete() error = %v", err)
	}

	_, err = repository.Get(user.ID)
	if !errors.Is(err, ErrUserNotFound) {
		t.Fatalf("Get() error = %v, want %v", err, ErrUserNotFound)
	}
}

func TestMemoryRepositoryValidatesInput(t *testing.T) {
	tests := []struct {
		name  string
		input UserInput
		want  error
	}{
		{name: "missing name", input: UserInput{Name: "", Email: "ana@example.com"}, want: ErrInvalidName},
		{name: "missing email", input: UserInput{Name: "Ana", Email: ""}, want: ErrInvalidEmail},
		{name: "invalid email", input: UserInput{Name: "Ana", Email: "ana.example.com"}, want: ErrInvalidEmail},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			repository := NewMemoryRepository()

			_, err := repository.Create(test.input)
			if !errors.Is(err, test.want) {
				t.Fatalf("Create() error = %v, want %v", err, test.want)
			}
		})
	}
}
