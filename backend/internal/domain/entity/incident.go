package entity

import "time"

const (
	IncidentOngoing  = "ongoing"
	IncidentResolved = "resolved"
)

type Incident struct {
	ID              uint       `json:"id"`
	MonitorID       uint       `json:"monitor_id"`
	Monitor         *Monitor   `json:"monitor,omitempty"`
	Status          string     `json:"status"`
	Cause           string     `json:"cause"`
	StartedAt       time.Time  `json:"started_at"`
	ResolvedAt      *time.Time `json:"resolved_at"`
	DurationSeconds int64      `json:"duration_seconds"`
	CreatedAt       time.Time  `json:"created_at"`
	UpdatedAt       time.Time  `json:"updated_at"`
}
