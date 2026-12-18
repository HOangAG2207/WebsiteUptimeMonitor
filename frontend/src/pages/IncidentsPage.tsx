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
    <div className="space-y-6">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight">Lịch sử sự cố (Incidents)</h1>
          <p className="text-sm text-muted-foreground">
            Theo dõi toàn bộ các đợt gián đoạn hoạt động và thời gian phục hồi của các website.
          </p>
        </div>

        <div className="flex items-center gap-2">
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
          <Button size="sm" variant="outline" onClick={load}>
            <RefreshCw className="h-4 w-4" />
          </Button>
        </div>
      </div>

      {loading ? (
        <Card>
          <CardContent className="py-12 text-center text-sm text-muted-foreground">
            Đang tải danh sách sự cố...
          </CardContent>
        </Card>
      ) : incidents.length === 0 ? (
        <Card>
          <CardContent className="py-12 text-center space-y-2">
            <CheckCircle2 className="mx-auto h-8 w-8 text-emerald-500" />
            <p className="text-sm text-muted-foreground">
              Không có sự cố nào trong bộ lọc này. Hệ thống đang hoạt động ổn định!
            </p>
          </CardContent>
        </Card>
      ) : (
        <div className="space-y-3">
          {incidents.map((inc) => (
            <Card key={inc.id}>
              <CardContent className="p-4 flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
                <div className="space-y-1">
                  <div className="flex flex-wrap items-center gap-2">
                    {inc.status === "ongoing" ? (
                      <Badge variant="destructive">
                        <AlertTriangle className="h-3 w-3" /> Đang diễn ra
                      </Badge>
                    ) : (
                      <Badge variant="success">Đã khắc phục</Badge>
                    )}
                    <Link
                      to={`/monitors/${inc.monitor_id}`}
                      className="font-semibold hover:text-primary transition-colors"
                    >
                      {inc.monitor?.name || `Monitor #${inc.monitor_id}`}
                    </Link>
                    {inc.monitor?.url && (
                      <span className="text-xs text-muted-foreground">{inc.monitor.url}</span>
                    )}
                  </div>
                  <p className="text-sm text-red-400">{inc.cause || "Không thể kết nối"}</p>
                  <p className="text-xs text-muted-foreground">
                    Bắt đầu: {formatDateTime(inc.started_at)}
                    {inc.resolved_at ? ` • Khắc phục: ${formatDateTime(inc.resolved_at)}` : ""}
                  </p>
                </div>

                <div className="text-xs font-mono text-muted-foreground whitespace-nowrap">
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
