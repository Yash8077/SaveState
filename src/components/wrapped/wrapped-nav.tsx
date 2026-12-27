import { useRef, useState, type PointerEvent } from "react";
import { Link } from "@tanstack/react-router";
import {
  ArrowLeft,
  ArrowUp,
  ArrowDown,
  Check,
  List,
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
  paletteLabel,
  onCyclePalette,
  onHero,
  year,
  statusLabel,
  availableYears,
  onSelectYear,
}: {
  slides: readonly WrappedNavSlide[];
  activeSlide: number;
  onSelectSlide: (idx: number) => void;
  fixtureVariant: WrappedFixtureVariant;
  onChangeVariant: (next: WrappedFixtureVariant) => void;
  paletteMode: WrappedPaletteMode;
  paletteLabel: string;
  onCyclePalette: () => void;
  onHero: boolean;
  year: number;
  statusLabel?: string | null;
  availableYears?: readonly number[];
  onSelectYear?: (year: number) => void;
}) {
  const [sheetOpen, setSheetOpen] = useState(false);
  const scrubRef = useRef<HTMLDivElement>(null);
  const draggingRef = useRef(false);
  const showDevSwitcher = import.meta.env.DEV;
  const total = slides.length;
  const activeAccent = slides[activeSlide]?.accent ?? "var(--w-accent-a)";
  const surfaceBg = onHero
    ? "color-mix(in srgb, var(--w-hero-bg) 82%, transparent)"
    : "color-mix(in srgb, var(--w-panel-high) 86%, transparent)";
  const borderCol = onHero ? "var(--w-hero-border)" : "var(--w-border)";
  const textCol = onHero ? "var(--w-hero-text)" : "var(--w-text)";

  const jumpFromPointer = (clientX: number) => {
    const el = scrubRef.current;
    if (!el || total <= 1) return;
    const rect = el.getBoundingClientRect();
    const frac = Math.max(0, Math.min(0.9999, (clientX - rect.left) / Math.max(1, rect.width)));
    const idx = Math.floor(frac * total);
    if (idx !== activeSlide) {
      onSelectSlide(idx);
    }
  };

  const handleScrubDown = (e: PointerEvent<HTMLDivElement>) => {
    draggingRef.current = true;
    e.currentTarget.setPointerCapture(e.pointerId);
    jumpFromPointer(e.clientX);
  };
  const handleScrubMove = (e: PointerEvent<HTMLDivElement>) => {
    if (!draggingRef.current) return;
    jumpFromPointer(e.clientX);
  };
  const handleScrubUp = () => {
    draggingRef.current = false;
  };

  const showYearPicker = Boolean(onSelectYear && availableYears && availableYears.length > 1);
  const paletteTitle =
    paletteMode === "year"
      ? `Theme: ${paletteLabel}. Tap to switch to Dynamic.`
      : paletteMode === "dynamic"
        ? "Theme: Dynamic. Tap to switch to Classic PS."
        : "Theme: Classic PS. Tap to switch to Year signature.";

  return (
    <>
      <header className="pointer-events-none fixed inset-x-0 top-0 z-40 px-2.5 pt-[max(0.5rem,env(safe-area-inset-top))] sm:px-5">
        {/* Phone portrait header: ← | drag-scrubbable full-width segment bar | palette | list counter pill */}
        <div className="mx-auto flex h-11 max-w-[1360px] items-center justify-between gap-2 min-[720px]:hidden">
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
            <div
              ref={scrubRef}
              role="slider"
              tabIndex={0}
              aria-label="Slide progress rail. Drag or tap to jump."
              aria-valuemin={1}
              aria-valuemax={total}
              aria-valuenow={activeSlide + 1}
              onPointerDown={handleScrubDown}
              onPointerMove={handleScrubMove}
              onPointerUp={handleScrubUp}
              onPointerCancel={handleScrubUp}
              className="pointer-events-auto flex h-9 min-w-0 flex-1 cursor-pointer touch-none items-center gap-[2px]"
            >
              {slides.map((slide, idx) => {
                const isPast = idx < activeSlide;
                const isCurrent = idx === activeSlide;
                return (
                  <span
                    key={slide.id}
                    className="min-w-0 flex-1 rounded-full transition-all duration-200"
                    style={{
                      height: isCurrent ? "6px" : "3.5px",
                      backgroundColor: isCurrent
                        ? slide.accent
                        : isPast
                          ? `color-mix(in srgb, ${slide.accent} 65%, transparent)`
                          : `color-mix(in srgb, ${textCol} 24%, transparent)`,
                    }}
                  />
                );
              })}
            </div>
          )}

          <div className="pointer-events-auto flex shrink-0 items-center gap-1.5">
            <button
              type="button"
              onClick={onCyclePalette}
              aria-label={paletteTitle}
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
              className="inline-flex h-9 items-center gap-1 rounded-full border px-2.5 text-[11px] font-black tabular-nums backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: textCol,
              }}
            >
              <List className="size-3.5 opacity-80" />
              <span>
                {activeSlide + 1}/{total}
              </span>
            </button>
          </div>
        </div>

        {/* Tablet (portrait & landscape) + laptop header */}
        <div className="mx-auto hidden max-w-[1360px] items-center justify-between gap-2 min-[720px]:flex">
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

            {showYearPicker ? (
              <label
                className="inline-flex h-11 min-w-11 cursor-pointer items-center gap-1.5 rounded-full border px-3 text-xs font-bold backdrop-blur-md transition-colors duration-200"
                style={{
                  backgroundColor: surfaceBg,
                  borderColor: statusLabel ? activeAccent : borderCol,
                  color: textCol,
                }}
              >
                <span className="sr-only">Select Wrapped year</span>
                <select
                  aria-label="Select Wrapped year"
                  value={year}
                  onChange={(e) => onSelectYear?.(Number(e.target.value))}
                  className="cursor-pointer bg-transparent text-xs font-black tabular-nums outline-none"
                  style={{ color: textCol }}
                >
                  {availableYears?.map((y) => (
                    <option
                      key={y}
                      value={y}
                      style={{ color: "CanvasText", backgroundColor: "Canvas" }}
                    >
                      {y}
                    </option>
                  ))}
                </select>
              </label>
            ) : (
              <span
                className="inline-flex h-11 items-center gap-1.5 rounded-full border px-3.5 text-xs font-black tabular-nums backdrop-blur-md"
                style={{
                  backgroundColor: surfaceBg,
                  borderColor: statusLabel ? activeAccent : borderCol,
                  color: textCol,
                }}
              >
                <span>{year}</span>
                {statusLabel && (
                  <span
                    className="rounded-full px-1.5 py-0.5 text-[10px] font-black uppercase tracking-wider"
                    style={{
                      backgroundColor: activeAccent,
                      color: onHero ? "var(--w-hero-bg)" : "var(--w-on-accent-a)",
                    }}
                  >
                    {statusLabel}
                  </span>
                )}
              </span>
            )}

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
                    Live (date-gated)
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
              onClick={onCyclePalette}
              aria-label={paletteTitle}
              className="inline-flex h-11 min-w-11 items-center gap-1.5 rounded-full border px-3 text-xs font-bold backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: textCol,
              }}
            >
              <Palette className="size-3.5" style={{ color: activeAccent }} />
              <span>{paletteLabel}</span>
            </button>

            <button
              type="button"
              onClick={() => setSheetOpen(true)}
              aria-label={`Slide ${activeSlide + 1} of ${total}. Open slide list.`}
              className="inline-flex h-11 min-w-11 items-center gap-1.5 rounded-full border px-3 text-xs font-black tabular-nums backdrop-blur-md transition-colors duration-200"
              style={{
                backgroundColor: surfaceBg,
                borderColor: borderCol,
                color: textCol,
              }}
            >
              <List className="size-3.5 opacity-80" />
              <span>
                {activeSlide + 1} / {total}
              </span>
            </button>
          </div>
        </div>
      </header>

      {/* Slide jump sheet (phone, tablet, and laptop) */}
      {sheetOpen && (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-black/60 backdrop-blur-xs min-[720px]:items-center min-[720px]:p-6"
          onClick={() => setSheetOpen(false)}
        >
          <div
            role="dialog"
            aria-label="Jump to slide"
            className="max-h-[75dvh] w-full overflow-y-auto rounded-t-3xl border p-4 pb-[max(1rem,env(safe-area-inset-bottom))] min-[720px]:max-w-md min-[720px]:rounded-3xl"
            style={{
              backgroundColor: "var(--w-panel-high)",
              borderColor: "var(--w-border)",
              color: "var(--w-text)",
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <div className="mx-auto mb-3 h-1 w-9 rounded-full bg-white/20 min-[720px]:hidden" />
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

      {/* Subtle right-edge progress rail on phone portrait */}
      {total > 1 && (
        <div
          aria-hidden="true"
          className="pointer-events-none fixed right-1.5 top-1/2 z-30 h-28 w-1 -translate-y-1/2 overflow-hidden rounded-full min-[720px]:hidden"
          style={{
            backgroundColor: `color-mix(in srgb, ${textCol} 16%, transparent)`,
          }}
        >
          <div
            className="w-full rounded-full transition-all duration-300"
            style={{
              height: `${Math.max(12, 100 / total)}%`,
              transform: `translateY(${(activeSlide / Math.max(1, total - 1)) * (100 - Math.max(12, 100 / total)) * (100 / Math.max(12, 100 / total))}%)`,
              backgroundColor: activeAccent,
            }}
          />
        </div>
      )}

      {/* Tablet (portrait & landscape) + laptop right-edge vertical rail with prev/next step controls */}
      {total > 1 && (
        <nav
          aria-label={`Slide rail, slide ${activeSlide + 1} of ${total}`}
          className="fixed right-3 top-1/2 z-40 hidden -translate-y-1/2 flex-col items-center gap-0.5 rounded-full border py-1.5 backdrop-blur-md transition-colors duration-200 min-[720px]:flex"
          style={{
            backgroundColor: surfaceBg,
            borderColor: borderCol,
          }}
        >
          <button
            type="button"
            disabled={activeSlide <= 0}
            aria-label="Previous slide"
            onClick={() => onSelectSlide(activeSlide - 1)}
            className="flex size-8 items-center justify-center rounded-full disabled:opacity-30"
            style={{ color: textCol }}
          >
            <ArrowUp className="size-3.5" />
          </button>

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
                className="flex h-6 w-9 items-center justify-center"
              >
                <span
                  className="block w-1.5 rounded-full transition-all duration-300"
                  style={{
                    height: isCurrent ? "1.2rem" : "0.4rem",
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

          <button
            type="button"
            disabled={activeSlide >= total - 1}
            aria-label="Next slide"
            onClick={() => onSelectSlide(activeSlide + 1)}
            className="flex size-8 items-center justify-center rounded-full disabled:opacity-30"
            style={{ color: textCol }}
          >
            <ArrowDown className="size-3.5" />
          </button>
        </nav>
      )}
    </>
  );
}
