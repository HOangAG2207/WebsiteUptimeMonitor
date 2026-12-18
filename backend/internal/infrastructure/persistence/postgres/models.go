package postgres

import (
	"time"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

type UserModel struct {
	ID           uint      `gorm:"primaryKey"`
	Username     string    `gorm:"size:64;uniqueIndex;not null"`
	Email        string    `gorm:"size:120;uniqueIndex;not null"`
	PasswordHash string    `gorm:"size:255;not null"`
	Role         string    `gorm:"size:20;not null;default:'member'"`
	CreatedAt    time.Time
	UpdatedAt    time.Time
}

func (UserModel) TableName() string { return "users" }

func (m *UserModel) toEntity() entity.User {
	return entity.User{
		ID:           m.ID,
		Username:     m.Username,
		Email:        m.Email,
		PasswordHash: m.PasswordHash,
		Role:         m.Role,
		CreatedAt:    m.CreatedAt,
		UpdatedAt:    m.UpdatedAt,
	}
}

type MonitorGroupModel struct {
	ID        uint   `gorm:"primaryKey"`
	Name      string `gorm:"size:80;uniqueIndex;not null"`
	SortOrder int    `gorm:"not null;default:0;index"`
	CreatedAt time.Time
	UpdatedAt time.Time
}

func (MonitorGroupModel) TableName() string { return "monitor_groups" }

func (m *MonitorGroupModel) toEntity() entity.MonitorGroup {
	return entity.MonitorGroup{
		ID:        m.ID,
		Name:      m.Name,
		SortOrder: m.SortOrder,
		CreatedAt: m.CreatedAt,
		UpdatedAt: m.UpdatedAt,
	}
}

func monitorGroupFromEntity(e *entity.MonitorGroup) MonitorGroupModel {
	return MonitorGroupModel{
		ID:        e.ID,
		Name:      e.Name,
		SortOrder: e.SortOrder,
		CreatedAt: e.CreatedAt,
		UpdatedAt: e.UpdatedAt,
	}
}

type MonitorModel struct {
	ID                 uint               `gorm:"primaryKey"`
	Name               string             `gorm:"size:120;not null"`
	GroupID            *uint              `gorm:"index"`
	Group              *MonitorGroupModel `gorm:"foreignKey:GroupID;constraint:OnDelete:SET NULL"`
	GroupName          string             `gorm:"size:80;default:'';index"`
	URL                string     `gorm:"size:2048;not null"`
	Method             string     `gorm:"size:10;not null;default:'GET'"`
	ExpectedStatus     int        `gorm:"not null;default:200"`
	IntervalSeconds    int        `gorm:"not null;default:60"`
	TimeoutSeconds     int        `gorm:"not null;default:10"`
	Keyword            string     `gorm:"size:255;default:''"`
	CheckSSL           bool       `gorm:"not null;default:true"`
	SSLWarningDays     int        `gorm:"not null;default:14"`
	IsActive           bool       `gorm:"not null;default:true"`
	CurrentStatus      string     `gorm:"size:20;not null;default:'pending'"`
	LastCheckedAt      *time.Time
	LastResponseTimeMs int        `gorm:"default:0"`
	LastStatusCode     int        `gorm:"default:0"`
	LastError          string     `gorm:"type:text;default:''"`
	SSLExpiryAt        *time.Time
	SSLDaysLeft        *int
	SSLIssuer          string     `gorm:"size:255;default:''"`
	CreatedBy          *uint
	CreatedAt          time.Time
	UpdatedAt          time.Time
}

func (MonitorModel) TableName() string { return "monitors" }

func (m *MonitorModel) toEntity() entity.Monitor {
	warnDays := m.SSLWarningDays
	if warnDays <= 0 {
		warnDays = 14
	}
	groupName := m.GroupName
	var groupEntity *entity.MonitorGroup
	if m.Group != nil {
		ge := m.Group.toEntity()
		groupEntity = &ge
		groupName = ge.Name
	}
	return entity.Monitor{
		ID:                 m.ID,
		Name:               m.Name,
		GroupID:            m.GroupID,
		Group:              groupEntity,
		GroupName:          groupName,
		URL:                m.URL,
		Method:             m.Method,
		ExpectedStatus:     m.ExpectedStatus,
		IntervalSeconds:    m.IntervalSeconds,
		TimeoutSeconds:     m.TimeoutSeconds,
		Keyword:            m.Keyword,
		CheckSSL:           m.CheckSSL,
		SSLWarningDays:     warnDays,
		IsActive:           m.IsActive,
		CurrentStatus:      m.CurrentStatus,
		LastCheckedAt:      m.LastCheckedAt,
		LastResponseTimeMs: m.LastResponseTimeMs,
		LastStatusCode:     m.LastStatusCode,
		LastError:          m.LastError,
		SSLExpiryAt:        m.SSLExpiryAt,
		SSLDaysLeft:        m.SSLDaysLeft,
		SSLIssuer:          m.SSLIssuer,
		CreatedBy:          m.CreatedBy,
		CreatedAt:          m.CreatedAt,
		UpdatedAt:          m.UpdatedAt,
	}
}

func monitorFromEntity(e *entity.Monitor) MonitorModel {
	warnDays := e.SSLWarningDays
	if warnDays <= 0 {
		warnDays = 14
	}
	return MonitorModel{
		ID:                 e.ID,
		Name:               e.Name,
		GroupID:            e.GroupID,
		GroupName:          e.GroupName,
		URL:                e.URL,
		Method:             e.Method,
		ExpectedStatus:     e.ExpectedStatus,
		IntervalSeconds:    e.IntervalSeconds,
		TimeoutSeconds:     e.TimeoutSeconds,
		Keyword:            e.Keyword,
		CheckSSL:           e.CheckSSL,
		SSLWarningDays:     warnDays,
		IsActive:           e.IsActive,
		CurrentStatus:      e.CurrentStatus,
		LastCheckedAt:      e.LastCheckedAt,
		LastResponseTimeMs: e.LastResponseTimeMs,
		LastStatusCode:     e.LastStatusCode,
		LastError:          e.LastError,
		SSLExpiryAt:        e.SSLExpiryAt,
		SSLDaysLeft:        e.SSLDaysLeft,
		SSLIssuer:          e.SSLIssuer,
		CreatedBy:          e.CreatedBy,
		CreatedAt:          e.CreatedAt,
		UpdatedAt:          e.UpdatedAt,
	}
}

type CheckResultModel struct {
	ID             uint          `gorm:"primaryKey"`
	MonitorID      uint          `gorm:"not null;index:idx_monitor_checked_at,priority:1;constraint:OnDelete:CASCADE"`
	Monitor        *MonitorModel `gorm:"foreignKey:MonitorID;constraint:OnDelete:CASCADE"`
	Status         string        `gorm:"size:20;not null"`
	StatusCode     int           `gorm:"default:0"`
	ResponseTimeMs int           `gorm:"default:0"`
	KeywordMatched *bool
	SSLValid       *bool
	SSLDaysLeft    *int
	ErrorMessage   string    `gorm:"type:text;default:''"`
	CheckedAt      time.Time `gorm:"not null;index:idx_monitor_checked_at,priority:2,sort:desc;index"`
}

func (CheckResultModel) TableName() string { return "check_results" }

func (m *CheckResultModel) toEntity() entity.CheckResult {
	return entity.CheckResult{
		ID:             m.ID,
		MonitorID:      m.MonitorID,
		Status:         m.Status,
		StatusCode:     m.StatusCode,
		ResponseTimeMs: m.ResponseTimeMs,
		KeywordMatched: m.KeywordMatched,
		SSLValid:       m.SSLValid,
		SSLDaysLeft:    m.SSLDaysLeft,
		ErrorMessage:   m.ErrorMessage,
		CheckedAt:      m.CheckedAt,
	}
}

type IncidentModel struct {
	ID              uint          `gorm:"primaryKey"`
	MonitorID       uint          `gorm:"not null;index"`
	Monitor         *MonitorModel `gorm:"foreignKey:MonitorID;constraint:OnDelete:CASCADE"`
	Status          string        `gorm:"size:20;not null;index"`
	Cause           string        `gorm:"type:text;default:''"`
	StartedAt       time.Time     `gorm:"not null;index"`
	ResolvedAt      *time.Time
	DurationSeconds int64 `gorm:"default:0"`
	CreatedAt       time.Time
	UpdatedAt       time.Time
}

func (IncidentModel) TableName() string { return "incidents" }

func (m *IncidentModel) toEntity() entity.Incident {
	inc := entity.Incident{
		ID:              m.ID,
		MonitorID:       m.MonitorID,
		Status:          m.Status,
		Cause:           m.Cause,
		StartedAt:       m.StartedAt,
		ResolvedAt:      m.ResolvedAt,
		DurationSeconds: m.DurationSeconds,
		CreatedAt:       m.CreatedAt,
		UpdatedAt:       m.UpdatedAt,
	}
	if m.Monitor != nil {
		mon := m.Monitor.toEntity()
		inc.Monitor = &mon
	}
	return inc
}
