import { Link } from "@tanstack/react-router";
import { CalendarClock, Play, Sparkles } from "lucide-react";
import { type WrappedEnvelope } from "@/lib/wrapped-demo";
import { WrappedPoster } from "./wrapped-poster";

function formatArrival(iso: string): string {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso.trim());
  if (!m) return iso;
  const dt = new Date(Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3])));
  return new Intl.DateTimeFormat("en-IN", {
    day: "numeric",
    month: "short",
    year: "numeric",
    timeZone: "UTC",
  }).format(dt);
}

/**
 * Always-visible Wrapped entry point on Stats:
 * - Shows highlighted card during 1-15 Jan (while recalculating for late syncs).
 * - Shows standard viewable card + older year pills after 15 Jan.
 * - Shows friendly "not ready yet" card with arrival date when no year is complete.
 */
export function WrappedStatsTeaser({
  envelope,
}: {
  envelope: WrappedEnvelope | null | undefined;
}) {
  const fallbackYear = new Date().getFullYear();
  const nextYear = envelope?.nextYear ?? fallbackYear;
  const nextAvailableAt = envelope?.nextAvailableAt ?? `${nextYear + 1}-01-01`;
  const ready = envelope?.status === "ready" && envelope.data;
  const highlighted = Boolean(envelope?.highlightYear && ready && envelope.year === envelope.highlightYear);
  const olderYears = (envelope?.availableYears ?? []).filter((y) => !ready || y.year !== envelope.year);

  if (!ready || !envelope?.data) {
    return (
      <section
        aria-label={`Your ${nextYear} Wrapped`}
        className="relative overflow-hidden rounded-[2rem] border border-border bg-elevated p-5 shadow-md sm:p-7"
      >
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div className="space-y-2">
            <div className="inline-flex items-center gap-1.5 rounded-full bg-subtle px-3 py-1 text-[11px] font-bold uppercase tracking-wider text-muted">
              <CalendarClock className="size-3.5 text-accent" />
              <span>Wrapped</span>
            </div>
            <h2 className="text-xl font-black tracking-tight text-fg sm:text-2xl">
              Your {nextYear} Wrapped arrives {formatArrival(nextAvailableAt)}
            </h2>
            <p className="max-w-xl text-sm text-muted">
              Each year covers 1 Jan to 31 Dec and unlocks on 1 Jan of the new year.
            </p>
            {olderYears.length > 0 && (
              <div className="flex flex-wrap items-center gap-2 pt-1">
                {olderYears.map((item) => (
                  <Link
                    key={item.year}
                    to="/wrapped"
                    search={{ year: item.year }}
                    className="inline-flex h-9 items-center rounded-full border border-border bg-subtle px-3.5 text-xs font-bold tabular-nums text-fg transition hover:border-accent"
                  >
                    {item.year} · {item.hours}h
                  </Link>
                ))}
              </div>
            )}
          </div>
          <div className="shrink-0">
            <Link
              to="/wrapped"
              className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full border border-border bg-subtle px-5 text-sm font-bold text-fg transition hover:border-accent"
            >
              <span>Open Wrapped</span>
            </Link>
          </div>
        </div>
      </section>
    );
  }

  const wrapped = envelope.data;
  const topThree = wrapped.topGames.slice(0, 3);
  const lead = topThree[0];

  return (
    <section
      aria-label={`Your ${wrapped.year} Wrap-Up`}
      className={`relative overflow-hidden rounded-[2rem] border bg-elevated p-5 shadow-xl sm:p-7 ${
        highlighted ? "border-accent ring-2 ring-accent/30" : "border-border"
      }`}
    >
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
          {highlighted && (
            <span className="inline-flex items-center gap-1.5 rounded-full bg-accent px-3 py-1 text-[10px] font-black uppercase tracking-wider text-accent-fg">
              <Sparkles className="size-3" />
              <span>New · Live through 15 Jan</span>
            </span>
          )}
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
          <div className="flex flex-wrap items-center gap-2 pt-1">
            <Link
              to="/wrapped"
              search={{ year: wrapped.year }}
              className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full bg-accent px-5 text-sm font-black text-accent-fg shadow-sm transition hover:brightness-110"
            >
              <Play className="size-4 fill-current" />
              <span>Watch it</span>
            </Link>
            {olderYears.map((item) => (
              <Link
                key={item.year}
                to="/wrapped"
                search={{ year: item.year }}
                className="inline-flex h-11 items-center rounded-full border border-border bg-subtle/80 px-4 text-xs font-bold tabular-nums text-fg backdrop-blur-xs transition hover:border-accent"
              >
                {item.year}
              </Link>
            ))}
          </div>
        </div>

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
