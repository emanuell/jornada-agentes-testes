package users

import "strings"

type User struct {
	ID    int64  `json:"id"`
	Name  string `json:"name"`
	Email string `json:"email"`
}

type UserInput struct {
	Name  string `json:"name"`
	Email string `json:"email"`
}

func normalizeInput(input UserInput) UserInput {
	return UserInput{
		Name:  strings.TrimSpace(input.Name),
		Email: strings.TrimSpace(strings.ToLower(input.Email)),
	}
}

func validateInput(input UserInput) error {
	if input.Name == "" {
		return ErrInvalidName
	}

	if input.Email == "" || !strings.Contains(input.Email, "@") {
		return ErrInvalidEmail
	}

	return nil
}
