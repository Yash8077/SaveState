import { Plus } from "lucide-react";
import {
  computeSharePct,
  type WrappedData,
  type WrappedTopGame,
} from "@/lib/wrapped-derived";
import { WrappedCarousel } from "../wrapped-carousel";
import { WrappedPoster } from "../wrapped-poster";
import {
  WrappedPieChart,
  WrappedReveal,
  WrappedTypeHeading,
} from "../wrapped-motion";

export function TopDetailsSlide({
  data,
  seen,
  accent = "var(--w-accent-b)",
  onAccent = "var(--w-on-accent-b)",
  heroAccent = "var(--w-hero-accent-b)",
  onSelectGame,
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
  onAccent?: string;
  heroAccent?: string;
  onSelectGame: (game: WrappedTopGame) => void;
}) {
  return (
    <div className="w-full max-w-[1320px] text-center">
      <WrappedTypeHeading
        text="YOUR TOP GAMES IN DETAIL"
        seen={seen}
        accentColor={accent}
      />

      <WrappedReveal seen={seen} index={0} fadeOnly className="mt-5 min-[900px]:mt-7">
        <div data-wrapped-hero="true">
          <WrappedCarousel label="Top games in detail" progressColor={accent}>
            {data.topGames.map((game) => {
              const pct =
                game.pctOfTotal || computeSharePct(game.hours, data.totals.hours);
              return (
                <div
                  key={game.rank}
                  className="relative h-[62dvh] min-h-[440px] max-h-[580px] w-[74vw] overflow-hidden rounded-3xl border-2 text-left min-[900px]:h-[480px] min-[900px]:w-[280px] min-[1180px]:w-[320px]"
                style={{
                  borderColor: accent,
                  backgroundColor: "var(--w-hero-bg)",
                }}
              >
                <WrappedPoster
                  title={game.title}
                  coverUrl={game.coverUrl}
                  showTitle={false}
                  className="absolute inset-0 size-full"
                />
                <div
                  className="pointer-events-none absolute inset-0"
                  style={{
                    background:
                      "linear-gradient(180deg, rgba(0,0,0,0.42) 0%, transparent 24%, transparent 48%, rgba(0,0,0,0.72) 72%, rgba(0,0,0,0.95) 100%)",
                  }}
                />
                <button
                  type="button"
                  aria-label={
                    game.sessions !== null
                      ? `Inspect ${game.title}: ${game.hours} hours across ${game.sessions} sessions`
                      : `Inspect ${game.title}: ${game.hours} hours played`
                  }
                  onClick={() => onSelectGame(game)}
                  className="relative z-10 flex size-full flex-col justify-between p-5 text-left"
                >
                  <div className="flex items-start justify-between">
                    <span className="text-3xl font-black text-white drop-shadow-[0_2px_8px_rgba(0,0,0,0.65)] tabular-nums min-[900px]:text-4xl">
                      #{game.rank}
                    </span>
                    <span
                      className="grid size-11 place-items-center rounded-full shadow-lg transition hover:scale-105"
                      style={{
                        backgroundColor: accent,
                        color: onAccent,
                      }}
                    >
                      <Plus className="size-4 stroke-[2.7]" />
                    </span>
                  </div>

                  <div className="space-y-2.5">
                    <div className="inline-flex items-center gap-2.5 rounded-full bg-black/55 py-1 pl-1 pr-3 backdrop-blur-sm">
                      <WrappedPieChart
                        percent={pct}
                        color={heroAccent}
                        seen={seen}
                        size={42}
                      />
                      <span className="text-xs font-bold leading-tight text-white/95">
                        of your total
                        <br />
                        playtime
                      </span>
                    </div>

                    <div className="space-y-1">
                      <p className="line-clamp-2 text-base font-black leading-snug text-white min-[900px]:text-lg">
                        {game.title}
                      </p>
                      <p
                        className="text-xs font-extrabold tabular-nums text-white/90 min-[900px]:text-sm"
                      >
                        {game.sessions !== null
                          ? `${game.hours}h played · ${game.sessions} sessions`
                          : `${game.hours}h played`}
                      </p>
                    </div>
                  </div>
                </button>
              </div>
            );
          })}
        </WrappedCarousel>
        </div>
      </WrappedReveal>

      <WrappedReveal seen={seen} index={2}>
        <p
          className="mt-3 text-xs font-medium min-[900px]:text-sm"
          style={{ color: "var(--w-text-muted)" }}
        >
          Tap a card for full details.
        </p>
      </WrappedReveal>
    </div>
  );
}
