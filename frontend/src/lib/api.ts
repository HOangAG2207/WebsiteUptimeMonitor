import type {
  CheckResult,
  DashboardSummary,
  Incident,
  Monitor,
  MonitorFormValues,
  MonitorGroup,
  MonitorStats,
  User,
} from "@/types";

const BASE_URL = (import.meta.env.VITE_API_BASE_URL || "").replace(/\/$/, "");
const TOKEN_KEY = "uptime_monitor_jwt";

export function getStoredToken(): string | null {
  return localStorage.getItem(TOKEN_KEY);
}

export function setStoredToken(token: string | null) {
  if (token) {
    localStorage.setItem(TOKEN_KEY, token);
  } else {
    localStorage.removeItem(TOKEN_KEY);
  }
}

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const token = getStoredToken();
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    ...(options.headers as Record<string, string> | undefined),
  };
  if (token) {
    headers["Authorization"] = `Bearer ${token}`;
  }

  const res = await fetch(`${BASE_URL}${path}`, {
    ...options,
    headers,
  });

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    if (res.status === 401 && path !== "/api/auth/login") {
      setStoredToken(null);
      window.dispatchEvent(new Event("auth:unauthorized"));
    }
    throw new Error(data.error || `Request failed (${res.status})`);
  }
  return data as T;
}

export const api = {
  login: (identifier: string, password: string) =>
    request<{ token: string; user: User }>("/api/auth/login", {
      method: "POST",
      body: JSON.stringify({ identifier, password }),
    }),

  me: () => request<{ user: User }>("/api/auth/me"),

  changePassword: (current_password: string, new_password: string) =>
    request<{ message: string }>("/api/auth/password", {
      method: "PUT",
      body: JSON.stringify({ current_password, new_password }),
    }),

  listUsers: () => request<{ users: User[] }>("/api/users"),

  createUser: (payload: {
    username: string;
    email: string;
    password: string;
    role: "admin" | "member";
  }) =>
    request<{ user: User }>("/api/users", {
      method: "POST",
      body: JSON.stringify(payload),
    }),

  deleteUser: (id: number) =>
    request<{ message: string }>(`/api/users/${id}`, { method: "DELETE" }),

  dashboardSummary: () => request<DashboardSummary>("/api/dashboard/summary"),

  listGroups: () => request<{ groups: MonitorGroup[] }>("/api/groups"),

  createGroup: (payload: { name: string; sort_order?: number }) =>
    request<{ group: MonitorGroup }>("/api/groups", {
      method: "POST",
      body: JSON.stringify(payload),
    }),

  updateGroup: (id: number, payload: { name: string; sort_order?: number }) =>
    request<{ group: MonitorGroup }>(`/api/groups/${id}`, {
      method: "PUT",
      body: JSON.stringify(payload),
    }),

  deleteGroup: (id: number) =>
    request<{ message: string }>(`/api/groups/${id}`, { method: "DELETE" }),

  listMonitors: () => request<{ monitors: Monitor[] }>("/api/monitors"),

  getMonitor: (id: number) => request<{ monitor: Monitor }>(`/api/monitors/${id}`),

  createMonitor: (payload: MonitorFormValues) =>
    request<{ monitor: Monitor }>("/api/monitors", {
      method: "POST",
      body: JSON.stringify(payload),
    }),

  updateMonitor: (id: number, payload: MonitorFormValues) =>
    request<{ monitor: Monitor }>(`/api/monitors/${id}`, {
      method: "PUT",
      body: JSON.stringify(payload),
    }),

  deleteMonitor: (id: number) =>
    request<{ message: string }>(`/api/monitors/${id}`, { method: "DELETE" }),

  toggleMonitor: (id: number) =>
    request<{ monitor: Monitor }>(`/api/monitors/${id}/toggle`, {
      method: "POST",
    }),

  checkMonitorNow: (id: number) =>
    request<{ result: CheckResult; monitor: Monitor }>(`/api/monitors/${id}/check`, {
      method: "POST",
    }),

  getMonitorStats: (id: number, range: "24h" | "7d" | "30d") =>
    request<MonitorStats>(`/api/monitors/${id}/stats?range=${range}`),

  getMonitorChecks: (id: number, limit = 50) =>
    request<{ checks: CheckResult[] }>(`/api/monitors/${id}/checks?limit=${limit}`),

  listIncidents: (params?: { status?: string; monitor_id?: number; limit?: number }) => {
    const qs = new URLSearchParams();
    if (params?.status) qs.set("status", params.status);
    if (params?.monitor_id) qs.set("monitor_id", String(params.monitor_id));
    if (params?.limit) qs.set("limit", String(params.limit));
    const query = qs.toString();
    return request<{ incidents: Incident[] }>(`/api/incidents${query ? `?${query}` : ""}`);
  },
};
