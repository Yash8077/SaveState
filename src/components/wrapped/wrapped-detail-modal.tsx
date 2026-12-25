import { ExternalLink, Search, X } from "lucide-react";
import {
  computeSharePct,
  hasTrophySection,
  type WrappedData,
  type WrappedTopGame,
} from "@/lib/wrapped-derived";
import { WrappedPoster } from "./wrapped-poster";

export function WrappedDetailModal({
  data,
  game,
  onClose,
}: {
  data: WrappedData;
  game: WrappedTopGame | null;
  onClose: () => void;
}) {
  if (!game) return null;

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label={game.title}
      onClick={onClose}
      className="fixed inset-0 z-50 grid place-items-center bg-black/75 p-4 backdrop-blur-sm"
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-md overflow-hidden rounded-3xl border shadow-2xl"
        style={{
          backgroundColor: "var(--w-panel-high)",
          borderColor: "var(--w-border)",
          color: "var(--w-text)",
        }}
      >
        <div className="relative aspect-[16/10] w-full">
          <WrappedPoster
            title={game.title}
            coverUrl={game.coverUrl}
            showTitle={false}
            className="size-full"
          />
          <button
            type="button"
            aria-label="Close game details"
            onClick={onClose}
            className="absolute right-3 top-3 grid size-11 place-items-center rounded-full border shadow-lg"
            style={{
              backgroundColor: "var(--w-panel-high)",
              borderColor: "var(--w-border)",
              color: "var(--w-text)",
            }}
          >
            <X className="size-5" />
          </button>
        </div>

        <div className="space-y-3.5 p-5">
          <h3 className="text-lg font-extrabold">{game.title}</h3>
          <dl className="divide-y text-sm" style={{ borderColor: "var(--w-border)" }}>
            <div className="flex items-center justify-between py-2.5">
              <dt style={{ color: "var(--w-text-muted)" }}>Play time</dt>
              <dd className="font-black tabular-nums" style={{ color: "var(--w-accent-a)" }}>
                {game.hours}h (
                {game.pctOfTotal || computeSharePct(game.hours, data.totals.hours)}
                %)
              </dd>
            </div>
            {game.sessions !== null && (
              <div className="flex items-center justify-between py-2.5">
                <dt style={{ color: "var(--w-text-muted)" }}>Gaming Sessions</dt>
                <dd className="font-black tabular-nums" style={{ color: "var(--w-accent-a)" }}>
                  {game.sessions}
                </dd>
              </div>
            )}
            {hasTrophySection(data) && game.trophies !== null && (
              <div className="flex items-center justify-between py-2.5">
                <dt style={{ color: "var(--w-text-muted)" }}>Trophies Earned</dt>
                <dd className="font-black tabular-nums" style={{ color: "var(--w-accent-a)" }}>
                  {game.trophies}
                </dd>
              </div>
            )}
          </dl>
          <a
            href={
              game.catalogId
                ? `/game/${encodeURIComponent(game.catalogId)}`
                : `/discover?q=${encodeURIComponent(game.title)}`
            }
            className="inline-flex h-11 w-full items-center justify-center gap-2 rounded-full px-4 text-sm font-black transition hover:opacity-95"
            style={{
              backgroundColor: "var(--w-accent-a)",
              color: "var(--w-on-accent-a)",
            }}
          >
            {game.catalogId ? (
              <>
                <ExternalLink className="size-4" />
                <span>Open game</span>
              </>
            ) : (
              <>
                <Search className="size-4" />
                <span>Search in Discover</span>
              </>
            )}
          </a>
        </div>
      </div>
    </div>
  );
}
