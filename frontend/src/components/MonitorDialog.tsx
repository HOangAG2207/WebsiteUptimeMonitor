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
import type { Monitor, MonitorFormValues } from "@/types";

interface MonitorDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  initial?: Monitor | null;
  onSubmit: (values: MonitorFormValues) => Promise<void>;
}

const DEFAULT_FORM: MonitorFormValues = {
  name: "",
  url: "https://",
  method: "GET",
  expected_status: 200,
  interval_seconds: 60,
  timeout_seconds: 10,
  keyword: "",
  check_ssl: true,
  is_active: true,
};

export function MonitorDialog({ open, onOpenChange, initial, onSubmit }: MonitorDialogProps) {
  const [form, setForm] = useState<MonitorFormValues>(DEFAULT_FORM);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    if (open) {
      setError("");
      if (initial) {
        setForm({
          name: initial.name,
          url: initial.url,
          method: initial.method,
          expected_status: initial.expected_status,
          interval_seconds: initial.interval_seconds,
          timeout_seconds: initial.timeout_seconds,
          keyword: initial.keyword || "",
          check_ssl: initial.check_ssl,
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
      setError(err instanceof Error ? err.message : "Có lỗi xảy ra");
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>{initial ? "Chỉnh sửa Monitor" : "Thêm Website theo dõi mới"}</DialogTitle>
          <DialogDescription>
            Cấu hình URL, chu kỳ kiểm tra, chứng chỉ SSL và từ khóa nội dung.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-5 mt-2">
          {error && (
            <div className="rounded-lg border border-red-500/40 bg-red-500/10 px-4 py-3 text-base text-red-400">
              {error}
            </div>
          )}

          <div className="grid grid-cols-1 gap-5 sm:grid-cols-2">
            <div className="space-y-2 sm:col-span-2">
              <Label htmlFor="m-name">Tên hiển thị *</Label>
              <Input
                id="m-name"
                required
                placeholder="VD: Cổng thông tin nội bộ"
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
              />
            </div>

            <div className="space-y-1.5 sm:col-span-2">
              <Label htmlFor="m-url">URL trang web *</Label>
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
              <Label htmlFor="m-method">HTTP Method</Label>
              <select
                id="m-method"
                value={form.method}
                onChange={(e) =>
                  setForm({ ...form, method: e.target.value as "GET" | "HEAD" | "POST" })
                }
                className="flex h-11 w-full rounded-lg border border-input bg-background px-3.5 py-2 text-base shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                <option value="GET">GET</option>
                <option value="HEAD">HEAD</option>
                <option value="POST">POST</option>
              </select>
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="m-status">HTTP Status kỳ vọng</Label>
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
              <Label htmlFor="m-interval">Chu kỳ kiểm tra (giây, tối thiểu 15)</Label>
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
              <Label htmlFor="m-timeout">Timeout (giây)</Label>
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
              <Label htmlFor="m-keyword">Từ khóa khớp nội dung (tùy chọn)</Label>
              <Input
                id="m-keyword"
                placeholder="VD: OK hoặc tên thương hiệu phải xuất hiện trong HTML/JSON"
                value={form.keyword}
                onChange={(e) => setForm({ ...form, keyword: e.target.value })}
              />
            </div>
          </div>

          <div className="flex flex-col gap-4 rounded-xl border p-4">
            <div className="flex items-center justify-between gap-4">
              <div>
                <p className="text-base font-medium">Kiểm tra chứng chỉ SSL</p>
                <p className="text-sm text-muted-foreground">
                  Theo dõi ngày hết hạn TLS/SSL với các địa chỉ HTTPS
                </p>
              </div>
              <Switch
                checked={form.check_ssl}
                onCheckedChange={(checked) => setForm({ ...form, check_ssl: checked })}
              />
            </div>

            <div className="flex items-center justify-between gap-4 border-t pt-4">
              <div>
                <p className="text-base font-medium">Kích hoạt giám sát ngay</p>
                <p className="text-sm text-muted-foreground">
                  Tắt tùy chọn này nếu muốn lưu ở trạng thái tạm dừng
                </p>
              </div>
              <Switch
                checked={form.is_active}
                onCheckedChange={(checked) => setForm({ ...form, is_active: checked })}
              />
            </div>
          </div>

          <div className="flex justify-end gap-3 pt-2">
            <Button type="button" variant="outline" onClick={() => onOpenChange(false)}>
              Hủy
            </Button>
            <Button type="submit" disabled={saving}>
              {saving ? "Đang lưu..." : initial ? "Lưu thay đổi" : "Tạo Monitor"}
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  );
}
