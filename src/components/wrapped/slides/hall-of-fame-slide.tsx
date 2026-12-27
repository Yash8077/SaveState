import { type WrappedData } from "@/lib/wrapped-derived";
import { yearThemeAccent } from "@/lib/wrapped-palette";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function HallOfFameSlide({
  data,
  seen,
  accent = "var(--w-accent-c)",
  onAccent = "var(--w-on-accent-c)",
  onSelectYear,
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
  onAccent?: string;
  onSelectYear?: (year: number) => void;
}) {
  return (
    <div className="flex w-full max-w-6xl flex-col items-center text-center">
      <WrappedTypeHeading
        text="THROUGH THE YEARS"
        seen={seen}
        accentColor={accent}
      />

      <div className="mt-5 grid w-full max-w-5xl grid-cols-2 gap-3 sm:grid-cols-3 min-[900px]:mt-10 min-[900px]:grid-cols-4 min-[900px]:gap-5">
        {data.hallOfFame.map((entry, idx) => {
          const yearAccent = entry.themeId ? yearThemeAccent(entry.themeId) : accent;
          return (
            <WrappedReveal key={entry.year} seen={seen} index={idx + 1}>
              <button
                type="button"
                onClick={() => onSelectYear?.(entry.year)}
                aria-label={`Open ${entry.year} Wrapped (${entry.title}${entry.hours != null ? `, ${entry.hours} hours` : ""})`}
                className="group flex w-full flex-col overflow-hidden rounded-2xl border-2 text-left shadow-xl transition hover:-translate-y-1"
                style={{
                  borderColor: idx === 0 ? yearAccent : "var(--w-border)",
                  backgroundColor: "var(--w-panel-high)",
                }}
              >
                <div className="relative aspect-[3/4] w-full overflow-hidden">
                  <WrappedPoster
                    title={entry.title}
                    coverUrl={entry.coverUrl}
                    showTitle={false}
                    className="size-full"
                  />
                  <span
                    className="absolute left-2.5 top-2.5 rounded-full px-2.5 py-0.5 text-[11px] font-black tabular-nums shadow"
                    style={{
                      backgroundColor: yearAccent,
                      color: idx === 0 ? onAccent : "#081018",
                    }}
                  >
                    {entry.year}
                  </span>
                </div>
                <div className="flex flex-1 flex-col justify-between gap-1 p-3">
                  <p
                    className="line-clamp-2 text-xs font-extrabold leading-snug min-[900px]:text-sm"
                    style={{ color: "var(--w-text)" }}
                  >
                    {entry.title}
                  </p>
                  {entry.hours != null && (
                    <p
                      className="text-xs font-bold tabular-nums"
                      style={{ color: yearAccent }}
                    >
                      {entry.hours.toLocaleString()}h
                    </p>
                  )}
                </div>
              </button>
            </WrappedReveal>
          );
        })}
      </div>

      <WrappedReveal seen={seen} index={data.hallOfFame.length + 1}>
        <p
          className="mt-5 text-xs font-semibold min-[900px]:mt-7 min-[900px]:text-sm"
          style={{ color: "var(--w-text-muted)" }}
        >
          Tap any year to reopen it in its signature theme.
        </p>
      </WrappedReveal>
    </div>
  );
}
