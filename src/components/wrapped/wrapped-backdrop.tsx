import type { CSSProperties, ReactNode } from "react";
import type { WrappedPaletteMode } from "@/lib/appearance";
import { isHeroStageTheme, type WrappedStageTheme } from "./wrapped-hooks";
import { WrappedPsSymbols } from "./wrapped-ps-symbols";

export function WrappedBackdrop({
  theme,
  heroAccent = "var(--w-hero-accent-a)",
  stageAccent = "var(--w-accent-a)",
  paletteMode = "dynamic",
  isDark = true,
}: {
  theme: WrappedStageTheme;
  heroAccent?: string;
  stageAccent?: string;
  paletteMode?: WrappedPaletteMode;
  isDark?: boolean;
}) {
  const isClassic = paletteMode === "classic";

  if (theme === "cobalt") {
    return (
      <div
        aria-hidden
        className={`pointer-events-none absolute inset-0 overflow-hidden transition-colors duration-200 ${
          isClassic
            ? "wrapped-ps-stage-classic wrapped-ps-stage-ambient"
            : "wrapped-ps-stage-dynamic"
        }`}
        style={
          isClassic
            ? undefined
            : {
                background: `linear-gradient(180deg, color-mix(in srgb, ${heroAccent} 42%, var(--w-intro-bg)) 0%, var(--w-intro-bg) 52%, color-mix(in srgb, var(--w-hero-bg) 88%, black) 100%)`,
              }
        }
      >
        <WrappedPsSymbols classic={isClassic} opacity={1} />
      </div>
    );
  }

  if (theme === "glitch") {
    return (
      <div
        aria-hidden
        className={`pointer-events-none absolute inset-0 overflow-hidden transition-colors duration-200 ${
          isClassic ? "wrapped-ps-stage-ambient" : "wrapped-ps-stage-dynamic"
        }`}
        style={{
          background: isClassic
            ? `radial-gradient(circle at 40% 35%, color-mix(in srgb, #005fbf 45%, #001460) 0%, #050b24 72%)`
            : `radial-gradient(circle at 38% 36%, color-mix(in srgb, ${heroAccent} 26%, var(--w-hero-bg)) 0%, var(--w-hero-bg) 72%)`,
        }}
      >
        <WrappedPsSymbols classic={isClassic} opacity={0.55} />
      </div>
    );
  }

  if (theme === "outro") {
    return (
      <div
        aria-hidden
        className={`pointer-events-none absolute inset-0 overflow-hidden transition-colors duration-200 ${
          isClassic
            ? "wrapped-ps-stage-classic wrapped-ps-stage-ambient"
            : "wrapped-ps-stage-dynamic"
        }`}
        style={
          isClassic
            ? undefined
            : {
                background:
                  "linear-gradient(180deg, color-mix(in srgb, var(--w-hero-accent-b) 24%, var(--w-intro-bg)) 0%, var(--w-intro-bg) 48%, var(--w-hero-bg) 100%)",
              }
        }
      >
        <WrappedPsSymbols classic={isClassic} opacity={0.8} />
      </div>
    );
  }

  // Content/chart slides ("dots", "shards", "waves"):
  // Deep tinted stage + drifting ambient glow + soft bokeh PS symbols + whisper motif.
  const contentStageStyle = {
    background: isClassic
      ? isDark
        ? `linear-gradient(165deg, color-mix(in srgb, ${stageAccent} 14%, #081a46) 0%, #07112b 48%, #040917 100%)`
        : `linear-gradient(165deg, color-mix(in srgb, ${stageAccent} 10%, #eaf0fc) 0%, #f2f6fd 55%, #e6eefb 100%)`
      : isDark
        ? `linear-gradient(165deg, color-mix(in srgb, ${stageAccent} 18%, var(--w-stage-bg)) 0%, var(--w-stage-bg) 52%, color-mix(in srgb, var(--w-hero-bg) 70%, var(--w-stage-bg)) 100%)`
        : `linear-gradient(165deg, color-mix(in srgb, ${stageAccent} 11%, var(--w-stage-bg)) 0%, var(--w-stage-bg) 60%, color-mix(in srgb, var(--w-accent-c) 8%, var(--w-stage-bg)) 100%)`,
    "--w-stage-glow": stageAccent,
    "--w-stage-glow-alt": isClassic ? "#209aff" : heroAccent,
  } as CSSProperties;

  const bokehOpacity = isDark ? 0.56 : 0.24;

  return (
    <div
      aria-hidden
      className="wrapped-ps-stage-content-ambient pointer-events-none absolute inset-0 overflow-hidden transition-colors duration-200"
      style={contentStageStyle}
    >
      <WrappedPsSymbols
        classic={isClassic}
        variant="bokeh"
        opacity={bokehOpacity}
        accentTint={stageAccent}
      />

      {theme === "shards" ? (
        <svg
          className="absolute inset-x-0 top-0 h-56 w-full opacity-12"
          viewBox="0 0 1200 220"
          preserveAspectRatio="none"
        >
          <polygon points="0,0 180,0 70,120" fill="var(--w-accent-b)" />
          <polygon points="260,0 440,0 370,145" fill="var(--w-accent-a)" />
          <polygon points="820,0 990,0 885,120" fill="var(--w-accent-c)" />
          <polygon points="1030,0 1200,0 1130,130" fill="var(--w-accent-b)" />
        </svg>
      ) : theme === "waves" ? (
        <svg
          className="absolute inset-0 size-full opacity-12"
          viewBox="0 0 1200 700"
          preserveAspectRatio="none"
        >
          {[0, 1, 2, 3, 4].map((row) => {
            const y = 90 + row * 120;
            return (
              <path
                key={row}
                d={`M0,${y} C280,${y - 45} 520,${y + 45} 800,${y - 25} C990,${y - 70} 1120,${y + 30} 1200,${y - 10}`}
                fill="none"
                stroke={row % 2 === 0 ? "var(--w-accent-a)" : "var(--w-accent-b)"}
                strokeWidth="2"
              />
            );
          })}
        </svg>
      ) : (
        <div className="wrapped-dot-canopy absolute inset-x-0 top-0 h-56 opacity-45" />
      )}
    </div>
  );
}

