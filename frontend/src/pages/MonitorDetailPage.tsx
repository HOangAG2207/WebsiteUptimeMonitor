import { useCallback, useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import {
  ArrowLeft,
  CheckCircle2,
  Clock,
  ExternalLink,
  Folder,
  Lock,
  RefreshCw,
  SearchCode,
  XCircle,
} from "lucide-react";
import {
  Area,
  AreaChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { api } from "@/lib/api";
import type { CheckResult, Incident, Monitor, MonitorStats } from "@/types";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useLocale } from "@/context/LocaleContext";
import { formatDateTime, formatDuration, getDateLocale, getSSLStatus } from "@/lib/utils";

export function MonitorDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { locale, t } = useLocale();
  const monitorId = Number(id);

  const [monitor, setMonitor] = useState<Monitor | null>(null);
  const [range, setRange] = useState<"24h" | "7d" | "30d">("24h");
  const [stats, setStats] = useState<MonitorStats | null>(null);
  const [checks, setChecks] = useState<CheckResult[]>([]);
  const [incidents, setIncidents] = useState<Incident[]>([]);
  const [loading, setLoading] = useState(true);
  const [checking, setChecking] = useState(false);

  const loadAll = useCallback(async () => {
    if (!monitorId) return;
    try {
      const [mRes, sRes, cRes, iRes] = await Promise.all([
        api.getMonitor(monitorId),
        api.getMonitorStats(monitorId, range),
        api.getMonitorChecks(monitorId, 50),
        api.listIncidents({ monitor_id: monitorId, limit: 30 }),
      ]);
      setMonitor(mRes.monitor);
      setStats(sRes);
      setChecks(cRes.checks);
      setIncidents(iRes.incidents);
    } catch (err) {
      console.error("Failed to load monitor details:", err);
    } finally {
      setLoading(false);
    }
  }, [monitorId, range]);

  useEffect(() => {
    loadAll();
  }, [loadAll]);

  const handleCheckNow = async () => {
    setChecking(true);
    try {
      await api.checkMonitorNow(monitorId);
      await loadAll();
    } finally {
      setChecking(false);
    }
  };

  if (loading) {
    return <div className="py-16 text-center text-base text-muted-foreground">{t("detail.loading")}</div>;
  }

  if (!monitor) {
    return (
      <div className="py-16 text-center space-y-4">
        <p className="text-base text-muted-foreground">{t("detail.notFound")}</p>
        <Button variant="outline" asChild>
          <Link to="/">{t("detail.backToDashboard")}</Link>
        </Button>
      </div>
    );
  }

  const dateLocale = getDateLocale(locale);
  const warnDays = monitor.ssl_warning_days > 0 ? monitor.ssl_warning_days : 14;
  const sslStatus = getSSLStatus(monitor.check_ssl, monitor.ssl_days_left, warnDays);
  const chartData = (stats?.series ?? []).map((pt) => {
    const d = new Date(pt.timestamp);
    const label =
      range === "24h"
        ? d.toLocaleTimeString(dateLocale, { hour: "2-digit", minute: "2-digit" })
        : d.toLocaleDateString(dateLocale, { day: "2-digit", month: "2-digit" });
    return {
      ...pt,
      label,
    };
  });

  return (
    <div className="space-y-5 sm:space-y-6">
      {/* Top Bar */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-1 min-w-0">
          <Link
            to="/"
            className="inline-flex items-center gap-1 text-xs sm:text-sm text-muted-foreground hover:text-foreground"
          >
            <ArrowLeft className="h-3.5 w-3.5" /> {t("detail.backToDashboard")}
          </Link>
          <div className="flex flex-wrap items-center gap-2">
            <h1 className="text-xl sm:text-2xl font-bold tracking-tight break-words">{monitor.name}</h1>
            {!monitor.is_active ? (
              <Badge variant="secondary">{t("common.paused")}</Badge>
            ) : monitor.current_status === "up" ? (
              <Badge variant="success">{t("common.up")}</Badge>
            ) : monitor.current_status === "down" ? (
              <Badge variant="destructive">{t("common.down")}</Badge>
            ) : (
              <Badge variant="warning">{t("common.pending")}</Badge>
            )}
            {monitor.group_name?.trim() && (
              <Badge variant="secondary" className="text-xs">
                <Folder className="h-3 w-3" />
                {monitor.group_name}
              </Badge>
            )}
          </div>
          <a
            href={monitor.url}
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center gap-1 text-xs sm:text-sm text-muted-foreground hover:text-foreground break-all sm:break-normal"
          >
            <span>{monitor.method} {monitor.url}</span>
            <ExternalLink className="h-3.5 w-3.5 shrink-0" />
          </a>
        </div>

        <Button size="sm" onClick={handleCheckNow} disabled={checking} className="self-start sm:self-auto shrink-0">
          <RefreshCw className={`h-4 w-4 ${checking ? "animate-spin" : ""}`} />
          {t("detail.checkNow")}
        </Button>
      </div>

      {/* Timeframe Switcher */}
      <div className="flex flex-col gap-2.5 sm:flex-row sm:items-center sm:justify-between">
        <h2 className="text-sm font-medium text-muted-foreground">{t("detail.statsHeading")}</h2>
        <Tabs value={range} onValueChange={(v) => setRange(v as "24h" | "7d" | "30d")} className="w-full sm:w-auto">
          <TabsList className="w-full sm:w-auto">
            <TabsTrigger value="24h" className="flex-1 sm:flex-initial">{t("detail.range24h")}</TabsTrigger>
            <TabsTrigger value="7d" className="flex-1 sm:flex-initial">{t("detail.range7d")}</TabsTrigger>
            <TabsTrigger value="30d" className="flex-1 sm:flex-initial">{t("detail.range30d")}</TabsTrigger>
          </TabsList>
        </Tabs>
      </div>

      {/* Stat Cards */}
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 sm:gap-4 lg:grid-cols-4">
        <Card>
          <CardContent className="p-4">
            <div className="flex items-center justify-between text-xs sm:text-sm font-medium text-muted-foreground">
              <span>{t("detail.uptimeRate", { range })}</span>
              <CheckCircle2 className="h-4 w-4 text-emerald-500 shrink-0" />
            </div>
            <div className="mt-2 text-xl sm:text-2xl font-bold">
              {stats ? `${stats.uptime_percentage.toFixed(2)}%` : "—"}
            </div>
            <p className="mt-1 text-xs text-muted-foreground">
              {t("detail.checksSummary", {
                up: stats?.up_checks ?? 0,
                down: stats?.down_checks ?? 0,
                total: stats?.total_checks ?? 0,
              })}
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-4">
            <div className="flex items-center justify-between text-xs sm:text-sm font-medium text-muted-foreground">
              <span>{t("detail.responseTime", { range })}</span>
              <Clock className="h-4 w-4 text-sky-400 shrink-0" />
            </div>
            <div className="mt-2 text-xl sm:text-2xl font-bold">{stats?.avg_response_ms ?? 0} ms</div>
            <p className="mt-1 text-xs text-muted-foreground">
              {t("detail.minMax", {
                min: stats?.min_response_ms ?? 0,
                max: stats?.max_response_ms ?? 0,
              })}
            </p>
          </CardContent>
        </Card>

        <Card
          className={
            sslStatus === "expired"
              ? "border-red-500/60"
              : sslStatus === "warning"
              ? "border-amber-500/60"
              : sslStatus === "valid"
              ? "border-sky-500/50"
              : undefined
          }
        >
          <CardContent className="p-4">
            <div className="flex items-center justify-between text-xs sm:text-sm font-medium text-muted-foreground">
              <span>{t("detail.sslCert")}</span>
              <Lock
                className={`h-4 w-4 shrink-0 ${
                  sslStatus === "expired"
                    ? "text-red-500"
                    : sslStatus === "warning"
                    ? "text-amber-500"
                    : sslStatus === "valid"
                    ? "text-sky-500"
                    : "text-muted-foreground"
                }`}
              />
            </div>
            <div className="mt-2 flex flex-wrap items-center gap-2">
              <span
                className={`text-xl sm:text-2xl font-bold ${
                  sslStatus === "expired"
                    ? "text-red-600 dark:text-red-400"
                    : sslStatus === "warning"
                    ? "text-amber-600 dark:text-amber-400"
                    : sslStatus === "valid"
                    ? "text-sky-600 dark:text-sky-400"
                    : ""
                }`}
              >
                {monitor.check_ssl && monitor.ssl_days_left !== null
                  ? sslStatus === "expired"
                    ? t("detail.sslStatusExpired")
                    : t("detail.daysLeft", { days: monitor.ssl_days_left })
                  : t("detail.sslDisabled")}
              </span>
              {sslStatus !== "none" && (
                <Badge
                  variant="outline"
                  className={`text-[11px] px-2 py-0.5 bg-transparent ${
                    sslStatus === "expired"
                      ? "border-red-500/70 text-red-600 dark:text-red-400"
                      : sslStatus === "warning"
                      ? "border-amber-500/70 text-amber-600 dark:text-amber-400"
                      : "border-sky-500/70 text-sky-600 dark:text-sky-400"
                  }`}
                >
                  {sslStatus === "expired"
                    ? t("detail.sslStatusExpired")
                    : sslStatus === "warning"
                    ? t("detail.sslStatusExpiring")
                    : t("detail.sslStatusValid")}
                </Badge>
              )}
            </div>
            <p className="mt-1 text-xs text-muted-foreground truncate">
              {monitor.ssl_expiry_at
                ? `${t("detail.sslExpires", {
                    date: new Date(monitor.ssl_expiry_at).toLocaleDateString(dateLocale),
                    issuer: monitor.ssl_issuer || "TLS",
                  })} • ${t("detail.sslWarnThreshold", { days: warnDays })}`
                : t("detail.sslNoInfo")}
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-4">
            <div className="flex items-center justify-between text-xs sm:text-sm font-medium text-muted-foreground">
              <span>{t("detail.keywordCheck")}</span>
              <SearchCode className="h-4 w-4 text-primary shrink-0" />
            </div>
            <div className="mt-2 text-base sm:text-lg font-semibold truncate">
              {monitor.keyword ? `"${monitor.keyword}"` : t("detail.notConfigured")}
            </div>
            <p className="mt-1 text-xs text-muted-foreground">
              {t("detail.expectedHttpInterval", {
                status: monitor.expected_status,
                interval: monitor.interval_seconds,
              })}
            </p>
          </CardContent>
        </Card>
      </div>

      {/* Response Time Chart */}
      <Card>
        <CardHeader>
          <CardTitle className="text-base">{t("detail.chartTitle")}</CardTitle>
          <CardDescription>{t("detail.chartDesc", { range })}</CardDescription>
        </CardHeader>
        <CardContent>
          {chartData.length === 0 ? (
            <div className="py-12 text-center text-sm text-muted-foreground">
              {t("detail.chartNoData", { range })}
            </div>
          ) : (
            <div className="h-60 sm:h-72 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={chartData} margin={{ top: 8, right: 12, left: 0, bottom: 0 }}>
                  <defs>
                    <linearGradient id="latencyGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#10b981" stopOpacity={0.35} />
                      <stop offset="95%" stopColor="#10b981" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
                  <XAxis dataKey="label" tick={{ fontSize: 12, fill: "hsl(var(--muted-foreground))" }} />
                  <YAxis
                    tick={{ fontSize: 12, fill: "hsl(var(--muted-foreground))" }}
                    unit="ms"
                    width={60}
                  />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: "hsl(var(--card))",
                      borderColor: "hsl(var(--border))",
                      borderRadius: "8px",
                      fontSize: "13px",
                    }}
                  />
                  <Area
                    type="monotone"
                    dataKey="avg_response_ms"
                    name={t("detail.chartSeriesName")}
                    stroke="#10b981"
                    strokeWidth={2}
                    fillOpacity={1}
                    fill="url(#latencyGrad)"
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          )}
        </CardContent>
      </Card>

      {/* Monitor Incidents */}
      <Card>
        <CardHeader>
          <CardTitle className="text-base">{t("detail.incidentsTitle")}</CardTitle>
        </CardHeader>
        <CardContent>
          {incidents.length === 0 ? (
            <p className="text-sm text-muted-foreground">{t("detail.noIncidents")}</p>
          ) : (
            <div className="space-y-2.5">
              {incidents.map((inc) => (
                <div
                  key={inc.id}
                  className="flex flex-col gap-1.5 sm:flex-row sm:items-center sm:justify-between rounded-lg border p-3.5 text-sm"
                >
                  <div className="space-y-1 min-w-0">
                    <div className="flex flex-wrap items-center gap-2">
                      {inc.status === "ongoing" ? (
                        <Badge variant="destructive">{t("detail.ongoing")}</Badge>
                      ) : (
                        <Badge variant="success">{t("detail.resolved")}</Badge>
                      )}
                      <span className="font-medium break-words">{inc.cause || t("common.cannotConnect")}</span>
                    </div>
                    <p className="text-xs text-muted-foreground">
                      {t("detail.startedAt", { time: formatDateTime(inc.started_at, locale) })}
                      {inc.resolved_at
                        ? t("detail.recoveredAt", { time: formatDateTime(inc.resolved_at, locale) })
                        : ""}
                    </p>
                  </div>
                  <span className="text-xs font-mono text-muted-foreground whitespace-nowrap">
                    {t("common.duration")}:{" "}
                    <strong className="text-foreground">{formatDuration(inc.duration_seconds)}</strong>
                  </span>
                </div>
              ))}
            </div>
          )}
        </CardContent>
      </Card>

      {/* Recent Check Logs */}
      <Card>
        <CardHeader>
          <CardTitle className="text-base">{t("detail.logsTitle")}</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="overflow-x-auto -mx-2 px-2">
            <table className="w-full min-w-[600px] text-sm">
              <thead>
                <tr className="border-b text-left text-xs text-muted-foreground">
                  <th className="pb-2.5 pr-4">{t("detail.colStatus")}</th>
                  <th className="pb-2.5 pr-4">{t("detail.colTime")}</th>
                  <th className="pb-2.5 pr-4">{t("detail.colHttp")}</th>
                  <th className="pb-2.5 pr-4">{t("detail.colLatency")}</th>
                  <th className="pb-2.5 pr-4">{t("detail.colKeyword")}</th>
                  <th className="pb-2.5">{t("detail.colNote")}</th>
                </tr>
              </thead>
              <tbody className="divide-y">
                {checks.map((c) => (
                  <tr key={c.id} className="hover:bg-muted/30">
                    <td className="py-2.5 pr-4">
                      {c.status === "up" ? (
                        <span className="inline-flex items-center gap-1 text-emerald-500 dark:text-emerald-400 font-medium text-xs sm:text-sm">
                          <CheckCircle2 className="h-3.5 w-3.5" /> UP
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 text-red-500 dark:text-red-400 font-medium text-xs sm:text-sm">
                          <XCircle className="h-3.5 w-3.5" /> DOWN
                        </span>
                      )}
                    </td>
                    <td className="py-2.5 pr-4 text-xs text-muted-foreground whitespace-nowrap">
                      {formatDateTime(c.checked_at, locale)}
                    </td>
                    <td className="py-2.5 pr-4 font-mono text-xs">{c.status_code || "—"}</td>
                    <td className="py-2.5 pr-4 font-mono text-xs">{c.response_time_ms} ms</td>
                    <td className="py-2.5 pr-4 text-xs">
                      {c.keyword_matched === null
                        ? "—"
                        : c.keyword_matched
                        ? t("detail.keywordMatched")
                        : t("detail.keywordNotMatched")}
                    </td>
                    <td className="py-2.5 text-xs text-red-400 max-w-md truncate">
                      {c.error_message || "—"}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
