package repository

import (
	"context"
	"time"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type MonitorStatusUpdate struct {
	CurrentStatus      string
	LastCheckedAt      time.Time
	LastResponseTimeMs int
	LastStatusCode     int
	LastError          string
	SSLExpiryAt        *time.Time
	SSLDaysLeft        *int
	SSLIssuer          string
}

type MonitorRepository interface {
	FindAll(ctx context.Context) ([]entity.Monitor, error)
	FindActive(ctx context.Context) ([]entity.Monitor, error)
	FindByID(ctx context.Context, id uint) (*entity.Monitor, error)
	Create(ctx context.Context, monitor *entity.Monitor) error
	Update(ctx context.Context, monitor *entity.Monitor) error
	UpdateActive(ctx context.Context, id uint, isActive bool) error
	UpdateCheckState(ctx context.Context, id uint, state MonitorStatusUpdate) error
	DeleteCascade(ctx context.Context, id uint) error
}