export function WrappedSlideFrame({
  index,
  totalSlides,
  label,
  theme,
  heroAccent,
  stageAccent,
  paletteMode = "dynamic",
  isDark = true,
  setRef,
  children,
}: {
  index: number;
  totalSlides: number;
  label: string;
  theme: WrappedStageTheme;
  heroAccent?: string;
  stageAccent?: string;
  paletteMode?: WrappedPaletteMode;
  isDark?: boolean;
  setRef: (el: HTMLElement | null) => void;
  children: ReactNode;
}) {
  const onHero = isHeroStageTheme(theme);

  return (
    <section
      ref={setRef}
      data-slide-index={index}
      aria-label={`${label}, slide ${index + 1} of ${totalSlides}`}
      className="relative flex min-h-dvh w-full snap-start flex-col items-center overflow-hidden border-b transition-colors duration-200"
      style={
        {
          borderColor: onHero ? "var(--w-hero-border)" : "var(--w-border)",
          color: onHero ? "var(--w-hero-text)" : "var(--w-text)",
          "--w-stage-ink": onHero ? "var(--w-hero-text)" : "var(--w-text)",
        } as CSSProperties
      }
    >
      <WrappedBackdrop
        theme={theme}
        heroAccent={heroAccent}
        stageAccent={stageAccent}
        paletteMode={paletteMode}
        isDark={isDark}
      />
      <div className="relative z-10 mx-auto flex w-full max-w-[1360px] flex-1 flex-col items-center justify-start px-4 pb-8 pt-24 sm:px-8 min-[900px]:justify-center min-[900px]:px-14 min-[900px]:pr-20 min-[900px]:pt-20">
        {children}
      </div>
    </section>
  );
}
