import { useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { CheckCircle2, ExternalLink, XCircle } from "lucide-react";
import { api } from "@/lib/api";
import type { CheckResult, Incident, Monitor } from "@/types";
import { useLocale } from "@/context/LocaleContext";
import { formatDateTime, formatDuration } from "@/lib/utils";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";

interface DownHistoryDialogProps {
  monitor: Monitor | null;
  onOpenChange: (open: boolean) => void;
}

export function DownHistoryDialog({ monitor, onOpenChange }: DownHistoryDialogProps) {
  const { locale, t } = useLocale();
  const [checks, setChecks] = useState<CheckResult[]>([]);
  const [incidents, setIncidents] = useState<Incident[]>([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (!monitor) return;
    let active = true;
    setLoading(true);
    Promise.all([
      api.getMonitorChecks(monitor.id, 100),
      api.listIncidents({ monitor_id: monitor.id, limit: 30 }),
    ])
      .then(([cRes, iRes]) => {
        if (!active) return;
        setChecks(cRes.checks);
        setIncidents(iRes.incidents);
      })
      .catch((err) => console.error("Failed to load monitor down details:", err))
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [monitor]);

  const downChecks = useMemo(
    () => checks.filter((c) => c.status !== "up"),
    [checks]
  );

  return (
    <Dialog open={Boolean(monitor)} onOpenChange={onOpenChange}>
      <DialogContent className="max-w-3xl max-h-[85vh] overflow-y-auto">
        {monitor && (
          <>
            <DialogHeader>
              <DialogTitle className="pr-6">
                {t("downDialog.title", { name: monitor.name })}
              </DialogTitle>
              <DialogDescription className="flex flex-wrap items-center gap-x-3 gap-y-1">
                <a
                  href={monitor.url}
                  target="_blank"
                  rel="noreferrer"
                  className="inline-flex items-center gap-1 hover:text-foreground break-all"
                >
                  {monitor.url}
                  <ExternalLink className="h-3 w-3 shrink-0" />
                </a>
                <span>•</span>
                <span>
                  24h:{" "}
                  <strong className="text-foreground">
                    {monitor.uptime_24h !== null && monitor.uptime_24h !== undefined
                      ? `${monitor.uptime_24h.toFixed(2)}%`
                      : "—"}
                  </strong>
                </span>
                <span>•</span>
                <span>
                  DOWN 24h:{" "}
                  <strong
                    className={
                      (monitor.down_count_24h ?? 0) > 0
                        ? "text-red-500 dark:text-red-400"
                        : "text-emerald-600 dark:text-emerald-400"
                    }
                  >
                    {monitor.down_count_24h ?? 0}
                  </strong>
                </span>
              </DialogDescription>
            </DialogHeader>

            {loading ? (
              <div className="py-10 text-center text-sm text-muted-foreground">
                {t("detail.loading")}
              </div>
            ) : (
              <Tabs defaultValue="downs" className="mt-1">
                <TabsList className="w-full sm:w-auto">
                  <TabsTrigger value="downs" className="flex-1 sm:flex-initial">
                    {t("downDialog.tabDowns", { count: downChecks.length })}
                  </TabsTrigger>
                  <TabsTrigger value="incidents" className="flex-1 sm:flex-initial">
                    {t("downDialog.tabIncidents", { count: incidents.length })}
                  </TabsTrigger>
                  <TabsTrigger value="all" className="flex-1 sm:flex-initial">
                    {t("downDialog.tabAll", { count: checks.length })}
                  </TabsTrigger>
                </TabsList>

                {/* Tab: DOWN Checks */}
                <TabsContent value="downs">
                  {downChecks.length === 0 ? (
                    <div className="py-10 text-center space-y-2">
                      <CheckCircle2 className="mx-auto h-7 w-7 text-emerald-500" />
                      <p className="text-sm text-muted-foreground">{t("downDialog.noDowns")}</p>
                    </div>
                  ) : (
                    <div className="overflow-x-auto rounded-lg border">
                      <table className="w-full min-w-[520px] text-sm">
                        <thead>
                          <tr className="border-b bg-muted/40 text-left text-xs text-muted-foreground">
                            <th className="py-2.5 px-3">{t("detail.colTime")}</th>
                            <th className="py-2.5 px-3">{t("detail.colHttp")}</th>
                            <th className="py-2.5 px-3">{t("detail.colLatency")}</th>
                            <th className="py-2.5 px-3">{t("detail.colNote")}</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y">
                          {downChecks.map((c) => (
                            <tr key={c.id} className="hover:bg-muted/30">
                              <td className="py-2.5 px-3 text-xs text-muted-foreground whitespace-nowrap">
                                {formatDateTime(c.checked_at, locale)}
                              </td>
                              <td className="py-2.5 px-3 font-mono text-xs">
                                {c.status_code || "—"}
                              </td>
                              <td className="py-2.5 px-3 font-mono text-xs">
                                {c.response_time_ms} ms
                              </td>
                              <td className="py-2.5 px-3 text-xs text-red-500 dark:text-red-400 break-words">
                                {c.error_message || t("common.cannotConnect")}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </TabsContent>

                {/* Tab: Incidents */}
                <TabsContent value="incidents">
                  {incidents.length === 0 ? (
                    <p className="py-8 text-center text-sm text-muted-foreground">
                      {t("detail.noIncidents")}
                    </p>
                  ) : (
                    <div className="space-y-2.5">
                      {incidents.map((inc) => (
                        <div
                          key={inc.id}
                          className="flex flex-col gap-1.5 sm:flex-row sm:items-center sm:justify-between rounded-lg border p-3 text-sm"
                        >
                          <div className="space-y-1 min-w-0">
                            <div className="flex flex-wrap items-center gap-2">
                              {inc.status === "ongoing" ? (
                                <Badge variant="destructive">{t("detail.ongoing")}</Badge>
                              ) : (
                                <Badge variant="success">{t("detail.resolved")}</Badge>
                              )}
                              <span className="font-medium break-words">
                                {inc.cause || t("common.cannotConnect")}
                              </span>
                            </div>
                            <p className="text-xs text-muted-foreground">
                              {t("detail.startedAt", {
                                time: formatDateTime(inc.started_at, locale),
                              })}
                              {inc.resolved_at
                                ? t("detail.recoveredAt", {
                                    time: formatDateTime(inc.resolved_at, locale),
                                  })
                                : ""}
                            </p>
                          </div>
                          <span className="text-xs font-mono text-muted-foreground whitespace-nowrap">
                            {t("common.duration")}:{" "}
                            <strong className="text-foreground">
                              {formatDuration(inc.duration_seconds)}
                            </strong>
                          </span>
                        </div>
                      ))}
                    </div>
                  )}
                </TabsContent>

                {/* Tab: All Checks */}
                <TabsContent value="all">
                  <div className="overflow-x-auto rounded-lg border">
                    <table className="w-full min-w-[540px] text-sm">
                      <thead>
                        <tr className="border-b bg-muted/40 text-left text-xs text-muted-foreground">
                          <th className="py-2.5 px-3">{t("detail.colStatus")}</th>
                          <th className="py-2.5 px-3">{t("detail.colTime")}</th>
                          <th className="py-2.5 px-3">{t("detail.colHttp")}</th>
                          <th className="py-2.5 px-3">{t("detail.colLatency")}</th>
                          <th className="py-2.5 px-3">{t("detail.colNote")}</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y">
                        {checks.map((c) => (
                          <tr key={c.id} className="hover:bg-muted/30">
                            <td className="py-2 px-3 whitespace-nowrap">
                              {c.status === "up" ? (
                                <span className="inline-flex items-center gap-1 text-emerald-600 dark:text-emerald-400 font-medium text-xs">
                                  <CheckCircle2 className="h-3.5 w-3.5" /> UP
                                </span>
                              ) : (
                                <span className="inline-flex items-center gap-1 text-red-500 dark:text-red-400 font-medium text-xs">
                                  <XCircle className="h-3.5 w-3.5" /> DOWN
                                </span>
                              )}
                            </td>
                            <td className="py-2 px-3 text-xs text-muted-foreground whitespace-nowrap">
                              {formatDateTime(c.checked_at, locale)}
                            </td>
                            <td className="py-2 px-3 font-mono text-xs">
                              {c.status_code || "—"}
                            </td>
                            <td className="py-2 px-3 font-mono text-xs">
                              {c.response_time_ms} ms
                            </td>
                            <td className="py-2 px-3 text-xs text-red-500 dark:text-red-400 max-w-xs truncate">
                              {c.error_message || "—"}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </TabsContent>
              </Tabs>
            )}

            <div className="flex justify-end gap-2 pt-2">
              <Button variant="outline" size="sm" asChild>
                <Link to={`/monitors/${monitor.id}`} onClick={() => onOpenChange(false)}>
                  {t("downDialog.viewFullPage")}
                </Link>
              </Button>
              <Button size="sm" onClick={() => onOpenChange(false)}>
                {t("common.close")}
              </Button>
            </div>
          </>
        )}
      </DialogContent>
    </Dialog>
  );
}
