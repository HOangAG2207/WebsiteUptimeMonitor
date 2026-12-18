import { useCallback, useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import {
  Activity,
  AlertTriangle,
  CheckCircle2,
  Clock,
  ExternalLink,
  Folder,
  Lock,
  Pause,
  Pencil,
  Play,
  Plus,
  RefreshCw,
  Search,
  ShieldAlert,
  Trash2,
  XCircle,
} from "lucide-react";
import { api } from "@/lib/api";
import type { DashboardSummary, Monitor, MonitorFormValues } from "@/types";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { HeartbeatBar } from "@/components/HeartbeatBar";
import { MonitorDialog } from "@/components/MonitorDialog";
import { useLocale } from "@/context/LocaleContext";
import { formatRelativeTime, getSSLStatus } from "@/lib/utils";

export function DashboardPage() {
  const { locale, t } = useLocale();
  const [summary, setSummary] = useState<DashboardSummary | null>(null);
  const [monitors, setMonitors] = useState<Monitor[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [checkingId, setCheckingId] = useState<number | null>(null);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<"all" | "up" | "down" | "paused" | "ssl_warning">("all");
  const [groupFilter, setGroupFilter] = useState<string>("__all__");
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editingMonitor, setEditingMonitor] = useState<Monitor | null>(null);

  const loadData = useCallback(async (silent = false) => {
    if (!silent) setRefreshing(true);
    try {
      const [sumRes, monRes] = await Promise.all([
        api.dashboardSummary(),
        api.listMonitors(),
      ]);
      setSummary(sumRes);
      setMonitors(monRes.monitors);
    } catch (err) {
      console.error("Failed to load dashboard:", err);
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    loadData();
    const timer = setInterval(() => loadData(true), 15000);
    return () => clearInterval(timer);
  }, [loadData]);

  const existingGroups = useMemo(() => {
    const set = new Set<string>();
    monitors.forEach((m) => {
      if (m.group_name?.trim()) set.add(m.group_name.trim());
    });
    return Array.from(set).sort((a, b) => a.localeCompare(b));
  }, [monitors]);

  const hasUngrouped = useMemo(
    () => monitors.some((m) => !m.group_name?.trim()),
    [monitors]
  );

  const filteredMonitors = useMemo(() => {
    const q = search.trim().toLowerCase();
    return monitors.filter((m) => {
      if (statusFilter === "paused" && m.is_active) return false;
      if (statusFilter === "up" && (!m.is_active || m.current_status !== "up")) return false;
      if (statusFilter === "down" && (!m.is_active || m.current_status !== "down")) return false;
      if (statusFilter === "ssl_warning") {
        const ssl = getSSLStatus(m.check_ssl, m.ssl_days_left, m.ssl_warning_days);
        if (ssl !== "warning" && ssl !== "expired") return false;
      }
      if (groupFilter === "__ungrouped__" && m.group_name?.trim()) return false;
      if (
        groupFilter !== "__all__" &&
        groupFilter !== "__ungrouped__" &&
        (m.group_name?.trim() || "") !== groupFilter
      ) {
        return false;
      }
      if (!q) return true;
      return (
        m.name.toLowerCase().includes(q) ||
        m.url.toLowerCase().includes(q) ||
        (m.group_name || "").toLowerCase().includes(q)
      );
    });
  }, [monitors, search, statusFilter, groupFilter]);

  const groupedMonitors = useMemo(() => {
    const map = new Map<string, Monitor[]>();
    filteredMonitors.forEach((m) => {
      const key = m.group_name?.trim() || "";
      const list = map.get(key) ?? [];
      list.push(m);
      map.set(key, list);
    });
    return Array.from(map.entries()).sort(([a], [b]) => {
      if (!a) return 1;
      if (!b) return -1;
      return a.localeCompare(b);
    });
  }, [filteredMonitors]);

  const showGroupHeaders = existingGroups.length > 0 && groupFilter === "__all__";

  const handleSaveMonitor = async (values: MonitorFormValues) => {
    if (editingMonitor) {
      await api.updateMonitor(editingMonitor.id, values);
    } else {
      await api.createMonitor(values);
    }
    await loadData(true);
  };

  const handleCheckNow = async (id: number) => {
    setCheckingId(id);
    try {
      await api.checkMonitorNow(id);
      await loadData(true);
    } finally {
      setCheckingId(null);
    }
  };

  const handleToggle = async (id: number) => {
    await api.toggleMonitor(id);
    await loadData(true);
  };

  const handleDelete = async (m: Monitor) => {
    if (!window.confirm(t("dashboard.confirmDelete", { name: m.name }))) {
      return;
    }
    await api.deleteMonitor(m.id);
    await loadData(true);
  };

  return (
    <div className="space-y-5 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-0.5 min-w-0">
          <h1 className="text-xl sm:text-2xl font-bold tracking-tight">{t("dashboard.title")}</h1>
          <p className="text-sm text-muted-foreground">{t("dashboard.subtitle")}</p>
        </div>

        <div className="flex flex-wrap items-center gap-2 shrink-0">
          <Button variant="outline" size="sm" onClick={() => loadData()} disabled={refreshing}>
            <RefreshCw className={`h-4 w-4 ${refreshing ? "animate-spin" : ""}`} />
            {t("common.refresh")}
          </Button>
          <Button
            size="sm"
            onClick={() => {
              setEditingMonitor(null);
              setDialogOpen(true);
            }}
          >
            <Plus className="h-4 w-4" />
            {t("dashboard.addWebsite")}
          </Button>
        </div>
      </div>

      {/* Ongoing Incident Banner */}
      {summary && summary.ongoing_incidents_count > 0 && (
        <div className="flex flex-col gap-2.5 sm:flex-row sm:items-center sm:justify-between rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-red-500 dark:text-red-400">
          <div className="flex items-center gap-2.5">
            <AlertTriangle className="h-5 w-5 shrink-0" />
            <span className="text-sm font-medium">
              {t("dashboard.ongoingBannerPrefix")}{" "}
              <strong>{summary.ongoing_incidents_count}</strong>{" "}
              {t("dashboard.ongoingBannerSuffix")}
            </span>
          </div>
          <Button variant="outline" size="sm" asChild className="self-start sm:self-auto border-red-500/40 text-red-500 dark:text-red-400 hover:bg-red-500/20">
            <Link to="/incidents">{t("dashboard.viewIncidents")}</Link>
          </Button>
        </div>
      )}

      {/* SSL Expiring Soon Banner */}
      {summary && summary.ssl_expiring_soon_count > 0 && (
        <div className="flex flex-col gap-2.5 sm:flex-row sm:items-center sm:justify-between rounded-xl border border-amber-500/40 bg-amber-500/10 px-4 py-3 text-amber-600 dark:text-amber-400">
          <div className="flex items-center gap-2.5">
            <ShieldAlert className="h-5 w-5 shrink-0" />
            <span className="text-sm font-medium">
              {t("dashboard.sslBannerPrefix")}{" "}
              <strong>{summary.ssl_expiring_soon_count}</strong>{" "}
              {t("dashboard.sslBannerSuffix")}
            </span>
          </div>
          <Button
            variant="outline"
            size="sm"
            onClick={() =>
              setStatusFilter((prev) => (prev === "ssl_warning" ? "all" : "ssl_warning"))
            }
            className="self-start sm:self-auto border-amber-500/40 text-amber-600 dark:text-amber-400 hover:bg-amber-500/20"
          >
            {t("dashboard.sslFilterAction")}
          </Button>
        </div>
      )}

      {/* KPI Cards */}
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 sm:gap-4 lg:grid-cols-5">
        <Card>
          <CardContent className="p-4">
            <div className="flex items-center justify-between gap-2 text-xs sm:text-sm font-medium text-muted-foreground">
              <span className="truncate">{t("dashboard.kpiTotal")}</span>
              <Activity className="h-4 w-4 text-primary shrink-0" />
            </div>
            <div className="mt-2 text-xl sm:text-2xl font-bold">{summary?.total_monitors ?? 0}</div>
            <p className="mt-1 text-xs text-muted-foreground truncate">
              {t("dashboard.kpiPausedSub", { count: summary?.paused_count ?? 0 })}
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-4">
            <div className="flex items-center justify-between gap-2 text-xs sm:text-sm font-medium text-muted-foreground">
              <span className="truncate">{t("dashboard.kpiUp")}</span>
              <CheckCircle2 className="h-4 w-4 text-emerald-500 shrink-0" />
            </div>
            <div className="mt-2 text-xl sm:text-2xl font-bold text-emerald-500 dark:text-emerald-400">
              {summary?.up_count ?? 0}
            </div>
            <p className="mt-1 text-xs text-muted-foreground truncate">{t("dashboard.kpiUpSub")}</p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-4">
            <div className="flex items-center justify-between gap-2 text-xs sm:text-sm font-medium text-muted-foreground">
              <span className="truncate">{t("dashboard.kpiDown")}</span>
              <XCircle className="h-4 w-4 text-red-500 shrink-0" />
            </div>
            <div className="mt-2 text-xl sm:text-2xl font-bold text-red-500 dark:text-red-400">
              {summary?.down_count ?? 0}
            </div>
            <p className="mt-1 text-xs text-muted-foreground truncate">
              {t("dashboard.kpiDownSub", { count: summary?.ongoing_incidents_count ?? 0 })}
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-4">
            <div className="flex items-center justify-between gap-2 text-xs sm:text-sm font-medium text-muted-foreground">
              <span className="truncate">{t("dashboard.kpiUptime24h")}</span>
              <CheckCircle2 className="h-4 w-4 text-sky-400 shrink-0" />
            </div>
            <div className="mt-2 text-xl sm:text-2xl font-bold">
              {summary ? `${summary.overall_uptime_24h.toFixed(2)}%` : "—"}
            </div>
            <p className="mt-1 text-xs text-muted-foreground truncate">{t("dashboard.kpiUptimeSub")}</p>
          </CardContent>
        </Card>

        <Card className="col-span-2 sm:col-span-2 lg:col-span-1">
          <CardContent className="p-4">
            <div className="flex items-center justify-between gap-2 text-xs sm:text-sm font-medium text-muted-foreground">
              <span className="truncate">{t("dashboard.kpiAvgResponse")}</span>
              <Clock className="h-4 w-4 text-amber-400 shrink-0" />
            </div>
            <div className="mt-2 text-xl sm:text-2xl font-bold">
              {summary ? `${summary.avg_response_time_ms} ms` : "—"}
            </div>
            <p
              className={`mt-1 text-xs truncate font-medium ${
                summary?.ssl_expiring_soon_count
                  ? "text-amber-500 dark:text-amber-400"
                  : "text-emerald-600 dark:text-emerald-400"
              }`}
            >
              {summary?.ssl_expiring_soon_count
                ? t("dashboard.kpiSslExpiring", { count: summary.ssl_expiring_soon_count })
                : t("dashboard.kpiSslValid")}
            </p>
          </CardContent>
        </Card>
      </div>

      {/* Filter Toolbar */}
      <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
        <div className="flex flex-col gap-2 sm:flex-row sm:items-center w-full lg:max-w-xl">
          <div className="relative flex-1">
            <Search className="absolute left-3 top-3 h-4 w-4 text-muted-foreground" />
            <Input
              placeholder={t("dashboard.searchPlaceholder")}
              className="pl-9"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>

          {existingGroups.length > 0 && (
            <div className="relative sm:w-48 shrink-0">
              <Folder className="pointer-events-none absolute left-3 top-3 h-4 w-4 text-muted-foreground" />
              <select
                value={groupFilter}
                onChange={(e) => setGroupFilter(e.target.value)}
                aria-label={t("dashboard.allGroups")}
                className="flex h-10 w-full rounded-lg border border-input bg-background pl-9 pr-3 py-1.5 text-sm shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                <option value="__all__">{t("dashboard.allGroups")}</option>
                {existingGroups.map((g) => (
                  <option key={g} value={g}>
                    {g}
                  </option>
                ))}
                {hasUngrouped && (
                  <option value="__ungrouped__">{t("dashboard.ungrouped")}</option>
                )}
              </select>
            </div>
          )}
        </div>

        <div className="flex flex-wrap items-center gap-1.5">
          {(["all", "up", "down", "paused", "ssl_warning"] as const).map((key) => {
            const labels = {
              all: t("common.all"),
              up: t("common.up"),
              down: t("common.down"),
              paused: t("common.paused"),
              ssl_warning: t("dashboard.sslFilterLabel"),
            };
            return (
              <Button
                key={key}
                size="sm"
                variant={statusFilter === key ? "default" : "outline"}
                onClick={() => setStatusFilter(key)}
              >
                {labels[key]}
              </Button>
            );
          })}
        </div>
      </div>

      {/* Monitor List */}
      {loading ? (
        <Card>
          <CardContent className="py-12 text-center text-sm text-muted-foreground">
            {t("dashboard.loading")}
          </CardContent>
        </Card>
      ) : filteredMonitors.length === 0 ? (
        <Card>
          <CardContent className="py-12 text-center space-y-3">
            <p className="text-sm text-muted-foreground">
              {monitors.length === 0
                ? t("dashboard.emptyNoMonitors")
                : t("dashboard.emptyNoMatch")}
            </p>
            {monitors.length === 0 && (
              <Button
                size="sm"
                onClick={() => {
                  setEditingMonitor(null);
                  setDialogOpen(true);
                }}
              >
                <Plus className="h-4 w-4" />
                {t("dashboard.addFirstWebsite")}
              </Button>
            )}
          </CardContent>
        </Card>
      ) : (
        <div className="space-y-5">
          {groupedMonitors.map(([groupKey, groupItems]) => (
            <div key={groupKey || "__ungrouped__"} className="space-y-3">
              {showGroupHeaders && (
                <div className="flex items-center gap-2 px-1">
                  <Folder className="h-4 w-4 text-primary shrink-0" />
                  <h2 className="text-sm font-semibold tracking-tight">
                    {groupKey || t("dashboard.ungrouped")}
                  </h2>
                  <span className="rounded-full bg-secondary px-2 py-0.5 text-xs font-medium text-muted-foreground">
                    {groupItems.length}
                  </span>
                </div>
              )}

              <div className="space-y-3">
                {groupItems.map((m) => {
                  const statusBadge = !m.is_active ? (
                    <Badge variant="secondary">{t("common.paused")}</Badge>
                  ) : m.current_status === "up" ? (
                    <Badge variant="success">{t("common.up")}</Badge>
                  ) : m.current_status === "down" ? (
                    <Badge variant="destructive">{t("common.down")}</Badge>
                  ) : (
                    <Badge variant="warning">{t("common.pending")}</Badge>
                  );

                  const warnDays = m.ssl_warning_days > 0 ? m.ssl_warning_days : 14;
                  const sslStatus = getSSLStatus(m.check_ssl, m.ssl_days_left, warnDays);

                  return (
                    <Card key={m.id} className="transition-colors hover:border-primary/40">
                      <CardContent className="p-4 flex flex-col gap-3.5 lg:flex-row lg:items-center lg:justify-between">
                        {/* Left: Info */}
                        <div className="min-w-0 flex-1 space-y-1.5">
                          <div className="flex flex-wrap items-center gap-2">
                            {statusBadge}
                            <Link
                              to={`/monitors/${m.id}`}
                              className="font-semibold text-base hover:text-primary transition-colors truncate max-w-full"
                            >
                              {m.name}
                            </Link>
                            {!showGroupHeaders && m.group_name?.trim() && (
                              <Badge variant="secondary" className="text-[11px] px-2 py-0.5">
                                <Folder className="h-3 w-3" />
                                {m.group_name}
                              </Badge>
                            )}
                            {sslStatus !== "none" && (
                              <Badge
                                variant={
                                  sslStatus === "expired"
                                    ? "destructive"
                                    : sslStatus === "warning"
                                    ? "warning"
                                    : "success"
                                }
                                title={t("dashboard.sslWarningTooltip", { days: warnDays })}
                                className="text-[11px] px-2 py-0.5"
                              >
                                <Lock className="h-3 w-3" />
                                {sslStatus === "expired"
                                  ? t("dashboard.sslExpired")
                                  : `SSL ${m.ssl_days_left}d`}
                              </Badge>
                            )}
                            {m.keyword && (
                              <Badge variant="outline" className="text-[11px] px-2 py-0.5 max-w-[200px] truncate">
                                Keyword: {m.keyword}
                              </Badge>
                            )}
                          </div>

                          <div className="flex flex-wrap items-center gap-x-2.5 gap-y-1 text-xs sm:text-sm text-muted-foreground">
                            <a
                              href={m.url}
                              target="_blank"
                              rel="noreferrer"
                              className="inline-flex items-center gap-1 hover:text-foreground truncate max-w-full sm:max-w-md"
                            >
                              <span className="truncate">{m.url}</span>
                              <ExternalLink className="h-3 w-3 shrink-0" />
                            </a>
                            <span className="hidden sm:inline">•</span>
                            <span>{t("dashboard.everyInterval", { seconds: m.interval_seconds })}</span>
                            <span>•</span>
                            <span>
                              {t("dashboard.checkedLabel", {
                                time: formatRelativeTime(m.last_checked_at, locale),
                              })}
                            </span>
                          </div>

                          {m.current_status === "down" && m.last_error && (
                            <p className="text-xs sm:text-sm text-red-400 truncate max-w-full lg:max-w-2xl">
                              {t("dashboard.errorLabel", { error: m.last_error })}
                            </p>
                          )}
                        </div>

                        {/* Middle: Heartbeat + Metrics */}
                        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between lg:justify-end lg:gap-4 pt-2 lg:pt-0 border-t lg:border-t-0">
                          <div className="flex flex-col items-start lg:items-end min-w-0">
                            <HeartbeatBar points={m.recent_heartbeats} slots={30} />
                            <div className="mt-1.5 flex items-center gap-3 text-xs text-muted-foreground">
                              <span>
                                24h:{" "}
                                <strong className="text-foreground">
                                  {m.uptime_24h !== null && m.uptime_24h !== undefined
                                    ? `${m.uptime_24h.toFixed(2)}%`
                                    : "—"}
                                </strong>
                              </span>
                              <span>
                                Latency:{" "}
                                <strong className="text-foreground">
                                  {m.last_checked_at ? `${m.last_response_time_ms} ms` : "—"}
                                </strong>
                              </span>
                            </div>
                          </div>

                          {/* Actions */}
                          <div className="flex items-center gap-1.5 shrink-0">
                            <Button
                              variant="outline"
                              size="icon"
                              title={t("dashboard.actionCheckNow")}
                              disabled={checkingId === m.id}
                              onClick={() => handleCheckNow(m.id)}
                            >
                              <RefreshCw
                                className={`h-4 w-4 ${checkingId === m.id ? "animate-spin" : ""}`}
                              />
                            </Button>
                            <Button
                              variant="outline"
                              size="icon"
                              title={m.is_active ? t("dashboard.actionPause") : t("dashboard.actionResume")}
                              onClick={() => handleToggle(m.id)}
                            >
                              {m.is_active ? <Pause className="h-4 w-4" /> : <Play className="h-4 w-4" />}
                            </Button>
                            <Button
                              variant="outline"
                              size="icon"
                              title={t("dashboard.actionEdit")}
                              onClick={() => {
                                setEditingMonitor(m);
                                setDialogOpen(true);
                              }}
                            >
                              <Pencil className="h-4 w-4" />
                            </Button>
                            <Button
                              variant="outline"
                              size="icon"
                              title={t("dashboard.actionDelete")}
                              className="text-red-400 hover:text-red-300"
                              onClick={() => handleDelete(m)}
                            >
                              <Trash2 className="h-4 w-4" />
                            </Button>
                          </div>
                        </div>
                      </CardContent>
                    </Card>
                  );
                })}
              </div>
            </div>
          ))}
        </div>
      )}

      <MonitorDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        initial={editingMonitor}
        existingGroups={existingGroups}
        onSubmit={handleSaveMonitor}
      />
    </div>
  );
}
