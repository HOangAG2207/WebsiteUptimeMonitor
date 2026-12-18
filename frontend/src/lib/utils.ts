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

export function getDateLocale(locale: Locale): string {
  if (locale === "en") return "en-US";
  if (locale === "zh") return "zh-CN";
  return "vi-VN";
}

export function formatRelativeTime(iso?: string | null, locale: Locale = "vi"): string {
  if (!iso) {
    if (locale === "en") return "Not checked yet";
    if (locale === "zh") return "尚未检查";
    return "Chưa kiểm tra";
  }
  const date = new Date(iso);
  const diffSec = Math.max(0, Math.floor((Date.now() - date.getTime()) / 1000));
  if (diffSec < 10) {
    if (locale === "en") return "Just now";
    if (locale === "zh") return "刚刚";
    return "Vừa xong";
  }
  if (diffSec < 60) {
    if (locale === "en") return `${diffSec}s ago`;
    if (locale === "zh") return `${diffSec}秒前`;
    return `${diffSec} giây trước`;
  }
  if (diffSec < 3600) {
    const mins = Math.floor(diffSec / 60);
    if (locale === "en") return `${mins}m ago`;
    if (locale === "zh") return `${mins}分钟前`;
    return `${mins} phút trước`;
  }
  if (diffSec < 86400) {
    const hrs = Math.floor(diffSec / 3600);
    if (locale === "en") return `${hrs}h ago`;
    if (locale === "zh") return `${hrs}小时前`;
    return `${hrs} giờ trước`;
  }
  return date.toLocaleString(getDateLocale(locale));
}

export function formatDateTime(iso?: string | null, locale: Locale = "vi"): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleString(getDateLocale(locale), {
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
