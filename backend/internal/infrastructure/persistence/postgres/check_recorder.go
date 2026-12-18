package postgres

import (
	"context"
	"errors"

	"gorm.io/gorm"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type CheckRecorder struct {
	db *gorm.DB
}

func NewCheckRecorder(db *gorm.DB) *CheckRecorder {
	return &CheckRecorder{db: db}
}

func (r *CheckRecorder) RecordCheckAndSyncIncident(
	ctx context.Context,
	monitorID uint,
	outcome entity.ProbeOutcome,
) (*entity.CheckResult, error) {
	row := CheckResultModel{
		MonitorID:      monitorID,
		Status:         outcome.Status,
		StatusCode:     outcome.StatusCode,
		ResponseTimeMs: outcome.ResponseTimeMs,
		KeywordMatched: outcome.KeywordMatched,
		SSLValid:       outcome.SSLValid,
		SSLDaysLeft:    outcome.SSLDaysLeft,
		ErrorMessage:   outcome.ErrorMessage,
		CheckedAt:      outcome.CheckedAt,
	}

	err := r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := tx.Create(&row).Error; err != nil {
			return err
		}

		updates := map[string]interface{}{
			"current_status":        outcome.Status,
			"last_checked_at":       outcome.CheckedAt,
			"last_response_time_ms": outcome.ResponseTimeMs,
			"last_status_code":      outcome.StatusCode,
			"last_error":            outcome.ErrorMessage,
		}
		if outcome.SSLExpiryAt != nil {
			updates["ssl_expiry_at"] = outcome.SSLExpiryAt
			updates["ssl_days_left"] = outcome.SSLDaysLeft
			updates["ssl_issuer"] = outcome.SSLIssuer
		}
		if err := tx.Model(&MonitorModel{}).Where("id = ?", monitorID).Updates(updates).Error; err != nil {
			return err
		}

		return syncIncidentTx(tx, monitorID, outcome)
	})
	if err != nil {
		return nil, err
	}

	res := row.toEntity()
	return &res, nil
}

func syncIncidentTx(tx *gorm.DB, monitorID uint, outcome entity.ProbeOutcome) error {
	var ongoing IncidentModel
	err := tx.Where("monitor_id = ? AND status = ?", monitorID, entity.IncidentOngoing).
		Order("started_at DESC").
		First(&ongoing).Error

	hasOngoing := err == nil
	if err != nil && !errors.Is(err, gorm.ErrRecordNotFound) {
		return err
	}

	if outcome.Status == entity.StatusDown {
		if !hasOngoing {
			cause := outcome.ErrorMessage
			if cause == "" {
				cause = "Website unreachable"
			}
			inc := IncidentModel{
				MonitorID: monitorID,
				Status:    entity.IncidentOngoing,
				Cause:     cause,
				StartedAt: outcome.CheckedAt,
			}
			return tx.Create(&inc).Error
		}
		duration := int64(outcome.CheckedAt.Sub(ongoing.StartedAt).Seconds())
		if duration < 0 {
			duration = 0
		}
		return tx.Model(&ongoing).Updates(map[string]interface{}{
			"duration_seconds": duration,
			"cause":            outcome.ErrorMessage,
		}).Error
	}

	if hasOngoing {
		resolvedAt := outcome.CheckedAt
		duration := int64(resolvedAt.Sub(ongoing.StartedAt).Seconds())
		if duration < 0 {
			duration = 0
		}
		return tx.Model(&ongoing).Updates(map[string]interface{}{
			"status":           entity.IncidentResolved,
			"resolved_at":      &resolvedAt,
			"duration_seconds": duration,
		}).Error
	}

	return nil
}
