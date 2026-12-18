package postgres

import (
	"context"
	"errors"

	"gorm.io/gorm"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
)

type MonitorRepository struct {
	db *gorm.DB
}

func NewMonitorRepository(db *gorm.DB) *MonitorRepository {
	return &MonitorRepository{db: db}
}

func (r *MonitorRepository) FindAll(ctx context.Context) ([]entity.Monitor, error) {
	var rows []MonitorModel
	if err := r.db.WithContext(ctx).Preload("Group").Order("id DESC").Find(&rows).Error; err != nil {
		return nil, err
	}
	out := make([]entity.Monitor, len(rows))
	for i := range rows {
		out[i] = rows[i].toEntity()
	}
	return out, nil
}

func (r *MonitorRepository) FindActive(ctx context.Context) ([]entity.Monitor, error) {
	var rows []MonitorModel
	if err := r.db.WithContext(ctx).Where("is_active = ?", true).Find(&rows).Error; err != nil {
		return nil, err
	}
	out := make([]entity.Monitor, len(rows))
	for i := range rows {
		out[i] = rows[i].toEntity()
	}
	return out, nil
}

func (r *MonitorRepository) FindByID(ctx context.Context, id uint) (*entity.Monitor, error) {
	var m MonitorModel
	err := r.db.WithContext(ctx).Preload("Group").First(&m, id).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}
	e := m.toEntity()
	return &e, nil
}

func (r *MonitorRepository) Create(ctx context.Context, monitor *entity.Monitor) error {
	m := monitorFromEntity(monitor)
	if err := r.db.WithContext(ctx).Create(&m).Error; err != nil {
		return err
	}
	if m.GroupID != nil {
		_ = r.db.WithContext(ctx).Preload("Group").First(&m, m.ID).Error
	}
	*monitor = m.toEntity()
	return nil
}

func (r *MonitorRepository) Update(ctx context.Context, monitor *entity.Monitor) error {
	m := monitorFromEntity(monitor)
	if err := r.db.WithContext(ctx).Save(&m).Error; err != nil {
		return err
	}
	if m.GroupID != nil {
		_ = r.db.WithContext(ctx).Preload("Group").First(&m, m.ID).Error
	}
	*monitor = m.toEntity()
	return nil
}

func (r *MonitorRepository) UpdateActive(ctx context.Context, id uint, isActive bool) error {
	res := r.db.WithContext(ctx).Model(&MonitorModel{}).Where("id = ?", id).Update("is_active", isActive)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return domain.ErrNotFound
	}
	return nil
}

func (r *MonitorRepository) UpdateCheckState(ctx context.Context, id uint, state repository.MonitorStatusUpdate) error {
	updates := map[string]interface{}{
		"current_status":        state.CurrentStatus,
		"last_checked_at":       state.LastCheckedAt,
		"last_response_time_ms": state.LastResponseTimeMs,
		"last_status_code":      state.LastStatusCode,
		"last_error":            state.LastError,
	}
	if state.SSLExpiryAt != nil {
		updates["ssl_expiry_at"] = state.SSLExpiryAt
		updates["ssl_days_left"] = state.SSLDaysLeft
		updates["ssl_issuer"] = state.SSLIssuer
	}
	return r.db.WithContext(ctx).Model(&MonitorModel{}).Where("id = ?", id).Updates(updates).Error
}

func (r *MonitorRepository) DeleteCascade(ctx context.Context, id uint) error {
	return r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := tx.Where("monitor_id = ?", id).Delete(&CheckResultModel{}).Error; err != nil {
			return err
		}
		if err := tx.Where("monitor_id = ?", id).Delete(&IncidentModel{}).Error; err != nil {
			return err
		}
		res := tx.Delete(&MonitorModel{}, id)
		if res.Error != nil {
			return res.Error
		}
		if res.RowsAffected == 0 {
			return domain.ErrNotFound
		}
		return nil
	})
}
