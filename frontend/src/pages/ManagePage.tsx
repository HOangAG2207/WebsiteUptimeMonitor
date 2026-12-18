import React, { useCallback, useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import {
  ExternalLink,
  Folder,
  FolderPlus,
  Globe,
  Lock,
  Pause,
  Pencil,
  Play,
  Plus,
  RefreshCw,
  Search,
  Trash2,
} from "lucide-react";
import { api } from "@/lib/api";
import type { Monitor, MonitorFormValues, MonitorGroup } from "@/types";
import { useLocale } from "@/context/LocaleContext";
import { getSSLStatus } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { MonitorDialog } from "@/components/MonitorDialog";

export function ManagePage() {
  const { t } = useLocale();
  const [monitors, setMonitors] = useState<Monitor[]>([]);
  const [groups, setGroups] = useState<MonitorGroup[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);

  // Website filter & dialog state
  const [search, setSearch] = useState("");
  const [groupFilter, setGroupFilter] = useState<string>("__all__");
  const [statusFilter, setStatusFilter] = useState<"all" | "up" | "down" | "paused">("all");
  const [checkingId, setCheckingId] = useState<number | null>(null);
  const [monitorDialogOpen, setMonitorDialogOpen] = useState(false);
  const [editingMonitor, setEditingMonitor] = useState<Monitor | null>(null);

  // Group form state
  const [editingGroup, setEditingGroup] = useState<MonitorGroup | null>(null);
  const [groupName, setGroupName] = useState("");
  const [groupSortOrder, setGroupSortOrder] = useState(0);
  const [savingGroup, setSavingGroup] = useState(false);
  const [groupError, setGroupError] = useState("");

  const loadData = useCallback(async (silent = false) => {
    if (!silent) setRefreshing(true);
    try {
      const [monRes, grpRes] = await Promise.all([api.listMonitors(), api.listGroups()]);
      setMonitors(monRes.monitors);
      setGroups(grpRes.groups);
    } catch (err) {
      console.error("Failed to load management data:", err);
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const groupById = useMemo(() => {
    const map = new Map<number, MonitorGroup>();
    groups.forEach((g) => map.set(g.id, g));
    return map;
  }, [groups]);

  const monitorCountByGroup = useMemo(() => {
    const counts = new Map<number, number>();
    monitors.forEach((m) => {
      if (m.group_id) {
        counts.set(m.group_id, (counts.get(m.group_id) ?? 0) + 1);
      }
    });
    return counts;
  }, [monitors]);

  const hasUngrouped = useMemo(() => monitors.some((m) => !m.group_id), [monitors]);

  const filteredMonitors = useMemo(() => {
    const q = search.trim().toLowerCase();
    return monitors.filter((m) => {
      if (statusFilter === "paused" && m.is_active) return false;
      if (statusFilter === "up" && (!m.is_active || m.current_status !== "up")) return false;
      if (statusFilter === "down" && (!m.is_active || m.current_status !== "down")) return false;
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

  // Monitor handlers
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

  const handleToggleMonitor = async (id: number) => {
    await api.toggleMonitor(id);
    await loadData(true);
  };

  const handleDeleteMonitor = async (m: Monitor) => {
    if (!window.confirm(t("dashboard.confirmDelete", { name: m.name }))) return;
    await api.deleteMonitor(m.id);
    await loadData(true);
  };

  // Group handlers
  const resetGroupForm = () => {
    setEditingGroup(null);
    setGroupName("");
    setGroupSortOrder(0);
    setGroupError("");
  };

  const handleSaveGroup = async (e: React.FormEvent) => {
    e.preventDefault();
    setGroupError("");
    setSavingGroup(true);
    try {
      if (editingGroup) {
        await api.updateGroup(editingGroup.id, {
          name: groupName,
          sort_order: groupSortOrder,
        });
      } else {
        await api.createGroup({
          name: groupName,
          sort_order: groupSortOrder,
        });
      }
      resetGroupForm();
      await loadData(true);
    } catch (err) {
      setGroupError(err instanceof Error ? err.message : t("common.errorGeneric"));
    } finally {
      setSavingGroup(false);
    }
  };

  const handleEditGroup = (g: MonitorGroup) => {
    setEditingGroup(g);
    setGroupName(g.name);
    setGroupSortOrder(g.sort_order ?? 0);
    setGroupError("");
  };

  const handleDeleteGroup = async (g: MonitorGroup) => {
    if (!window.confirm(t("groups.confirmDelete", { name: g.name }))) return;
    setGroupError("");
    try {
      await api.deleteGroup(g.id);
      if (editingGroup?.id === g.id) resetGroupForm();
      await loadData(true);
    } catch (err) {
      setGroupError(err instanceof Error ? err.message : t("common.errorGeneric"));
    }
  };

  return (
    <div className="space-y-5 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-0.5 min-w-0">
          <h1 className="text-xl sm:text-2xl font-bold tracking-tight">{t("manage.title")}</h1>
          <p className="text-sm text-muted-foreground">{t("manage.subtitle")}</p>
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
              setMonitorDialogOpen(true);
            }}
          >
            <Plus className="h-4 w-4" />
            {t("dashboard.addWebsite")}
          </Button>
        </div>
      </div>

      {/* Tabs: Websites & Groups */}
      <Tabs defaultValue="websites" className="space-y-4">
        <TabsList className="w-full sm:w-auto">
          <TabsTrigger value="websites" className="flex-1 sm:flex-initial gap-2">
            <Globe className="h-4 w-4" />
            {t("manage.tabWebsites", { count: monitors.length })}
          </TabsTrigger>
          <TabsTrigger value="groups" className="flex-1 sm:flex-initial gap-2">
            <Folder className="h-4 w-4" />
            {t("manage.tabGroups", { count: groups.length })}
          </TabsTrigger>
        </TabsList>

        {/* TAB 1: Websites */}
        <TabsContent value="websites" className="space-y-4">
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
              {(["all", "up", "down", "paused"] as const).map((key) => {
                const labels = {
                  all: t("common.all"),
                  up: t("common.up"),
                  down: t("common.down"),
                  paused: t("common.paused"),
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
                      setMonitorDialogOpen(true);
                    }}
                  >
                    <Plus className="h-4 w-4" />
                    {t("dashboard.addFirstWebsite")}
                  </Button>
                )}
              </CardContent>
            </Card>
          ) : (
            <Card>
              <CardContent className="p-0">
                <div className="overflow-x-auto">
                  <table className="w-full min-w-[760px] text-sm">
                    <thead>
                      <tr className="border-b text-left text-xs text-muted-foreground">
                        <th className="py-3 pl-5 pr-4">{t("manage.colWebsite")}</th>
                        <th className="py-3 px-4">{t("manage.colGroup")}</th>
                        <th className="py-3 px-4">{t("manage.colConfig")}</th>
                        <th className="py-3 px-4">{t("manage.colSsl")}</th>
                        <th className="py-3 px-4">{t("manage.colStatus")}</th>
                        <th className="py-3 pl-4 pr-5 text-right">{t("manage.colActions")}</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y">
                      {filteredMonitors.map((m) => {
                        const grp = m.group_id ? groupById.get(m.group_id) ?? m.group : null;
                        const warnDays = m.ssl_warning_days > 0 ? m.ssl_warning_days : 14;
                        const sslStatus = getSSLStatus(m.check_ssl, m.ssl_days_left, warnDays);

                        return (
                          <tr key={m.id} className="hover:bg-muted/30 transition-colors">
                            <td className="py-3.5 pl-5 pr-4 max-w-[280px]">
                              <Link
                                to={`/monitors/${m.id}`}
                                className="font-semibold hover:text-primary transition-colors block truncate"
                              >
                                {m.name}
                              </Link>
                              <a
                                href={m.url}
                                target="_blank"
                                rel="noreferrer"
                                className="inline-flex items-center gap-1 text-xs text-muted-foreground hover:text-foreground max-w-full truncate"
                              >
                                <span className="truncate">{m.url}</span>
                                <ExternalLink className="h-3 w-3 shrink-0" />
                              </a>
                            </td>

                            <td className="py-3.5 px-4 whitespace-nowrap">
                              {grp ? (
                                <span className="inline-flex items-center gap-1.5 rounded-full border px-2.5 py-0.5 text-xs font-medium">
                                  <Folder className="h-3 w-3 text-muted-foreground shrink-0" />
                                  {grp.name}
                                </span>
                              ) : (
                                <span className="text-xs text-muted-foreground">—</span>
                              )}
                            </td>

                            <td className="py-3.5 px-4 text-xs text-muted-foreground whitespace-nowrap">
                              <span className="font-mono text-foreground">{m.method}</span> • HTTP{" "}
                              {m.expected_status} • {m.interval_seconds}s
                              {m.keyword && (
                                <span className="block truncate max-w-[160px] text-[11px]">
                                  Keyword: {m.keyword}
                                </span>
                              )}
                            </td>

                            <td className="py-3.5 px-4 whitespace-nowrap">
                              {sslStatus !== "none" ? (
                                <Badge
                                  variant="outline"
                                  title={t("dashboard.sslWarningTooltip", { days: warnDays })}
                                  className={`text-[11px] px-2 py-0.5 bg-transparent ${
                                    sslStatus === "expired"
                                      ? "border-red-500/70 text-red-600 dark:text-red-400"
                                      : sslStatus === "warning"
                                      ? "border-amber-500/70 text-amber-600 dark:text-amber-400"
                                      : "border-sky-500/70 text-sky-600 dark:text-sky-400"
                                  }`}
                                >
                                  <Lock className="h-3 w-3" />
                                  {sslStatus === "expired"
                                    ? t("dashboard.sslExpired")
                                    : `${m.ssl_days_left}d (≤${warnDays}d)`}
                                </Badge>
                              ) : (
                                <span className="text-xs text-muted-foreground">—</span>
                              )}
                            </td>

                            <td className="py-3.5 px-4 whitespace-nowrap">
                              {!m.is_active ? (
                                <Badge variant="secondary">{t("common.paused")}</Badge>
                              ) : m.current_status === "up" ? (
                                <Badge variant="success">{t("common.up")}</Badge>
                              ) : m.current_status === "down" ? (
                                <Badge variant="destructive">{t("common.down")}</Badge>
                              ) : (
                                <Badge variant="warning">{t("common.pending")}</Badge>
                              )}
                            </td>

                            <td className="py-3.5 pl-4 pr-5">
                              <div className="flex items-center justify-end gap-1">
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
                                  title={
                                    m.is_active
                                      ? t("dashboard.actionPause")
                                      : t("dashboard.actionResume")
                                  }
                                  onClick={() => handleToggleMonitor(m.id)}
                                >
                                  {m.is_active ? (
                                    <Pause className="h-4 w-4" />
                                  ) : (
                                    <Play className="h-4 w-4" />
                                  )}
                                </Button>
                                <Button
                                  variant="outline"
                                  size="icon"
                                  title={t("dashboard.actionEdit")}
                                  onClick={() => {
                                    setEditingMonitor(m);
                                    setMonitorDialogOpen(true);
                                  }}
                                >
                                  <Pencil className="h-4 w-4" />
                                </Button>
                                <Button
                                  variant="outline"
                                  size="icon"
                                  title={t("dashboard.actionDelete")}
                                  className="text-red-500 dark:text-red-400 hover:bg-red-500/10"
                                  onClick={() => handleDeleteMonitor(m)}
                                >
                                  <Trash2 className="h-4 w-4" />
                                </Button>
                              </div>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              </CardContent>
            </Card>
          )}
        </TabsContent>

        {/* TAB 2: Groups */}
        <TabsContent value="groups">
          <div className="grid grid-cols-1 gap-5 lg:grid-cols-5">
            {/* Create / Edit Group Form */}
            <Card className="lg:col-span-2 h-fit">
              <CardHeader>
                <CardTitle className="flex items-center gap-2 text-base">
                  <FolderPlus className="h-4 w-4 text-primary" />
                  {editingGroup ? t("manage.editGroupTitle") : t("manage.createGroupTitle")}
                </CardTitle>
                <CardDescription>{t("groups.description")}</CardDescription>
              </CardHeader>
              <CardContent>
                <form onSubmit={handleSaveGroup} className="space-y-4">
                  {groupError && (
                    <div className="rounded-lg border border-red-500/40 bg-red-500/10 px-3 py-2 text-sm text-red-500 dark:text-red-400">
                      {groupError}
                    </div>
                  )}

                  <div className="space-y-1.5">
                    <Label htmlFor="page-grp-name">{t("groups.nameLabel")}</Label>
                    <Input
                      id="page-grp-name"
                      required
                      maxLength={80}
                      placeholder={t("groups.namePlaceholder")}
                      value={groupName}
                      onChange={(e) => setGroupName(e.target.value)}
                    />
                  </div>

                  <div className="space-y-1.5">
                    <Label htmlFor="page-grp-order">{t("groups.sortOrderLabel")}</Label>
                    <Input
                      id="page-grp-order"
                      type="number"
                      value={groupSortOrder}
                      onChange={(e) => setGroupSortOrder(Number(e.target.value) || 0)}
                    />
                    <p className="text-xs text-muted-foreground">{t("groups.sortOrderHint")}</p>
                  </div>

                  <div className="flex items-center gap-2 pt-1">
                    <Button type="submit" disabled={savingGroup}>
                      <Plus className="h-4 w-4" />
                      {editingGroup ? t("groups.saveBtn") : t("groups.createBtn")}
                    </Button>
                    {editingGroup && (
                      <Button type="button" variant="outline" onClick={resetGroupForm}>
                        {t("groups.cancelEdit")}
                      </Button>
                    )}
                  </div>
                </form>
              </CardContent>
            </Card>

            {/* Group List */}
            <Card className="lg:col-span-3">
              <CardHeader>
                <CardTitle className="flex items-center gap-2 text-base">
                  <Folder className="h-4 w-4 text-primary" />
                  {t("manage.groupListTitle", { count: groups.length })}
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-2.5">
                {groups.length === 0 ? (
                  <p className="py-8 text-center text-sm text-muted-foreground">
                    {t("groups.empty")}
                  </p>
                ) : (
                  groups.map((g) => {
                    const count = monitorCountByGroup.get(g.id) ?? 0;
                    return (
                      <div
                        key={g.id}
                        className="flex items-center justify-between gap-3 rounded-lg border p-3.5 text-sm"
                      >
                        <div className="flex flex-wrap items-center gap-2 min-w-0">
                          <Folder className="h-4 w-4 text-primary shrink-0" />
                          <span className="font-semibold truncate">{g.name}</span>
                          <Badge variant="outline" className="text-[11px] px-2 py-0 shrink-0">
                            {t("groups.sortOrderBadge", { order: g.sort_order ?? 0 })}
                          </Badge>
                          <Badge variant="secondary" className="text-[11px] px-2 py-0 shrink-0">
                            {t("manage.groupWebsitesCount", { count })}
                          </Badge>
                        </div>

                        <div className="flex items-center gap-1 shrink-0">
                          <Button
                            variant="outline"
                            size="icon"
                            title={t("dashboard.actionEdit")}
                            onClick={() => handleEditGroup(g)}
                          >
                            <Pencil className="h-4 w-4" />
                          </Button>
                          <Button
                            variant="outline"
                            size="icon"
                            title={t("dashboard.actionDelete")}
                            className="text-red-500 dark:text-red-400 hover:bg-red-500/10"
                            onClick={() => handleDeleteGroup(g)}
                          >
                            <Trash2 className="h-4 w-4" />
                          </Button>
                        </div>
                      </div>
                    );
                  })
                )}
              </CardContent>
            </Card>
          </div>
        </TabsContent>
      </Tabs>

      <MonitorDialog
        open={monitorDialogOpen}
        onOpenChange={setMonitorDialogOpen}
        initial={editingMonitor}
        groups={groups}
        onGroupCreated={(g) =>
          setGroups((prev) =>
            [...prev, g].sort(
              (a, b) => (a.sort_order ?? 0) - (b.sort_order ?? 0) || a.name.localeCompare(b.name)
            )
          )
        }
        onSubmit={handleSaveMonitor}
      />
    </div>
  );
}
