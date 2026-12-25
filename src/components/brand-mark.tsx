import { useAppearance } from "@/components/appearance-provider";
import { appIconPath, type AppIconId } from "@/lib/appearance";
import { cn } from "@/lib/utils";

/** SaveState 2x2 PlayStation memory-card mark following the picked app icon. */
export function BrandMark({
  className,
  title,
  iconId,
}: {
  className?: string;
  title?: string;
  iconId?: AppIconId;
}) {
  const { appearance } = useAppearance();
  const src = appIconPath(iconId ?? appearance.appIcon);
  return (
    <img
      src={src}
      alt={title ?? ""}
      aria-hidden={title ? undefined : true}
      draggable={false}
      className={cn("select-none rounded-full object-contain", className)}
    />
  );
}
