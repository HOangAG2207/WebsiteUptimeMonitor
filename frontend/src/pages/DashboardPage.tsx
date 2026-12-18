import { useCallback, useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import {
  Activity,
  AlertTriangle,
  CheckCircle2,
  ChevronDown,
  Clock,
  ExternalLink,
  Folder,
  Layers,
  Plus,
  RefreshCw,
  Search,
  ShieldAlert,
  XCircle,
} from "lucide-react";
import { api } from "@/lib/api";
import type { DashboardSummary, Monitor, MonitorGroup } from "@/types";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { DownHistoryDialog } from "@/components/DownHistoryDialog";
import { SSLBadge } from "@/components/SSLBadge";
import { useLocale } from "@/context/LocaleContext";
import { formatRelativeTime, getSSLStatus } from "@/lib/utils";

export function DashboardPage() {
  const { locale, t } = useLocale();
  const [summary, setSummary] = useState<DashboardSummary | null>(null);
  const [monitors, setMonitors] = useState<Monitor[]>([]);
  const [groups, setGroups] = useState<MonitorGroup[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [checkingId, setCheckingId] = useState<number | null>(null);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<"all" | "up" | "down" | "paused" | "ssl_warning">("all");
  const [groupFilter, setGroupFilter] = useState<string>("__all__");
  const [expandedGroups, setExpandedGroups] = useState<Record<string, boolean>>({});
  const [detailMonitor, setDetailMonitor] = useState<Monitor | null>(null);

  const loadData = useCallback(async (silent = false) => {
    if (!silent) setRefreshing(true);
    try {
      const [sumRes, monRes, grpRes] = await Promise.all([
        api.dashboardSummary(),
        api.listMonitors(),
        api.listGroups(),
      ]);
      setSummary(sumRes);
      setMonitors(monRes.monitors);
      setGroups(grpRes.groups);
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

  const groupById = useMemo(() => {
    const map = new Map<number, MonitorGroup>();
    groups.forEach((g) => map.set(g.id, g));
    return map;
  }, [groups]);

  const hasUngrouped = useMemo(
    () => monitors.some((m) => !m.group_id),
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
      if (groupFilter === "__ungrouped__" && m.group_id) return false;
      if (
        groupFilter !== "__all__" &&
        groupFilter !== "__ungrouped__" &&
        String(m.group_id ?? "") !== groupFilter
      ) {
        return false;
      }
      if (!q) return true;
      const gName = m.group?.name || m.group_name || "";
      return (
        m.name.toLowerCase().includes(q) ||
        m.url.toLowerCase().includes(q) ||
        gName.toLowerCase().includes(q)
      );
    });
  }, [monitors, search, statusFilter, groupFilter]);

  const groupedMonitors = useMemo(() => {
    const map = new Map<string, { group: MonitorGroup | null; items: Monitor[] }>();
    filteredMonitors.forEach((m) => {
      const grp = m.group_id ? groupById.get(m.group_id) ?? m.group ?? null : null;
      const key = grp ? String(grp.id) : "__ungrouped__";
      const entry = map.get(key) ?? { group: grp, items: [] };
      entry.items.push(m);
      map.set(key, entry);
    });
    return Array.from(map.entries()).sort(([, a], [, b]) => {
      if (!a.group) return 1;
      if (!b.group) return -1;
      const orderDiff = (a.group.sort_order ?? 0) - (b.group.sort_order ?? 0);
      if (orderDiff !== 0) return orderDiff;
      return a.group.name.localeCompare(b.group.name);
    });
  }, [filteredMonitors, groupById]);

  const showGroupHeaders = groups.length > 0 && groupFilter === "__all__";

  const toggleGroupCollapse = (key: string) => {
    setExpandedGroups((prev) => ({ ...prev, [key]: !prev[key] }));
  };

  const allCollapsed =
    groupedMonitors.length > 0 &&
    groupedMonitors.every(([key]) => !expandedGroups[key]);

  const toggleAllGroups = () => {
    if (allCollapsed) {
      const next: Record<string, boolean> = {};
      groupedMonitors.forEach(([key]) => {
        next[key] = true;
      });
      setExpandedGroups(next);
    } else {
      setExpandedGroups({});
    }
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
          <Button size="sm" asChild>
            <Link to="/manage">
              <Layers className="h-4 w-4" />
              {t("nav.manage")}
            </Link>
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
                  ? "text-amber-600 dark:text-amber-400"
                  : "text-sky-600 dark:text-sky-400"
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

          {groups.length > 0 && (
            <div className="relative sm:w-48 shrink-0">
              <Folder className="pointer-events-none absolute left-3 top-3 h-4 w-4 text-muted-foreground" />
              <select
                value={groupFilter}
                onChange={(e) => setGroupFilter(e.target.value)}
                aria-label={t("dashboard.allGroups")}
                className="flex h-10 w-full rounded-lg border border-input bg-background pl-9 pr-3 py-1.5 text-sm shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                <option value="__all__">{t("dashboard.allGroups")}</option>
                {groups.map((g) => (
                  <option key={g.id} value={String(g.id)}>
                    {g.name}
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
              <Button size="sm" asChild>
                <Link to="/manage">
                  <Plus className="h-4 w-4" />
                  {t("dashboard.addFirstWebsite")}
                </Link>
              </Button>
            )}
          </CardContent>
        </Card>
      ) : (
        <div className="space-y-4">
          {showGroupHeaders && groupedMonitors.length > 0 && (
            <div className="flex justify-end">
              <Button variant="ghost" size="sm" onClick={toggleAllGroups} className="text-xs text-muted-foreground">
                <ChevronDown
                  className={`h-4 w-4 transition-transform duration-200 ${
                    allCollapsed ? "-rotate-90" : "rotate-0"
                  }`}
                />
                {allCollapsed ? t("dashboard.expandAll") : t("dashboard.collapseAll")}
              </Button>
            </div>
          )}

          {groupedMonitors.map(([groupKey, { group, items: groupItems }]) => {
            const isCollapsed = showGroupHeaders && !expandedGroups[groupKey];
            const upInGroup = groupItems.filter((m) => m.is_active && m.current_status === "up").length;
            const downInGroup = groupItems.filter((m) => m.is_active && m.current_status === "down").length;

            return (
              <div key={groupKey} className="space-y-3">
                {showGroupHeaders && (
                  <button
                    type="button"
                    onClick={() => toggleGroupCollapse(groupKey)}
                    aria-expanded={!isCollapsed}
                    className="flex w-full items-center justify-between gap-3 rounded-xl border bg-card/70 px-4 py-2.5 text-left transition-colors hover:bg-accent/60 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    <div className="flex items-center gap-2.5 min-w-0">
                      <ChevronDown
                        className={`h-4 w-4 text-muted-foreground shrink-0 transition-transform duration-200 ${
                          isCollapsed ? "-rotate-90" : "rotate-0"
                        }`}
                      />
                      <Folder
                        className={`h-4 w-4 shrink-0 ${
                          group ? "text-primary" : "text-muted-foreground"
                        }`}
                      />
                      <h2 className="text-sm font-semibold tracking-tight truncate">
                        {group ? group.name : t("dashboard.ungrouped")}
                      </h2>
                      <span className="rounded-full bg-secondary px-2 py-0.5 text-xs font-medium text-muted-foreground shrink-0">
                        {groupItems.length}
                      </span>
                    </div>

                    <div className="flex items-center gap-2 text-xs shrink-0">
                      <span className="font-medium text-emerald-600 dark:text-emerald-400">
                        {upInGroup} UP
                      </span>
                      {downInGroup > 0 && (
                        <span className="font-medium text-red-500 dark:text-red-400">
                          {downInGroup} DOWN
                        </span>
                      )}
                    </div>
                  </button>
                )}

                {!isCollapsed && (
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
                            <SSLBadge
                              checkSSL={m.check_ssl}
                              daysLeft={m.ssl_days_left}
                              warningDays={m.ssl_warning_days}
                              expiryAt={m.ssl_expiry_at}
                              issuer={m.ssl_issuer}
                            />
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

                        {/* Middle: Down count + Metrics */}
                        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between lg:justify-end lg:gap-4 pt-2 lg:pt-0 border-t lg:border-t-0">
                          <div className="flex flex-col items-start lg:items-end min-w-0">
                            {(() => {
                              const downCount =
                                m.down_count_24h ??
                                (m.recent_heartbeats?.filter((p) => p.status !== "up").length ?? 0);
                              const hasDowns = downCount > 0;
                              return (
                                <button
                                  type="button"
                                  onClick={() => setDetailMonitor(m)}
                                  title={t("dashboard.downCountTooltip")}
                                  className={`inline-flex items-center gap-1.5 rounded-lg border px-3 py-1.5 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring ${
                                    hasDowns
                                      ? "border-red-500/60 bg-red-500/10 text-red-600 dark:text-red-400 hover:bg-red-500/20"
                                      : "border-emerald-500/40 bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 hover:bg-emerald-500/20"
                                  }`}
                                >
                                  {hasDowns ? (
                                    <XCircle className="h-3.5 w-3.5 shrink-0" />
                                  ) : (
                                    <CheckCircle2 className="h-3.5 w-3.5 shrink-0" />
                                  )}
                                  <span>{t("dashboard.downCountLabel", { count: downCount })}</span>
                                </button>
                              );
                            })()}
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
                          </div>
                        </div>
                      </CardContent>
                    </Card>
                  );
                })}
                  </div>
                )}
              </div>
            );
          })}
        </div>
      )}
      <DownHistoryDialog
        monitor={detailMonitor}
        onOpenChange={(open) => {
          if (!open) setDetailMonitor(null);
        }}
      />
    </div>
  );
}
