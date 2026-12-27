import { Link } from "@tanstack/react-router";
import { Play, Sparkles } from "lucide-react";
import { type WrappedEnvelope } from "@/lib/wrapped-demo";
import { WrappedPoster } from "./wrapped-poster";

/**
 * Stats entry card — controlled solely by the server's `showOnStats` flag:
 * - Visible & highlighted ONLY from 15 Dec Y through 7 Jan Y+1 (IST).
 * - Completely hidden outside that window (no "not ready" card, never revived by late syncs).
 */
export function WrappedStatsTeaser({
  envelope,
}: {
  envelope: WrappedEnvelope | null | undefined;
}) {
  if (!envelope || !envelope.showOnStats || !envelope.data) {
    return null;
  }

  const wrapped = envelope.data;
  const heading = (
    envelope.title ??
    wrapped.title ??
    `Your ${wrapped.year} Wrapped`
  ).toUpperCase();
  const lead = wrapped.topGames[0];
  const eyebrow =
    envelope.status === "so_far" ? "Still counting" : "Updating through 7 Jan";

  return (
    <section
      aria-label={envelope.title ?? `Your ${wrapped.year} Wrapped`}
      className="relative overflow-hidden rounded-[1.5rem] border border-accent/45 bg-elevated shadow-md"
    >
      {lead && (
        <div
          aria-hidden
          className="pointer-events-none absolute inset-0 overflow-hidden"
        >
          <div className="size-full scale-110 opacity-30 blur-md">
            <WrappedPoster
              title={lead.title}
              coverUrl={lead.coverUrl}
              showTitle={false}
              className="size-full"
            />
          </div>
          <div
            className="absolute inset-0"
            style={{
              background:
                "linear-gradient(90deg, color-mix(in srgb, var(--color-elevated) 94%, transparent) 0%, color-mix(in srgb, var(--color-elevated) 86%, transparent) 60%, color-mix(in srgb, var(--color-accent) 14%, color-mix(in srgb, var(--color-elevated) 78%, transparent)) 100%)",
            }}
          />
        </div>
      )}

      <div className="relative z-10 flex items-center justify-between gap-3 px-4 py-4 sm:px-6">
        <div className="min-w-0 space-y-1">
          <p className="inline-flex items-center gap-1.5 text-[10.5px] font-extrabold uppercase tracking-[0.1em] text-accent">
            <Sparkles className="size-3 shrink-0" />
            <span className="truncate">{eyebrow}</span>
          </p>
          <h2 className="truncate text-xl font-black uppercase tracking-[0.02em] text-fg sm:text-2xl">
            {heading}
          </h2>
          <p className="truncate text-sm font-semibold text-muted">
            <span className="font-black text-accent tabular-nums">
              {wrapped.totals.hours.toLocaleString()}h
            </span>{" "}
            · {wrapped.totals.gamesPlayed} games
          </p>
        </div>

        <Link
          to="/wrapped"
          search={{ year: wrapped.year }}
          className="inline-flex h-10 shrink-0 items-center gap-1.5 rounded-full bg-accent px-4 text-sm font-extrabold text-accent-fg shadow-sm transition hover:brightness-110"
        >
          <Play className="size-4 fill-current" />
          <span>Watch it</span>
        </Link>
      </div>
    </section>
  );
}
