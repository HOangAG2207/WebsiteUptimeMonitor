package service

import (
	"context"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type TokenClaims struct {
	UserID   uint
	Username string
	Role     string
}

type TokenService interface {
	Generate(userID uint, username, role string) (string, error)
	Parse(tokenString string) (*TokenClaims, error)
}

type PasswordHasher interface {
	Hash(plain string) (string, error)
	Verify(hash, plain string) bool
}

type Prober interface {
	Probe(ctx context.Context, monitor *entity.Monitor) entity.ProbeOutcome
}

type CheckRecorder interface {
	RecordCheckAndSyncIncident(
		ctx context.Context,
		monitorID uint,
		outcome entity.ProbeOutcome,
	) (*entity.CheckResult, error)
}
