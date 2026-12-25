import {
  computeSharePct,
  type WrappedData,
  type WrappedTopGame,
} from "@/lib/wrapped-derived";
import { WrappedCarousel } from "../wrapped-carousel";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function TopDetailsSlide({
  data,
  seen,
  accent = "var(--w-accent-b)",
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
                  className="relative aspect-[3/4] max-h-[54dvh] w-[80vw] max-w-[330px] overflow-hidden rounded-3xl border border-white/15 text-left min-[900px]:aspect-auto min-[900px]:h-[480px] min-[900px]:max-h-none min-[900px]:w-[280px] min-[900px]:max-w-none min-[1180px]:w-[320px]"
                style={{
                  backgroundColor: "var(--w-hero-bg)",
                }}
              >
                <WrappedPoster
                  title={game.title}
                  coverUrl={game.coverUrl}
                  enableParallax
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
                  <div className="flex items-start justify-start">
                    <span className="text-3xl font-black text-white drop-shadow-[0_2px_8px_rgba(0,0,0,0.65)] tabular-nums min-[900px]:text-4xl">
                      #{game.rank}
                    </span>
                  </div>

                  <div className="space-y-2">
                    <p className="line-clamp-2 text-base font-black leading-snug text-white min-[900px]:text-lg">
                      {game.title}
                    </p>
                    <div className="flex flex-wrap items-center gap-1.5 text-[11.5px] font-extrabold tabular-nums text-white">
                      <span className="rounded-full border border-white/25 bg-black/70 px-2.5 py-0.5">
                        {game.hours}h
                      </span>
                      {game.sessions !== null && (
                        <span className="rounded-full border border-white/25 bg-black/70 px-2.5 py-0.5">
                          {game.sessions} sessions
                        </span>
                      )}
                      <span className="inline-flex items-center gap-1.5 rounded-full border border-white/25 bg-black/70 px-2.5 py-0.5">
                        <svg viewBox="0 0 16 16" className="size-3 shrink-0 -rotate-90" aria-hidden>
                          <circle cx="8" cy="8" r="6" fill="none" stroke="rgba(255,255,255,0.24)" strokeWidth="2.5" />
                          <circle
                            cx="8"
                            cy="8"
                            r="6"
                            fill="none"
                            stroke={heroAccent}
                            strokeWidth="2.5"
                            strokeDasharray={`${Math.max(4, Math.min(100, pct)) * 0.377} 37.7`}
                            strokeLinecap="round"
                          />
                        </svg>
                        <span>{pct}% total</span>
                      </span>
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
