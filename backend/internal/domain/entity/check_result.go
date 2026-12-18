package entity

import "time"

type CheckResult struct {
	ID             uint      `json:"id"`
	MonitorID      uint      `json:"monitor_id"`
	Status         string    `json:"status"`
	StatusCode     int       `json:"status_code"`
	ResponseTimeMs int       `json:"response_time_ms"`
	KeywordMatched *bool     `json:"keyword_matched"`
	SSLValid       *bool     `json:"ssl_valid"`
	SSLDaysLeft    *int      `json:"ssl_days_left"`
	ErrorMessage   string    `json:"error_message"`
	CheckedAt      time.Time `json:"checked_at"`
}

type ProbeOutcome struct {
	Status         string
	StatusCode     int
	ResponseTimeMs int
	KeywordMatched *bool
	SSLValid       *bool
	SSLExpiryAt    *time.Time
	SSLDaysLeft    *int
	SSLIssuer      string
	ErrorMessage   string
	CheckedAt      time.Time
}
