package handler

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/usecase"
)

type MonitorGroupHandler struct {
	groupUC *usecase.MonitorGroupUseCase
}

func NewMonitorGroupHandler(groupUC *usecase.MonitorGroupUseCase) *MonitorGroupHandler {
	return &MonitorGroupHandler{groupUC: groupUC}
}

type monitorGroupRequest struct {
	Name      string `json:"name" binding:"required,max=80"`
	SortOrder int    `json:"sort_order"`
}

func (h *MonitorGroupHandler) List(c *gin.Context) {
	groups, err := h.groupUC.List(c.Request.Context())
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"groups": groups})
}

func (h *MonitorGroupHandler) Create(c *gin.Context) {
	var req monitorGroupRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "group name is required (max 80 chars)"})
		return
	}

	group, err := h.groupUC.Create(c.Request.Context(), usecase.MonitorGroupInput{
		Name:      req.Name,
		SortOrder: req.SortOrder,
	})
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusCreated, gin.H{"group": group})
}

func (h *MonitorGroupHandler) Update(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid group id"})
		return
	}

	var req monitorGroupRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "group name is required (max 80 chars)"})
		return
	}

	group, err := h.groupUC.Update(c.Request.Context(), uint(id), usecase.MonitorGroupInput{
		Name:      req.Name,
		SortOrder: req.SortOrder,
	})
	if err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"group": group})
}

func (h *MonitorGroupHandler) Delete(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid group id"})
		return
	}

	if err := h.groupUC.Delete(c.Request.Context(), uint(id)); err != nil {
		respondDomainError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "group deleted"})
}
