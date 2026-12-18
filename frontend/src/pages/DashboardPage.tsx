import { useCallback, useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import {
  Activity,
  AlertTriangle,
  CheckCircle2,
  Clock,
  ExternalLink,
  Lock,
  Pause,
  Pencil,
  Play,
  Plus,
  RefreshCw,
  Search,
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
import { formatRelativeTime } from "@/lib/utils";

export function DashboardPage() {
  const [summary, setSummary] = useState<DashboardSummary | null>(null);
  const [monitors, setMonitors] = useState<Monitor[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [checkingId, setCheckingId] = useState<number | null>(null);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<"all" | "up" | "down" | "paused">("all");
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

  const filteredMonitors = useMemo(() => {
    const q = search.trim().toLowerCase();
    return monitors.filter((m) => {
      if (statusFilter === "paused" && m.is_active) return false;
      if (statusFilter === "up" && (!m.is_active || m.current_status !== "up")) return false;
      if (statusFilter === "down" && (!m.is_active || m.current_status !== "down")) return false;
      if (!q) return true;
      return m.name.toLowerCase().includes(q) || m.url.toLowerCase().includes(q);
    });
  }, [monitors, search, statusFilter]);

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
    if (!window.confirm(`Bạn có chắc muốn xóa monitor "${m.name}" và toàn bộ lịch sử kiểm tra?`)) {
      return;
    }
    await api.deleteMonitor(m.id);
    await loadData(true);
  };

  return (
    <div className="space-y-7">
      {/* Header */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-1">
          <h1 className="text-3xl font-bold tracking-tight">Tổng quan giám sát</h1>
          <p className="text-base text-muted-foreground">
            Theo dõi trạng thái hoạt động, thời gian phản hồi, chứng chỉ SSL và từ khóa của các website nội bộ.
          </p>
        </div>

        <div className="flex items-center gap-3">
          <Button variant="outline" onClick={() => loadData()} disabled={refreshing}>
            <RefreshCw className={`h-5 w-5 ${refreshing ? "animate-spin" : ""}`} />
            Làm mới
          </Button>
          <Button
            onClick={() => {
              setEditingMonitor(null);
              setDialogOpen(true);
            }}
          >
            <Plus className="h-5 w-5" />
            Thêm Website
          </Button>
        </div>
      </div>

      {/* Ongoing Incident Banner */}
      {summary && summary.ongoing_incidents_count > 0 && (
        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between rounded-xl border border-red-500/40 bg-red-500/10 px-5 py-4 text-red-300">
          <div className="flex items-center gap-3">
            <AlertTriangle className="h-6 w-6 text-red-400 shrink-0" />
            <span className="text-base font-medium">
              Hiện có <strong>{summary.ongoing_incidents_count}</strong> sự cố đang diễn ra cần kiểm tra!
            </span>
          </div>
          <Button variant="outline" size="sm" asChild className="border-red-500/40 text-red-300 hover:bg-red-500/20">
            <Link to="/incidents">Xem danh sách sự cố</Link>
          </Button>
        </div>
      )}

      {/* KPI Cards */}
      <div className="grid grid-cols-2 gap-5 lg:grid-cols-5">
        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Tổng số Monitor</span>
              <Activity className="h-5 w-5 text-primary" />
            </div>
            <div className="mt-3 text-3xl font-bold">{summary?.total_monitors ?? 0}</div>
            <p className="mt-1.5 text-sm text-muted-foreground">
              {summary?.paused_count ?? 0} đang tạm dừng
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Đang hoạt động (UP)</span>
              <CheckCircle2 className="h-5 w-5 text-emerald-500" />
            </div>
            <div className="mt-3 text-3xl font-bold text-emerald-400">{summary?.up_count ?? 0}</div>
            <p className="mt-1.5 text-sm text-muted-foreground">Hoạt động ổn định</p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Gặp sự cố (DOWN)</span>
              <XCircle className="h-5 w-5 text-red-500" />
            </div>
            <div className="mt-3 text-3xl font-bold text-red-400">{summary?.down_count ?? 0}</div>
            <p className="mt-1.5 text-sm text-muted-foreground">
              {summary?.ongoing_incidents_count ?? 0} sự cố đang mở
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Uptime 24h</span>
              <CheckCircle2 className="h-5 w-5 text-sky-400" />
            </div>
            <div className="mt-3 text-3xl font-bold">
              {summary ? `${summary.overall_uptime_24h.toFixed(2)}%` : "—"}
            </div>
            <p className="mt-1.5 text-sm text-muted-foreground">Trung bình toàn hệ thống</p>
          </CardContent>
        </Card>

        <Card className="col-span-2 lg:col-span-1">
          <CardContent className="p-5">
            <div className="flex items-center justify-between text-sm font-medium text-muted-foreground">
              <span>Phản hồi TB</span>
              <Clock className="h-5 w-5 text-amber-400" />
            </div>
            <div className="mt-3 text-3xl font-bold">
              {summary ? `${summary.avg_response_time_ms} ms` : "—"}
            </div>
            <p className="mt-1.5 text-sm text-muted-foreground">
              {summary?.ssl_expiring_soon_count
                ? `${summary.ssl_expiring_soon_count} SSL sắp hết hạn`
                : "SSL đều hợp lệ"}
            </p>
          </CardContent>
        </Card>
      </div>

      {/* Filter Toolbar */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="relative w-full sm:max-w-md">
          <Search className="absolute left-3.5 top-3 h-5 w-5 text-muted-foreground" />
          <Input
            placeholder="Tìm theo tên hoặc URL..."
            className="pl-11"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {(["all", "up", "down", "paused"] as const).map((key) => {
            const labels = {
              all: "Tất cả",
              up: "UP",
              down: "DOWN",
              paused: "Tạm dừng",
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
          <CardContent className="py-14 text-center text-base text-muted-foreground">
            Đang tải danh sách website...
          </CardContent>
        </Card>
      ) : filteredMonitors.length === 0 ? (
        <Card>
          <CardContent className="py-14 text-center space-y-4">
            <p className="text-base text-muted-foreground">
              {monitors.length === 0
                ? "Chưa có website nào được theo dõi. Hãy thêm website đầu tiên!"
                : "Không tìm thấy website nào khớp với bộ lọc hiện tại."}
            </p>
            {monitors.length === 0 && (
              <Button
                onClick={() => {
                  setEditingMonitor(null);
                  setDialogOpen(true);
                }}
              >
                <Plus className="h-5 w-5" />
                Thêm Website đầu tiên
              </Button>
            )}
          </CardContent>
        </Card>
      ) : (
        <div className="space-y-4">
          {filteredMonitors.map((m) => {
            const statusBadge = !m.is_active ? (
              <Badge variant="secondary">Tạm dừng</Badge>
            ) : m.current_status === "up" ? (
              <Badge variant="success">UP</Badge>
            ) : m.current_status === "down" ? (
              <Badge variant="destructive">DOWN</Badge>
            ) : (
              <Badge variant="warning">Đang chờ</Badge>
            );

            const sslWarning =
              m.check_ssl && m.ssl_days_left !== null && m.ssl_days_left <= 14;

            return (
              <Card key={m.id} className="transition-colors hover:border-primary/40">
                <CardContent className="p-5 flex flex-col gap-5 lg:flex-row lg:items-center lg:justify-between">
                  {/* Left: Info */}
                  <div className="min-w-0 flex-1 space-y-2">
                    <div className="flex flex-wrap items-center gap-2.5">
                      {statusBadge}
                      <Link
                        to={`/monitors/${m.id}`}
                        className="font-semibold text-lg hover:text-primary transition-colors truncate"
                      >
                        {m.name}
                      </Link>
                      {m.check_ssl && m.ssl_days_left !== null && (
                        <Badge variant={sslWarning ? "warning" : "outline"} className="text-xs px-2.5 py-0.5">
                          <Lock className="h-3.5 w-3.5" />
                          SSL {m.ssl_days_left}d
                        </Badge>
                      )}
                      {m.keyword && (
                        <Badge variant="outline" className="text-xs px-2.5 py-0.5">
                          Keyword: {m.keyword}
                        </Badge>
                      )}
                    </div>

                    <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
                      <a
                        href={m.url}
                        target="_blank"
                        rel="noreferrer"
                        className="inline-flex items-center gap-1.5 hover:text-foreground truncate max-w-lg"
                      >
                        {m.url}
                        <ExternalLink className="h-3.5 w-3.5 shrink-0" />
                      </a>
                      <span>•</span>
                      <span>Mỗi {m.interval_seconds}s</span>
                      <span>•</span>
                      <span>Kiểm tra: {formatRelativeTime(m.last_checked_at)}</span>
                    </div>

                    {m.current_status === "down" && m.last_error && (
                      <p className="text-sm text-red-400 truncate max-w-2xl">
                        Lỗi: {m.last_error}
                      </p>
                    )}
                  </div>

                  {/* Middle: Heartbeat + Metrics */}
                  <div className="flex flex-wrap items-center gap-5">
                    <div className="flex flex-col items-end">
                      <HeartbeatBar points={m.recent_heartbeats} slots={30} />
                      <div className="mt-2 flex items-center gap-4 text-sm text-muted-foreground">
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
                    <div className="flex items-center gap-1.5">
                      <Button
                        variant="outline"
                        size="icon"
                        title="Kiểm tra ngay"
                        disabled={checkingId === m.id}
                        onClick={() => handleCheckNow(m.id)}
                      >
                        <RefreshCw
                          className={`h-5 w-5 ${checkingId === m.id ? "animate-spin" : ""}`}
                        />
                      </Button>
                      <Button
                        variant="outline"
                        size="icon"
                        title={m.is_active ? "Tạm dừng" : "Tiếp tục"}
                        onClick={() => handleToggle(m.id)}
                      >
                        {m.is_active ? <Pause className="h-5 w-5" /> : <Play className="h-5 w-5" />}
                      </Button>
                      <Button
                        variant="outline"
                        size="icon"
                        title="Chỉnh sửa"
                        onClick={() => {
                          setEditingMonitor(m);
                          setDialogOpen(true);
                        }}
                      >
                        <Pencil className="h-5 w-5" />
                      </Button>
                      <Button
                        variant="outline"
                        size="icon"
                        title="Xóa"
                        className="text-red-400 hover:text-red-300"
                        onClick={() => handleDelete(m)}
                      >
                        <Trash2 className="h-5 w-5" />
                      </Button>
                    </div>
                  </div>
                </CardContent>
              </Card>
            );
          })}
        </div>
      )}

      <MonitorDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        initial={editingMonitor}
        onSubmit={handleSaveMonitor}
      />
    </div>
  );
}
