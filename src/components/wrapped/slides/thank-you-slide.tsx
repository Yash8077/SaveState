import { Link } from "@tanstack/react-router";
import { RotateCcw } from "lucide-react";
import { type WrappedData } from "@/lib/wrapped-derived";
import { type WrappedPalette } from "@/lib/wrapped-palette";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";
import { WrappedShareCard } from "../wrapped-share-card";

export function ThankYouSlide({
  data,
  palette,
  seen,
  heroAccent = "var(--w-hero-accent-b)",
  onReplay,
}: {
  data: WrappedData;
  palette: WrappedPalette;
  seen: boolean;
  heroAccent?: string;
  onReplay: () => void;
}) {
  const headingAndReplay = (
    <div className="flex flex-col items-center gap-3 text-center min-[900px]:items-start min-[900px]:text-left">
      <WrappedTypeHeading
        text="THANK YOU"
        seen={seen}
        onHero
        accentColor={heroAccent}
        className="min-[900px]:text-left"
      />
      <p
        className="text-sm min-[900px]:text-base"
        style={{ color: "var(--w-hero-muted)" }}
      >
        Every hour from your {data.year} log, ready to save, copy, or share.
      </p>
      <div className="flex flex-wrap items-center justify-center gap-2.5 min-[900px]:justify-start">
        <button
          type="button"
          onClick={onReplay}
          className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full border px-4 text-xs font-bold transition"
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
          className="inline-flex h-11 min-w-11 items-center rounded-full border px-4 text-xs font-bold transition"
          style={{
            borderColor: "var(--w-hero-border)",
            color: "var(--w-hero-text)",
          }}
        >
          <span>Back to Stats</span>
        </Link>
      </div>
    </div>
  );

  return (
    <WrappedReveal seen={seen} index={0} className="w-full">
      <WrappedShareCard
        data={data}
        palette={palette}
        controlsSlot={headingAndReplay}
      />
    </WrappedReveal>
  );
}
