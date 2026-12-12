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
  const headingBlock = (
    <div className="flex flex-col items-center gap-1.5 text-center min-[900px]:items-start min-[900px]:gap-2 min-[900px]:text-left">
      <WrappedTypeHeading
        text="THANK YOU"
        seen={seen}
        onHero
        accentColor={heroAccent}
        className="min-[900px]:text-left"
      />
      <p
        className="hidden text-sm min-[900px]:block min-[900px]:text-base"
        style={{ color: "var(--w-hero-muted)" }}
      >
        Every hour from your {data.year} log, ready to save or copy.
      </p>
    </div>
  );

  const bottomLinks = (
    <div className="flex flex-wrap items-center justify-center gap-3">
      <button
        type="button"
        onClick={onReplay}
        className="inline-flex h-11 min-w-11 items-center gap-1.5 rounded-full border px-3.5 text-xs font-bold opacity-85 transition hover:opacity-100"
        style={{
          backgroundColor: "var(--w-hero-bg)",
          borderColor: "var(--w-hero-border)",
          color: "var(--w-hero-text)",
        }}
      >
        <RotateCcw className="size-3.5" />
        <span>Replay</span>
      </button>

      <Link
        to="/stats"
        className="inline-flex h-11 min-w-11 items-center rounded-full border px-3.5 text-xs font-bold opacity-85 transition hover:opacity-100"
        style={{
          borderColor: "var(--w-hero-border)",
          color: "var(--w-hero-text)",
        }}
      >
        <span>Back to Stats</span>
      </Link>
    </div>
  );

  return (
    <WrappedReveal seen={seen} index={0} fadeOnly className="w-full">
      <WrappedShareCard
        data={data}
        palette={palette}
        controlsSlot={headingBlock}
        bottomSlot={bottomLinks}
      />
    </WrappedReveal>
  );
}
