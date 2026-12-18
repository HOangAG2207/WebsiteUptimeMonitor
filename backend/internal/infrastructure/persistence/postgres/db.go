package postgres

import (
	"context"
	"log"

	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/service"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/infrastructure/config"
)

func ConnectAndMigrate(cfg *config.Config, hasher service.PasswordHasher) (*gorm.DB, error) {
	logLevel := logger.Warn
	if cfg.GinMode == "debug" {
		logLevel = logger.Info
	}

	db, err := gorm.Open(postgres.Open(cfg.DSN()), &gorm.Config{
		Logger: logger.Default.LogMode(logLevel),
	})
	if err != nil {
		return nil, err
	}

	if err := db.AutoMigrate(
		&UserModel{},
		&MonitorGroupModel{},
		&MonitorModel{},
		&CheckResultModel{},
		&IncidentModel{},
	); err != nil {
		return nil, err
	}

	if err := seedAdminUser(db, cfg, hasher); err != nil {
		return nil, err
	}

	return db, nil
}

func seedAdminUser(db *gorm.DB, cfg *config.Config, hasher service.PasswordHasher) error {
	var count int64
	if err := db.Model(&UserModel{}).Count(&count).Error; err != nil {
		return err
	}
	if count > 0 {
		return nil
	}

	hash, err := hasher.Hash(cfg.AdminPassword)
	if err != nil {
		return err
	}

	admin := UserModel{
		Username:     cfg.AdminUsername,
		Email:        cfg.AdminEmail,
		PasswordHash: hash,
		Role:         entity.RoleAdmin,
	}
	if err := db.Create(&admin).Error; err != nil {
		return err
	}

	log.Printf("[seed] Created initial admin user: username=%s email=%s", admin.Username, admin.Email)
	return nil
}

type HealthChecker struct {
	db *gorm.DB
}

func NewHealthChecker(db *gorm.DB) *HealthChecker {
	return &HealthChecker{db: db}
}

func (h *HealthChecker) Ping(ctx context.Context) error {
	sqlDB, err := h.db.DB()
	if err != nil {
		return err
	}
	return sqlDB.PingContext(ctx)
}
