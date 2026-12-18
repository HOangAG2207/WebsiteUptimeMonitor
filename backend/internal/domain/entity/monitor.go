package entity

import "time"

const (
	StatusUp      = "up"
	StatusDown    = "down"
	StatusPending = "pending"
)

type Monitor struct {
	ID                 uint          `json:"id"`
	Name               string        `json:"name"`
	GroupID            *uint         `json:"group_id"`
	Group              *MonitorGroup `json:"group,omitempty"`
	GroupName          string        `json:"group_name"`
	URL                string        `json:"url"`
	Method             string     `json:"method"`
	ExpectedStatus     int        `json:"expected_status"`
	IntervalSeconds    int        `json:"interval_seconds"`
	TimeoutSeconds     int        `json:"timeout_seconds"`
	Keyword            string     `json:"keyword"`
	CheckSSL           bool       `json:"check_ssl"`
	SSLWarningDays     int        `json:"ssl_warning_days"`
	IsActive           bool       `json:"is_active"`
	CurrentStatus      string     `json:"current_status"`
	LastCheckedAt      *time.Time `json:"last_checked_at"`
	LastResponseTimeMs int        `json:"last_response_time_ms"`
	LastStatusCode     int        `json:"last_status_code"`
	LastError          string     `json:"last_error"`
	SSLExpiryAt        *time.Time `json:"ssl_expiry_at"`
	SSLDaysLeft        *int       `json:"ssl_days_left"`
	SSLIssuer          string     `json:"ssl_issuer"`
	CreatedBy          *uint      `json:"created_by"`
	CreatedAt          time.Time  `json:"created_at"`
	UpdatedAt          time.Time  `json:"updated_at"`
}

type HeartbeatPoint struct {
	Status         string    `json:"status"`
	StatusCode     int       `json:"status_code"`
	ResponseTimeMs int       `json:"response_time_ms"`
	CheckedAt      time.Time `json:"checked_at"`
}

type MonitorListItem struct {
	Monitor
	Uptime24h        *float64         `json:"uptime_24h"`
	DownCount24h     int64            `json:"down_count_24h"`
	RecentHeartbeats []HeartbeatPoint `json:"recent_heartbeats"`
}

type StatsSeriesPoint struct {
	Timestamp     string  `json:"timestamp"`
	AvgResponseMs int     `json:"avg_response_ms"`
	UptimePercent float64 `json:"uptime_percent"`
	TotalChecks   int     `json:"total_checks"`
	DownChecks    int     `json:"down_checks"`
}

type MonitorStats struct {
	Range            string             `json:"range"`
	UptimePercentage float64            `json:"uptime_percentage"`
	TotalChecks      int                `json:"total_checks"`
	UpChecks         int                `json:"up_checks"`
	DownChecks       int                `json:"down_checks"`
	AvgResponseMs    int                `json:"avg_response_ms"`
	MinResponseMs    int                `json:"min_response_ms"`
	MaxResponseMs    int                `json:"max_response_ms"`
	Series           []StatsSeriesPoint `json:"series"`
}

type DashboardSummary struct {
	TotalMonitors         int     `json:"total_monitors"`
	UpCount               int     `json:"up_count"`
	DownCount             int     `json:"down_count"`
	PausedCount           int     `json:"paused_count"`
	PendingCount          int     `json:"pending_count"`
	AvgResponseTimeMs     int     `json:"avg_response_time_ms"`
	OverallUptime24h      float64 `json:"overall_uptime_24h"`
	OngoingIncidentsCount int64   `json:"ongoing_incidents_count"`
	SSLExpiringSoonCount  int     `json:"ssl_expiring_soon_count"`
}
