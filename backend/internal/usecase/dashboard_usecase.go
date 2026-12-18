package usecase

import (
	"context"
	"math"
	"time"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
)

type DashboardUseCase struct {
	monitorRepo  repository.MonitorRepository
	checkRepo    repository.CheckResultRepository
	incidentRepo repository.IncidentRepository
}

func NewDashboardUseCase(
	monitorRepo repository.MonitorRepository,
	checkRepo repository.CheckResultRepository,
	incidentRepo repository.IncidentRepository,
) *DashboardUseCase {
	return &DashboardUseCase{
		monitorRepo:  monitorRepo,
		checkRepo:    checkRepo,
		incidentRepo: incidentRepo,
	}
}

func (u *DashboardUseCase) Summary(ctx context.Context) (*entity.DashboardSummary, error) {
	monitors, err := u.monitorRepo.FindAll(ctx)
	if err != nil {
		return nil, err
	}

	summary := &entity.DashboardSummary{
		TotalMonitors: len(monitors),
	}

	var latencySum, latencyCount int
	for _, m := range monitors {
		if !m.IsActive {
			summary.PausedCount++
			continue
		}
		switch m.CurrentStatus {
		case entity.StatusUp:
			summary.UpCount++
		case entity.StatusDown:
			summary.DownCount++
		default:
			summary.PendingCount++
		}

		if m.LastCheckedAt != nil && m.LastResponseTimeMs > 0 {
			latencySum += m.LastResponseTimeMs
			latencyCount++
		}
		warnDays := m.SSLWarningDays
		if warnDays <= 0 {
			warnDays = 14
		}
		if m.CheckSSL && m.SSLDaysLeft != nil && *m.SSLDaysLeft <= warnDays {
			summary.SSLExpiringSoonCount++
		}
	}

	if latencyCount > 0 {
		summary.AvgResponseTimeMs = latencySum / latencyCount
	}

	since := time.Now().UTC().Add(-24 * time.Hour)
	totalChecks, upChecks, err := u.checkRepo.CountSince(ctx, since)
	if err != nil {
		return nil, err
	}
	if totalChecks > 0 {
		pct := (float64(upChecks) / float64(totalChecks)) * 100.0
		summary.OverallUptime24h = math.Round(pct*100) / 100
	} else {
		summary.OverallUptime24h = 100.0
	}

	ongoing, err := u.incidentRepo.CountOngoing(ctx)
	if err != nil {
		return nil, err
	}
	summary.OngoingIncidentsCount = ongoing

	return summary, nil
}
