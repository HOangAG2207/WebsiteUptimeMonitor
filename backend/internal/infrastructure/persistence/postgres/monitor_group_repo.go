package postgres

import (
	"context"
	"errors"

	"gorm.io/gorm"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type MonitorGroupRepository struct {
	db *gorm.DB
}

func NewMonitorGroupRepository(db *gorm.DB) *MonitorGroupRepository {
	return &MonitorGroupRepository{db: db}
}

func (r *MonitorGroupRepository) FindAll(ctx context.Context) ([]entity.MonitorGroup, error) {
	var rows []MonitorGroupModel
	if err := r.db.WithContext(ctx).Order("sort_order ASC, name ASC").Find(&rows).Error; err != nil {
		return nil, err
	}
	out := make([]entity.MonitorGroup, len(rows))
	for i := range rows {
		out[i] = rows[i].toEntity()
	}
	return out, nil
}

func (r *MonitorGroupRepository) FindByID(ctx context.Context, id uint) (*entity.MonitorGroup, error) {
	var m MonitorGroupModel
	err := r.db.WithContext(ctx).First(&m, id).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}
	e := m.toEntity()
	return &e, nil
}

func (r *MonitorGroupRepository) ExistsByName(ctx context.Context, name string, excludeID uint) (bool, error) {
	var count int64
	q := r.db.WithContext(ctx).Model(&MonitorGroupModel{}).Where("LOWER(name) = LOWER(?)", name)
	if excludeID > 0 {
		q = q.Where("id <> ?", excludeID)
	}
	if err := q.Count(&count).Error; err != nil {
		return false, err
	}
	return count > 0, nil
}

func (r *MonitorGroupRepository) Create(ctx context.Context, group *entity.MonitorGroup) error {
	m := monitorGroupFromEntity(group)
	if err := r.db.WithContext(ctx).Create(&m).Error; err != nil {
		return err
	}
	*group = m.toEntity()
	return nil
}

func (r *MonitorGroupRepository) Update(ctx context.Context, group *entity.MonitorGroup) error {
	return r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		m := monitorGroupFromEntity(group)
		if err := tx.Save(&m).Error; err != nil {
			return err
		}
		if err := tx.Model(&MonitorModel{}).
			Where("group_id = ?", m.ID).
			Update("group_name", m.Name).Error; err != nil {
			return err
		}
		*group = m.toEntity()
		return nil
	})
}

func (r *MonitorGroupRepository) Delete(ctx context.Context, id uint) error {
	return r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := tx.Model(&MonitorModel{}).
			Where("group_id = ?", id).
			Updates(map[string]interface{}{
				"group_id":   nil,
				"group_name": "",
			}).Error; err != nil {
			return err
		}
		res := tx.Delete(&MonitorGroupModel{}, id)
		if res.Error != nil {
			return res.Error
		}
		if res.RowsAffected == 0 {
			return domain.ErrNotFound
		}
		return nil
	})
}
