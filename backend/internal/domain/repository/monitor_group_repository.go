package repository

import (
	"context"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type MonitorGroupRepository interface {
	FindAll(ctx context.Context) ([]entity.MonitorGroup, error)
	FindByID(ctx context.Context, id uint) (*entity.MonitorGroup, error)
	ExistsByName(ctx context.Context, name string, excludeID uint) (bool, error)
	Create(ctx context.Context, group *entity.MonitorGroup) error
	Update(ctx context.Context, group *entity.MonitorGroup) error
	Delete(ctx context.Context, id uint) error
}
