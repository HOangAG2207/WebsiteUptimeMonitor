import React, { useEffect, useState } from "react";
import { KeyRound, Trash2, UserPlus, Users } from "lucide-react";
import { useAuth } from "@/context/AuthContext";
import { api } from "@/lib/api";
import type { User } from "@/types";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";

export function SettingsPage() {
  const { user } = useAuth();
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
      setPwMsg({ type: "ok", text: "Đổi mật khẩu thành công." });
      setCurrentPassword("");
      setNewPassword("");
    } catch (err) {
      setPwMsg({
        type: "err",
        text: err instanceof Error ? err.message : "Đổi mật khẩu thất bại",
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
      setUserMsg({ type: "ok", text: `Đã tạo tài khoản "${newUsername}".` });
      setNewUsername("");
      setNewEmail("");
      setNewUserPassword("");
      setNewRole("member");
      await loadUsers();
    } catch (err) {
      setUserMsg({
        type: "err",
        text: err instanceof Error ? err.message : "Không thể tạo tài khoản",
      });
    }
  };

  const handleDeleteUser = async (target: User) => {
    if (!window.confirm(`Xóa tài khoản nội bộ "${target.username}"?`)) return;
    try {
      await api.deleteUser(target.id);
      await loadUsers();
    } catch (err) {
      alert(err instanceof Error ? err.message : "Xóa thất bại");
    }
  };

  return (
    <div className="space-y-7">
      <div className="space-y-1">
        <h1 className="text-3xl font-bold tracking-tight">Tài khoản & Quản trị nội bộ</h1>
        <p className="text-base text-muted-foreground">
          Đổi mật khẩu cá nhân và quản lý danh sách người dùng được phép truy cập hệ thống.
        </p>
      </div>

      {/* Change Password */}
      <Card className="max-w-2xl">
        <CardHeader>
          <CardTitle className="flex items-center gap-2.5 text-lg">
            <KeyRound className="h-5 w-5 text-primary" /> Đổi mật khẩu
          </CardTitle>
          <CardDescription>
            Đang đăng nhập với tài khoản <strong>{user?.username}</strong> ({user?.email})
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleChangePassword} className="space-y-5">
            {pwMsg && (
              <div
                className={`rounded-lg border px-4 py-3 text-base ${
                  pwMsg.type === "ok"
                    ? "border-emerald-500/40 bg-emerald-500/10 text-emerald-400"
                    : "border-red-500/40 bg-red-500/10 text-red-400"
                }`}
              >
                {pwMsg.text}
              </div>
            )}
            <div className="space-y-2">
              <Label htmlFor="cur-pw">Mật khẩu hiện tại</Label>
              <Input
                id="cur-pw"
                type="password"
                required
                value={currentPassword}
                onChange={(e) => setCurrentPassword(e.target.value)}
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="new-pw">Mật khẩu mới (tối thiểu 6 ký tự)</Label>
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
              {pwLoading ? "Đang cập nhật..." : "Cập nhật mật khẩu"}
            </Button>
          </form>
        </CardContent>
      </Card>

      {/* Admin Internal Users */}
      {isAdmin && (
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2.5 text-lg">
                <UserPlus className="h-5 w-5 text-primary" /> Tạo tài khoản nội bộ
              </CardTitle>
              <CardDescription>Chỉ Admin mới có quyền thêm tài khoản mới.</CardDescription>
            </CardHeader>
            <CardContent>
              <form onSubmit={handleCreateUser} className="space-y-4">
                {userMsg && (
                  <div
                    className={`rounded-lg border px-4 py-3 text-base ${
                      userMsg.type === "ok"
                        ? "border-emerald-500/40 bg-emerald-500/10 text-emerald-400"
                        : "border-red-500/40 bg-red-500/10 text-red-400"
                    }`}
                  >
                    {userMsg.text}
                  </div>
                )}
                <div className="space-y-2">
                  <Label htmlFor="u-name">Username</Label>
                  <Input
                    id="u-name"
                    required
                    minLength={3}
                    value={newUsername}
                    onChange={(e) => setNewUsername(e.target.value)}
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="u-email">Email</Label>
                  <Input
                    id="u-email"
                    type="email"
                    required
                    value={newEmail}
                    onChange={(e) => setNewEmail(e.target.value)}
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="u-pw">Mật khẩu ban đầu</Label>
                  <Input
                    id="u-pw"
                    type="password"
                    required
                    minLength={6}
                    value={newUserPassword}
                    onChange={(e) => setNewUserPassword(e.target.value)}
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="u-role">Vai trò</Label>
                  <select
                    id="u-role"
                    value={newRole}
                    onChange={(e) => setNewRole(e.target.value as "member" | "admin")}
                    className="flex h-11 w-full rounded-lg border border-input bg-background px-3.5 py-2 text-base"
                  >
                    <option value="member">Member</option>
                    <option value="admin">Admin</option>
                  </select>
                </div>
                <Button type="submit">Tạo tài khoản</Button>
              </form>
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2.5 text-lg">
                <Users className="h-5 w-5 text-primary" /> Danh sách tài khoản ({users.length})
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-3">
              {users.map((u) => (
                <div
                  key={u.id}
                  className="flex items-center justify-between rounded-xl border p-4 text-base"
                >
                  <div className="space-y-0.5">
                    <div className="flex items-center gap-2.5 font-medium">
                      <span>{u.username}</span>
                      <Badge variant={u.role === "admin" ? "default" : "secondary"}>
                        {u.role}
                      </Badge>
                    </div>
                    <p className="text-sm text-muted-foreground">{u.email}</p>
                  </div>
                  {u.id !== user?.id && (
                    <Button
                      variant="ghost"
                      size="icon"
                      className="text-red-400 hover:text-red-300"
                      onClick={() => handleDeleteUser(u)}
                    >
                      <Trash2 className="h-5 w-5" />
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
