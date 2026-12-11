import { hasTrophySection, type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import {
  WrappedHeroStack,
  WrappedReveal,
  WrappedTypeHeading,
} from "../wrapped-motion";

export function YearHappenedSlide({
  data,
  active,
  resetKey,
}: {
  data: WrappedData;
  active: boolean;
  resetKey: string;
}) {
  const hours = useCountUp(data.totals.hours, active, resetKey);
  const avgPerDay =
    data.rhythm.daysPlayed > 0
      ? (data.totals.hours / data.rhythm.daysPlayed).toFixed(1)
      : "0";

  return (
    <div className="flex w-full max-w-xl flex-col items-center text-center">
      <WrappedTypeHeading
        text="WHERE YOUR YEAR HAPPENED"
        active={active}
        onHero
      />

      <WrappedReveal active={active} index={1} className="mt-4">
        <WrappedHeroStack
          games={data.topGames}
          trophiesAvailable={hasTrophySection(data)}
          active={active}
        />
      </WrappedReveal>

      <WrappedReveal active={active} index={2} className="mt-4">
        <p
          className="text-xs font-bold uppercase tracking-[0.2em]"
          style={{ color: "var(--w-hero-muted)" }}
        >
          Across {data.totals.gamesPlayed} games you logged
        </p>
        <p
          className="mt-1 text-6xl font-black leading-none tabular-nums sm:text-7xl"
          style={{ color: "var(--w-hero-accent-a)" }}
        >
          {hours.toLocaleString()}
        </p>
        <p
          className="mt-1 text-lg font-extrabold"
          style={{ color: "var(--w-hero-text)" }}
        >
          total hours played
        </p>
      </WrappedReveal>

      <WrappedReveal active={active} index={3} className="mt-5">
        <p
          className="inline-flex items-center gap-2 rounded-full border px-4 py-2 text-sm font-medium"
          style={{
            backgroundColor: "var(--w-hero-bg)",
            borderColor: "var(--w-hero-border)",
            color: "var(--w-hero-muted)",
          }}
        >
          <span>Averaging</span>
          <strong
            className="font-black tabular-nums"
            style={{ color: "var(--w-hero-accent-b)" }}
          >
            {avgPerDay}h
          </strong>
          <span>on every active day</span>
        </p>
      </WrappedReveal>
    </div>
  );
}
