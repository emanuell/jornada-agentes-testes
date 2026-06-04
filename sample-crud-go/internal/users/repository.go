package users

import (
	"errors"
	"sync"
)

var (
	ErrInvalidName    = errors.New("name is required")
	ErrInvalidEmail   = errors.New("email is required and must contain @")
	ErrEmailAlreadyIn = errors.New("email already exists")
	ErrUserNotFound   = errors.New("user not found")
)

type Repository interface {
	Create(input UserInput) (User, error)
	List() []User
	Get(id int64) (User, error)
	Update(id int64, input UserInput) (User, error)
	Delete(id int64) error
}

type MemoryRepository struct {
	mu     sync.RWMutex
	nextID int64
	users  map[int64]User
}

func NewMemoryRepository() *MemoryRepository {
	return &MemoryRepository{
		nextID: 1,
		users:  make(map[int64]User),
	}
}

func (r *MemoryRepository) Create(input UserInput) (User, error) {
	input = normalizeInput(input)
	if err := validateInput(input); err != nil {
		return User{}, err
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if r.emailExists(input.Email, 0) {
		return User{}, ErrEmailAlreadyIn
	}

	user := User{
		ID:    r.nextID,
		Name:  input.Name,
		Email: input.Email,
	}

	r.users[user.ID] = user
	r.nextID++

	return user, nil
}

func (r *MemoryRepository) List() []User {
	r.mu.RLock()
	defer r.mu.RUnlock()

	result := make([]User, 0, len(r.users))
	for id := int64(1); id < r.nextID; id++ {
		if user, ok := r.users[id]; ok {
			result = append(result, user)
		}
	}

	return result
}

func (r *MemoryRepository) Get(id int64) (User, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	user, ok := r.users[id]
	if !ok {
		return User{}, ErrUserNotFound
	}

	return user, nil
}

func (r *MemoryRepository) Update(id int64, input UserInput) (User, error) {
	input = normalizeInput(input)
	if err := validateInput(input); err != nil {
		return User{}, err
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, ok := r.users[id]; !ok {
		return User{}, ErrUserNotFound
	}

	if r.emailExists(input.Email, id) {
		return User{}, ErrEmailAlreadyIn
	}

	user := User{
		ID:    id,
		Name:  input.Name,
		Email: input.Email,
	}
	r.users[id] = user

	return user, nil
}

func (r *MemoryRepository) Delete(id int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	if _, ok := r.users[id]; !ok {
		return ErrUserNotFound
	}

	delete(r.users, id)
	return nil
}

func (r *MemoryRepository) emailExists(email string, ignoreID int64) bool {
	for id, user := range r.users {
		if id != ignoreID && user.Email == email {
			return true
		}
	}
	return false
}
