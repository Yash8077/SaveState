import {
  monthShortName,
  streakLabel,
  type WrappedData,
} from "@/lib/wrapped-derived";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function YearGridSlide({
  data,
  seen,
  accent = "var(--w-accent-b)",
  onAccent = "var(--w-on-accent-b)",
  onSelectMonth,
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
  onAccent?: string;
  onSelectMonth: (monthIdx: number) => void;
}) {
  return (
    <div className="grid w-full max-w-[1280px] grid-cols-1 items-center gap-3.5 text-center min-[900px]:grid-cols-12 min-[900px]:gap-10 min-[900px]:text-left">
      <div className="order-1 flex flex-col items-center min-[900px]:order-2 min-[900px]:col-span-4 min-[900px]:items-start">
        <WrappedTypeHeading
          text="HOW IT PLAYED OUT"
          seen={seen}
          accentColor={accent}
          className="min-[900px]:text-left"
        />

        <WrappedReveal seen={seen} index={0} fadeOnly className="mt-3 w-full min-[900px]:mt-5">
          <div
            className="rounded-2xl border p-3.5 text-center min-[900px]:rounded-3xl min-[900px]:p-6 min-[900px]:text-left"
            style={{
              backgroundColor: "var(--w-panel-high)",
              borderColor: "var(--w-border)",
            }}
          >
            <p
              className="text-3xl font-black tabular-nums min-[900px]:text-5xl"
              style={{ color: accent }}
            >
              {data.rhythm.daysPlayed} days
            </p>
            <p
              className="mt-1 text-sm font-semibold text-balance min-[900px]:mt-2 min-[900px]:text-base"
              style={{ color: "var(--w-text-muted)" }}
            >
              You showed up across {data.year}.{" "}
              <strong
                className="whitespace-nowrap font-black"
                style={{ color: accent }}
              >
                {streakLabel(data.rhythm.longestStreak)}
              </strong>
              .
            </p>
            <p
              className="mt-3 text-xs font-medium min-[900px]:text-sm"
              style={{ color: "var(--w-text-muted)" }}
            >
              Tap any month to jump to its card.
            </p>
          </div>
        </WrappedReveal>
      </div>

      <div
        data-wrapped-hero="true"
        className="order-2 mx-auto flex w-full max-w-[520px] flex-wrap justify-center gap-2 min-[900px]:order-1 min-[900px]:col-span-8 min-[900px]:max-w-none min-[900px]:gap-4"
      >
        {(() => {
          const maxHours = Math.max(1, ...data.months.map((item) => item.hours));
          const basisClass =
            data.months.length <= 6
              ? "w-[calc((100%-0.5rem)/2)] sm:w-[calc((100%-1rem)/3)] min-[900px]:w-[calc((100%-2rem)/3)]"
              : "w-[calc((100%-1rem)/3)] sm:w-[calc((100%-1.5rem)/4)] min-[900px]:w-[calc((100%-3rem)/4)]";
          return data.months.map((m, idx) => {
            const pct = Math.max(12, Math.round((m.hours / maxHours) * 100));
            return (
              <WrappedReveal key={m.month} seen={seen} index={Math.min(idx, 5)} fadeOnly className={basisClass}>
                <button
                  type="button"
                  onClick={() => onSelectMonth(idx)}
                  aria-label={`Jump to ${monthShortName(m.month)}, ${m.hours} hours, top game ${m.topGame.title}`}
                  className="group flex min-h-11 w-full flex-col overflow-hidden rounded-xl border border-white/15 text-left transition hover:-translate-y-0.5 focus-visible:outline focus-visible:outline-2 min-[900px]:min-h-[118px]"
                  style={{
                    backgroundColor: "var(--w-panel-high)",
                    outlineColor: accent,
                  }}
                >
                  <div className="aspect-[4/2.6] w-full overflow-hidden min-[900px]:aspect-[4/3.4]">
                    <WrappedPoster
                      title={m.topGame.title}
                      coverUrl={m.topGame.coverUrl}
                      showTitle={false}
                      compact
                      className="size-full transition-transform duration-300 group-hover:scale-105"
                    />
                  </div>
                  <div
                    className="flex w-full flex-col gap-1 px-2 py-1.5 text-xs font-black tracking-wider min-[900px]:px-2.5 min-[900px]:text-sm"
                    style={{
                      backgroundColor: accent,
                      color: onAccent,
                    }}
                  >
                    <div className="flex items-center justify-between">
                      <span>{monthShortName(m.month)}</span>
                      <span className="tabular-nums opacity-95">{m.hours}h</span>
                    </div>
                    <div className="h-1 w-full overflow-hidden rounded-full bg-black/25">
                      <div className="h-full rounded-full bg-current" style={{ width: `${pct}%` }} />
                    </div>
                  </div>
                </button>
              </WrappedReveal>
            );
          });
        })()}
      </div>
    </div>
  );
}
