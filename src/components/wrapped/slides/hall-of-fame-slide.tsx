import { type WrappedData } from "@/lib/wrapped-derived";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function HallOfFameSlide({
  data,
  active,
}: {
  data: WrappedData;
  active: boolean;
}) {
  return (
    <div className="flex w-full max-w-2xl flex-col items-center text-center">
      <WrappedTypeHeading text="YOUR TOP GAME HALL OF FAME" active={active} />

      <div className="mt-7 flex flex-wrap justify-center gap-3">
        {data.hallOfFame.map((entry, idx) => (
          <WrappedReveal key={entry.year} active={active} index={idx + 1}>
            <div
              className="w-24 overflow-hidden rounded-lg border shadow-md sm:w-28"
              style={{
                borderColor: "var(--w-border)",
                backgroundColor: "var(--w-panel-high)",
              }}
            >
              <div className="aspect-square w-full">
                <WrappedPoster
                  title={entry.title}
                  coverUrl={entry.coverUrl}
                  className="size-full"
                />
              </div>
              <div
                className="py-1 text-center text-xs font-black tabular-nums"
                style={{
                  backgroundColor: "var(--w-accent-a)",
                  color: "var(--w-on-accent-a)",
                }}
              >
                {entry.year}
              </div>
            </div>
          </WrappedReveal>
        ))}
      </div>

      {data.profile.joinedYear !== null && (
        <WrappedReveal active={active} index={data.hallOfFame.length + 1}>
          <p className="mt-6 text-sm" style={{ color: "var(--w-text-muted)" }}>
            Prior-year champions on record since{" "}
            <strong
              className="font-black"
              style={{ color: "var(--w-accent-a)" }}
            >
              {data.profile.joinedYear}
            </strong>
            .
          </p>
        </WrappedReveal>
      )}
    </div>
  );
}
