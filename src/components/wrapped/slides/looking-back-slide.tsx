import { hasTrophySection, type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import {
  WrappedHeroStack,
  WrappedReveal,
  WrappedTypeHeading,
} from "../wrapped-motion";

export function LookingBackSlide({
  data,
  active,
  resetKey,
}: {
  data: WrappedData;
  active: boolean;
  resetKey: string;
}) {
  const gamesCount = useCountUp(data.totals.gamesPlayed, active, resetKey);
  const newGamesCount = useCountUp(data.totals.newGamesTried, active, resetKey);

  return (
    <div className="flex w-full max-w-xl flex-col items-center text-center">
      <WrappedTypeHeading text="LOOKING BACK" active={active} onHero />

      <WrappedReveal active={active} index={1} className="mt-5 w-full">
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
          You played
        </p>
        <p
          className="mt-1 text-6xl font-black leading-none tabular-nums sm:text-7xl"
          style={{ color: "var(--w-hero-accent-a)" }}
        >
          {gamesCount.toLocaleString()}
        </p>
        <p
          className="mt-1 text-lg font-extrabold"
          style={{ color: "var(--w-hero-text)" }}
        >
          games this year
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
          <span>That includes</span>
          <strong
            className="text-base font-black tabular-nums"
            style={{ color: "var(--w-hero-accent-b)" }}
          >
            {newGamesCount}
          </strong>
          <span>new titles tried!</span>
        </p>
      </WrappedReveal>
    </div>
  );
}
