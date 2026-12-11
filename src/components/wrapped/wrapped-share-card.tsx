import { useState } from "react";
import { Download, Share2 } from "lucide-react";
import { BrandMark } from "@/components/brand-mark";
import { type WrappedData } from "@/lib/wrapped-derived";
import { type WrappedPalette } from "@/lib/wrapped-palette";
import { WrappedPoster } from "./wrapped-poster";
import {
  buildShareVariants,
  shareOrDownloadWrappedPng,
} from "./wrapped-share";

export function WrappedShareCard({
  data,
  palette,
}: {
  data: WrappedData;
  palette: WrappedPalette;
}) {
  const variants = buildShareVariants(palette);
  const [variantIdx, setVariantIdx] = useState(0);
  const [busy, setBusy] = useState(false);
  const [feedback, setFeedback] = useState<string | null>(null);
  const activeVariant = variants[variantIdx % variants.length] ?? variants[0]!;
  const lead = data.topGames[0];

  async function onExport() {
    setBusy(true);
    setFeedback(null);
    try {
      const outcome = await shareOrDownloadWrappedPng(data, activeVariant);
      setFeedback(outcome === "shared" ? "Shared PNG!" : "Saved 1200x680 PNG!");
    } catch {
      setFeedback("Could not export image.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="mx-auto w-full max-w-xl">
      <div
        className="overflow-hidden rounded-3xl border p-4 shadow-2xl transition-colors sm:p-5"
        style={{
          backgroundColor: activeVariant.cardBg,
          borderColor: activeVariant.border,
          color: activeVariant.text,
        }}
      >
        <div className="flex flex-col gap-4 sm:flex-row sm:items-stretch">
          <div className="flex flex-1 flex-col justify-between gap-3">
            <div>
              <span
                className="inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-[11px] font-black uppercase tracking-wider"
                style={{
                  backgroundColor: activeVariant.chipBg,
                  color: activeVariant.chipText,
                }}
              >
                <BrandMark className="size-3.5" title="SaveState" />
                SaveState {data.year}
              </span>
              <h3 className="mt-2.5 text-xl font-black tracking-tight sm:text-2xl">
                {data.profile.name}&rsquo;s {data.year} Wrap-Up
              </h3>
            </div>

            <div className="grid grid-cols-2 gap-2.5">
              <div
                className="rounded-xl border p-2.5"
                style={{
                  backgroundColor: activeVariant.bg,
                  borderColor: activeVariant.border,
                }}
              >
                <p
                  className="text-xl font-black tabular-nums"
                  style={{ color: activeVariant.accent }}
                >
                  {data.totals.hours.toLocaleString()}
                </p>
                <p
                  className="text-[10px] font-bold uppercase tracking-wider"
                  style={{ color: activeVariant.muted }}
                >
                  Hours
                </p>
              </div>
              <div
                className="rounded-xl border p-2.5"
                style={{
                  backgroundColor: activeVariant.bg,
                  borderColor: activeVariant.border,
                }}
              >
                <p
                  className="text-xl font-black tabular-nums"
                  style={{ color: activeVariant.accent }}
                >
                  {data.totals.gamesPlayed}
                </p>
                <p
                  className="text-[10px] font-bold uppercase tracking-wider"
                  style={{ color: activeVariant.muted }}
                >
                  Games
                </p>
              </div>
              <div
                className="rounded-xl border p-2.5"
                style={{
                  backgroundColor: activeVariant.bg,
                  borderColor: activeVariant.border,
                }}
              >
                <p
                  className="text-xl font-black tabular-nums"
                  style={{ color: activeVariant.accent }}
                >
                  {data.rhythm.daysPlayed}
                </p>
                <p
                  className="text-[10px] font-bold uppercase tracking-wider"
                  style={{ color: activeVariant.muted }}
                >
                  Days played
                </p>
              </div>
              <div
                className="rounded-xl border p-2.5"
                style={{
                  backgroundColor: activeVariant.bg,
                  borderColor: activeVariant.border,
                }}
              >
                <p
                  className="text-xl font-black tabular-nums"
                  style={{ color: activeVariant.accent }}
                >
                  {data.rhythm.longestStreak}d
                </p>
                <p
                  className="text-[10px] font-bold uppercase tracking-wider"
                  style={{ color: activeVariant.muted }}
                >
                  Longest streak
                </p>
              </div>
            </div>
          </div>

          {lead && (
            <div
              className="relative h-44 w-full shrink-0 overflow-hidden rounded-2xl border-2 sm:h-auto sm:w-40"
              style={{ borderColor: activeVariant.accent }}
            >
              <WrappedPoster
                title={lead.title}
                coverUrl={lead.coverUrl}
                className="size-full"
              />
              <div
                className="absolute inset-x-0 bottom-0 p-2.5"
                style={{
                  background:
                    "linear-gradient(180deg, transparent 0%, rgba(0,0,0,0.86) 100%)",
                }}
              >
                <p
                  className="text-[9px] font-black uppercase tracking-wider"
                  style={{ color: activeVariant.accent }}
                >
                  #1 Game
                </p>
                <p className="line-clamp-2 text-xs font-extrabold text-white">
                  {lead.title}
                </p>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* 3 color variants + Share/Download 44px controls */}
      <div className="mt-4 flex flex-wrap items-center justify-center gap-2">
        <div
          className="inline-flex items-center gap-1 rounded-full border p-1"
          style={{
            backgroundColor: "var(--w-hero-bg)",
            borderColor: "var(--w-hero-border)",
          }}
        >
          {variants.map((v, idx) => {
            const active = idx === variantIdx;
            return (
              <button
                key={v.id}
                type="button"
                aria-label={`Share card color variant: ${v.label}`}
                aria-pressed={active}
                onClick={() => setVariantIdx(idx)}
                className="inline-flex h-11 min-w-11 items-center justify-center gap-1.5 rounded-full px-3 text-xs font-bold transition"
                style={{
                  backgroundColor: active ? v.chipBg : "transparent",
                  color: active ? v.chipText : "var(--w-hero-text)",
                }}
              >
                <span
                  className="size-3 rounded-full border"
                  style={{ backgroundColor: v.accent, borderColor: v.border }}
                />
                <span>{v.label}</span>
              </button>
            );
          })}
        </div>

        <button
          type="button"
          disabled={busy}
          onClick={onExport}
          className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full px-5 text-sm font-black transition disabled:opacity-60"
          style={{
            backgroundColor: "var(--w-hero-accent-a)",
            color: "var(--w-on-accent-a)",
          }}
        >
          {typeof navigator !== "undefined" && typeof navigator.share === "function" ? (
            <Share2 className="size-4" />
          ) : (
            <Download className="size-4" />
          )}
          <span>{busy ? "Rendering PNG..." : "Share PNG"}</span>
        </button>
      </div>

      {feedback && (
        <p
          role="status"
          className="mt-2 text-center text-xs font-bold"
          style={{ color: "var(--w-hero-accent-b)" }}
        >
          {feedback}
        </p>
      )}
    </div>
  );
}
