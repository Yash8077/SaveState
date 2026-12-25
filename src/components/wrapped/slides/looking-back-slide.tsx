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
  const colsBasis =
    mosaic.length <= 5 ? "w-[calc((100%-1rem)/3)] sm:w-[calc((100%-2.5rem)/5)]" : "w-[calc((100%-2rem)/5)] sm:w-[calc((100%-2.5rem)/5)] min-[900px]:w-[calc((100%-3rem)/5)]";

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
          className="mx-auto flex w-full max-w-[440px] flex-wrap justify-center gap-2 sm:gap-2.5 min-[900px]:max-w-none min-[900px]:gap-3"
        >
          {mosaic.map((item, idx) => (
            <WrappedReveal
              key={item.title}
              seen={seen}
              index={idx % 5}
              fadeOnly
              className={colsBasis}
            >
              <button
                type="button"
                title={item.title}
                aria-label={
                  item.catalogId
                    ? `Open ${item.title}`
                    : `Search for ${item.title}`
                }
                onClick={() => {
                  window.location.href = item.catalogId
                    ? `/game/${encodeURIComponent(item.catalogId)}`
                    : `/discover?q=${encodeURIComponent(item.title)}`;
                }}
                className="block aspect-[3/4] w-full cursor-pointer overflow-hidden rounded-xl border border-white/15 shadow-md transition hover:scale-[1.03] focus-visible:outline focus-visible:outline-2"
                style={{
                  backgroundColor: "var(--w-hero-bg)",
                  outlineColor: heroAccent,
                }}
              >
                <WrappedPoster
                  title={item.title}
                  coverUrl={item.coverUrl}
                  showTitle={false}
                  compact
                  className="size-full"
                />
              </button>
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
              {newGamesTried > 0 && newGamesTried >= data.totals.gamesPlayed ? (
                <span>
                  All{" "}
                  <strong
                    className="text-base font-black tabular-nums min-[900px]:text-xl"
                    style={{ color: "var(--w-hero-accent-c)" }}
                  >
                    {newGamesCount}
                  </strong>{" "}
                  were brand new this year!
                </span>
              ) : (
                <>
                  <span>That includes</span>
                  <strong
                    className="text-base font-black tabular-nums min-[900px]:text-xl"
                    style={{ color: "var(--w-hero-accent-c)" }}
                  >
                    {newGamesCount}
                  </strong>
                  <span>new titles tried!</span>
                </>
              )}
            </p>
          </WrappedReveal>
        )}
      </div>
    </div>
  );
}
