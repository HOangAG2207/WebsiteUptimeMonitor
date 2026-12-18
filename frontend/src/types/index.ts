export interface User {
  id: number;
  username: string;
  email: string;
  role: "admin" | "member";
  created_at: string;
  updated_at: string;
}

export interface HeartbeatPoint {
  status: "up" | "down" | "pending";
  status_code: number;
  response_time_ms: number;
  checked_at: string;
}

export interface MonitorGroup {
  id: number;
  name: string;
  sort_order: number;
  created_at: string;
  updated_at: string;
}

export interface Monitor {
  id: number;
  name: string;
  group_id: number | null;
  group?: MonitorGroup | null;
  group_name: string;
  url: string;
  method: "GET" | "HEAD" | "POST";
  expected_status: number;
  interval_seconds: number;
  timeout_seconds: number;
  keyword: string;
  check_ssl: boolean;
  ssl_warning_days: number;
  is_active: boolean;
  current_status: "up" | "down" | "pending";
  last_checked_at: string | null;
  last_response_time_ms: number;
  last_status_code: number;
  last_error: string;
  ssl_expiry_at: string | null;
  ssl_days_left: number | null;
  ssl_issuer: string;
  created_at: string;
  updated_at: string;
  uptime_24h?: number | null;
  down_count_24h?: number;
  recent_heartbeats?: HeartbeatPoint[];
}

export interface MonitorFormValues {
  name: string;
  group_id: number | null;
  url: string;
  method: "GET" | "HEAD" | "POST";
  expected_status: number;
  interval_seconds: number;
  timeout_seconds: number;
  keyword: string;
  check_ssl: boolean;
  ssl_warning_days: number;
  is_active: boolean;
}

export interface CheckResult {
  id: number;
  monitor_id: number;
  status: "up" | "down";
  status_code: number;
  response_time_ms: number;
  keyword_matched: boolean | null;
  ssl_valid: boolean | null;
  ssl_days_left: number | null;
  error_message: string;
  checked_at: string;
}

export interface Incident {
  id: number;
  monitor_id: number;
  monitor?: Monitor;
  status: "ongoing" | "resolved";
  cause: string;
  started_at: string;
  resolved_at: string | null;
  duration_seconds: number;
  created_at: string;
  updated_at: string;
}

export interface DashboardSummary {
  total_monitors: number;
  up_count: number;
  down_count: number;
  paused_count: number;
  pending_count: number;
  avg_response_time_ms: number;
  overall_uptime_24h: number;
  ongoing_incidents_count: number;
  ssl_expiring_soon_count: number;
}

export interface StatsSeriesPoint {
  timestamp: string;
  avg_response_ms: number;
  uptime_percent: number;
  total_checks: number;
  down_checks: number;
}

export interface MonitorStats {
  range: "24h" | "7d" | "30d";
  uptime_percentage: number;
  total_checks: number;
  up_checks: number;
  down_checks: number;
  avg_response_ms: number;
  min_response_ms: number;
  max_response_ms: number;
  series: StatsSeriesPoint[];
}
