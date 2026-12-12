import { type WrappedData } from "@/lib/wrapped-derived";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function HallOfFameSlide({
  data,
  seen,
  accent = "var(--w-accent-c)",
  onAccent = "var(--w-on-accent-c)",
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
  onAccent?: string;
}) {
  return (
    <div className="flex w-full max-w-6xl flex-col items-center text-center">
      <WrappedTypeHeading
        text="YOUR TOP GAME HALL OF FAME"
        seen={seen}
        accentColor={accent}
      />

      <div className="mt-5 grid w-full max-w-5xl grid-cols-3 gap-2.5 sm:gap-3.5 min-[900px]:mt-10 min-[900px]:grid-cols-5 min-[900px]:gap-5">
        {data.hallOfFame.map((entry, idx) => (
          <WrappedReveal key={entry.year} seen={seen} index={idx + 1}>
            <div
              className="overflow-hidden rounded-2xl border-2 shadow-xl"
              style={{
                borderColor: idx === 0 ? accent : "var(--w-border)",
                backgroundColor: "var(--w-panel-high)",
              }}
            >
              <div className="aspect-[3/4] w-full">
                <WrappedPoster
                  title={entry.title}
                  coverUrl={entry.coverUrl}
                  showTitle={false}
                  className="size-full"
                />
              </div>
              <div
                className="py-1.5 text-center text-xs font-black tabular-nums min-[900px]:py-2 min-[900px]:text-sm"
                style={{
                  backgroundColor: accent,
                  color: onAccent,
                }}
              >
                {entry.year}
              </div>
            </div>
          </WrappedReveal>
        ))}
      </div>

      {data.profile.joinedYear !== null && (
        <WrappedReveal seen={seen} index={data.hallOfFame.length + 1}>
          <p
            className="mt-6 text-sm min-[900px]:text-base"
            style={{ color: "var(--w-text-muted)" }}
          >
            Prior-year champions on record since{" "}
            <strong className="font-black" style={{ color: accent }}>
              {data.profile.joinedYear}
            </strong>
            .
          </p>
        </WrappedReveal>
      )}
    </div>
  );
}
