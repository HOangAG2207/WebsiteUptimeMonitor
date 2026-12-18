import { Lock } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { useLocale } from "@/context/LocaleContext";
import { getDateLocale, getSSLStatus } from "@/lib/utils";

interface SSLBadgeProps {
  checkSSL: boolean;
  daysLeft: number | null;
  warningDays?: number;
  expiryAt?: string | null;
  issuer?: string;
  showThresholdInLabel?: boolean;
}

export function SSLBadge({
  checkSSL,
  daysLeft,
  warningDays = 14,
  expiryAt,
  issuer,
  showThresholdInLabel = false,
}: SSLBadgeProps) {
  const { locale, t } = useLocale();
  const warnDays = warningDays > 0 ? warningDays : 14;
  const sslStatus = getSSLStatus(checkSSL, daysLeft, warnDays);

  if (sslStatus === "none") return null;

  const dateLocale = getDateLocale(locale);
  const formattedExpiry = expiryAt
    ? new Date(expiryAt).toLocaleDateString(dateLocale, {
        day: "2-digit",
        month: "2-digit",
        year: "numeric",
      })
    : null;

  const expiryLine = formattedExpiry
    ? t("detail.sslExpires", { date: formattedExpiry, issuer: issuer || "TLS" })
    : t("detail.sslNoInfo");
  const warnLine = t("dashboard.sslWarningTooltip", { days: warnDays });
  const titleText = `${expiryLine} • ${warnLine}`;

  const colorClasses =
    sslStatus === "expired"
      ? "border-red-500/70 text-red-600 dark:text-red-400"
      : sslStatus === "warning"
      ? "border-amber-500/70 text-amber-600 dark:text-amber-400"
      : "border-sky-500/70 text-sky-600 dark:text-sky-400";

  const label =
    sslStatus === "expired"
      ? t("dashboard.sslExpired")
      : showThresholdInLabel
      ? `SSL ${daysLeft}d (≤${warnDays}d)`
      : `SSL ${daysLeft}d`;

  return (
    <span className="group/ssl relative inline-flex">
      <Badge
        variant="outline"
        title={titleText}
        className={`text-[11px] px-2 py-0.5 bg-transparent cursor-help ${colorClasses}`}
      >
        <Lock className="h-3 w-3" />
        {label}
      </Badge>

      <span
        role="tooltip"
        className="pointer-events-none absolute bottom-full left-1/2 z-50 mb-1.5 -translate-x-1/2 whitespace-nowrap rounded-lg border bg-popover px-2.5 py-1.5 text-xs text-popover-foreground shadow-md opacity-0 transition-opacity duration-150 group-hover/ssl:opacity-100"
      >
        <span className="block font-medium">{expiryLine}</span>
        <span className="block text-[11px] text-muted-foreground">{warnLine}</span>
      </span>
    </span>
  );
}
