import { cn } from "@/lib/utils";

interface BrandLogoProps {
  className?: string;
}

export function BrandLogo({ className }: BrandLogoProps) {
  return (
    <img
      src="/logo.png"
      alt="Uptime Monitor"
      className={cn(
        "h-8 w-8 shrink-0 rounded-lg bg-white p-0.5 object-contain shadow-sm",
        className
      )}
    />
  );
}
