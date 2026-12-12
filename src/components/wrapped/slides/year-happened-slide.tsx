import { hasTrophySection, type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import {
  WrappedHeroStack,
  WrappedReveal,
  WrappedTypeHeading,
} from "../wrapped-motion";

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
    data.rhythm.daysPlayed > 0
      ? (data.totals.hours / data.rhythm.daysPlayed).toFixed(1)
      : "0";

  return (
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-8 text-center min-[900px]:grid-cols-12 min-[900px]:gap-12 min-[900px]:text-left">
      <WrappedReveal
        seen={seen}
        index={1}
        className="flex justify-center min-[900px]:col-span-6"
      >
        <WrappedHeroStack
          games={data.topGames}
          trophiesAvailable={hasTrophySection(data)}
          seen={seen}
          accentColor={heroAccent}
        />
      </WrappedReveal>

      <div className="flex flex-col items-center min-[900px]:col-span-6 min-[900px]:items-start">
        <WrappedTypeHeading
          text="WHERE YOUR YEAR HAPPENED"
          seen={seen}
          onHero
          accentColor={heroAccent}
          className="min-[900px]:text-left"
        />

        <WrappedReveal seen={seen} index={2} className="mt-6">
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

        <WrappedReveal seen={seen} index={3} className="mt-6">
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
