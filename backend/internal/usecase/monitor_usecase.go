package usecase

import (
	"context"
	"fmt"
	"math"
	"net/http"
	"net/url"
	"strings"
	"time"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
)

type MonitorUseCase struct {
	monitorRepo repository.MonitorRepository
	groupRepo   repository.MonitorGroupRepository
	checkRepo   repository.CheckResultRepository
	checkerUC   *CheckerUseCase
}

func NewMonitorUseCase(
	monitorRepo repository.MonitorRepository,
	groupRepo repository.MonitorGroupRepository,
	checkRepo repository.CheckResultRepository,
	checkerUC *CheckerUseCase,
) *MonitorUseCase {
	return &MonitorUseCase{
		monitorRepo: monitorRepo,
		groupRepo:   groupRepo,
		checkRepo:   checkRepo,
		checkerUC:   checkerUC,
	}
}

type MonitorInput struct {
	Name            string
	GroupID         *uint
	GroupName       string
	URL             string
	Method          string
	ExpectedStatus  int
	IntervalSeconds int
	TimeoutSeconds  int
	Keyword         string
	CheckSSL        *bool
	SSLWarningDays  int
	IsActive        *bool
}

func normalizeMonitorInput(in *MonitorInput) error {
	in.Name = strings.TrimSpace(in.Name)
	if in.Name == "" || len(in.Name) > 120 {
		return fmt.Errorf("%w: name is required (max 120 chars)", domain.ErrInvalidInput)
	}

	in.GroupName = strings.TrimSpace(in.GroupName)
	if len(in.GroupName) > 80 {
		return fmt.Errorf("%w: group_name must be at most 80 chars", domain.ErrInvalidInput)
	}

	rawURL := strings.TrimSpace(in.URL)
	parsed, err := url.ParseRequestURI(rawURL)
	if err != nil || (parsed.Scheme != "http" && parsed.Scheme != "https") || parsed.Host == "" {
		return fmt.Errorf("%w: url must start with http:// or https://", domain.ErrInvalidInput)
	}
	in.URL = rawURL

	method := strings.ToUpper(strings.TrimSpace(in.Method))
	if method != http.MethodGet && method != http.MethodHead && method != http.MethodPost {
		method = http.MethodGet
	}
	in.Method = method

	if in.ExpectedStatus <= 0 || in.ExpectedStatus > 599 {
		in.ExpectedStatus = 200
	}
	if in.IntervalSeconds < 15 {
		in.IntervalSeconds = 60
	}
	if in.TimeoutSeconds < 1 || in.TimeoutSeconds > 60 {
		in.TimeoutSeconds = 10
	}
	if in.SSLWarningDays < 1 || in.SSLWarningDays > 365 {
		in.SSLWarningDays = 14
	}
	in.Keyword = strings.TrimSpace(in.Keyword)
	return nil
}

func (u *MonitorUseCase) List(ctx context.Context) ([]entity.MonitorListItem, error) {
	monitors, err := u.monitorRepo.FindAll(ctx)
	if err != nil {
		return nil, err
	}

	since := time.Now().UTC().Add(-24 * time.Hour)
	items := make([]entity.MonitorListItem, 0, len(monitors))

	for _, m := range monitors {
		totalChecks, upChecks, err := u.checkRepo.CountByMonitorSince(ctx, m.ID, since)
		if err != nil {
			return nil, err
		}

		var uptimePtr *float64
		if totalChecks > 0 {
			pct := math.Round((float64(upChecks)/float64(totalChecks))*10000) / 100
			uptimePtr = &pct
		}

		recent, err := u.checkRepo.FindRecentByMonitor(ctx, m.ID, 30)
		if err != nil {
			return nil, err
		}

		heartbeats := make([]entity.HeartbeatPoint, len(recent))
		for i := range recent {
			r := recent[len(recent)-1-i]
			heartbeats[i] = entity.HeartbeatPoint{
				Status:         r.Status,
				StatusCode:     r.StatusCode,
				ResponseTimeMs: r.ResponseTimeMs,
				CheckedAt:      r.CheckedAt,
			}
		}

		items = append(items, entity.MonitorListItem{
			Monitor:          m,
			Uptime24h:        uptimePtr,
			DownCount24h:     totalChecks - upChecks,
			RecentHeartbeats: heartbeats,
		})
	}

	return items, nil
}

