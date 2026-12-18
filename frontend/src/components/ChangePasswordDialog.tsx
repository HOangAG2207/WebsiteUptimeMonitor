import React, { useEffect, useState } from "react";
import { KeyRound } from "lucide-react";
import { api } from "@/lib/api";
import { useAuth } from "@/context/AuthContext";
import { useLocale } from "@/context/LocaleContext";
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

interface ChangePasswordDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
}

export function ChangePasswordDialog({ open, onOpenChange }: ChangePasswordDialogProps) {
  const { user } = useAuth();
  const { t } = useLocale();
  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [msg, setMsg] = useState<{ type: "ok" | "err"; text: string } | null>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (open) {
      setCurrentPassword("");
      setNewPassword("");
      setMsg(null);
    }
  }, [open]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setMsg(null);
    setLoading(true);
    try {
      await api.changePassword(currentPassword, newPassword);
      setMsg({ type: "ok", text: t("settings.passwordSuccess") });
      setCurrentPassword("");
      setNewPassword("");
      window.setTimeout(() => onOpenChange(false), 900);
    } catch (err) {
      setMsg({
        type: "err",
        text: err instanceof Error ? err.message : t("settings.passwordFailed"),
      });
    } finally {
      setLoading(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-w-md">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <KeyRound className="h-4 w-4 text-primary" />
            {t("settings.changePasswordTitle")}
          </DialogTitle>
          <DialogDescription>
            {t("settings.loggedInAs")} <strong>{user?.username}</strong> ({user?.email})
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4 mt-1">
          {msg && (
            <div
              className={`rounded-lg border px-3 py-2 text-sm ${
                msg.type === "ok"
                  ? "border-emerald-500/40 bg-emerald-500/10 text-emerald-500 dark:text-emerald-400"
                  : "border-red-500/40 bg-red-500/10 text-red-500 dark:text-red-400"
              }`}
            >
              {msg.text}
            </div>
          )}

          <div className="space-y-1.5">
            <Label htmlFor="dlg-cur-pw">{t("settings.currentPassword")}</Label>
            <Input
              id="dlg-cur-pw"
              type="password"
              required
              autoFocus
              value={currentPassword}
              onChange={(e) => setCurrentPassword(e.target.value)}
            />
          </div>

          <div className="space-y-1.5">
            <Label htmlFor="dlg-new-pw">{t("settings.newPassword")}</Label>
            <Input
              id="dlg-new-pw"
              type="password"
              minLength={6}
              required
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
            />
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <Button type="button" variant="outline" onClick={() => onOpenChange(false)}>
              {t("common.cancel")}
            </Button>
            <Button type="submit" disabled={loading}>
              {loading ? t("settings.updating") : t("settings.updatePassword")}
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  );
}
