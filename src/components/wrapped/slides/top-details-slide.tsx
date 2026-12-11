import { Plus } from "lucide-react";
import { computeSharePct, type WrappedData, type WrappedTopGame } from "@/lib/wrapped-derived";
import { WrappedCarousel } from "../wrapped-carousel";
import { WrappedPoster } from "../wrapped-poster";
import {
  WrappedPieChart,
  WrappedReveal,
  WrappedTypeHeading,
} from "../wrapped-motion";

export function TopDetailsSlide({
  data,
  active,
  onSelectGame,
}: {
  data: WrappedData;
  active: boolean;
  onSelectGame: (game: WrappedTopGame) => void;
}) {
  return (
    <div className="w-full max-w-4xl text-center">
      <WrappedTypeHeading text="YOUR TOP GAMES IN DETAIL" active={active} />

      <WrappedReveal active={active} index={1} className="mt-6">
        <WrappedCarousel label="Top games in detail">
          {data.topGames.map((game) => {
            const pct =
              game.pctOfTotal || computeSharePct(game.hours, data.totals.hours);
            return (
              <div
                key={game.rank}
                className="relative h-72 w-56 overflow-hidden rounded-2xl border-2 text-left sm:h-76 sm:w-60"
                style={{
                  borderColor: "var(--w-accent-a)",
                  backgroundColor: "var(--w-hero-bg)",
                }}
              >
                <WrappedPoster
                  title={game.title}
                  coverUrl={game.coverUrl}
                  className="absolute inset-0 size-full"
                />
                <div
                  className="absolute inset-0"
                  style={{
                    background:
                      "linear-gradient(180deg, rgba(0,0,0,0.45) 0%, rgba(0,0,0,0.55) 45%, rgba(0,0,0,0.92) 100%)",
                  }}
                />
                <button
                  type="button"
                  aria-label={`Inspect ${game.title} playtime, sessions, and stats`}
                  onClick={() => onSelectGame(game)}
                  className="relative z-10 flex size-full flex-col justify-between p-4 text-left"
                >
                  <div className="flex items-start justify-between">
                    <span className="text-2xl font-black text-white tabular-nums">
                      {game.rank}
                    </span>
                    <span
                      className="grid size-11 place-items-center rounded-full shadow-lg transition hover:scale-105"
                      style={{
                        backgroundColor: "var(--w-accent-a)",
                        color: "var(--w-on-accent-a)",
                      }}
                    >
                      <Plus className="size-4 stroke-[2.7]" />
                    </span>
                  </div>

                  <div className="my-auto flex flex-col items-center text-center">
                    <WrappedPieChart
                      percent={pct}
                      color="var(--w-hero-accent-a)"
                      active={active}
                    />
                    <span className="mt-2 text-[11px] font-semibold text-white/85">
                      {pct}% of your total playtime
                    </span>
                  </div>

                  <div className="flex items-center justify-between gap-2">
                    <p className="line-clamp-2 text-xs font-extrabold leading-tight text-white">
                      {game.title}
                    </p>
                    <span className="shrink-0 text-xs font-black text-white/80 tabular-nums">
                      {game.hours}h
                    </span>
                  </div>
                </button>
              </div>
            );
          })}
        </WrappedCarousel>
      </WrappedReveal>

      <WrappedReveal active={active} index={2}>
        <p className="mt-3 text-xs font-medium" style={{ color: "var(--w-text-muted)" }}>
          Select a game to inspect hours, sessions, and milestones.
        </p>
      </WrappedReveal>
    </div>
  );
}
