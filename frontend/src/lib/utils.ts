import { type ClassValue, clsx } from "clsx";
import { twMerge } from "tailwind-merge";
import type { Locale } from "@/lib/i18n";

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}

export function formatDuration(seconds: number): string {
  if (!seconds || seconds < 0) return "0s";
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const s = seconds % 60;
  const parts: string[] = [];
  if (d > 0) parts.push(`${d}d`);
  if (h > 0) parts.push(`${h}h`);
  if (m > 0) parts.push(`${m}m`);
  if (s > 0 || parts.length === 0) parts.push(`${s}s`);
  return parts.join(" ");
}

export function formatRelativeTime(iso?: string | null, locale: Locale = "vi"): string {
  if (!iso) return locale === "en" ? "Not checked yet" : "Chưa kiểm tra";
  const date = new Date(iso);
  const diffSec = Math.max(0, Math.floor((Date.now() - date.getTime()) / 1000));
  if (diffSec < 10) return locale === "en" ? "Just now" : "Vừa xong";
  if (diffSec < 60) {
    return locale === "en" ? `${diffSec}s ago` : `${diffSec} giây trước`;
  }
  if (diffSec < 3600) {
    const mins = Math.floor(diffSec / 60);
    return locale === "en" ? `${mins}m ago` : `${mins} phút trước`;
  }
  if (diffSec < 86400) {
    const hrs = Math.floor(diffSec / 3600);
    return locale === "en" ? `${hrs}h ago` : `${hrs} giờ trước`;
  }
  return date.toLocaleString(locale === "en" ? "en-US" : "vi-VN");
}

export function formatDateTime(iso?: string | null, locale: Locale = "vi"): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleString(locale === "en" ? "en-US" : "vi-VN", {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
  });
}

export type SSLStatusLevel = "expired" | "warning" | "valid" | "none";

export function getSSLStatus(
  checkSSL: boolean,
  daysLeft: number | null | undefined,
  warningDays = 14
): SSLStatusLevel {
  if (!checkSSL || daysLeft === null || daysLeft === undefined) return "none";
  const threshold = warningDays > 0 ? warningDays : 14;
  if (daysLeft <= 0) return "expired";
  if (daysLeft <= threshold) return "warning";
  return "valid";
}
