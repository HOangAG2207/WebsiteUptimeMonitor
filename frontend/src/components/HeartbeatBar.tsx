import type { HeartbeatPoint } from "@/types";
import { useLocale } from "@/context/LocaleContext";
import { cn, formatDateTime } from "@/lib/utils";

interface HeartbeatBarProps {
  points?: HeartbeatPoint[];
  slots?: number;
}

export function HeartbeatBar({ points = [], slots = 30 }: HeartbeatBarProps) {
  const { locale, t } = useLocale();
  const padded: (HeartbeatPoint | null)[] = [
    ...Array(Math.max(0, slots - points.length)).fill(null),
    ...points.slice(-slots),
  ];

  return (
    <div className="flex items-center gap-[2px] sm:gap-[3px] max-w-full overflow-x-auto py-0.5" aria-label={t("heartbeat.ariaLabel")}>
      {padded.map((pt, idx) => {
        if (!pt) {
          return (
            <div
              key={idx}
              className="h-6 w-1.5 sm:h-7 sm:w-2 shrink-0 rounded-sm bg-muted/60"
              title={t("heartbeat.noData")}
            />
          );
        }
        const isUp = pt.status === "up";
        const tooltip = `${isUp ? "UP" : "DOWN"} • HTTP ${pt.status_code || "N/A"} • ${
          pt.response_time_ms
        }ms • ${formatDateTime(pt.checked_at, locale)}`;

        return (
          <div
            key={idx}
            title={tooltip}
            className={cn(
              "h-6 w-1.5 sm:h-7 sm:w-2 shrink-0 rounded-sm transition-transform hover:scale-y-125",
              isUp ? "bg-emerald-500" : "bg-red-500"
            )}
          />
        );
      })}
    </div>
  );
}
