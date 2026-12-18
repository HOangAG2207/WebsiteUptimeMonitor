package usecase

import (
	"context"
	"fmt"
	"strings"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
)

type MonitorGroupUseCase struct {
	groupRepo repository.MonitorGroupRepository
}

func NewMonitorGroupUseCase(groupRepo repository.MonitorGroupRepository) *MonitorGroupUseCase {
	return &MonitorGroupUseCase{groupRepo: groupRepo}
}

type MonitorGroupInput struct {
	Name      string
	SortOrder int
}

func normalizeGroupInput(in *MonitorGroupInput) error {
	in.Name = strings.TrimSpace(in.Name)
	if in.Name == "" || len(in.Name) > 80 {
		return fmt.Errorf("%w: group name is required (max 80 chars)", domain.ErrInvalidInput)
	}
	return nil
}

func (u *MonitorGroupUseCase) List(ctx context.Context) ([]entity.MonitorGroup, error) {
	return u.groupRepo.FindAll(ctx)
}

func (u *MonitorGroupUseCase) Create(ctx context.Context, input MonitorGroupInput) (*entity.MonitorGroup, error) {
	if err := normalizeGroupInput(&input); err != nil {
		return nil, err
	}

	exists, err := u.groupRepo.ExistsByName(ctx, input.Name, 0)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, fmt.Errorf("%w: group name already exists", domain.ErrConflict)
	}

	group := &entity.MonitorGroup{
		Name:      input.Name,
		SortOrder: input.SortOrder,
	}
	if err := u.groupRepo.Create(ctx, group); err != nil {
		return nil, err
	}
	return group, nil
}

func (u *MonitorGroupUseCase) Update(ctx context.Context, id uint, input MonitorGroupInput) (*entity.MonitorGroup, error) {
	group, err := u.groupRepo.FindByID(ctx, id)
	if err != nil {
		return nil, err
	}
	if err := normalizeGroupInput(&input); err != nil {
		return nil, err
	}

	exists, err := u.groupRepo.ExistsByName(ctx, input.Name, id)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, fmt.Errorf("%w: group name already exists", domain.ErrConflict)
	}

	group.Name = input.Name
	group.SortOrder = input.SortOrder

	if err := u.groupRepo.Update(ctx, group); err != nil {
		return nil, err
	}
	return group, nil
}

func (u *MonitorGroupUseCase) Delete(ctx context.Context, id uint) error {
	return u.groupRepo.Delete(ctx, id)
}
