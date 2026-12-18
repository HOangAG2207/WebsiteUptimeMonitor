package usecase

import (
	"context"
	"fmt"
	"strings"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/service"
)

type AuthUseCase struct {
	userRepo repository.UserRepository
	hasher   service.PasswordHasher
	tokens   service.TokenService
}

func NewAuthUseCase(
	userRepo repository.UserRepository,
	hasher service.PasswordHasher,
	tokens service.TokenService,
) *AuthUseCase {
	return &AuthUseCase{
		userRepo: userRepo,
		hasher:   hasher,
		tokens:   tokens,
	}
}

func (u *AuthUseCase) Login(ctx context.Context, identifier, password string) (string, *entity.User, error) {
	id := strings.TrimSpace(identifier)
	if id == "" || password == "" {
		return "", nil, fmt.Errorf("%w: identifier and password are required", domain.ErrInvalidInput)
	}

	user, err := u.userRepo.FindByIdentifier(ctx, id)
	if err != nil {
		return "", nil, domain.ErrInvalidCredentials
	}

	if !u.hasher.Verify(user.PasswordHash, password) {
		return "", nil, domain.ErrInvalidCredentials
	}

	token, err := u.tokens.Generate(user.ID, user.Username, user.Role)
	if err != nil {
		return "", nil, err
	}

	return token, user, nil
}

func (u *AuthUseCase) GetProfile(ctx context.Context, userID uint) (*entity.User, error) {
	return u.userRepo.FindByID(ctx, userID)
}

func (u *AuthUseCase) ChangePassword(ctx context.Context, userID uint, currentPassword, newPassword string) error {
	if len(newPassword) < 6 {
		return fmt.Errorf("%w: new password must be at least 6 characters", domain.ErrInvalidInput)
	}

	user, err := u.userRepo.FindByID(ctx, userID)
	if err != nil {
		return err
	}

	if !u.hasher.Verify(user.PasswordHash, currentPassword) {
		return domain.ErrInvalidCredentials
	}

	hash, err := u.hasher.Hash(newPassword)
	if err != nil {
		return err
	}

	return u.userRepo.UpdatePassword(ctx, userID, hash)
}

func (u *AuthUseCase) ListUsers(ctx context.Context) ([]entity.User, error) {
	return u.userRepo.FindAll(ctx)
}

type CreateUserInput struct {
	Username string
	Email    string
	Password string
	Role     string
}

func (u *AuthUseCase) CreateUser(ctx context.Context, input CreateUserInput) (*entity.User, error) {
	username := strings.TrimSpace(input.Username)
	email := strings.ToLower(strings.TrimSpace(input.Email))
	if len(username) < 3 || len(username) > 64 || email == "" || len(input.Password) < 6 {
		return nil, fmt.Errorf("%w: invalid username, email, or password", domain.ErrInvalidInput)
	}

	role := strings.ToLower(strings.TrimSpace(input.Role))
	if role != entity.RoleAdmin {
		role = entity.RoleMember
	}

	hash, err := u.hasher.Hash(input.Password)
	if err != nil {
		return nil, err
	}

	user := &entity.User{
		Username:     username,
		Email:        email,
		PasswordHash: hash,
		Role:         role,
	}

	if err := u.userRepo.Create(ctx, user); err != nil {
		return nil, err
	}
	return user, nil
}

func (u *AuthUseCase) DeleteUser(ctx context.Context, actorID, targetID uint) error {
	if actorID == targetID {
		return fmt.Errorf("%w: cannot delete your own account", domain.ErrInvalidInput)
	}
	return u.userRepo.Delete(ctx, targetID)
}
