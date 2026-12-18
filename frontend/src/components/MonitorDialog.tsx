import React, { useEffect, useState } from "react";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Switch } from "@/components/ui/switch";
import { useLocale } from "@/context/LocaleContext";
import type { Monitor, MonitorFormValues } from "@/types";

interface MonitorDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  initial?: Monitor | null;
  existingGroups?: string[];
  onSubmit: (values: MonitorFormValues) => Promise<void>;
}

const DEFAULT_FORM: MonitorFormValues = {
  name: "",
  group_name: "",
  url: "https://",
  method: "GET",
  expected_status: 200,
  interval_seconds: 60,
  timeout_seconds: 10,
  keyword: "",
  check_ssl: true,
  ssl_warning_days: 14,
  is_active: true,
};

export function MonitorDialog({
  open,
  onOpenChange,
  initial,
  existingGroups = [],
  onSubmit,
}: MonitorDialogProps) {
  const { t } = useLocale();
  const [form, setForm] = useState<MonitorFormValues>(DEFAULT_FORM);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    if (open) {
      setError("");
      if (initial) {
        setForm({
          name: initial.name,
          group_name: initial.group_name || "",
          url: initial.url,
          method: initial.method,
          expected_status: initial.expected_status,
          interval_seconds: initial.interval_seconds,
          timeout_seconds: initial.timeout_seconds,
          keyword: initial.keyword || "",
          check_ssl: initial.check_ssl,
          ssl_warning_days: initial.ssl_warning_days > 0 ? initial.ssl_warning_days : 14,
          is_active: initial.is_active,
        });
      } else {
        setForm(DEFAULT_FORM);
      }
    }
  }, [open, initial]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    setSaving(true);
    try {
      await onSubmit(form);
      onOpenChange(false);
    } catch (err) {
      setError(err instanceof Error ? err.message : t("common.errorGeneric"));
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-w-xl max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>
            {initial ? t("monitorDialog.editTitle") : t("monitorDialog.addTitle")}
          </DialogTitle>
          <DialogDescription>{t("monitorDialog.description")}</DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4 mt-1">
          {error && (
            <div className="rounded-lg border border-red-500/40 bg-red-500/10 px-3 py-2 text-sm text-red-400">
              {error}
            </div>
          )}

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div className="space-y-1.5">
              <Label htmlFor="m-name">{t("monitorDialog.nameLabel")}</Label>
              <Input
                id="m-name"
                required
                placeholder={t("monitorDialog.namePlaceholder")}
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="m-group">{t("monitorDialog.groupLabel")}</Label>
              <Input
                id="m-group"
                list="monitor-groups-list"
                maxLength={80}
                placeholder={t("monitorDialog.groupPlaceholder")}
                value={form.group_name}
                onChange={(e) => setForm({ ...form, group_name: e.target.value })}
              />
              {existingGroups.length > 0 && (
                <datalist id="monitor-groups-list">
                  {existingGroups.map((g) => (
                    <option key={g} value={g} />
                  ))}
                </datalist>
              )}
            </div>

            <div className="space-y-1.5 sm:col-span-2">
              <Label htmlFor="m-url">{t("monitorDialog.urlLabel")}</Label>
              <Input
                id="m-url"
                required
                type="url"
                placeholder="https://example.com"
                value={form.url}
                onChange={(e) => setForm({ ...form, url: e.target.value })}
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="m-method">{t("monitorDialog.methodLabel")}</Label>
              <select
                id="m-method"
                value={form.method}
                onChange={(e) =>
                  setForm({ ...form, method: e.target.value as "GET" | "HEAD" | "POST" })
                }
                className="flex h-10 w-full rounded-lg border border-input bg-background px-3 py-1.5 text-sm shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                <option value="GET">GET</option>
                <option value="HEAD">HEAD</option>
                <option value="POST">POST</option>
              </select>
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="m-status">{t("monitorDialog.expectedStatusLabel")}</Label>
              <Input
                id="m-status"
                type="number"
                min={100}
                max={599}
                value={form.expected_status}
                onChange={(e) =>
                  setForm({ ...form, expected_status: Number(e.target.value) || 200 })
                }
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="m-interval">{t("monitorDialog.intervalLabel")}</Label>
              <Input
                id="m-interval"
                type="number"
                min={15}
                max={86400}
                value={form.interval_seconds}
                onChange={(e) =>
                  setForm({ ...form, interval_seconds: Number(e.target.value) || 60 })
                }
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="m-timeout">{t("monitorDialog.timeoutLabel")}</Label>
              <Input
                id="m-timeout"
                type="number"
                min={1}
                max={60}
                value={form.timeout_seconds}
                onChange={(e) =>
                  setForm({ ...form, timeout_seconds: Number(e.target.value) || 10 })
                }
              />
            </div>

            <div className="space-y-1.5 sm:col-span-2">
              <Label htmlFor="m-keyword">{t("monitorDialog.keywordLabel")}</Label>
              <Input
                id="m-keyword"
                placeholder={t("monitorDialog.keywordPlaceholder")}
                value={form.keyword}
                onChange={(e) => setForm({ ...form, keyword: e.target.value })}
              />
            </div>
          </div>

          <div className="flex flex-col gap-3 rounded-lg border p-3.5">
            <div className="flex items-center justify-between gap-4">
              <div>
                <p className="text-sm font-medium">{t("monitorDialog.checkSslTitle")}</p>
                <p className="text-xs text-muted-foreground">
                  {t("monitorDialog.checkSslDesc")}
                </p>
              </div>
              <Switch
                checked={form.check_ssl}
                onCheckedChange={(checked) => setForm({ ...form, check_ssl: checked })}
              />
            </div>

            {form.check_ssl && (
              <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between border-t pt-3">
                <div>
                  <Label htmlFor="m-ssl-warn" className="text-sm font-medium">
                    {t("monitorDialog.sslWarningDaysLabel")}
                  </Label>
                  <p className="text-xs text-muted-foreground">
                    {t("monitorDialog.sslWarningDaysHint")}
                  </p>
                </div>
                <Input
                  id="m-ssl-warn"
                  type="number"
                  min={1}
                  max={365}
                  className="w-full sm:w-28"
                  value={form.ssl_warning_days}
                  onChange={(e) =>
                    setForm({
                      ...form,
                      ssl_warning_days: Math.max(1, Math.min(365, Number(e.target.value) || 14)),
                    })
                  }
                />
              </div>
            )}

            <div className="flex items-center justify-between gap-4 border-t pt-3">
              <div>
                <p className="text-sm font-medium">{t("monitorDialog.activeTitle")}</p>
                <p className="text-xs text-muted-foreground">
                  {t("monitorDialog.activeDesc")}
                </p>
              </div>
              <Switch
                checked={form.is_active}
                onCheckedChange={(checked) => setForm({ ...form, is_active: checked })}
              />
            </div>
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <Button type="button" variant="outline" onClick={() => onOpenChange(false)}>
              {t("common.cancel")}
            </Button>
            <Button type="submit" disabled={saving}>
              {saving
                ? t("monitorDialog.saving")
                : initial
                ? t("monitorDialog.saveChanges")
                : t("monitorDialog.createMonitor")}
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  );
}