func (u *MonitorUseCase) Get(ctx context.Context, id uint) (*entity.Monitor, error) {
	return u.monitorRepo.FindByID(ctx, id)
}

func (u *MonitorUseCase) Create(ctx context.Context, actorID uint, input MonitorInput) (*entity.Monitor, error) {
	if err := normalizeMonitorInput(&input); err != nil {
		return nil, err
	}

	checkSSL := true
	if input.CheckSSL != nil {
		checkSSL = *input.CheckSSL
	}
	isActive := true
	if input.IsActive != nil {
		isActive = *input.IsActive
	}

	var resolvedGroupID *uint
	resolvedGroupName := ""
	if input.GroupID != nil && *input.GroupID > 0 {
		grp, err := u.groupRepo.FindByID(ctx, *input.GroupID)
		if err != nil {
			return nil, fmt.Errorf("%w: selected group not found", domain.ErrInvalidInput)
		}
		gid := grp.ID
		resolvedGroupID = &gid
		resolvedGroupName = grp.Name
	}

	monitor := &entity.Monitor{
		Name:            input.Name,
		GroupID:         resolvedGroupID,
		GroupName:       resolvedGroupName,
		URL:             input.URL,
		Method:          input.Method,
		ExpectedStatus:  input.ExpectedStatus,
		IntervalSeconds: input.IntervalSeconds,
		TimeoutSeconds:  input.TimeoutSeconds,
		Keyword:         input.Keyword,
		CheckSSL:        checkSSL,
		SSLWarningDays:  input.SSLWarningDays,
		IsActive:        isActive,
		CurrentStatus:   entity.StatusPending,
		CreatedBy:       &actorID,
	}

	if err := u.monitorRepo.Create(ctx, monitor); err != nil {
		return nil, err
	}

	if monitor.IsActive && u.checkerUC != nil {
		u.checkerUC.TriggerAsyncCheck(*monitor)
	}

	return monitor, nil
}

func (u *MonitorUseCase) Update(ctx context.Context, id uint, input MonitorInput) (*entity.Monitor, error) {
	monitor, err := u.monitorRepo.FindByID(ctx, id)
	if err != nil {
		return nil, err
	}

	if err := normalizeMonitorInput(&input); err != nil {
		return nil, err
	}

	var resolvedGroupID *uint
	resolvedGroupName := ""
	if input.GroupID != nil && *input.GroupID > 0 {
		grp, err := u.groupRepo.FindByID(ctx, *input.GroupID)
		if err != nil {
			return nil, fmt.Errorf("%w: selected group not found", domain.ErrInvalidInput)
		}
		gid := grp.ID
		resolvedGroupID = &gid
		resolvedGroupName = grp.Name
	}

	monitor.Name = input.Name
	monitor.GroupID = resolvedGroupID
	monitor.GroupName = resolvedGroupName
	monitor.URL = input.URL
	monitor.Method = input.Method
	monitor.ExpectedStatus = input.ExpectedStatus
	monitor.IntervalSeconds = input.IntervalSeconds
	monitor.TimeoutSeconds = input.TimeoutSeconds
	monitor.Keyword = input.Keyword
	monitor.SSLWarningDays = input.SSLWarningDays
	if input.CheckSSL != nil {
		monitor.CheckSSL = *input.CheckSSL
	}
	if input.IsActive != nil {
		monitor.IsActive = *input.IsActive
	}

	if err := u.monitorRepo.Update(ctx, monitor); err != nil {
		return nil, err
	}
	return monitor, nil
}

func (u *MonitorUseCase) Delete(ctx context.Context, id uint) error {
	return u.monitorRepo.DeleteCascade(ctx, id)
}

func (u *MonitorUseCase) Toggle(ctx context.Context, id uint) (*entity.Monitor, error) {
	monitor, err := u.monitorRepo.FindByID(ctx, id)
	if err != nil {
		return nil, err
	}
	monitor.IsActive = !monitor.IsActive
	if err := u.monitorRepo.UpdateActive(ctx, id, monitor.IsActive); err != nil {
		return nil, err
	}
	return monitor, nil
}

