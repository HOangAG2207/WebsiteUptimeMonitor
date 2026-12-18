import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { AlertTriangle, CheckCircle2, RefreshCw } from "lucide-react";
import { api } from "@/lib/api";
import type { Incident } from "@/types";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { useLocale } from "@/context/LocaleContext";
import { formatDateTime, formatDuration } from "@/lib/utils";

export function IncidentsPage() {
  const { locale, t } = useLocale();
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
    <div className="space-y-5 sm:space-y-6">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-0.5">
          <h1 className="text-xl sm:text-2xl font-bold tracking-tight">{t("incidents.title")}</h1>
          <p className="text-sm text-muted-foreground">{t("incidents.subtitle")}</p>
        </div>

        <div className="flex flex-wrap items-center gap-1.5">
          {(["all", "ongoing", "resolved"] as const).map((key) => {
            const labels = {
              all: t("incidents.filterAll"),
              ongoing: t("incidents.filterOngoing"),
              resolved: t("incidents.filterResolved"),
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
          <Button size="icon" variant="outline" onClick={load} title={t("common.refresh")}>
            <RefreshCw className="h-4 w-4" />
          </Button>
        </div>
      </div>

      {loading ? (
        <Card>
          <CardContent className="py-12 text-center text-sm text-muted-foreground">
            {t("incidents.loading")}
          </CardContent>
        </Card>
      ) : incidents.length === 0 ? (
        <Card>
          <CardContent className="py-12 text-center space-y-2.5">
            <CheckCircle2 className="mx-auto h-8 w-8 text-emerald-500" />
            <p className="text-sm text-muted-foreground">{t("incidents.empty")}</p>
          </CardContent>
        </Card>
      ) : (
        <div className="space-y-3">
          {incidents.map((inc) => (
            <Card key={inc.id}>
              <CardContent className="p-4 flex flex-col gap-2.5 sm:flex-row sm:items-center sm:justify-between">
                <div className="space-y-1 min-w-0">
                  <div className="flex flex-wrap items-center gap-2">
                    {inc.status === "ongoing" ? (
                      <Badge variant="destructive">
                        <AlertTriangle className="h-3 w-3" /> {t("detail.ongoing")}
                      </Badge>
                    ) : (
                      <Badge variant="success">{t("detail.resolved")}</Badge>
                    )}
                    <Link
                      to={`/monitors/${inc.monitor_id}`}
                      className="text-base font-semibold hover:text-primary transition-colors"
                    >
                      {inc.monitor?.name || `Monitor #${inc.monitor_id}`}
                    </Link>
                    {inc.monitor?.url && (
                      <span className="text-xs text-muted-foreground break-all sm:break-normal">
                        {inc.monitor.url}
                      </span>
                    )}
                  </div>
                  <p className="text-sm text-red-400 break-words">{inc.cause || t("common.cannotConnect")}</p>
                  <p className="text-xs text-muted-foreground">
                    {t("incidents.startedAt", { time: formatDateTime(inc.started_at, locale) })}
                    {inc.resolved_at
                      ? t("incidents.resolvedAt", { time: formatDateTime(inc.resolved_at, locale) })
                      : ""}
                  </p>
                </div>

                <div className="text-xs font-mono text-muted-foreground whitespace-nowrap">
                  {t("common.duration")}:{" "}
                  <strong className="text-foreground">{formatDuration(inc.duration_seconds)}</strong>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      )}
    </div>
  );
}
