import React, { useEffect, useState } from "react";
import { KeyRound, Trash2, UserPlus, Users } from "lucide-react";
import { useAuth } from "@/context/AuthContext";
import { useLocale } from "@/context/LocaleContext";
import { api } from "@/lib/api";
import type { User } from "@/types";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";

export function SettingsPage() {
  const { user } = useAuth();
  const { t } = useLocale();
  const isAdmin = user?.role === "admin";

  // Change password state
  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [pwMsg, setPwMsg] = useState<{ type: "ok" | "err"; text: string } | null>(null);
  const [pwLoading, setPwLoading] = useState(false);

  // Admin users state
  const [users, setUsers] = useState<User[]>([]);
  const [newUsername, setNewUsername] = useState("");
  const [newEmail, setNewEmail] = useState("");
  const [newUserPassword, setNewUserPassword] = useState("");
  const [newRole, setNewRole] = useState<"member" | "admin">("member");
  const [userMsg, setUserMsg] = useState<{ type: "ok" | "err"; text: string } | null>(null);

  const loadUsers = async () => {
    if (!isAdmin) return;
    try {
      const res = await api.listUsers();
      setUsers(res.users);
    } catch (err) {
      console.error(err);
    }
  };

  useEffect(() => {
    loadUsers();
  }, [isAdmin]);

  const handleChangePassword = async (e: React.FormEvent) => {
    e.preventDefault();
    setPwMsg(null);
    setPwLoading(true);
    try {
      await api.changePassword(currentPassword, newPassword);
      setPwMsg({ type: "ok", text: t("settings.passwordSuccess") });
      setCurrentPassword("");
      setNewPassword("");
    } catch (err) {
      setPwMsg({
        type: "err",
        text: err instanceof Error ? err.message : t("settings.passwordFailed"),
      });
    } finally {
      setPwLoading(false);
    }
  };

  const handleCreateUser = async (e: React.FormEvent) => {
    e.preventDefault();
    setUserMsg(null);
    try {
      await api.createUser({
        username: newUsername,
        email: newEmail,
        password: newUserPassword,
        role: newRole,
      });
      setUserMsg({ type: "ok", text: t("settings.userCreated", { username: newUsername }) });
      setNewUsername("");
      setNewEmail("");
      setNewUserPassword("");
      setNewRole("member");
      await loadUsers();
    } catch (err) {
      setUserMsg({
        type: "err",
        text: err instanceof Error ? err.message : t("settings.userCreateFailed"),
      });
    }
  };

  const handleDeleteUser = async (target: User) => {
    if (!window.confirm(t("settings.confirmDeleteUser", { username: target.username }))) return;
    try {
      await api.deleteUser(target.id);
      await loadUsers();
    } catch (err) {
      alert(err instanceof Error ? err.message : t("settings.deleteFailed"));
    }
  };

  return (
    <div className="space-y-5 sm:space-y-6">
      <div className="space-y-0.5">
        <h1 className="text-xl sm:text-2xl font-bold tracking-tight">{t("settings.title")}</h1>
        <p className="text-sm text-muted-foreground">{t("settings.subtitle")}</p>
      </div>

      {/* Change Password */}
      <Card className="max-w-xl">
        <CardHeader>
          <CardTitle className="flex items-center gap-2 text-base">
            <KeyRound className="h-4 w-4 text-primary" /> {t("settings.changePasswordTitle")}
          </CardTitle>
          <CardDescription>
            {t("settings.loggedInAs")} <strong>{user?.username}</strong> ({user?.email})
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleChangePassword} className="space-y-4">
            {pwMsg && (
              <div
                className={`rounded-lg border px-3 py-2 text-sm ${
                  pwMsg.type === "ok"
                    ? "border-emerald-500/40 bg-emerald-500/10 text-emerald-500 dark:text-emerald-400"
                    : "border-red-500/40 bg-red-500/10 text-red-500 dark:text-red-400"
                }`}
              >
                {pwMsg.text}
              </div>
            )}
            <div className="space-y-1.5">
              <Label htmlFor="cur-pw">{t("settings.currentPassword")}</Label>
              <Input
                id="cur-pw"
                type="password"
                required
                value={currentPassword}
                onChange={(e) => setCurrentPassword(e.target.value)}
              />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="new-pw">{t("settings.newPassword")}</Label>
              <Input
                id="new-pw"
                type="password"
                minLength={6}
                required
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
              />
            </div>
            <Button type="submit" disabled={pwLoading}>
              {pwLoading ? t("settings.updating") : t("settings.updatePassword")}
            </Button>
          </form>
        </CardContent>
      </Card>

      {/* Admin Internal Users */}
      {isAdmin && (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2 text-base">
                <UserPlus className="h-4 w-4 text-primary" /> {t("settings.createUserTitle")}
              </CardTitle>
              <CardDescription>{t("settings.createUserDesc")}</CardDescription>
            </CardHeader>
            <CardContent>
              <form onSubmit={handleCreateUser} className="space-y-3.5">
                {userMsg && (
                  <div
                    className={`rounded-lg border px-3 py-2 text-sm ${
                      userMsg.type === "ok"
                        ? "border-emerald-500/40 bg-emerald-500/10 text-emerald-500 dark:text-emerald-400"
                        : "border-red-500/40 bg-red-500/10 text-red-500 dark:text-red-400"
                    }`}
                  >
                    {userMsg.text}
                  </div>
                )}
                <div className="space-y-1.5">
                  <Label htmlFor="u-name">{t("settings.username")}</Label>
                  <Input
                    id="u-name"
                    required
                    minLength={3}
                    value={newUsername}
                    onChange={(e) => setNewUsername(e.target.value)}
                  />
                </div>
                <div className="space-y-1.5">
                  <Label htmlFor="u-email">{t("settings.email")}</Label>
                  <Input
                    id="u-email"
                    type="email"
                    required
                    value={newEmail}
                    onChange={(e) => setNewEmail(e.target.value)}
                  />
                </div>
                <div className="space-y-1.5">
                  <Label htmlFor="u-pw">{t("settings.initialPassword")}</Label>
                  <Input
                    id="u-pw"
                    type="password"
                    required
                    minLength={6}
                    value={newUserPassword}
                    onChange={(e) => setNewUserPassword(e.target.value)}
                  />
                </div>
                <div className="space-y-1.5">
                  <Label htmlFor="u-role">{t("settings.role")}</Label>
                  <select
                    id="u-role"
                    value={newRole}
                    onChange={(e) => setNewRole(e.target.value as "member" | "admin")}
                    className="flex h-10 w-full rounded-lg border border-input bg-background px-3 py-1.5 text-sm"
                  >
                    <option value="member">{t("settings.roleMember")}</option>
                    <option value="admin">{t("settings.roleAdmin")}</option>
                  </select>
                </div>
                <Button type="submit">{t("settings.createUserBtn")}</Button>
              </form>
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2 text-base">
                <Users className="h-4 w-4 text-primary" />{" "}
                {t("settings.userListTitle", { count: users.length })}
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-2.5">
              {users.map((u) => (
                <div
                  key={u.id}
                  className="flex items-center justify-between gap-2 rounded-lg border p-3 text-sm"
                >
                  <div className="space-y-0.5 min-w-0">
                    <div className="flex flex-wrap items-center gap-2 font-medium">
                      <span className="truncate">{u.username}</span>
                      <Badge variant={u.role === "admin" ? "default" : "secondary"}>
                        {u.role}
                      </Badge>
                    </div>
                    <p className="text-xs text-muted-foreground truncate">{u.email}</p>
                  </div>
                  {u.id !== user?.id && (
                    <Button
                      variant="ghost"
                      size="icon"
                      className="text-red-400 hover:text-red-300 shrink-0"
                      onClick={() => handleDeleteUser(u)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  )}
                </div>
              ))}
            </CardContent>
          </Card>
        </div>
      )}
    </div>
  );
}
