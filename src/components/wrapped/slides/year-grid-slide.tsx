import {
  monthShortName,
  streakLabel,
  type WrappedData,
} from "@/lib/wrapped-derived";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function YearGridSlide({
  data,
  active,
  onSelectMonth,
}: {
  data: WrappedData;
  active: boolean;
  onSelectMonth: (monthIdx: number) => void;
}) {
  return (
    <div className="flex w-full max-w-2xl flex-col items-center text-center">
      <WrappedTypeHeading text="HOW IT PLAYED OUT" active={active} />

      <div className="mt-6 grid w-full max-w-[490px] grid-cols-3 gap-2 sm:grid-cols-4 sm:gap-2.5">
        {data.months.map((m, idx) => (
          <WrappedReveal key={m.month} active={active} index={Math.min(idx, 6)}>
            <button
              type="button"
              onClick={() => onSelectMonth(idx)}
              aria-label={`Jump to ${monthShortName(m.month)}, top game ${m.topGame.title}`}
              className="group flex min-h-11 w-full flex-col overflow-hidden rounded-lg border text-left transition hover:-translate-y-0.5 focus-visible:outline focus-visible:outline-2"
              style={{
                borderColor: "var(--w-border)",
                backgroundColor: "var(--w-panel-high)",
                outlineColor: "var(--w-accent-b)",
              }}
            >
              <div className="aspect-[4/3.6] w-full overflow-hidden">
                <WrappedPoster
                  title={m.topGame.title}
                  coverUrl={m.topGame.coverUrl}
                  compact
                  className="size-full transition-transform duration-300 group-hover:scale-105"
                />
              </div>
              <span
                className="block w-full py-1 text-center text-[11px] font-black tracking-wider"
                style={{
                  backgroundColor: "var(--w-accent-b)",
                  color: "var(--w-on-accent-b)",
                }}
              >
                {monthShortName(m.month)}
              </span>
            </button>
          </WrappedReveal>
        ))}
      </div>

      <WrappedReveal active={active} index={7}>
        <p className="mt-5 text-sm" style={{ color: "var(--w-text-muted)" }}>
          You showed up on{" "}
          <strong style={{ color: "var(--w-accent-b)" }}>
            {data.rhythm.daysPlayed} days
          </strong>
          .{" "}
          <strong style={{ color: "var(--w-accent-b)" }}>
            {streakLabel(data.rhythm.longestStreak)}
          </strong>
          .
        </p>
      </WrappedReveal>
    </div>
  );
}
