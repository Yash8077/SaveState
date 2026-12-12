import { hasTrophySection, type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import {
  WrappedHeroStack,
  WrappedReveal,
  WrappedTypeHeading,
} from "../wrapped-motion";

export function LookingBackSlide({
  data,
  seen,
  resetKey,
  heroAccent = "var(--w-hero-accent-b)",
}: {
  data: WrappedData;
  seen: boolean;
  resetKey: string;
  heroAccent?: string;
}) {
  const gamesCount = useCountUp(data.totals.gamesPlayed, seen, resetKey);
  const newGamesCount = useCountUp(data.totals.newGamesTried, seen, resetKey);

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
          text="LOOKING BACK"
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
            You played
          </p>
          <p
            className="mt-2 text-7xl font-black leading-none tabular-nums min-[900px]:text-9xl"
            style={{ color: heroAccent }}
          >
            {gamesCount.toLocaleString()}
          </p>
          <p
            className="mt-2 text-xl font-extrabold min-[900px]:text-3xl"
            style={{ color: "var(--w-hero-text)" }}
          >
            games in {data.year}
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
            <span>That includes</span>
            <strong
              className="text-base font-black tabular-nums min-[900px]:text-xl"
              style={{ color: "var(--w-hero-accent-c)" }}
            >
              {newGamesCount}
            </strong>
            <span>new titles tried!</span>
          </p>
        </WrappedReveal>
      </div>
    </div>
  );
}
