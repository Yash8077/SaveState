import { lookingBackMosaic, type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";
import { WrappedPoster } from "../wrapped-poster";

export function LookingBackSlide({
  data,
  seen,
  resetKey,
  heroAccent = "var(--w-hero-accent-b)",
}: {
  data: WrappedData;
  seen: boolean;
  resetKey: string;
  heroAccent?: string;
}) {
  const gamesCount = useCountUp(data.totals.gamesPlayed, seen, resetKey);
  const newGamesTried = data.totals.newGamesTried;
  const newGamesCount = useCountUp(newGamesTried ?? 0, seen, resetKey);
  const mosaic = lookingBackMosaic(data, 15);
  const colsClass =
    mosaic.length <= 5
      ? "grid-cols-3 sm:grid-cols-5"
      : "grid-cols-5";

  return (
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-6 text-center min-[900px]:grid-cols-12 min-[900px]:gap-10 min-[900px]:text-left">
      <WrappedReveal
        seen={seen}
        index={0}
        fadeOnly
        className="min-[900px]:col-span-7"
      >
        <div
          data-wrapped-hero="true"
          className={`mx-auto grid w-full max-w-[440px] gap-2 sm:gap-2.5 min-[900px]:max-w-none min-[900px]:gap-3 ${colsClass}`}
        >
          {mosaic.map((item, idx) => (
            <WrappedReveal
              key={item.title}
              seen={seen}
              index={idx % 5}
              fadeOnly
            >
              <div
                className="aspect-[3/4] overflow-hidden rounded-xl border shadow-md"
                style={{
                  borderColor:
                    idx === 0 ? heroAccent : "var(--w-hero-border)",
                  backgroundColor: "var(--w-hero-bg)",
                }}
              >
                <WrappedPoster
                  title={item.title}
                  coverUrl={item.coverUrl}
                  showTitle={false}
                  compact
                  className="size-full"
                />
              </div>
            </WrappedReveal>
          ))}
        </div>
      </WrappedReveal>

      <div className="flex flex-col items-center min-[900px]:col-span-5 min-[900px]:items-start">
        <WrappedTypeHeading
          text="LOOKING BACK"
          seen={seen}
          onHero
          accentColor={heroAccent}
          className="min-[900px]:text-left"
        />

        <WrappedReveal seen={seen} index={1} fadeOnly className="mt-5 min-[900px]:mt-6">
          <p
            className="text-xs font-bold uppercase tracking-[0.2em] min-[900px]:text-sm"
            style={{ color: "var(--w-hero-muted)" }}
          >
            You played
          </p>
          <p
            className="mt-2 text-7xl font-black leading-none tabular-nums min-[900px]:text-9xl"
            style={{ color: heroAccent }}
          >
            {gamesCount.toLocaleString()}
          </p>
          <p
            className="mt-2 text-xl font-extrabold min-[900px]:text-3xl"
            style={{ color: "var(--w-hero-text)" }}
          >
            games in {data.year}
          </p>
        </WrappedReveal>

        {newGamesTried !== null && (
          <WrappedReveal seen={seen} index={2} className="mt-5 min-[900px]:mt-6">
            <p
              className="inline-flex flex-wrap items-center justify-center gap-2 rounded-full border px-5 py-2.5 text-sm font-medium min-[900px]:text-base"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-border)",
                color: "var(--w-hero-muted)",
              }}
            >
              <span>That includes</span>
              <strong
                className="text-base font-black tabular-nums min-[900px]:text-xl"
                style={{ color: "var(--w-hero-accent-c)" }}
              >
                {newGamesCount}
              </strong>
              <span>new titles tried!</span>
            </p>
          </WrappedReveal>
        )}
      </div>
    </div>
  );
}
