import type { CSSProperties, ReactNode } from "react";
import { isHeroStageTheme, type WrappedStageTheme } from "./wrapped-hooks";

export function WrappedBackdrop({
  theme,
  heroAccent = "var(--w-hero-accent-a)",
}: {
  theme: WrappedStageTheme;
  heroAccent?: string;
}) {
  if (theme === "cobalt") {
    return (
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 overflow-hidden transition-colors duration-200"
        style={{
          background: `radial-gradient(circle at 50% 24%, color-mix(in srgb, ${heroAccent} 24%, var(--w-intro-bg)) 0%, var(--w-intro-bg) 72%)`,
        }}
      >
        <div className="wrapped-scanlines absolute inset-0 opacity-60" />
        <div className="absolute inset-x-0 bottom-0 h-6 overflow-hidden opacity-90">
          <div className="flex h-full w-full items-end gap-1.5">
            <span
              className="h-3.5 w-[22%]"
              style={{ backgroundColor: "var(--w-hero-accent-a)" }}
            />
            <span
              className="h-2.5 w-[18%]"
              style={{ backgroundColor: "var(--w-hero-accent-c)" }}
            />
            <span
              className="h-4 w-[24%]"
              style={{ backgroundColor: "var(--w-hero-accent-b)" }}
            />
            <span
              className="h-2.5 flex-1"
              style={{ backgroundColor: "var(--w-hero-accent-a)" }}
            />
          </div>
        </div>
      </div>
    );
  }

  if (theme === "glitch") {
    return (
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 overflow-hidden transition-colors duration-200"
        style={{
          background: `radial-gradient(circle at 38% 36%, color-mix(in srgb, ${heroAccent} 28%, var(--w-hero-bg)) 0%, var(--w-hero-bg) 68%)`,
        }}
      >
        <div
          className="absolute -left-24 -top-12 h-[130%] w-[52%] -skew-x-12 opacity-18"
          style={{
            background: `linear-gradient(180deg, ${heroAccent} 0%, transparent 80%)`,
          }}
        />
        <div
          className="absolute right-[-10%] top-[28%] h-40 w-[55%] -skew-x-12 opacity-16"
          style={{ backgroundColor: "var(--w-hero-accent-c)" }}
        />
        <div className="wrapped-scanlines absolute inset-0 opacity-75" />
      </div>
    );
  }

  if (theme === "shards") {
    return (
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 overflow-hidden"
        style={{ backgroundColor: "var(--w-stage-bg)" }}
      >
        <svg
          className="absolute inset-x-0 top-0 h-56 w-full opacity-20"
          viewBox="0 0 1200 220"
          preserveAspectRatio="none"
        >
          <polygon points="0,0 180,0 70,120" fill="var(--w-accent-b)" />
          <polygon points="260,0 440,0 370,145" fill="var(--w-accent-a)" />
          <polygon points="820,0 990,0 885,120" fill="var(--w-accent-c)" />
          <polygon points="1030,0 1200,0 1130,130" fill="var(--w-accent-b)" />
        </svg>
      </div>
    );
  }

  if (theme === "waves") {
    return (
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 overflow-hidden"
        style={{ backgroundColor: "var(--w-stage-bg)" }}
      >
        <svg
          className="absolute inset-0 size-full opacity-15"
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
      </div>
    );
  }

  if (theme === "outro") {
    return (
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 overflow-hidden"
        style={{
          background:
            "radial-gradient(circle at 50% 35%, color-mix(in srgb, var(--w-hero-accent-b) 18%, var(--w-intro-bg)) 0%, var(--w-hero-bg) 75%)",
        }}
      >
        <div className="wrapped-dot-canopy absolute inset-x-0 top-0 h-60 opacity-70" />
      </div>
    );
  }

  return (
    <div
      aria-hidden
      className="pointer-events-none absolute inset-0 overflow-hidden"
      style={{ backgroundColor: "var(--w-stage-bg)" }}
    >
      <div className="wrapped-dot-canopy absolute inset-x-0 top-0 h-56 opacity-90" />
    </div>
  );
}

export function WrappedSlideFrame({
  index,
  totalSlides,
  label,
  theme,
  heroAccent,
  setRef,
  children,
}: {
  index: number;
  totalSlides: number;
  label: string;
  theme: WrappedStageTheme;
  heroAccent?: string;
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
      <WrappedBackdrop theme={theme} heroAccent={heroAccent} />
      <div className="relative z-10 mx-auto flex w-full max-w-[1280px] flex-1 flex-col items-center justify-start px-4 pb-8 pt-28 sm:px-8 min-[900px]:justify-center min-[900px]:px-14 min-[900px]:pr-20 min-[900px]:pt-20">
        {children}
      </div>
    </section>
  );
}
