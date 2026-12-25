import { useState } from "react";
import { Check, Clock, Copy, Download, Flame, Gamepad2, Share2, Trophy } from "lucide-react";
import { BrandMark } from "@/components/brand-mark";
import { trophyTierSrc, trophyTiers } from "@/components/trophy-tier";
import {
  hasTrophySection,
  streakLabel,
  type WrappedData,
} from "@/lib/wrapped-derived";
import { type WrappedPalette } from "@/lib/wrapped-palette";
import { WrappedPoster } from "./wrapped-poster";
import {
  SHARE_DIMENSIONS,
  buildShareVariants,
  canCopyShareImage,
  copyWrappedPng,
  shareOrDownloadWrappedPng,
  type ShareCardFormat,
  type ShareCardLayout,
  type ShareCardVariant,
} from "./wrapped-share";

function SummarySharePreview({
  data,
  variant,
  isStory,
}: {
  data: WrappedData;
  variant: ShareCardVariant;
  isStory: boolean;
}) {
  const lead = data.topGames[0];
  const showTrophies = hasTrophySection(data) && Boolean(data.trophies);
  const subParts: string[] = [];
  if (data.profile.joinedYear !== null) {
    subParts.push(`Joined ${data.profile.joinedYear}`);
  }
  if (showTrophies && data.trophies?.level !== null && data.trophies?.level !== undefined) {
    subParts.push(`Level ${data.trophies.level}`);
  }

  return (
    <div
      data-wrapped-hero="true"
      className={`relative flex w-full flex-col overflow-hidden rounded-3xl border-2 shadow-2xl transition-all duration-300 ${
        isStory
          ? "aspect-[9/16] max-h-[46dvh] min-[900px]:w-auto min-[900px]:h-[64dvh] min-[900px]:min-h-[540px] min-[900px]:max-h-[72dvh] min-[900px]:max-w-[390px]"
          : "aspect-square max-w-[356px] max-h-[44dvh] min-[900px]:w-auto min-[900px]:h-[62dvh] min-[900px]:min-h-[520px] min-[900px]:max-h-[68dvh] min-[900px]:max-w-[560px]"
      }`}
      style={{
        backgroundColor: variant.bg,
        borderColor: variant.border,
        color: variant.text,
      }}
    >
      {/* Ambient tinted light blooms */}
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0"
        style={{
          background: `radial-gradient(circle at 86% 12%, color-mix(in srgb, ${variant.accent} 24%, transparent) 0%, transparent 45%), radial-gradient(circle at 12% 88%, color-mix(in srgb, ${variant.accentAlt} 18%, transparent) 0%, transparent 45%)`,
        }}
      />

      {/* Top header strip */}
      <div
        className="relative z-10 flex items-center justify-between border-b px-3 py-2 min-[900px]:px-4 min-[900px]:py-2.5"
        style={{
          background: `linear-gradient(90deg, ${variant.cardBg}ee 0%, ${variant.cardBg}ee 72%, color-mix(in srgb, ${variant.accent} 28%, ${variant.cardBg}) 100%)`,
          borderColor: variant.border,
        }}
      >
        <span
          className="inline-flex items-center gap-1 rounded-full px-1.5 py-0.5 text-[7px] font-black uppercase tracking-wider min-[900px]:px-2 min-[900px]:text-[9px]"
          style={{
            backgroundColor: variant.chipBg,
            color: variant.chipText,
          }}
        >
          <BrandMark className="size-2.5 min-[900px]:size-3" title="SaveState" />
          <span className="hidden min-[900px]:inline">SaveState</span>
        </span>
        <span className="text-[10px] font-black uppercase tracking-wider min-[900px]:text-xs">
          {data.year} WRAP-UP
        </span>
        <div
          className="size-6 overflow-hidden rounded-full border min-[900px]:size-7"
          style={{
            borderColor: variant.accent,
            backgroundColor: variant.cardBg,
          }}
        >
          <img
            src={data.profile.avatarAsset}
            alt={data.profile.name}
            className="size-full object-cover"
          />
        </div>
      </div>

      {/* Body */}
      <div className="relative z-10 flex min-h-0 flex-1 flex-col gap-1.5 p-2.5 min-[900px]:gap-2.5 min-[900px]:p-4">
        <p className="text-left text-[9px] font-black uppercase tracking-[0.06em] min-[900px]:text-xs">
          A Summary of Your Year
        </p>

        <div
          className="relative flex min-h-0 flex-1 flex-col justify-between overflow-hidden rounded-2xl border p-2.5 min-[900px]:p-3.5"
          style={{
            backgroundColor: variant.cardBg,
            borderColor: variant.border,
          }}
        >
          {/* Subtle top wash inside the card */}
          <div
            aria-hidden
            className="pointer-events-none absolute inset-x-0 top-0 h-20"
            style={{
              background: `linear-gradient(120deg, color-mix(in srgb, ${variant.accent} 8%, transparent) 0%, color-mix(in srgb, ${variant.accentAlt} 22%, transparent) 100%)`,
            }}
          />

          {/* Profile row */}
          <div className="relative z-10 flex items-center gap-2 min-[900px]:gap-2.5">
            <div
              className="size-7 shrink-0 overflow-hidden rounded-full border-2 min-[900px]:size-9"
              style={{
                borderColor: variant.accentAlt,
                backgroundColor: variant.bg,
              }}
            >
              <img
                src={data.profile.avatarAsset}
                alt={data.profile.name}
                className="size-full object-cover"
              />
            </div>
            <div className="min-w-0 text-left">
              <p className="truncate text-[10px] font-black leading-tight min-[900px]:text-sm">
                {data.profile.name}
              </p>
              {subParts.length > 0 && (
                <p
                  className="truncate text-[8px] font-bold min-[900px]:text-[10px]"
                  style={{ color: variant.muted }}
                >
                  {subParts.join(" · ")}
                </p>
              )}
            </div>
          </div>

          {/* Featured Top Game banner */}
          {lead && (
            <div
              className={`relative z-10 my-1.5 overflow-hidden rounded-xl border min-[900px]:my-2 ${
                isStory ? "aspect-[16/10]" : "aspect-[2.1/1]"
              }`}
              style={{ borderColor: `color-mix(in srgb, ${variant.accent} 55%, transparent)` }}
            >
              <WrappedPoster
                title={lead.title}
                coverUrl={lead.coverUrl}
                showTitle={false}
                className="absolute inset-0 size-full"
              />
              <div
                aria-hidden
                className="absolute inset-0"
                style={{
                  background:
                    "linear-gradient(180deg, rgba(0,0,0,0.22) 0%, transparent 48%, rgba(0,0,0,0.92) 100%)",
                }}
              />
              <span
                className="absolute right-2 top-2 rounded-full border px-2 py-0.5 text-[7px] font-extrabold text-white backdrop-blur-sm min-[900px]:text-[9px]"
                style={{
                  backgroundColor: "rgba(5,10,20,0.8)",
                  borderColor: variant.accent,
                }}
              >
                Your Top Game
              </span>
              <div className="absolute inset-x-2 bottom-2 flex items-end gap-2 text-left text-white">
                <div className="h-9 w-7 shrink-0 overflow-hidden rounded border border-white/40 min-[900px]:h-12 min-[900px]:w-9">
                  <WrappedPoster
                    title={lead.title}
                    coverUrl={lead.coverUrl}
                    showTitle={false}
                    compact
                    className="size-full"
                  />
                </div>
                <p className="min-w-0 flex-1 truncate text-[9px] font-extrabold min-[900px]:text-xs">
                  {lead.title}
                </p>
                <div className="shrink-0 text-right leading-none">
                  <p className="inline-flex items-center gap-0.5 text-[10px] font-black tabular-nums min-[900px]:text-sm">
                    <Clock className="size-2.5 min-[900px]:size-3" style={{ color: variant.accent }} />
                    {lead.hours}
                  </p>
                  <p className="text-[7px] font-bold text-white/80 min-[900px]:text-[9px]">
                    Hours
                  </p>
                </div>
              </div>
            </div>
          )}

          {/* Stat rows */}
          <div
            className="relative z-10 divide-y text-[9px] min-[900px]:text-xs"
            style={{ borderColor: variant.border }}
          >
            <div className="flex items-center justify-between py-1 min-[900px]:py-1.5">
              <span className="inline-flex items-center gap-1.5 font-bold">
                <Gamepad2 className="size-3 min-[900px]:size-3.5" style={{ color: variant.accent }} />
                Games Played
              </span>
              <span className="font-black tabular-nums min-[900px]:text-sm">
                {data.totals.gamesPlayed.toLocaleString()}
              </span>
            </div>
            {showTrophies && data.trophies && (
              <div className="flex items-center justify-between py-1 min-[900px]:py-1.5">
                <span className="inline-flex items-center gap-1.5 font-bold">
                  <Trophy className="size-3 min-[900px]:size-3.5" style={{ color: variant.accent }} />
                  Total Trophies
                </span>
                <span className="font-black tabular-nums min-[900px]:text-sm">
                  {data.trophies.total.toLocaleString()}
                </span>
              </div>
            )}
            <div className="flex items-center justify-between py-1 min-[900px]:py-1.5">
              <span className="inline-flex items-center gap-1.5 font-bold">
                <Clock className="size-3 min-[900px]:size-3.5" style={{ color: variant.accent }} />
                Hours Played
              </span>
              <span className="font-black tabular-nums min-[900px]:text-sm">
                {data.totals.hours.toLocaleString()}
              </span>
            </div>
            {isStory && (
              <div className="flex items-center justify-between py-1 min-[900px]:py-1.5">
                <span className="inline-flex items-center gap-1.5 font-bold">
                  <Flame className="size-3 min-[900px]:size-3.5" style={{ color: variant.accent }} />
                  Active Days
                </span>
                <span className="font-black tabular-nums min-[900px]:text-sm">
                  {data.rhythm.daysPlayed.toLocaleString()}
                </span>
              </div>
            )}
          </div>

          {isStory && showTrophies && data.trophies && (
            <div
              className="relative z-10 mt-1 flex items-center justify-between border-t pt-1.5"
              style={{ borderColor: variant.border }}
            >
              {trophyTiers.map((tier) => (
                <div key={tier} className="inline-flex items-center gap-1">
                  <img
                    src={trophyTierSrc(tier)}
                    alt={tier}
                    className="h-3.5 w-auto object-contain min-[900px]:h-5"
                  />
                  <span className="text-[8.5px] font-black tabular-nums min-[900px]:text-[11px]">
                    {data.trophies!.tiers[tier]}
                  </span>
                </div>
              ))}
            </div>
          )}

          {/* Footer */}
          <div className="relative z-10 mt-1 flex items-center justify-between pt-1 text-[8px] font-black uppercase tracking-wide min-[900px]:text-[10px]">
            <span>{data.year} WRAP-UP</span>
            <span
              className="inline-flex items-center gap-1 font-extrabold normal-case"
              style={{ color: variant.muted }}
            >
              <BrandMark className="size-2.5 min-[900px]:size-3" title="SaveState" />
              SaveState
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}

export function WrappedShareCard({
  data,
  palette,
  controlsSlot,
  bottomSlot,
}: {
  data: WrappedData;
  palette: WrappedPalette;
  controlsSlot?: React.ReactNode;
  bottomSlot?: React.ReactNode;
}) {
  const variants = buildShareVariants(palette);
  const [variantIdx, setVariantIdx] = useState(0);
  const [format, setFormat] = useState<ShareCardFormat>("story");
  const [layout, setLayout] = useState<ShareCardLayout>("poster");
  const [busy, setBusy] = useState(false);
  const [copied, setCopied] = useState(false);
  const [feedback, setFeedback] = useState<string | null>(null);

  const activeVariant = variants[variantIdx % variants.length] ?? variants[0]!;
  const isStory = format === "story";
  const posters = data.topGames.slice(0, isStory ? 5 : 4);
  const lead = posters[0];
  const showTrophies = hasTrophySection(data) && Boolean(data.trophies);

  async function onExport() {
    setBusy(true);
    setFeedback(null);
    try {
      const dims = SHARE_DIMENSIONS[format];
      const outcome = await shareOrDownloadWrappedPng(data, activeVariant, format, layout);
      setFeedback(
        outcome === "shared"
          ? `Shared ${dims.width}x${dims.height} PNG!`
          : `Saved ${dims.width}x${dims.height} PNG!`,
      );
    } catch {
      setFeedback("Could not export image.");
    } finally {
      setBusy(false);
    }
  }

  async function onCopy() {
    setBusy(true);
    setFeedback(null);
    try {
      await copyWrappedPng(data, activeVariant, format, layout);
      setCopied(true);
      setFeedback("Copied image to clipboard!");
      window.setTimeout(() => setCopied(false), 1800);
    } catch {
      setFeedback("Clipboard image copy failed.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="w-full max-w-[1280px]">
      <div className="grid w-full grid-cols-1 items-center gap-2.5 min-[900px]:grid-cols-12 min-[900px]:gap-10">
        {/* Live Share Preview matching true 9:16 or 1:1 ratio */}
        <div className="flex w-full justify-center min-[900px]:col-span-6">
          {layout === "summary" ? (
            <SummarySharePreview
              data={data}
              variant={activeVariant}
              isStory={isStory}
            />
          ) : (
            <div
              data-wrapped-hero="true"
              className={`relative flex w-full flex-col justify-between overflow-hidden rounded-3xl border-2 p-3 shadow-2xl transition-all duration-300 min-[900px]:p-5 ${
                isStory
                  ? "aspect-[9/16] max-h-[46dvh] min-[900px]:w-auto min-[900px]:h-[64dvh] min-[900px]:min-h-[540px] min-[900px]:max-h-[72dvh] min-[900px]:max-w-[390px]"
                  : "aspect-square max-w-[356px] max-h-[44dvh] min-[900px]:w-auto min-[900px]:h-[62dvh] min-[900px]:min-h-[520px] min-[900px]:max-h-[68dvh] min-[900px]:max-w-[560px]"
              }`}
              style={{
                backgroundColor: activeVariant.bg,
                borderColor: activeVariant.border,
                color: activeVariant.text,
              }}
            >
              {/* Blurred full-bleed backdrop */}
              {lead && (
                <div aria-hidden className="pointer-events-none absolute inset-0 overflow-hidden">
                  <div className="size-full scale-115 blur-xl opacity-55">
                    <WrappedPoster
                      title={lead.title}
                      coverUrl={lead.coverUrl}
                      showTitle={false}
                      className="size-full"
                    />
                  </div>
                  <div
                    className="absolute inset-0"
                    style={{
                      background: `linear-gradient(180deg, color-mix(in srgb, ${activeVariant.cardBg} 82%, transparent) 0%, color-mix(in srgb, ${activeVariant.bg} 78%, transparent) 48%, color-mix(in srgb, ${activeVariant.cardBg} 92%, transparent) 100%)`,
                    }}
                  />
                </div>
              )}

              {/* Header badges */}
              <div className="relative z-10 text-left">
                <div className="flex flex-wrap items-center gap-1 min-[900px]:gap-1.5">
                  <span
                    className="inline-flex items-center gap-1 rounded-full px-1.5 py-0.5 text-[7.5px] font-black uppercase tracking-wider min-[900px]:px-2.5 min-[900px]:text-[10px]"
                    style={{
                      backgroundColor: activeVariant.chipBg,
                      color: activeVariant.chipText,
                    }}
                  >
                    <BrandMark className="size-2.5 min-[900px]:size-3" title="SaveState" />
                    SAVESTATE {data.year}
                  </span>
                  {data.genres[0]?.name && (
                    <span
                      className="rounded-full border px-1.5 py-0.5 text-[7px] font-black uppercase tracking-wider min-[900px]:px-2 min-[900px]:text-[9px]"
                      style={{
                        borderColor: activeVariant.accentAlt,
                        color: activeVariant.accentAlt,
                        backgroundColor: activeVariant.cardBg,
                      }}
                    >
                      {data.genres[0].name} Year
                    </span>
                  )}
                </div>
                <h3 className="mt-1 truncate text-xs font-black tracking-tight min-[900px]:mt-2 min-[900px]:text-lg">
                  {data.profile.name}&rsquo;s {data.year} Wrap-Up
                </h3>
              </div>

              {/* Hero hours + chips */}
              <div className="relative z-10 my-0.5 py-0.5 text-left min-[900px]:my-auto min-[900px]:py-2">
                <p
                  className="text-[7.5px] font-extrabold uppercase tracking-[0.18em] min-[900px]:text-[10px] min-[900px]:tracking-[0.2em]"
                  style={{ color: activeVariant.muted }}
                >
                  HOURS PLAYED
                </p>
                <p
                  className="text-xl font-black leading-none tabular-nums min-[900px]:text-5xl"
                  style={{ color: activeVariant.accent }}
                >
                  {data.totals.hours.toLocaleString()}
                </p>

                <div className="mt-1 flex flex-wrap gap-1 text-[7.5px] font-extrabold min-[900px]:mt-2.5 min-[900px]:gap-1.5 min-[900px]:text-[10px]">
                  <span
                    className="rounded-full border px-1.5 py-0.5 tabular-nums min-[900px]:px-2.5 min-[900px]:py-1"
                    style={{
                      backgroundColor: activeVariant.cardBg,
                      borderColor: activeVariant.border,
                    }}
                  >
                    {data.rhythm.daysPlayed} days played
                  </span>
                  <span
                    className="whitespace-nowrap rounded-full border px-1.5 py-0.5 tabular-nums min-[900px]:px-2.5 min-[900px]:py-1"
                    style={{
                      backgroundColor: activeVariant.cardBg,
                      borderColor: activeVariant.border,
                    }}
                  >
                    {streakLabel(data.rhythm.longestStreak)}
                  </span>
                  <span
                    className="rounded-full border px-1.5 py-0.5 tabular-nums min-[900px]:px-2.5 min-[900px]:py-1"
                    style={{
                      backgroundColor: activeVariant.cardBg,
                      borderColor: activeVariant.border,
                    }}
                  >
                    {data.totals.gamesPlayed} games
                  </span>
                </div>

                {/* Top 3-5 posters row */}
                <div
                  className="mt-1.5 grid gap-1 min-[900px]:mt-3 min-[900px]:gap-1.5"
                  style={{
                    gridTemplateColumns: `repeat(${Math.max(1, posters.length)}, minmax(0, 1fr))`,
                  }}
                >
                  {posters.map((game, idx) => (
                    <div
                      key={game.rank}
                      className="aspect-[3/4] overflow-hidden rounded-lg border"
                      style={{
                        borderColor: idx === 0 ? activeVariant.accent : activeVariant.border,
                      }}
                    >
                      <WrappedPoster
                        title={game.title}
                        coverUrl={game.coverUrl}
                        showTitle={false}
                        compact
                        className="size-full"
                      />
                    </div>
                  ))}
                </div>

                {/* Genre strip */}
                {data.genres.length > 0 && (
                  <div className="mt-1 flex flex-wrap gap-1 text-[7.5px] font-extrabold min-[900px]:mt-2.5 min-[900px]:text-[9px]">
                    {data.genres.slice(0, 3).map((g) => (
                      <span
                        key={g.name}
                        className="rounded-full border px-1.5 py-0.5 min-[900px]:px-2"
                        style={{
                          borderColor: activeVariant.accentAlt,
                          backgroundColor: activeVariant.cardBg,
                        }}
                      >
                        {g.name} · {g.pct}%
                      </span>
                    ))}
                  </div>
                )}

                {/* Trophy counts ONLY if available */}
                {showTrophies && data.trophies && (
                  <div className="mt-1 grid grid-cols-4 gap-1 min-[900px]:mt-2.5 min-[900px]:gap-1.5">
                    {trophyTiers.map((tier) => (
                      <div
                        key={tier}
                        className="flex flex-col items-center rounded-lg border py-0.5 min-[900px]:py-1.5"
                        style={{
                          backgroundColor: activeVariant.cardBg,
                          borderColor: activeVariant.border,
                        }}
                      >
                        <img
                          src={trophyTierSrc(tier)}
                          alt={tier}
                          className="h-3 w-auto object-contain min-[900px]:h-5"
                        />
                        <span className="mt-0.5 text-[7.5px] font-black tabular-nums min-[900px]:mt-1 min-[900px]:text-[10px]">
                          {data.trophies!.tiers[tier]}
                        </span>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              <p
                className="relative z-10 text-center text-[8px] font-bold tracking-wide min-[900px]:text-[10px]"
                style={{ color: activeVariant.muted }}
              >
                made with SaveState
              </p>
            </div>
          )}
        </div>

        {/* Layout, Format, Palette Variants, Share/Save/Copy, and Slot Controls */}
        <div className="flex flex-col items-center gap-2 min-[900px]:col-span-6 min-[900px]:items-start min-[900px]:gap-4">
          {controlsSlot}

          <div className="flex flex-wrap items-center justify-center gap-2 min-[900px]:flex-col min-[900px]:items-start min-[900px]:gap-3">
            {/* Layout switch: existing Poster vs new Summary card */}
            <div
              className="inline-flex items-center gap-1 rounded-full border p-1"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-border)",
              }}
            >
              {(["poster", "summary"] as const).map((key) => {
                const active = layout === key;
                return (
                  <button
                    key={key}
                    type="button"
                    aria-pressed={active}
                    onClick={() => setLayout(key)}
                    className="inline-flex h-11 min-w-11 items-center rounded-full px-3 text-xs font-extrabold transition min-[900px]:px-4"
                    style={{
                      backgroundColor: active ? "var(--w-hero-accent-c)" : "transparent",
                      color: active ? "var(--w-on-accent-c)" : "var(--w-hero-text)",
                    }}
                  >
                    {key === "poster" ? "Poster" : "Summary"}
                  </button>
                );
              })}
            </div>

            <div
              className="inline-flex items-center gap-1 rounded-full border p-1"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-border)",
              }}
            >
              {(["story", "square"] as const).map((key) => {
                const active = format === key;
                return (
                  <button
                    key={key}
                    type="button"
                    aria-pressed={active}
                    onClick={() => setFormat(key)}
                    className="inline-flex h-11 min-w-11 items-center rounded-full px-3 text-xs font-extrabold transition min-[900px]:px-4"
                    style={{
                      backgroundColor: active ? "var(--w-hero-accent-b)" : "transparent",
                      color: active ? "var(--w-on-accent-b)" : "var(--w-hero-text)",
                    }}
                  >
                    <span className="min-[900px]:hidden">
                      {key === "story" ? "Story" : "Square"}
                    </span>
                    <span className="hidden min-[900px]:inline">
                      {SHARE_DIMENSIONS[key].label}
                    </span>
                  </button>
                );
              })}
            </div>

            <div
              className="inline-flex flex-wrap items-center gap-1 rounded-full border p-1"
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
                    className="inline-flex h-11 min-w-11 items-center justify-center gap-1.5 rounded-full px-2.5 text-xs font-bold transition min-[900px]:px-3"
                    style={{
                      backgroundColor: active ? v.chipBg : "transparent",
                      color: active ? v.chipText : "var(--w-hero-text)",
                    }}
                  >
                    <span
                      className="size-3.5 rounded-full border min-[900px]:size-3"
                      style={{ backgroundColor: v.accent, borderColor: v.border }}
                    />
                    <span className="hidden min-[900px]:inline">{v.label}</span>
                  </button>
                );
              })}
            </div>
          </div>

          {/* Export / Copy action buttons */}
          <div className="flex flex-wrap items-center justify-center gap-2.5 min-[900px]:justify-start">
            <button
              type="button"
              disabled={busy}
              onClick={onExport}
              className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full px-6 text-sm font-black transition disabled:opacity-60"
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
              <span>{busy ? "Rendering PNG..." : "Save image"}</span>
            </button>

            {canCopyShareImage() && (
              <button
                type="button"
                disabled={busy}
                onClick={onCopy}
                className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full border px-4 text-sm font-bold transition disabled:opacity-60"
                style={{
                  backgroundColor: "var(--w-hero-bg)",
                  borderColor: "var(--w-hero-border)",
                  color: "var(--w-hero-text)",
                }}
              >
                {copied ? <Check className="size-4" /> : <Copy className="size-4" />}
                <span>{copied ? "Copied" : "Copy"}</span>
              </button>
            )}
          </div>

          {feedback && (
            <p
              role="status"
              className="text-xs font-bold min-[900px]:text-sm"
              style={{ color: "var(--w-hero-accent-b)" }}
            >
              {feedback}
            </p>
          )}
        </div>
      </div>

      {bottomSlot && (
        <div className="mt-2.5 flex justify-center min-[900px]:mt-6">{bottomSlot}</div>
      )}
    </div>
  );
}
