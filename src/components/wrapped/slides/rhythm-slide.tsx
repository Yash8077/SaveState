import { Calendar, Flame, Gamepad2, Trophy } from "lucide-react";
import {
  WEEKDAY_SHORT,
  busiestMonth,
  busiestWeekday,
  formatWrappedDay,
  type WrappedData,
} from "@/lib/wrapped-derived";
import {
  WrappedReveal,
  WrappedSpringBar,
  WrappedTypeHeading,
} from "../wrapped-motion";

export function RhythmSlide({
  data,
  active,
}: {
  data: WrappedData;
  active: boolean;
}) {
  const maxWeekday = Math.max(...data.rhythm.weekdayHours, 1);
  const peakDay = busiestWeekday(data.rhythm.weekdayHours);
  const peakMonth = busiestMonth(data.months);

  return (
    <div className="w-full max-w-3xl text-center">
      <WrappedTypeHeading text="YOUR RHYTHM" active={active} />

      <WrappedReveal active={active} index={1}>
        <div
          className="mt-6 rounded-3xl border p-5"
          style={{
            backgroundColor: "var(--w-panel-high)",
            borderColor: "var(--w-border)",
          }}
        >
          <div className="grid h-40 grid-cols-7 items-end gap-2 sm:gap-3">
            {WEEKDAY_SHORT.map((day, idx) => {
              const hours = data.rhythm.weekdayHours[idx] ?? 0;
              const isPeak = idx === peakDay.index;
              return (
                <div
                  key={day}
                  className="flex h-full flex-col items-center justify-end gap-1.5"
                >
                  <span
                    className="text-[11px] font-black tabular-nums"
                    style={{
                      color: isPeak
                        ? "var(--w-accent-a)"
                        : "var(--w-text-muted)",
                    }}
                  >
                    {hours}h
                  </span>
                  <div
                    className="flex h-24 w-full max-w-10 items-end overflow-hidden rounded-t-md"
                    style={{ backgroundColor: "var(--w-panel)" }}
                  >
                    <WrappedSpringBar
                      value={hours}
                      max={maxWeekday}
                      active={active}
                      vertical
                      color={isPeak ? "var(--w-accent-a)" : "var(--w-accent-b)"}
                    />
                  </div>
                  <span
                    className="text-xs font-extrabold"
                    style={{
                      color: isPeak ? "var(--w-accent-a)" : "var(--w-text)",
                    }}
                  >
                    {day}
                  </span>
                </div>
              );
            })}
          </div>
        </div>
      </WrappedReveal>

      <div className="mt-4 grid grid-cols-1 gap-3 text-left sm:grid-cols-2">
        <WrappedReveal active={active} index={2}>
          <div
            className="flex items-start gap-3 rounded-2xl border p-4"
            style={{
              backgroundColor: "var(--w-panel)",
              borderColor: "var(--w-border)",
            }}
          >
            <Flame
              className="mt-0.5 size-5 shrink-0"
              style={{ color: "var(--w-accent-a)" }}
            />
            <div>
              <p className="text-[11px] font-bold uppercase tracking-wider" style={{ color: "var(--w-text-muted)" }}>
                Busiest Weekday
              </p>
              <p className="text-base font-black">
                {peakDay.fullLabel} ({peakDay.hours}h · {peakDay.pct}%)
              </p>
            </div>
          </div>
        </WrappedReveal>

        <WrappedReveal active={active} index={3}>
          <div
            className="flex items-start gap-3 rounded-2xl border p-4"
            style={{
              backgroundColor: "var(--w-panel)",
              borderColor: "var(--w-border)",
            }}
          >
            <Trophy
              className="mt-0.5 size-5 shrink-0"
              style={{ color: "var(--w-accent-b)" }}
            />
            <div>
              <p className="text-[11px] font-bold uppercase tracking-wider" style={{ color: "var(--w-text-muted)" }}>
                Biggest Single Day
              </p>
              <p className="text-base font-black">
                {formatWrappedDay(data.rhythm.biggestDay.date)} ·{" "}
                {data.rhythm.biggestDay.hours}h in {data.rhythm.biggestDay.game}
              </p>
            </div>
          </div>
        </WrappedReveal>

        <WrappedReveal active={active} index={4}>
          <div
            className="flex items-start gap-3 rounded-2xl border p-4"
            style={{
              backgroundColor: "var(--w-panel)",
              borderColor: "var(--w-border)",
            }}
          >
            <Gamepad2
              className="mt-0.5 size-5 shrink-0"
              style={{ color: "var(--w-accent-c)" }}
            />
            <div>
              <p className="text-[11px] font-bold uppercase tracking-wider" style={{ color: "var(--w-text-muted)" }}>
                Most Returned Game
              </p>
              <p className="text-base font-black">
                {data.rhythm.mostReturnedGame.title} (
                {data.rhythm.mostReturnedGame.daysPlayed} days)
              </p>
            </div>
          </div>
        </WrappedReveal>

        {peakMonth && (
          <WrappedReveal active={active} index={5}>
            <div
              className="flex items-start gap-3 rounded-2xl border p-4"
              style={{
                backgroundColor: "var(--w-panel)",
                borderColor: "var(--w-border)",
              }}
            >
              <Calendar
                className="mt-0.5 size-5 shrink-0"
                style={{ color: "var(--w-accent-a)" }}
              />
              <div>
                <p className="text-[11px] font-bold uppercase tracking-wider" style={{ color: "var(--w-text-muted)" }}>
                  Busiest Month
                </p>
                <p className="text-base font-black">
                  {peakMonth.name} ({peakMonth.hours}h · Top:{" "}
                  {peakMonth.topGameTitle})
                </p>
              </div>
            </div>
          </WrappedReveal>
        )}
      </div>
    </div>
  );
}
