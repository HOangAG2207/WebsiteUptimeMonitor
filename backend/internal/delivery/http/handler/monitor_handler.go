package handler

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/delivery/http/middleware"
	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/usecase"
)

type MonitorHandler struct {
	monitorUC *usecase.MonitorUseCase
}

func NewMonitorHandler(monitorUC *usecase.MonitorUseCase) *MonitorHandler {
	return &MonitorHandler{monitorUC: monitorUC}
}

type monitorRequest struct {
	Name            string `json:"name" binding:"required,max=120"`
	GroupID         *uint  `json:"group_id"`
	GroupName       string `json:"group_name" binding:"max=80"`
	URL             string `json:"url" binding:"required,max=2048"`
	Method          string `json:"method"`
	ExpectedStatus  int    `json:"expected_status"`
	IntervalSeconds int    `json:"interval_seconds"`
	TimeoutSeconds  int    `json:"timeout_seconds"`
	Keyword         string `json:"keyword"`
	CheckSSL        *bool  `json:"check_ssl"`
	SSLWarningDays  int    `json:"ssl_warning_days"`
	IsActive        *bool  `json:"is_active"`
}

func (r monitorRequest) toInput() usecase.MonitorInput {
	return usecase.MonitorInput{
		Name:            r.Name,
		GroupID:         r.GroupID,
		GroupName:       r.GroupName,
		URL:             r.URL,
		Method:          r.Method,
		ExpectedStatus:  r.ExpectedStatus,
		IntervalSeconds: r.IntervalSeconds,
		TimeoutSeconds:  r.TimeoutSeconds,
		Keyword:         r.Keyword,
		CheckSSL:        r.CheckSSL,
		SSLWarningDays:  r.SSLWarningDays,
		IsActive:        r.IsActive,
	}
}

func (h *MonitorHandler) List(c *gin.Context) {
	items, err := h.monitorUC.List(c.Request.Context())
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"monitors": items})
}

func (h *MonitorHandler) Create(c *gin.Context) {
	var req monitorRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "name and valid url are required"})
		return
	}

	actorID := c.GetUint(middleware.ContextUserIDKey)
	monitor, err := h.monitorUC.Create(c.Request.Context(), actorID, req.toInput())
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusCreated, gin.H{"monitor": monitor})
}

func (h *MonitorHandler) Get(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid monitor id"})
		return
	}

	monitor, err := h.monitorUC.Get(c.Request.Context(), uint(id))
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"monitor": monitor})
}

func (h *MonitorHandler) Update(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid monitor id"})
		return
	}

	var req monitorRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "name and valid url are required"})
		return
	}

	monitor, err := h.monitorUC.Update(c.Request.Context(), uint(id), req.toInput())
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"monitor": monitor})
}

func (h *MonitorHandler) Delete(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid monitor id"})
		return
	}

	if err := h.monitorUC.Delete(c.Request.Context(), uint(id)); err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "monitor deleted"})
}

func (h *MonitorHandler) Toggle(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid monitor id"})
		return
	}

	monitor, err := h.monitorUC.Toggle(c.Request.Context(), uint(id))
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"monitor": monitor})
}

func (h *MonitorHandler) CheckNow(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid monitor id"})
		return
	}

	result, monitor, err := h.monitorUC.CheckNow(c.Request.Context(), uint(id))
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{
		"result":  result,
		"monitor": monitor,
	})
}

func (h *MonitorHandler) Stats(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid monitor id"})
		return
	}

	rangeParam := c.DefaultQuery("range", "24h")
	stats, err := h.monitorUC.Stats(c.Request.Context(), uint(id), rangeParam)
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, stats)
}

func (h *MonitorHandler) Checks(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid monitor id"})
		return
	}

	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "50"))
	checks, err := h.monitorUC.Checks(c.Request.Context(), uint(id), limit)
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"checks": checks})
}
