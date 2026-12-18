package usecase

import (
	"context"
	"log"
	"sync"
	"time"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/service"
)

type CheckerUseCase struct {
	monitorRepo repository.MonitorRepository
	prober      service.Prober
	recorder    service.CheckRecorder

	tickEvery time.Duration
	sem       chan struct{}
	inFlight  sync.Map
	stopCh    chan struct{}
	stopOnce  sync.Once
	wg        sync.WaitGroup
}

func NewCheckerUseCase(
	monitorRepo repository.MonitorRepository,
	prober service.Prober,
	recorder service.CheckRecorder,
	workers int,
	tickSeconds int,
) *CheckerUseCase {
	if workers <= 0 {
		workers = 20
	}
	if tickSeconds <= 0 {
		tickSeconds = 5
	}
	return &CheckerUseCase{
		monitorRepo: monitorRepo,
		prober:      prober,
		recorder:    recorder,
		tickEvery:   time.Duration(tickSeconds) * time.Second,
		sem:         make(chan struct{}, workers),
		stopCh:      make(chan struct{}),
	}
}

func (c *CheckerUseCase) StartScheduler() {
	c.wg.Add(1)
	go func() {
		defer c.wg.Done()
		log.Printf("[scheduler] started (tick=%s, workers=%d)", c.tickEvery, cap(c.sem))
		c.dispatchDueMonitors()

		ticker := time.NewTicker(c.tickEvery)
		defer ticker.Stop()

		for {
			select {
			case <-ticker.C:
				c.dispatchDueMonitors()
			case <-c.stopCh:
				log.Printf("[scheduler] stopping...")
				return
			}
		}
	}()
}

func (c *CheckerUseCase) StopScheduler() {
	c.stopOnce.Do(func() {
		close(c.stopCh)
	})
	c.wg.Wait()
}

func (c *CheckerUseCase) RunCheck(ctx context.Context, monitor *entity.Monitor) (*entity.CheckResult, error) {
	outcome := c.prober.Probe(ctx, monitor)
	return c.recorder.RecordCheckAndSyncIncident(ctx, monitor.ID, outcome)
}

func (c *CheckerUseCase) TriggerAsyncCheck(monitor entity.Monitor) {
	go func(m entity.Monitor) {
		ctx, cancel := context.WithTimeout(context.Background(), time.Duration(m.TimeoutSeconds+5)*time.Second)
		defer cancel()
		if _, err := c.RunCheck(ctx, &m); err != nil {
			log.Printf("[checker] async check error monitor_id=%d (%s): %v", m.ID, m.Name, err)
		}
	}(monitor)
}

func (c *CheckerUseCase) dispatchDueMonitors() {
	monitors, err := c.monitorRepo.FindActive(context.Background())
	if err != nil {
		log.Printf("[scheduler] failed to load active monitors: %v", err)
		return
	}

	now := time.Now().UTC()
	for i := range monitors {
		m := monitors[i]
		interval := time.Duration(m.IntervalSeconds) * time.Second
		if interval < 15*time.Second {
			interval = 15 * time.Second
		}

		due := m.LastCheckedAt == nil || now.Sub(*m.LastCheckedAt) >= interval
		if !due {
			continue
		}

		if _, alreadyRunning := c.inFlight.LoadOrStore(m.ID, struct{}{}); alreadyRunning {
			continue
		}

		c.wg.Add(1)
		go func(monitor entity.Monitor) {
			defer c.wg.Done()
			defer c.inFlight.Delete(monitor.ID)

			select {
			case c.sem <- struct{}{}:
				defer func() { <-c.sem }()
			case <-c.stopCh:
				return
			}

			ctx, cancel := context.WithTimeout(context.Background(), time.Duration(monitor.TimeoutSeconds+5)*time.Second)
			defer cancel()

			if _, err := c.RunCheck(ctx, &monitor); err != nil {
				log.Printf("[scheduler] check error monitor_id=%d (%s): %v", monitor.ID, monitor.Name, err)
			}
		}(m)
	}
}
