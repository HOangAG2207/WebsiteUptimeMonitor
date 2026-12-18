package postgres

import (
	"context"
	"time"

	"gorm.io/gorm"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type CheckResultRepository struct {
	db *gorm.DB
}

func NewCheckResultRepository(db *gorm.DB) *CheckResultRepository {
	return &CheckResultRepository{db: db}
}

func (r *CheckResultRepository) Create(ctx context.Context, result *entity.CheckResult) error {
	m := CheckResultModel{
		MonitorID:      result.MonitorID,
		Status:         result.Status,
		StatusCode:     result.StatusCode,
		ResponseTimeMs: result.ResponseTimeMs,
		KeywordMatched: result.KeywordMatched,
		SSLValid:       result.SSLValid,
		SSLDaysLeft:    result.SSLDaysLeft,
		ErrorMessage:   result.ErrorMessage,
		CheckedAt:      result.CheckedAt,
	}
	if err := r.db.WithContext(ctx).Create(&m).Error; err != nil {
		return err
	}
	*result = m.toEntity()
	return nil
}

func (r *CheckResultRepository) FindRecentByMonitor(ctx context.Context, monitorID uint, limit int) ([]entity.CheckResult, error) {
	var rows []CheckResultModel
	err := r.db.WithContext(ctx).
		Where("monitor_id = ?", monitorID).
		Order("checked_at DESC").
		Limit(limit).
		Find(&rows).Error
	if err != nil {
		return nil, err
	}
	out := make([]entity.CheckResult, len(rows))
	for i := range rows {
		out[i] = rows[i].toEntity()
	}
	return out, nil
}

func (r *CheckResultRepository) FindByMonitorSince(ctx context.Context, monitorID uint, since time.Time) ([]entity.CheckResult, error) {
	var rows []CheckResultModel
	err := r.db.WithContext(ctx).
		Where("monitor_id = ? AND checked_at >= ?", monitorID, since).
		Order("checked_at ASC").
		Find(&rows).Error
	if err != nil {
		return nil, err
	}
	out := make([]entity.CheckResult, len(rows))
	for i := range rows {
		out[i] = rows[i].toEntity()
	}
	return out, nil
}

func (r *CheckResultRepository) CountSince(ctx context.Context, since time.Time) (int64, int64, error) {
	var total, up int64
	if err := r.db.WithContext(ctx).Model(&CheckResultModel{}).Where("checked_at >= ?", since).Count(&total).Error; err != nil {
		return 0, 0, err
	}
	if err := r.db.WithContext(ctx).Model(&CheckResultModel{}).Where("checked_at >= ? AND status = ?", since, entity.StatusUp).Count(&up).Error; err != nil {
		return 0, 0, err
	}
	return total, up, nil
}

func (r *CheckResultRepository) CountByMonitorSince(ctx context.Context, monitorID uint, since time.Time) (int64, int64, error) {
	var total, up int64
	if err := r.db.WithContext(ctx).Model(&CheckResultModel{}).
		Where("monitor_id = ? AND checked_at >= ?", monitorID, since).Count(&total).Error; err != nil {
		return 0, 0, err
	}
	if err := r.db.WithContext(ctx).Model(&CheckResultModel{}).
		Where("monitor_id = ? AND checked_at >= ? AND status = ?", monitorID, since, entity.StatusUp).Count(&up).Error; err != nil {
		return 0, 0, err
	}
	return total, up, nil
}
