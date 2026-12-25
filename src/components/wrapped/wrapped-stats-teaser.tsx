import { Link } from "@tanstack/react-router";
import { Play } from "lucide-react";
import { isEmptyWrapped, type WrappedData } from "@/lib/wrapped-derived";
import { WrappedPoster } from "./wrapped-poster";

export function WrappedStatsTeaser({
  wrapped,
}: {
  wrapped: WrappedData | null | undefined;
}) {
  if (!wrapped || isEmptyWrapped(wrapped)) {
    return null;
  }

  const topThree = wrapped.topGames.slice(0, 3);
  const lead = topThree[0];

  return (
    <section
      aria-label={`Your ${wrapped.year} Wrap-Up`}
      className="relative overflow-hidden rounded-[2rem] border border-border bg-elevated p-5 shadow-xl sm:p-7"
    >
      {/* Top-game cover blurred background */}
      {lead && (
        <div aria-hidden className="pointer-events-none absolute inset-0 overflow-hidden">
          <div className="size-full scale-110 opacity-35 blur-md">
            <WrappedPoster
              title={lead.title}
              coverUrl={lead.coverUrl}
              showTitle={false}
              className="size-full"
            />
          </div>
          <div className="absolute inset-0 bg-gradient-to-r from-elevated via-elevated/92 to-elevated/70" />
        </div>
      )}

      <div className="relative z-10 flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-2">
          <h2 className="text-2xl font-black uppercase tracking-[0.05em] text-fg sm:text-3xl">
            YOUR {wrapped.year} WRAP-UP
            <span className="text-accent">_</span>
          </h2>
          <p className="text-base font-bold text-muted sm:text-lg">
            <span className="text-2xl font-black text-accent tabular-nums sm:text-3xl">
              {wrapped.totals.hours.toLocaleString()}
            </span>{" "}
            hours across {wrapped.totals.gamesPlayed} games
          </p>
          <div className="pt-1">
            <Link
              to="/wrapped"
              className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full bg-accent px-5 text-sm font-black text-accent-fg shadow-sm transition hover:brightness-110"
            >
              <Play className="size-4 fill-current" />
              <span>Watch it</span>
            </Link>
          </div>
        </div>

        {/* Top 3 poster thumbnails */}
        <div className="flex items-center gap-2.5 sm:gap-3">
          {topThree.map((game, idx) => (
            <div
              key={game.rank}
              className="aspect-[3/4] w-20 overflow-hidden rounded-xl border border-border bg-subtle shadow-lg sm:w-24"
              style={{
                borderColor: idx === 0 ? "var(--color-accent)" : undefined,
              }}
            >
              <WrappedPoster
                title={game.title}
                coverUrl={game.coverUrl}
                showTitle={false}
                compact
                className="size-full"
              />
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
