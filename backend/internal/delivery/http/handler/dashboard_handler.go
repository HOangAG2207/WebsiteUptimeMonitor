package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/usecase"
)

type DashboardHandler struct {
	dashboardUC *usecase.DashboardUseCase
}

func NewDashboardHandler(dashboardUC *usecase.DashboardUseCase) *DashboardHandler {
	return &DashboardHandler{dashboardUC: dashboardUC}
}

func (h *DashboardHandler) Summary(c *gin.Context) {
	summary, err := h.dashboardUC.Summary(c.Request.Context())
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, summary)
}
