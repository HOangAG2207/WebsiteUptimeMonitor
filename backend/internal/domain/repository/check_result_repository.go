package repository

import (
	"context"
	"time"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type CheckResultRepository interface {
	Create(ctx context.Context, result *entity.CheckResult) error
	FindRecentByMonitor(ctx context.Context, monitorID uint, limit int) ([]entity.CheckResult, error)
	FindByMonitorSince(ctx context.Context, monitorID uint, since time.Time) ([]entity.CheckResult, error)
	CountSince(ctx context.Context, since time.Time) (total int64, up int64, err error)
	CountByMonitorSince(ctx context.Context, monitorID uint, since time.Time) (total int64, up int64, err error)
}
