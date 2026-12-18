import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { AlertTriangle, CheckCircle2, RefreshCw } from "lucide-react";
import { api } from "@/lib/api";
import type { Incident } from "@/types";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { formatDateTime, formatDuration } from "@/lib/utils";

export function IncidentsPage() {
  const [incidents, setIncidents] = useState<Incident[]>([]);
  const [status, setStatus] = useState<"all" | "ongoing" | "resolved">("all");
  const [loading, setLoading] = useState(true);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const res = await api.listIncidents({ status, limit: 100 });
      setIncidents(res.incidents);
    } finally {
      setLoading(false);
    }
  }, [status]);

  useEffect(() => {
    load();
  }, [load]);

  return (
    <div className="space-y-7">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-1">
          <h1 className="text-3xl font-bold tracking-tight">Lịch sử sự cố (Incidents)</h1>
          <p className="text-base text-muted-foreground">
            Theo dõi toàn bộ các đợt gián đoạn hoạt động và thời gian phục hồi của các website.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {(["all", "ongoing", "resolved"] as const).map((key) => {
            const labels = {
              all: "Tất cả",
              ongoing: "Đang diễn ra",
              resolved: "Đã khắc phục",
            };
            return (
              <Button
                key={key}
                size="sm"
                variant={status === key ? "default" : "outline"}
                onClick={() => setStatus(key)}
              >
                {labels[key]}
              </Button>
            );
          })}
          <Button size="icon" variant="outline" onClick={load} title="Làm mới">
            <RefreshCw className="h-5 w-5" />
          </Button>
        </div>
      </div>

      {loading ? (
        <Card>
          <CardContent className="py-14 text-center text-base text-muted-foreground">
            Đang tải danh sách sự cố...
          </CardContent>
        </Card>
      ) : incidents.length === 0 ? (
        <Card>
          <CardContent className="py-14 text-center space-y-3">
            <CheckCircle2 className="mx-auto h-10 w-10 text-emerald-500" />
            <p className="text-base text-muted-foreground">
              Không có sự cố nào trong bộ lọc này. Hệ thống đang hoạt động ổn định!
            </p>
          </CardContent>
        </Card>
      ) : (
        <div className="space-y-4">
          {incidents.map((inc) => (
            <Card key={inc.id}>
              <CardContent className="p-5 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                <div className="space-y-1.5">
                  <div className="flex flex-wrap items-center gap-2.5">
                    {inc.status === "ongoing" ? (
                      <Badge variant="destructive">
                        <AlertTriangle className="h-3.5 w-3.5" /> Đang diễn ra
                      </Badge>
                    ) : (
                      <Badge variant="success">Đã khắc phục</Badge>
                    )}
                    <Link
                      to={`/monitors/${inc.monitor_id}`}
                      className="text-lg font-semibold hover:text-primary transition-colors"
                    >
                      {inc.monitor?.name || `Monitor #${inc.monitor_id}`}
                    </Link>
                    {inc.monitor?.url && (
                      <span className="text-sm text-muted-foreground">{inc.monitor.url}</span>
                    )}
                  </div>
                  <p className="text-base text-red-400">{inc.cause || "Không thể kết nối"}</p>
                  <p className="text-sm text-muted-foreground">
                    Bắt đầu: {formatDateTime(inc.started_at)}
                    {inc.resolved_at ? ` • Khắc phục: ${formatDateTime(inc.resolved_at)}` : ""}
                  </p>
                </div>

                <div className="text-sm font-mono text-muted-foreground whitespace-nowrap">
                  Thời lượng: <strong className="text-foreground">{formatDuration(inc.duration_seconds)}</strong>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      )}
    </div>
  );
}
