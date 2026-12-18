package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	httpDelivery "uptime-monitor-backend/internal/delivery/http"
	"uptime-monitor-backend/internal/delivery/http/handler"
	"uptime-monitor-backend/internal/infrastructure/config"
	"uptime-monitor-backend/internal/infrastructure/persistence/postgres"
	"uptime-monitor-backend/internal/infrastructure/prober"
	"uptime-monitor-backend/internal/infrastructure/security"
	"uptime-monitor-backend/internal/usecase"
)

func main() {
	// 1. Infrastructure: Config & Security
	cfg := config.Load()
	hasher := security.NewBcryptHasher()
	tokenService := security.NewJWTService(cfg.JWTSecret, cfg.JWTExpiryHours)

	// 2. Infrastructure: PostgreSQL & Repositories
	db, err := postgres.ConnectAndMigrate(cfg, hasher)
	if err != nil {
		log.Fatalf("failed to connect to PostgreSQL: %v", err)
	}

	healthChecker := postgres.NewHealthChecker(db)
	userRepo := postgres.NewUserRepository(db)
	monitorRepo := postgres.NewMonitorRepository(db)
	checkRepo := postgres.NewCheckResultRepository(db)
	incidentRepo := postgres.NewIncidentRepository(db)
	checkRecorder := postgres.NewCheckRecorder(db)
	httpProber := prober.NewHTTPProber()

	// 3. Application: Use Cases
	authUC := usecase.NewAuthUseCase(userRepo, hasher, tokenService)
	checkerUC := usecase.NewCheckerUseCase(
		monitorRepo,
		httpProber,
		checkRecorder,
		cfg.CheckerWorkers,
		cfg.CheckerTickSeconds,
	)
	monitorUC := usecase.NewMonitorUseCase(monitorRepo, checkRepo, checkerUC)
	dashboardUC := usecase.NewDashboardUseCase(monitorRepo, checkRepo, incidentRepo)
	incidentUC := usecase.NewIncidentUseCase(incidentRepo)

	checkerUC.StartScheduler()

	// 4. Delivery: HTTP Handlers & Gin Router
	engine := httpDelivery.NewRouter(httpDelivery.RouterDependencies{
		GinMode:          cfg.GinMode,
		CORSOrigins:      cfg.CORSOrigins,
		TokenService:     tokenService,
		HealthHandler:    handler.NewHealthHandler(healthChecker),
		AuthHandler:      handler.NewAuthHandler(authUC),
		DashboardHandler: handler.NewDashboardHandler(dashboardUC),
		MonitorHandler:   handler.NewMonitorHandler(monitorUC),
		IncidentHandler:  handler.NewIncidentHandler(incidentUC),
	})

	srv := &http.Server{
		Addr:    ":" + cfg.Port,
		Handler: engine,
	}

	go func() {
		log.Printf("[server] listening on http://localhost:%s", cfg.Port)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("server failed: %v", err)
		}
	}()

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit

	log.Println("[server] shutting down gracefully...")
	checkerUC.StopScheduler()

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := srv.Shutdown(ctx); err != nil {
		log.Printf("server forced to shutdown: %v", err)
	}
	log.Println("[server] exited cleanly")
}
