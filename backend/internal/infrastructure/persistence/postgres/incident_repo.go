package postgres

import (
	"context"
	"errors"

	"gorm.io/gorm"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
)

type IncidentRepository struct {
	db *gorm.DB
}

func NewIncidentRepository(db *gorm.DB) *IncidentRepository {
	return &IncidentRepository{db: db}
}

func (r *IncidentRepository) FindAll(ctx context.Context, filter repository.IncidentFilter) ([]entity.Incident, error) {
	query := r.db.WithContext(ctx).Preload("Monitor").Order("started_at DESC")
	if filter.Limit > 0 {
		query = query.Limit(filter.Limit)
	}
	if filter.Status != "" {
		query = query.Where("status = ?", filter.Status)
	}
	if filter.MonitorID != nil {
		query = query.Where("monitor_id = ?", *filter.MonitorID)
	}

	var rows []IncidentModel
	if err := query.Find(&rows).Error; err != nil {
		return nil, err
	}
	out := make([]entity.Incident, len(rows))
	for i := range rows {
		out[i] = rows[i].toEntity()
	}
	return out, nil
}

func (r *IncidentRepository) FindOngoingByMonitor(ctx context.Context, monitorID uint) (*entity.Incident, error) {
	var m IncidentModel
	err := r.db.WithContext(ctx).
		Where("monitor_id = ? AND status = ?", monitorID, entity.IncidentOngoing).
		Order("started_at DESC").
		First(&m).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}
	e := m.toEntity()
	return &e, nil
}

func (r *IncidentRepository) CountOngoing(ctx context.Context) (int64, error) {
	var count int64
	err := r.db.WithContext(ctx).Model(&IncidentModel{}).
		Where("status = ?", entity.IncidentOngoing).
		Count(&count).Error
	return count, err
}

func (r *IncidentRepository) Create(ctx context.Context, incident *entity.Incident) error {
	m := IncidentModel{
		MonitorID:       incident.MonitorID,
		Status:          incident.Status,
		Cause:           incident.Cause,
		StartedAt:       incident.StartedAt,
		ResolvedAt:      incident.ResolvedAt,
		DurationSeconds: incident.DurationSeconds,
	}
	if err := r.db.WithContext(ctx).Create(&m).Error; err != nil {
		return err
	}
	*incident = m.toEntity()
	return nil
}

func (r *IncidentRepository) Update(ctx context.Context, incident *entity.Incident) error {
	return r.db.WithContext(ctx).Model(&IncidentModel{}).Where("id = ?", incident.ID).Updates(map[string]interface{}{
		"status":           incident.Status,
		"cause":            incident.Cause,
		"resolved_at":      incident.ResolvedAt,
		"duration_seconds": incident.DurationSeconds,
	}).Error
}
