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
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-3.5 text-center min-[900px]:grid-cols-12 min-[900px]:gap-10 min-[900px]:text-left">
      <div className="order-1 flex flex-col items-center min-[900px]:order-2 min-[900px]:col-span-4 min-[900px]:items-start">
        <WrappedTypeHeading
          text="HOW IT PLAYED OUT"
          seen={seen}
          accentColor={accent}
          className="min-[900px]:text-left"
        />

        <WrappedReveal seen={seen} index={7} className="mt-3 w-full min-[900px]:mt-5">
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
              className="mt-1 text-xs font-semibold text-balance min-[900px]:mt-2 min-[900px]:text-base"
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
              className="mt-3 text-xs font-medium"
              style={{ color: "var(--w-text-muted)" }}
            >
              Tap any month to jump to its card.
            </p>
          </div>
        </WrappedReveal>
      </div>

      <div className="order-2 mx-auto grid w-full max-w-[520px] grid-cols-3 gap-2 sm:grid-cols-4 min-[900px]:order-1 min-[900px]:col-span-8 min-[900px]:max-w-none min-[900px]:gap-4">
        {data.months.map((m, idx) => (
          <WrappedReveal key={m.month} seen={seen} index={Math.min(idx, 6)}>
            <button
              type="button"
              onClick={() => onSelectMonth(idx)}
              aria-label={`Jump to ${monthShortName(m.month)}, top game ${m.topGame.title}`}
              className="group flex min-h-11 w-full flex-col overflow-hidden rounded-xl border text-left transition hover:-translate-y-0.5 focus-visible:outline focus-visible:outline-2"
              style={{
                borderColor: "var(--w-border)",
                backgroundColor: "var(--w-panel-high)",
                outlineColor: accent,
              }}
            >
              <div className="aspect-[4/2.5] w-full overflow-hidden min-[900px]:aspect-[4/3.6]">
                <WrappedPoster
                  title={m.topGame.title}
                  coverUrl={m.topGame.coverUrl}
                  showTitle={false}
                  compact
                  className="size-full transition-transform duration-300 group-hover:scale-105"
                />
              </div>
              <span
                className="block w-full py-1.5 text-center text-xs font-black tracking-wider min-[900px]:text-sm"
                style={{
                  backgroundColor: accent,
                  color: onAccent,
                }}
              >
                {monthShortName(m.month)}
              </span>
            </button>
          </WrappedReveal>
        ))}
      </div>
    </div>
  );
}
