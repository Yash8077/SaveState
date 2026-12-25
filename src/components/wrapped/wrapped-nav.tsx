import { useState } from "react";
import { Link } from "@tanstack/react-router";
import {
  ArrowLeft,
  Check,
  ChevronDown,
  Palette,
  SlidersHorizontal,
  X,
} from "lucide-react";
import { type WrappedFixtureVariant } from "@/lib/wrapped-demo";
import { type WrappedPaletteMode } from "@/lib/appearance";

export type WrappedNavSlide = {
  id: string;
  label: string;
  accent: string;
};

export function WrappedNav({
  slides,
  activeSlide,
  onSelectSlide,
  fixtureVariant,
  onChangeVariant,
  paletteMode,
  onTogglePalette,
  onHero,
}: {
  slides: readonly WrappedNavSlide[];
  activeSlide: number;
  onSelectSlide: (idx: number) => void;
  fixtureVariant: WrappedFixtureVariant;
  onChangeVariant: (next: WrappedFixtureVariant) => void;
  paletteMode: WrappedPaletteMode;
  onTogglePalette: () => void;
  onHero: boolean;
}) {
  const [sheetOpen, setSheetOpen] = useState(false);
  const showDevSwitcher = import.meta.env.DEV;
  const total = slides.length;
  const activeAccent = slides[activeSlide]?.accent ?? "var(--w-accent-a)";
  const surfaceBg = onHero
    ? "color-mix(in srgb, var(--w-hero-bg) 82%, transparent)"
    : "color-mix(in srgb, var(--w-panel-high) 86%, transparent)";
  const borderCol = onHero ? "var(--w-hero-border)" : "var(--w-border)";
  const textCol = onHero ? "var(--w-hero-text)" : "var(--w-text)";

  return (
    <>
      <header className="pointer-events-none fixed inset-x-0 top-0 z-40 px-2.5 pt-[max(0.5rem,env(safe-area-inset-top))] sm:px-6">
        {/* Compact single-row phone header: ← | 13 micro-segments | palette | 4/13 sheet trigger */}
        <div className="mx-auto flex h-11 max-w-[1360px] items-center justify-between gap-2 min-[900px]:hidden">
          <Link
            to="/stats"
            aria-label="Back to Stats"
            className="pointer-events-auto inline-flex size-9 shrink-0 items-center justify-center rounded-full border backdrop-blur-md transition-colors duration-200"
            style={{
              backgroundColor: surfaceBg,
              borderColor: borderCol,
              color: textCol,
            }}
          >
            <ArrowLeft className="size-4" />
          </Link>

          {total > 1 && (
            <button
              type="button"
              onClick={() => setSheetOpen(true)}
              aria-label={`Slide progress, slide ${activeSlide + 1} of ${total}. Tap to jump.`}
              className="pointer-events-auto flex h-9 min-w-0 flex-1 items-center gap-[2px]"
            >
              {slides.map((slide, idx) => {
                const isPast = idx < activeSlide;
                const isCurrent = idx === activeSlide;
                return (
                  <span
                    key={slide.id}
                    className="min-w-0 flex-1 rounded-full transition-all duration-300"
                    style={{
                      height: isCurrent ? "5px" : "3.5px",
                      backgroundColor: isCurrent
                        ? slide.accent
                        : isPast
                          ? `color-mix(in srgb, ${slide.accent} 65%, transparent)`
                          : `color-mix(in srgb, ${textCol} 24%, transparent)`,
                    }}
                  />
                );
              })}
            </button>
          )}

          <div className="pointer-events-auto flex shrink-0 items-center gap-1.5">
            <button
              type="button"
              onClick={onTogglePalette}
              aria-label={`Switch Wrap-Up colors (currently ${paletteMode === "dynamic" ? "Dynamic" : "Classic PlayStation"})`}
              className="inline-flex size-9 items-center justify-center rounded-full border backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: activeAccent,
              }}
            >
              <Palette className="size-4" />
            </button>

            <button
              type="button"
              onClick={() => setSheetOpen(true)}
              aria-label={`Slide ${activeSlide + 1} of ${total}. Open slide list.`}
              className="inline-flex h-9 items-center gap-0.5 rounded-full border px-2.5 text-[11px] font-black tabular-nums backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: textCol,
              }}
            >
              <span>
                {activeSlide + 1}/{total}
              </span>
              <ChevronDown className="size-3.5 opacity-75" />
            </button>
          </div>
        </div>

        {/* Tablet / desktop header */}
        <div className="mx-auto hidden max-w-[1360px] items-center justify-between gap-2 min-[900px]:flex">
          <div className="pointer-events-auto flex items-center gap-1.5">
            <Link
              to="/stats"
              className="inline-flex h-11 min-w-11 items-center gap-1.5 rounded-full border px-3.5 text-xs font-bold backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: textCol,
              }}
            >
              <ArrowLeft className="size-4" />
              <span>Stats</span>
            </Link>

            {showDevSwitcher && (
              <label
                data-testid="wrapped-dev-switcher"
                className="inline-flex h-11 min-w-11 cursor-pointer items-center gap-1.5 rounded-full border px-3 text-xs font-semibold backdrop-blur-md transition-colors duration-200"
                style={{
                  backgroundColor: surfaceBg,
                  borderColor: borderCol,
                  color: textCol,
                }}
              >
                <SlidersHorizontal
                  className="size-3.5 shrink-0"
                  style={{ color: activeAccent }}
                />
                <span className="sr-only">Preview fixture</span>
                <select
                  aria-label="Preview fixture"
                  value={fixtureVariant}
                  onChange={(e) =>
                    onChangeVariant(e.target.value as WrappedFixtureVariant)
                  }
                  className="cursor-pointer bg-transparent text-xs font-bold outline-none"
                  style={{ color: textCol }}
                >
                  <option value="live" style={{ color: "CanvasText", backgroundColor: "Canvas" }}>
                    Live 2026
                  </option>
                  <option value="real-2026" style={{ color: "CanvasText", backgroundColor: "Canvas" }}>
                    2026 (Gated)
                  </option>
                  <option value="trophies-preview" style={{ color: "CanvasText", backgroundColor: "Canvas" }}>
                    Trophies Preview
                  </option>
                  <option value="empty" style={{ color: "CanvasText", backgroundColor: "Canvas" }}>
                    Empty State
                  </option>
                  <option value="error" style={{ color: "CanvasText", backgroundColor: "Canvas" }}>
                    Error State
                  </option>
                </select>
              </label>
            )}
          </div>

          <div className="pointer-events-auto flex items-center gap-1.5">
            <button
              type="button"
              onClick={onTogglePalette}
              aria-label={`Switch Wrap-Up colors (currently ${paletteMode === "dynamic" ? "Dynamic" : "Classic PlayStation"})`}
              className="inline-flex h-11 min-w-11 items-center gap-1.5 rounded-full border px-3 text-xs font-bold backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: textCol,
              }}
            >
              <Palette className="size-3.5" style={{ color: activeAccent }} />
              <span>{paletteMode === "dynamic" ? "Dynamic" : "Classic PS"}</span>
            </button>

            <span
              role="status"
              aria-label={`slide ${activeSlide + 1} of ${total}`}
              className="inline-flex h-11 min-w-11 items-center justify-center rounded-full border px-3 text-xs font-black tabular-nums backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: textCol,
              }}
            >
              {activeSlide + 1} / {total}
            </span>
          </div>
        </div>
      </header>

      {/* Phone slide-list sheet */}
      {sheetOpen && (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-black/60 backdrop-blur-xs min-[900px]:hidden"
          onClick={() => setSheetOpen(false)}
        >
          <div
            role="dialog"
            aria-label="Jump to slide"
            className="max-h-[75dvh] w-full overflow-y-auto rounded-t-3xl border-t p-4 pb-[max(1rem,env(safe-area-inset-bottom))]"
            style={{
              backgroundColor: "var(--w-panel-high)",
              borderColor: "var(--w-border)",
              color: "var(--w-text)",
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <div className="mx-auto mb-3 h-1 w-9 rounded-full bg-white/20" />
            <div className="mb-2 flex items-center justify-between">
              <p className="text-base font-black">Jump to slide</p>
              <button
                type="button"
                aria-label="Close slide list"
                onClick={() => setSheetOpen(false)}
                className="inline-flex size-9 items-center justify-center rounded-full"
              >
                <X className="size-4" />
              </button>
            </div>
            <div className="space-y-1">
              {slides.map((s, idx) => {
                const isCurrent = idx === activeSlide;
                return (
                  <button
                    key={s.id}
                    type="button"
                    onClick={() => {
                      setSheetOpen(false);
                      onSelectSlide(idx);
                    }}
                    className="flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm transition"
                    style={{
                      backgroundColor: isCurrent
                        ? `color-mix(in srgb, ${s.accent} 16%, transparent)`
                        : "transparent",
                    }}
                  >
                    <span
                      className="size-2 shrink-0 rounded-full"
                      style={{ backgroundColor: s.accent }}
                    />
                    <span
                      className="w-5 text-xs font-extrabold tabular-nums"
                      style={{ color: "var(--w-text-muted)" }}
                    >
                      {idx + 1}
                    </span>
                    <span
                      className={`flex-1 ${isCurrent ? "font-black" : "font-bold"}`}
                      style={{ color: isCurrent ? s.accent : "var(--w-text)" }}
                    >
                      {s.label}
                    </span>
                    {isCurrent && (
                      <Check className="size-4" style={{ color: s.accent }} />
                    )}
                  </button>
                );
              })}
            </div>
          </div>
        </div>
      )}

      {/* Tablet / laptop right-edge vertical dot rail */}
      {total > 1 && (
        <nav
          aria-label={`Slide rail, slide ${activeSlide + 1} of ${total}`}
          className="fixed right-3 top-1/2 z-40 hidden -translate-y-1/2 flex-col items-center rounded-full border py-1.5 backdrop-blur-md transition-colors duration-200 min-[900px]:flex"
          style={{
            backgroundColor: surfaceBg,
            borderColor: borderCol,
          }}
        >
          {slides.map((slide, idx) => {
            const isCurrent = idx === activeSlide;
            const isPast = idx < activeSlide;
            return (
              <button
                key={slide.id}
                type="button"
                title={`${slide.label} (${idx + 1} / ${total})`}
                aria-label={`${slide.label}, slide ${idx + 1} of ${total}`}
                aria-current={isCurrent ? "step" : undefined}
                onClick={() => onSelectSlide(idx)}
                className="flex h-11 w-11 items-center justify-center"
              >
                <span
                  className="block w-2 rounded-full transition-all duration-300"
                  style={{
                    height: isCurrent ? "1.65rem" : "0.5rem",
                    backgroundColor: isCurrent
                      ? slide.accent
                      : isPast
                        ? `color-mix(in srgb, ${slide.accent} 55%, transparent)`
                        : `color-mix(in srgb, ${textCol} 28%, transparent)`,
                  }}
                />
              </button>
            );
          })}
        </nav>
      )}
    </>
  );
}
