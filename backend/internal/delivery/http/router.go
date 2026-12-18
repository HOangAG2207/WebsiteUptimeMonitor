package http

import (
	"github.com/gin-gonic/gin"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/delivery/http/handler"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/delivery/http/middleware"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/service"
)

type RouterDependencies struct {
	GinMode          string
	CORSOrigins      []string
	TokenService     service.TokenService
	HealthHandler    *handler.HealthHandler
	AuthHandler      *handler.AuthHandler
	DashboardHandler    *handler.DashboardHandler
	MonitorGroupHandler *handler.MonitorGroupHandler
	MonitorHandler      *handler.MonitorHandler
	IncidentHandler     *handler.IncidentHandler
}

func NewRouter(deps RouterDependencies) *gin.Engine {
	gin.SetMode(deps.GinMode)
	r := gin.Default()
	r.Use(middleware.CORS(deps.CORSOrigins))

	api := r.Group("/api")
	{
		api.GET("/health", deps.HealthHandler.Check)
		api.POST("/auth/login", deps.AuthHandler.Login)

		protected := api.Group("")
		protected.Use(middleware.AuthRequired(deps.TokenService))
		{
			protected.GET("/auth/me", deps.AuthHandler.Me)
			protected.PUT("/auth/password", deps.AuthHandler.ChangePassword)

			protected.GET("/dashboard/summary", deps.DashboardHandler.Summary)

			protected.GET("/groups", deps.MonitorGroupHandler.List)
			protected.POST("/groups", deps.MonitorGroupHandler.Create)
			protected.PUT("/groups/:id", deps.MonitorGroupHandler.Update)
			protected.DELETE("/groups/:id", deps.MonitorGroupHandler.Delete)

			protected.GET("/monitors", deps.MonitorHandler.List)
			protected.POST("/monitors", deps.MonitorHandler.Create)
			protected.GET("/monitors/:id", deps.MonitorHandler.Get)
			protected.PUT("/monitors/:id", deps.MonitorHandler.Update)
			protected.DELETE("/monitors/:id", deps.MonitorHandler.Delete)
			protected.POST("/monitors/:id/toggle", deps.MonitorHandler.Toggle)
			protected.POST("/monitors/:id/check", deps.MonitorHandler.CheckNow)
			protected.GET("/monitors/:id/stats", deps.MonitorHandler.Stats)
			protected.GET("/monitors/:id/checks", deps.MonitorHandler.Checks)

			protected.GET("/incidents", deps.IncidentHandler.List)

			admin := protected.Group("/users")
			admin.Use(middleware.AdminOnly())
			{
				admin.GET("", deps.AuthHandler.ListUsers)
				admin.POST("", deps.AuthHandler.CreateUser)
				admin.DELETE("/:id", deps.AuthHandler.DeleteUser)
			}
		}
	}

	return r
}
