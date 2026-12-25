import { useEffect, useRef } from "react";
import { Link } from "@tanstack/react-router";
import { ArrowLeft, Palette, SlidersHorizontal } from "lucide-react";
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
  const showDevSwitcher = import.meta.env.DEV;
  const total = slides.length;
  const activeAccent = slides[activeSlide]?.accent ?? "var(--w-accent-a)";
  const surfaceBg = onHero
    ? "color-mix(in srgb, var(--w-hero-bg) 82%, transparent)"
    : "color-mix(in srgb, var(--w-panel-high) 86%, transparent)";
  const borderCol = onHero ? "var(--w-hero-border)" : "var(--w-border)";
  const textCol = onHero ? "var(--w-hero-text)" : "var(--w-text)";
  const segRefs = useRef<Array<HTMLButtonElement | null>>([]);

  useEffect(() => {
    const activeEl = segRefs.current[activeSlide];
    if (activeEl && typeof activeEl.scrollIntoView === "function") {
      activeEl.scrollIntoView({ inline: "center", block: "nearest", behavior: "smooth" });
    }
  }, [activeSlide]);

  return (
    <>
      <header className="pointer-events-none fixed inset-x-0 top-0 z-40 px-3 pt-[max(0.5rem,env(safe-area-inset-top))] sm:px-6">
        <div className="mx-auto flex max-w-[1360px] items-center justify-between gap-2">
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
                <SlidersHorizontal className="size-3.5 shrink-0" style={{ color: activeAccent }} />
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
              <span className="hidden sm:inline">
                {paletteMode === "dynamic" ? "Dynamic" : "Classic PS"}
              </span>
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

        {/* Phone segmented progress bar: >= 44px hit width and >= 44px height per segment */}
        {total > 1 && (
          <nav
            aria-label={`Slide progress, slide ${activeSlide + 1} of ${total}`}
            className="pointer-events-auto mx-auto mt-1 flex w-full items-center gap-1 overflow-x-auto px-1 min-[900px]:hidden"
            style={{ scrollbarWidth: "none" }}
          >
            {slides.map((slide, idx) => {
              const isPast = idx < activeSlide;
              const isCurrent = idx === activeSlide;
              return (
                <button
                  key={slide.id}
                  ref={(el) => {
                    segRefs.current[idx] = el;
                  }}
                  type="button"
                  aria-label={`Jump to ${slide.label}, slide ${idx + 1} of ${total}`}
                  aria-current={isCurrent ? "step" : undefined}
                  onClick={() => onSelectSlide(idx)}
                  className="flex h-11 min-w-[44px] flex-1 shrink-0 items-center px-0.5 py-4"
                >
                  <span
                    className="block h-1.5 w-full rounded-full transition-all duration-300"
                    style={{
                      backgroundColor: isCurrent
                        ? slide.accent
                        : isPast
                          ? `color-mix(in srgb, ${slide.accent} 65%, transparent)`
                          : `color-mix(in srgb, ${textCol} 24%, transparent)`,
                    }}
                  />
                </button>
              );
            })}
          </nav>
        )}
      </header>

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
