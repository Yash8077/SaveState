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
  seen,
  accent = "var(--w-accent-c)",
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
}) {
  const maxWeekday = Math.max(...data.rhythm.weekdayHours, 1);
  const peakDay = busiestWeekday(data.rhythm.weekdayHours);
  const peakMonth = busiestMonth(data.months);

  return (
    <div className="w-full max-w-6xl text-center">
      <WrappedTypeHeading
        text="YOUR RHYTHM"
        seen={seen}
        accentColor={accent}
      />

      <div className="mt-6 grid grid-cols-1 items-stretch gap-5 min-[900px]:mt-8 min-[900px]:grid-cols-12 min-[900px]:gap-7">
        <WrappedReveal seen={seen} index={1} className="min-[900px]:col-span-7">
          <div
            className="flex h-full flex-col justify-between rounded-3xl border p-5 min-[900px]:p-7"
            style={{
              backgroundColor: "var(--w-panel-high)",
              borderColor: "var(--w-border)",
            }}
          >
            <div className="mb-3 flex items-center justify-between">
              <span
                className="text-xs font-extrabold uppercase tracking-[0.16em]"
                style={{ color: "var(--w-text-muted)" }}
              >
                Hours by weekday
              </span>
              <span className="text-xs font-black" style={{ color: accent }}>
                Peak: {peakDay.fullLabel}
              </span>
            </div>

            <div className="grid h-44 grid-cols-7 items-end gap-2 sm:gap-3 min-[900px]:h-64">
              {WEEKDAY_SHORT.map((day, idx) => {
                const hours = data.rhythm.weekdayHours[idx] ?? 0;
                const isPeak = idx === peakDay.index;
                return (
                  <div
                    key={day}
                    className="flex h-full flex-col items-center justify-end gap-2"
                  >
                    <span
                      className="text-xs font-black tabular-nums min-[900px]:text-sm"
                      style={{
                        color: isPeak ? accent : "var(--w-text-muted)",
                      }}
                    >
                      {hours}h
                    </span>
                    <div
                      className="flex h-28 w-full max-w-12 items-end overflow-hidden rounded-t-lg min-[900px]:h-44"
                      style={{ backgroundColor: "var(--w-panel)" }}
                    >
                      <WrappedSpringBar
                        value={hours}
                        max={maxWeekday}
                        seen={seen}
                        vertical
                        color={isPeak ? accent : "var(--w-accent-b)"}
                      />
                    </div>
                    <span
                      className="text-xs font-extrabold min-[900px]:text-sm"
                      style={{
                        color: isPeak ? accent : "var(--w-text)",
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

        <div className="grid grid-cols-1 gap-3 text-left sm:grid-cols-2 min-[900px]:col-span-5 min-[900px]:grid-cols-1 min-[900px]:gap-3.5">
          <WrappedReveal seen={seen} index={2}>
            <div
              className="flex items-start gap-3.5 rounded-2xl border p-4 min-[900px]:p-5"
              style={{
                backgroundColor: "var(--w-panel)",
                borderColor: "var(--w-border)",
              }}
            >
              <Flame className="mt-0.5 size-5 shrink-0 min-[900px]:size-6" style={{ color: accent }} />
              <div className="min-w-0">
                <p
                  className="text-[11px] font-bold uppercase tracking-wider min-[900px]:text-xs"
                  style={{ color: "var(--w-text-muted)" }}
                >
                  Busiest Weekday
                </p>
                <p className="text-base font-black min-[900px]:text-lg">
                  {peakDay.fullLabel} ({peakDay.hours}h · {peakDay.pct}%)
                </p>
              </div>
            </div>
          </WrappedReveal>

          <WrappedReveal seen={seen} index={3}>
            <div
              className="flex items-start gap-3.5 rounded-2xl border p-4 min-[900px]:p-5"
              style={{
                backgroundColor: "var(--w-panel)",
                borderColor: "var(--w-border)",
              }}
            >
              <Trophy
                className="mt-0.5 size-5 shrink-0 min-[900px]:size-6"
                style={{ color: "var(--w-accent-b)" }}
              />
              <div className="min-w-0">
                <p
                  className="text-[11px] font-bold uppercase tracking-wider min-[900px]:text-xs"
                  style={{ color: "var(--w-text-muted)" }}
                >
                  Biggest Single Day
                </p>
                <p className="text-base font-black min-[900px]:text-lg">
                  {formatWrappedDay(data.rhythm.biggestDay.date)} ·{" "}
                  <span className="whitespace-nowrap">
                    {data.rhythm.biggestDay.hours}h
                  </span>{" "}
                  in {data.rhythm.biggestDay.game}
                </p>
              </div>
            </div>
          </WrappedReveal>

          <WrappedReveal seen={seen} index={4}>
            <div
              className="flex items-start gap-3.5 rounded-2xl border p-4 min-[900px]:p-5"
              style={{
                backgroundColor: "var(--w-panel)",
                borderColor: "var(--w-border)",
              }}
            >
              <Gamepad2
                className="mt-0.5 size-5 shrink-0 min-[900px]:size-6"
                style={{ color: "var(--w-accent-a)" }}
              />
              <div className="min-w-0">
                <p
                  className="text-[11px] font-bold uppercase tracking-wider min-[900px]:text-xs"
                  style={{ color: "var(--w-text-muted)" }}
                >
                  Most Returned Game
                </p>
                <p className="text-base font-black min-[900px]:text-lg">
                  {data.rhythm.mostReturnedGame.title} (
                  <span className="whitespace-nowrap">
                    {data.rhythm.mostReturnedGame.daysPlayed} days
                  </span>
                  )
                </p>
              </div>
            </div>
          </WrappedReveal>

          {peakMonth && (
            <WrappedReveal seen={seen} index={5}>
              <div
                className="flex items-start gap-3.5 rounded-2xl border p-4 min-[900px]:p-5"
                style={{
                  backgroundColor: "var(--w-panel)",
                  borderColor: "var(--w-border)",
                }}
              >
                <Calendar
                  className="mt-0.5 size-5 shrink-0 min-[900px]:size-6"
                  style={{ color: accent }}
                />
                <div className="min-w-0">
                  <p
                    className="text-[11px] font-bold uppercase tracking-wider min-[900px]:text-xs"
                    style={{ color: "var(--w-text-muted)" }}
                  >
                    Busiest Month
                  </p>
                  <p className="text-base font-black min-[900px]:text-lg">
                    {peakMonth.name} ({peakMonth.hours}h · Top:{" "}
                    {peakMonth.topGameTitle})
                  </p>
                </div>
              </div>
            </WrappedReveal>
          )}
        </div>
      </div>
    </div>
  );
}
