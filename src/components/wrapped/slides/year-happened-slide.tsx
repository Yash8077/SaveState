import { type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function YearHappenedSlide({
  data,
  seen,
  resetKey,
  heroAccent = "var(--w-hero-accent-c)",
}: {
  data: WrappedData;
  seen: boolean;
  resetKey: string;
  heroAccent?: string;
}) {
  const hours = useCountUp(data.totals.hours, seen, resetKey);
  const avgPerDay =
    data.totals.avgHoursPerActiveDay != null
      ? data.totals.avgHoursPerActiveDay.toFixed(1)
      : data.rhythm.daysPlayed > 0
        ? (data.totals.hours / data.rhythm.daysPlayed).toFixed(1)
        : "0";

  return (
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-6 text-center min-[900px]:grid-cols-12 min-[900px]:gap-12 min-[900px]:text-left">
      <WrappedReveal
        seen={seen}
        index={0}
        fadeOnly
        className="flex justify-center min-[900px]:col-span-6"
      >
        <div
          data-wrapped-hero="true"
          className="relative flex w-full items-center justify-center py-2"
        >
          <div
            aria-hidden
            className="pointer-events-none absolute inset-0 m-auto size-[min(76vw,440px)] rounded-full blur-3xl min-[900px]:size-[min(42vw,540px)]"
            style={{
              background: `radial-gradient(circle, color-mix(in srgb, ${heroAccent} 42%, transparent) 0%, transparent 70%)`,
            }}
          />
          <img
            src="/wrapped/ps5-slim-dualsense.webp"
            alt="PlayStation 5 console and DualSense controller"
            className="wrapped-float-idle relative z-10 h-[40dvh] w-auto max-w-full object-contain drop-shadow-[0_24px_48px_rgba(0,0,0,0.65)] min-[900px]:h-[55dvh]"
          />
          <div
            aria-hidden
            className="pointer-events-none absolute bottom-1 left-1/2 h-6 w-3/4 -translate-x-1/2 rounded-full bg-black/55 blur-xl"
          />
        </div>
      </WrappedReveal>

      <div className="flex flex-col items-center min-[900px]:col-span-6 min-[900px]:items-start">
        <span
          className="mb-3 inline-flex rounded-full border border-white/15 px-3 py-1 text-[11px] font-black uppercase tracking-[0.16em]"
          style={{
            backgroundColor: "color-mix(in srgb, var(--w-hero-bg) 72%, transparent)",
            color: heroAccent,
          }}
        >
          PlayStation 5
        </span>
        <WrappedTypeHeading
          text="WHERE YOUR YEAR HAPPENED"
          seen={seen}
          onHero
          accentColor={heroAccent}
          className="min-[900px]:text-left"
        />

        <WrappedReveal seen={seen} index={1} fadeOnly className="mt-5 min-[900px]:mt-6">
          <p
            className="text-xs font-bold uppercase tracking-[0.2em] min-[900px]:text-sm"
            style={{ color: "var(--w-hero-muted)" }}
          >
            Across {data.totals.gamesPlayed} games you logged
          </p>
          <p
            className="mt-2 text-7xl font-black leading-none tabular-nums min-[900px]:text-9xl"
            style={{ color: heroAccent }}
          >
            {hours.toLocaleString()}
          </p>
          <p
            className="mt-2 text-xl font-extrabold min-[900px]:text-3xl"
            style={{ color: "var(--w-hero-text)" }}
          >
            total hours played
          </p>
        </WrappedReveal>

        <WrappedReveal seen={seen} index={2} className="mt-5 min-[900px]:mt-6">
          <p
            className="inline-flex flex-wrap items-center justify-center gap-2 rounded-full border px-5 py-2.5 text-sm font-medium min-[900px]:text-base"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-border)",
              color: "var(--w-hero-muted)",
            }}
          >
            <span>Averaging</span>
            <strong
              className="whitespace-nowrap font-black tabular-nums min-[900px]:text-lg"
              style={{ color: "var(--w-hero-accent-b)" }}
            >
              {avgPerDay}h
            </strong>
            <span>on every active day</span>
          </p>
        </WrappedReveal>
      </div>
    </div>
  );
}