func (u *MonitorUseCase) CheckNow(ctx context.Context, id uint) (*entity.CheckResult, *entity.Monitor, error) {
	monitor, err := u.monitorRepo.FindByID(ctx, id)
	if err != nil {
		return nil, nil, err
	}

	checkCtx, cancel := context.WithTimeout(ctx, time.Duration(monitor.TimeoutSeconds+5)*time.Second)
	defer cancel()

	result, err := u.checkerUC.RunCheck(checkCtx, monitor)
	if err != nil {
		return nil, nil, err
	}

	updated, err := u.monitorRepo.FindByID(ctx, id)
	if err != nil {
		return result, monitor, nil
	}
	return result, updated, nil
}

func (u *MonitorUseCase) Stats(ctx context.Context, id uint, rangeParam string) (*entity.MonitorStats, error) {
	rangeKey := strings.ToLower(strings.TrimSpace(rangeParam))
	now := time.Now().UTC()

	var since time.Time
	var bucketDuration time.Duration
	switch rangeKey {
	case "7d":
		since = now.Add(-7 * 24 * time.Hour)
		bucketDuration = 4 * time.Hour
	case "30d":
		since = now.Add(-30 * 24 * time.Hour)
		bucketDuration = 24 * time.Hour
	default:
		rangeKey = "24h"
		since = now.Add(-24 * time.Hour)
		bucketDuration = 30 * time.Minute
	}

	results, err := u.checkRepo.FindByMonitorSince(ctx, id, since)
	if err != nil {
		return nil, err
	}

	resp := &entity.MonitorStats{
		Range:            rangeKey,
		UptimePercentage: 100.0,
		Series:           make([]entity.StatsSeriesPoint, 0),
	}

	if len(results) == 0 {
		return resp, nil
	}

	resp.TotalChecks = len(results)
	minMs := math.MaxInt
	maxMs := 0
	sumMs := 0

	type bucketAgg struct {
		bucketTime time.Time
		total      int
		up         int
		down       int
		sumMs      int
	}
	buckets := make([]*bucketAgg, 0)
	bucketMap := make(map[int64]*bucketAgg)

	for _, r := range results {
		if r.Status == entity.StatusUp {
			resp.UpChecks++
		} else {
			resp.DownChecks++
		}
		sumMs += r.ResponseTimeMs
		if r.ResponseTimeMs < minMs {
			minMs = r.ResponseTimeMs
		}
		if r.ResponseTimeMs > maxMs {
			maxMs = r.ResponseTimeMs
		}

		bTime := r.CheckedAt.UTC().Truncate(bucketDuration)
		bKey := bTime.Unix()
		agg, exists := bucketMap[bKey]
		if !exists {
			agg = &bucketAgg{bucketTime: bTime}
			bucketMap[bKey] = agg
			buckets = append(buckets, agg)
		}
		agg.total++
		if r.Status == entity.StatusUp {
			agg.up++
		} else {
			agg.down++
		}
		agg.sumMs += r.ResponseTimeMs
	}

	resp.AvgResponseMs = sumMs / resp.TotalChecks
	if minMs != math.MaxInt {
		resp.MinResponseMs = minMs
	}
	resp.MaxResponseMs = maxMs
	resp.UptimePercentage = math.Round((float64(resp.UpChecks)/float64(resp.TotalChecks))*10000) / 100

	for _, b := range buckets {
		uptimePct := math.Round((float64(b.up)/float64(b.total))*10000) / 100
		resp.Series = append(resp.Series, entity.StatsSeriesPoint{
			Timestamp:     b.bucketTime.Format(time.RFC3339),
			AvgResponseMs: b.sumMs / b.total,
			UptimePercent: uptimePct,
			TotalChecks:   b.total,
			DownChecks:    b.down,
		})
	}

	return resp, nil
}

func (u *MonitorUseCase) Checks(ctx context.Context, id uint, limit int) ([]entity.CheckResult, error) {
	if limit <= 0 || limit > 200 {
		limit = 50
	}
	return u.checkRepo.FindRecentByMonitor(ctx, id, limit)
}
