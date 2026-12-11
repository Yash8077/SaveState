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
  active,
  resetKey,
}: {
  data: WrappedData;
  active: boolean;
  resetKey: string;
}) {
  const lead = data.topGames[0];
  const rest = data.topGames.slice(1, 5);
  const leadHours = useCountUp(lead?.hours ?? 0, active, resetKey);

  return (
    <div className="w-full max-w-4xl">
      <WrappedTypeHeading text="YOUR MOST-PLAYED GAMES" active={active} />

      <div className="mt-6 grid grid-cols-1 items-start gap-6 md:grid-cols-[1.08fr_1fr] md:gap-8">
        {lead && (
          <WrappedReveal active={active} index={1}>
            <div
              className="overflow-hidden rounded-2xl border p-4 shadow-xl"
              style={{
                backgroundColor: "var(--w-panel-high)",
                borderColor: "var(--w-border)",
              }}
            >
              <div
                className="aspect-[16/10] w-full overflow-hidden rounded-xl border"
                style={{ borderColor: "var(--w-border)" }}
              >
                <WrappedPoster
                  title={lead.title}
                  coverUrl={lead.coverUrl}
                  className="size-full"
                />
              </div>
              <div className="mt-4 flex items-center gap-3.5">
                <span
                  className="inline-flex size-10 shrink-0 items-center justify-center rounded-xl text-base font-black"
                  style={{
                    backgroundColor: "var(--w-accent-a)",
                    color: "var(--w-on-accent-a)",
                  }}
                >
                  {lead.rank}
                </span>
                <div className="min-w-0 flex-1">
                  <p className="truncate text-lg font-extrabold leading-snug">
                    {lead.title}
                  </p>
                  <p
                    className="text-sm font-bold tabular-nums"
                    style={{ color: "var(--w-accent-a)" }}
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

        <div className="space-y-3">
          {rest.map((game, idx) => {
            const share =
              game.pctOfTotal || computeSharePct(game.hours, data.totals.hours);
            return (
              <WrappedReveal key={game.rank} active={active} index={idx + 2}>
                <div
                  className="flex items-center gap-3 rounded-2xl border p-2.5"
                  style={{
                    backgroundColor: "var(--w-panel)",
                    borderColor: "var(--w-border)",
                  }}
                >
                  <span
                    className="w-6 shrink-0 text-center text-base font-black tabular-nums"
                    style={{ color: "var(--w-accent-a)" }}
                  >
                    {game.rank}
                  </span>
                  <div
                    className="size-13 shrink-0 overflow-hidden rounded-lg border"
                    style={{ borderColor: "var(--w-border)" }}
                  >
                    <WrappedPoster
                      title={game.title}
                      coverUrl={game.coverUrl}
                      compact
                      className="size-full"
                    />
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-baseline justify-between gap-2">
                      <p className="truncate text-sm font-bold">{game.title}</p>
                      <span
                        className="shrink-0 text-xs font-black tabular-nums"
                        style={{ color: "var(--w-text-muted)" }}
                      >
                        {game.hours}h
                      </span>
                    </div>
                    <div
                      className="mt-1.5 h-2 w-full overflow-hidden rounded-full"
                      style={{ backgroundColor: "var(--w-panel-high)" }}
                    >
                      <WrappedSpringBar
                        value={share}
                        max={30}
                        active={active}
                        color="var(--w-accent-a)"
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
