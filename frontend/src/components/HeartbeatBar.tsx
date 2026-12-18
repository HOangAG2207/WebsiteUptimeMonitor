import type { HeartbeatPoint } from "@/types";
import { cn, formatDateTime } from "@/lib/utils";

interface HeartbeatBarProps {
  points?: HeartbeatPoint[];
  slots?: number;
}

export function HeartbeatBar({ points = [], slots = 30 }: HeartbeatBarProps) {
  const padded: (HeartbeatPoint | null)[] = [
    ...Array(Math.max(0, slots - points.length)).fill(null),
    ...points.slice(-slots),
  ];

  return (
    <div className="flex items-center gap-[3px]" aria-label="Lịch sử kiểm tra gần nhất">
      {padded.map((pt, idx) => {
        if (!pt) {
          return (
            <div
              key={idx}
              className="h-6 w-1.5 rounded-sm bg-muted/60"
              title="Chưa có dữ liệu"
            />
          );
        }
        const isUp = pt.status === "up";
        const tooltip = `${isUp ? "UP" : "DOWN"} • HTTP ${pt.status_code || "N/A"} • ${
          pt.response_time_ms
        }ms • ${formatDateTime(pt.checked_at)}`;

        return (
          <div
            key={idx}
            title={tooltip}
            className={cn(
              "h-6 w-1.5 rounded-sm transition-transform hover:scale-y-125",
              isUp ? "bg-emerald-500" : "bg-red-500"
            )}
          />
        );
      })}
    </div>
  );
}
