import { Link } from "@tanstack/react-router";
import { RotateCcw } from "lucide-react";
import { type WrappedData } from "@/lib/wrapped-derived";
import { type WrappedPalette } from "@/lib/wrapped-palette";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";
import { WrappedShareCard } from "../wrapped-share-card";

export function ThankYouSlide({
  data,
  palette,
  active,
  onReplay,
}: {
  data: WrappedData;
  palette: WrappedPalette;
  active: boolean;
  onReplay: () => void;
}) {
  return (
    <div className="flex w-full max-w-2xl flex-col items-center text-center">
      <WrappedTypeHeading text="THANK YOU" active={active} onHero />

      <WrappedReveal active={active} index={1} className="mt-2">
        <p className="text-sm" style={{ color: "var(--w-hero-muted)" }}>
          Every hour from your {data.year} log, ready to save or share.
        </p>
      </WrappedReveal>

      <WrappedReveal active={active} index={2} className="mt-5 w-full">
        <WrappedShareCard data={data} palette={palette} />
      </WrappedReveal>

      <WrappedReveal active={active} index={3} className="mt-6">
        <div className="flex flex-wrap items-center justify-center gap-3">
          <button
            type="button"
            onClick={onReplay}
            className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full border px-5 text-sm font-bold transition"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-border)",
              color: "var(--w-hero-text)",
            }}
          >
            <RotateCcw className="size-4" />
            <span>Replay from start</span>
          </button>

          <Link
            to="/stats"
            className="inline-flex h-11 min-w-11 items-center rounded-full border px-5 text-sm font-bold transition"
            style={{
              borderColor: "var(--w-hero-border)",
              color: "var(--w-hero-text)",
            }}
          >
            <span>Back to Stats</span>
          </Link>
        </div>
      </WrappedReveal>
    </div>
  );
}
