package handler

import (
	"net/http"
	"time"

	"github.com/gin-gonic/gin"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/repository"
)

type HealthHandler struct {
	health repository.HealthChecker
}

func NewHealthHandler(health repository.HealthChecker) *HealthHandler {
	return &HealthHandler{health: health}
}

func (h *HealthHandler) Check(c *gin.Context) {
	if err := h.health.Ping(c.Request.Context()); err != nil {
		c.JSON(http.StatusServiceUnavailable, gin.H{
			"status":   "unhealthy",
			"database": "disconnected",
			"time":     time.Now().UTC(),
		})
		return
	}
	c.JSON(http.StatusOK, gin.H{
		"status":   "ok",
		"database": "connected",
		"time":     time.Now().UTC(),
	})
}
