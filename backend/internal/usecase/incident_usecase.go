package usecase

import (
	"context"
	"strings"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
)

type IncidentUseCase struct {
	incidentRepo repository.IncidentRepository
}

func NewIncidentUseCase(incidentRepo repository.IncidentRepository) *IncidentUseCase {
	return &IncidentUseCase{incidentRepo: incidentRepo}
}

func (u *IncidentUseCase) List(ctx context.Context, status string, monitorID *uint, limit int) ([]entity.Incident, error) {
	normalizedStatus := strings.ToLower(strings.TrimSpace(status))
	if normalizedStatus != entity.IncidentOngoing && normalizedStatus != entity.IncidentResolved {
		normalizedStatus = ""
	}
	if limit <= 0 || limit > 500 {
		limit = 100
	}

	return u.incidentRepo.FindAll(ctx, repository.IncidentFilter{
		Status:    normalizedStatus,
		MonitorID: monitorID,
		Limit:     limit,
	})
}
