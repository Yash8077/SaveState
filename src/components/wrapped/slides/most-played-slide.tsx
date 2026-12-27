import { computeSharePct, type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import { WrappedPoster } from "../wrapped-poster";
import {
  WrappedReveal,
  WrappedSpringBar,
  WrappedTypeHeading,
} from "../wrapped-motion";

export function MostPlayedSlide({
  data,
  seen,
  resetKey,
  accent = "var(--w-accent-a)",
  onAccent = "var(--w-on-accent-a)",
}: {
  data: WrappedData;
  seen: boolean;
  resetKey: string;
  accent?: string;
  onAccent?: string;
}) {
  const lead = data.topGames[0];
  const rest = data.topGames.slice(1, 5);
  const leadHours = useCountUp(lead?.hours ?? 0, seen, resetKey);

  return (
    <div className="w-full max-w-6xl">
      <WrappedTypeHeading
        text="YOUR MOST-PLAYED GAMES"
        seen={seen}
        accentColor={accent}
      />

      <div className="mt-6 grid grid-cols-1 items-center gap-6 min-[900px]:mt-8 min-[900px]:grid-cols-12 min-[900px]:gap-10">
        {lead && (
          <WrappedReveal
            seen={seen}
            index={1}
            className="mx-auto w-[min(88vw,420px)] min-[900px]:col-span-6 min-[900px]:w-full"
          >
            <div
              className="overflow-hidden rounded-3xl border p-4 shadow-2xl min-[900px]:p-5"
              style={{
                backgroundColor: "var(--w-panel-high)",
                borderColor: "var(--w-border)",
              }}
            >
              <div
                className="aspect-[4/3] w-full overflow-hidden rounded-2xl border"
                style={{ borderColor: "var(--w-border)" }}
              >
                <WrappedPoster
                  title={lead.title}
                  coverUrl={lead.coverUrl}
                  showTitle={false}
                  className="size-full"
                />
              </div>
              <div className="mt-4 flex items-center gap-4">
                <span
                  className="inline-flex size-12 shrink-0 items-center justify-center rounded-2xl text-lg font-black min-[900px]:size-14 min-[900px]:text-2xl"
                  style={{
                    backgroundColor: accent,
                    color: onAccent,
                  }}
                >
                  {lead.rank}
                </span>
                <div className="min-w-0 flex-1">
                  <p className="truncate text-lg font-black leading-snug min-[900px]:text-2xl">
                    {lead.title}
                  </p>
                  <p
                    className="text-sm font-extrabold tabular-nums min-[900px]:text-base"
                    style={{ color: accent }}
                  >
                    {leadHours.toLocaleString()} hours ·{" "}
                    {lead.pctOfTotal ||
                      computeSharePct(lead.hours, data.totals.hours)}
                    % of year
                  </p>
                </div>
              </div>
            </div>
          </WrappedReveal>
        )}

        <div className="space-y-3 min-[900px]:col-span-6 min-[900px]:space-y-4">
          {rest.map((game, idx) => {
            const share =
              game.pctOfTotal || computeSharePct(game.hours, data.totals.hours);
            return (
              <WrappedReveal key={game.rank} seen={seen} index={idx + 2}>
                <div
                  className="flex items-center gap-3.5 rounded-2xl border p-3 min-[900px]:p-4"
                  style={{
                    backgroundColor: "var(--w-panel)",
                    borderColor: "var(--w-border)",
                  }}
                >
                  <span
                    className="w-7 shrink-0 text-center text-lg font-black tabular-nums min-[900px]:text-2xl"
                    style={{ color: accent }}
                  >
                    {game.rank}
                  </span>
                  <div
                    className="size-16 shrink-0 overflow-hidden rounded-xl border min-[900px]:size-20"
                    style={{ borderColor: "var(--w-border)" }}
                  >
                    <WrappedPoster
                      title={game.title}
                      coverUrl={game.coverUrl}
                      showTitle={false}
                      compact
                      className="size-full"
                    />
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-baseline justify-between gap-2">
                      <p className="truncate text-base font-extrabold min-[900px]:text-lg">
                        {game.title}
                      </p>
                      <span
                        className="shrink-0 text-sm font-black tabular-nums min-[900px]:text-base"
                        style={{ color: "var(--w-text)" }}
                      >
                        {game.hours}h
                      </span>
                    </div>
                    <div
                      className="mt-2 h-2.5 w-full overflow-hidden rounded-full min-[900px]:h-3"
                      style={{ backgroundColor: "var(--w-panel-high)" }}
                    >
                      <WrappedSpringBar
                        value={share}
                        max={30}
                        seen={seen}
                        color={accent}
                      />
                    </div>
                  </div>
                </div>
              </WrappedReveal>
            );
          })}
        </div>
      </div>
    </div>
  );
}
