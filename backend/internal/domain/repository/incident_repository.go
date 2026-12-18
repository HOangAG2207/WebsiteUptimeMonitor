package repository

import (
	"context"

	"uptime-monitor-backend/internal/domain/entity"
)

type IncidentFilter struct {
	Status    string
	MonitorID *uint
	Limit     int
}

type IncidentRepository interface {
	FindAll(ctx context.Context, filter IncidentFilter) ([]entity.Incident, error)
	FindOngoingByMonitor(ctx context.Context, monitorID uint) (*entity.Incident, error)
	CountOngoing(ctx context.Context) (int64, error)
	Create(ctx context.Context, incident *entity.Incident) error
	Update(ctx context.Context, incident *entity.Incident) error
}

type HealthChecker interface {
	Ping(ctx context.Context) error
}
