package handler

import (
	"net/http"
	"strconv"
	"strings"

	"github.com/gin-gonic/gin"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/usecase"
)

type IncidentHandler struct {
	incidentUC *usecase.IncidentUseCase
}

func NewIncidentHandler(incidentUC *usecase.IncidentUseCase) *IncidentHandler {
	return &IncidentHandler{incidentUC: incidentUC}
}

func (h *IncidentHandler) List(c *gin.Context) {
	statusFilter := c.DefaultQuery("status", "all")
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "100"))

	var monitorID *uint
	if raw := strings.TrimSpace(c.Query("monitor_id")); raw != "" {
		if parsed, err := strconv.ParseUint(raw, 10, 64); err == nil {
			val := uint(parsed)
			monitorID = &val
		}
	}

	incidents, err := h.incidentUC.List(c.Request.Context(), statusFilter, monitorID, limit)
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"incidents": incidents})
}
