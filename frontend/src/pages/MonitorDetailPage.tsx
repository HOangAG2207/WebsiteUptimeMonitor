import { useCallback, useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import {
  ArrowLeft,
  CheckCircle2,
  Clock,
  ExternalLink,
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
import { formatDateTime, formatDuration } from "@/lib/utils";

export function MonitorDetailPage() {
  const { id } = useParams<{ id: string }>();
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
    return <div className="py-16 text-center text-base text-muted-foreground">Đang tải chi tiết...</div>;
  }

  if (!monitor) {
    return (
      <div className="py-16 text-center space-y-4">
        <p className="text-base text-muted-foreground">Không tìm thấy monitor.</p>
        <Button variant="outline" asChild>
          <Link to="/">Quay lại Tổng quan</Link>
        </Button>
      </div>
    );
  }

  const chartData = (stats?.series ?? []).map((pt) => {
    const d = new Date(pt.timestamp);
    const label =
      range === "24h"
        ? d.toLocaleTimeString("vi-VN", { hour: "2-digit", minute: "2-digit" })
        : d.toLocaleDateString("vi-VN", { day: "2-digit", month: "2-digit" });
    return {
      ...pt,
      label,
    };
  });

  return (
    <div className="space-y-7">
      {/* Top Bar */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-1.5">
          <Link
            to="/"
            className="inline-flex items-center gap-1.5 text-sm text-muted-foreground hover:text-foreground"
          >
            <ArrowLeft className="h-4 w-4" /> Quay lại Tổng quan
          </Link>
          <div className="flex flex-wrap items-center gap-3">
            <h1 className="text-3xl font-bold tracking-tight">{monitor.name}</h1>
            {!monitor.is_active ? (
              <Badge variant="secondary">Tạm dừng</Badge>
            ) : monitor.current_status === "up" ? (
              <Badge variant="success">UP</Badge>
            ) : monitor.current_status === "down" ? (
              <Badge variant="destructive">DOWN</Badge>
            ) : (
              <Badge variant="warning">Đang chờ</Badge>
            )}
          </div>
          <a
            href={monitor.url}
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center gap-1.5 text-base text-muted-foreground hover:text-foreground"
          >
            {monitor.method} {monitor.url}
            <ExternalLink className="h-4 w-4" />
          </a>
        </div>

        <Button onClick={handleCheckNow} disabled={checking}>
          <RefreshCw className={`h-5 w-5 ${checking ? "animate-spin" : ""}`} />
          Kiểm tra ngay
        </Button>
      </div>

      {/* Timeframe Switcher */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2 className="text-base font-medium text-muted-foreground">Thống kê hiệu năng & Uptime</h2>
        <Tabs value={range} onValueChange={(v) => setRange(v as "24h" | "7d" | "30d")}>
          <TabsList>
            <TabsTrigger value="24h">24 giờ</TabsTrigger>
            <TabsTrigger value="7d">7 ngày</TabsTrigger>
            <TabsTrigger value="30d">30 ngày</TabsTrigger>
          </TabsList>
        </Tabs>
      </div>

      {/* Stat Cards */}
      <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Tỷ lệ Uptime ({range})</span>
              <CheckCircle2 className="h-5 w-5 text-emerald-500" />
            </div>
            <div className="mt-3 text-3xl font-bold">
              {stats ? `${stats.uptime_percentage.toFixed(2)}%` : "—"}
            </div>
            <p className="mt-1.5 text-sm text-muted-foreground">
              {stats?.up_checks ?? 0} UP / {stats?.down_checks ?? 0} DOWN ({stats?.total_checks ?? 0}{" "}
              lượt)
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Thời gian phản hồi ({range})</span>
              <Clock className="h-5 w-5 text-sky-400" />
            </div>
            <div className="mt-3 text-3xl font-bold">{stats?.avg_response_ms ?? 0} ms</div>
            <p className="mt-1.5 text-sm text-muted-foreground">
              Min {stats?.min_response_ms ?? 0} ms • Max {stats?.max_response_ms ?? 0} ms
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Chứng chỉ SSL</span>
              <Lock className="h-5 w-5 text-amber-400" />
            </div>
            <div className="mt-3 text-3xl font-bold">
              {monitor.check_ssl && monitor.ssl_days_left !== null
                ? `${monitor.ssl_days_left} ngày`
                : "Không bật / HTTP"}
            </div>
            <p className="mt-1.5 text-sm text-muted-foreground truncate">
              {monitor.ssl_expiry_at
                ? `Hết hạn: ${new Date(monitor.ssl_expiry_at).toLocaleDateString("vi-VN")} (${monitor.ssl_issuer || "TLS"})`
                : "Chưa có thông tin SSL"}
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Kiểm tra từ khóa</span>
              <SearchCode className="h-5 w-5 text-primary" />
            </div>
            <div className="mt-3 text-xl font-semibold truncate">
              {monitor.keyword ? `"${monitor.keyword}"` : "Không cấu hình"}
            </div>
            <p className="mt-1.5 text-sm text-muted-foreground">
              HTTP kỳ vọng: {monitor.expected_status} • Chu kỳ {monitor.interval_seconds}s
            </p>
          </CardContent>
        </Card>
      </div>

      {/* Response Time Chart */}
      <Card>
        <CardHeader>
          <CardTitle className="text-lg">Biểu đồ thời gian phản hồi (ms)</CardTitle>
          <CardDescription>Độ trễ trung bình theo khung thời gian ({range})</CardDescription>
        </CardHeader>
        <CardContent>
          {chartData.length === 0 ? (
            <div className="py-14 text-center text-base text-muted-foreground">
              Chưa có đủ dữ liệu kiểm tra trong khoảng {range}.
            </div>
          ) : (
            <div className="h-80 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={chartData} margin={{ top: 10, right: 16, left: 0, bottom: 0 }}>
                  <defs>
                    <linearGradient id="latencyGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#10b981" stopOpacity={0.35} />
                      <stop offset="95%" stopColor="#10b981" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
                  <XAxis dataKey="label" tick={{ fontSize: 13, fill: "hsl(var(--muted-foreground))" }} />
                  <YAxis
                    tick={{ fontSize: 13, fill: "hsl(var(--muted-foreground))" }}
                    unit="ms"
                    width={68}
                  />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: "hsl(var(--card))",
                      borderColor: "hsl(var(--border))",
                      borderRadius: "10px",
                      fontSize: "14px",
                    }}
                  />
                  <Area
                    type="monotone"
                    dataKey="avg_response_ms"
                    name="Độ trễ TB (ms)"
                    stroke="#10b981"
                    strokeWidth={2.5}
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
          <CardTitle className="text-lg">Lịch sử sự cố của trang web</CardTitle>
        </CardHeader>
        <CardContent>
          {incidents.length === 0 ? (
            <p className="text-base text-muted-foreground">Chưa ghi nhận sự cố nào.</p>
          ) : (
            <div className="space-y-3">
              {incidents.map((inc) => (
                <div
                  key={inc.id}
                  className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between rounded-xl border p-4 text-base"
                >
                  <div className="space-y-1">
                    <div className="flex flex-wrap items-center gap-2.5">
                      {inc.status === "ongoing" ? (
                        <Badge variant="destructive">Đang diễn ra</Badge>
                      ) : (
                        <Badge variant="success">Đã khắc phục</Badge>
                      )}
                      <span className="font-medium">{inc.cause || "Không thể kết nối"}</span>
                    </div>
                    <p className="text-sm text-muted-foreground">
                      Bắt đầu: {formatDateTime(inc.started_at)}
                      {inc.resolved_at ? ` • Phục hồi: ${formatDateTime(inc.resolved_at)}` : ""}
                    </p>
                  </div>
                  <span className="text-sm font-mono text-muted-foreground">
                    Thời lượng: <strong className="text-foreground">{formatDuration(inc.duration_seconds)}</strong>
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
          <CardTitle className="text-lg">Nhật ký kiểm tra gần nhất (50 lượt)</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="overflow-x-auto">
            <table className="w-full text-base">
              <thead>
                <tr className="border-b text-left text-sm text-muted-foreground">
                  <th className="pb-3 pr-4">Trạng thái</th>
                  <th className="pb-3 pr-4">Thời điểm</th>
                  <th className="pb-3 pr-4">HTTP</th>
                  <th className="pb-3 pr-4">Latency</th>
                  <th className="pb-3 pr-4">Keyword</th>
                  <th className="pb-3">Ghi chú / Lỗi</th>
                </tr>
              </thead>
              <tbody className="divide-y">
                {checks.map((c) => (
                  <tr key={c.id} className="hover:bg-muted/30">
                    <td className="py-3 pr-4">
                      {c.status === "up" ? (
                        <span className="inline-flex items-center gap-1.5 text-emerald-400 font-medium text-sm">
                          <CheckCircle2 className="h-4 w-4" /> UP
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1.5 text-red-400 font-medium text-sm">
                          <XCircle className="h-4 w-4" /> DOWN
                        </span>
                      )}
                    </td>
                    <td className="py-3 pr-4 text-sm text-muted-foreground whitespace-nowrap">
                      {formatDateTime(c.checked_at)}
                    </td>
                    <td className="py-3 pr-4 font-mono text-sm">{c.status_code || "—"}</td>
                    <td className="py-3 pr-4 font-mono text-sm">{c.response_time_ms} ms</td>
                    <td className="py-3 pr-4 text-sm">
                      {c.keyword_matched === null
                        ? "—"
                        : c.keyword_matched
                        ? "Khớp"
                        : "Không khớp"}
                    </td>
                    <td className="py-3 text-sm text-red-400 max-w-md truncate">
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
