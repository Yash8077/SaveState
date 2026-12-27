import { trophyTierSrc } from "@/components/trophy-tier";
import { formatWrappedDay, type WrappedData } from "@/lib/wrapped-derived";
import { WrappedCarousel } from "../wrapped-carousel";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function TrophyHighlightsSlide({
  data,
  seen,
  accent = "var(--w-accent-c)",
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
}) {
  const highlights = data.trophies?.highlights;
  if (!data.trophies || !highlights || highlights.length === 0) return null;

  const count = highlights.length;

  return (
    <div className="w-full max-w-[1240px] text-center">
      <WrappedTypeHeading
        text="TROPHIES WORTH REMEMBERING"
        seen={seen}
        accentColor={accent}
      />

      <WrappedReveal seen={seen} index={1} className="mt-5 min-[900px]:mt-7">
        <WrappedCarousel label="Trophy highlights" progressColor={accent}>
          {highlights.map((h) => (
            <div
              key={`${h.game}-${h.title}`}
              className="flex aspect-[3/4] max-h-[53dvh] w-[80vw] max-w-[330px] flex-col overflow-hidden rounded-3xl border text-left min-[900px]:aspect-auto min-[900px]:h-[480px] min-[900px]:max-h-none min-[900px]:w-[300px] min-[900px]:max-w-none xl:w-[320px]"
              style={{
                borderColor: "var(--w-border)",
                backgroundColor: "var(--w-panel-high)",
              }}
            >
              <div className="relative flex-1 overflow-hidden">
                <WrappedPoster
                  title={h.game}
                  coverUrl={h.coverUrl}
                  enableParallax
                  showTitle={false}
                  className="size-full"
                />
                <div
                  className="absolute inset-0"
                  style={{
                    background:
                      "linear-gradient(180deg, transparent 35%, rgba(0,0,0,0.9) 100%)",
                  }}
                />
                {h.date ? (
                  <span
                    className="absolute left-3.5 top-3.5 rounded-full bg-black/65 px-2.5 py-1 text-[11px] font-black tracking-wide text-white backdrop-blur-sm"
                  >
                    {formatWrappedDay(h.date)}
                  </span>
                ) : null}
                <p className="absolute bottom-3 left-4 right-16 line-clamp-2 text-sm font-black leading-snug text-white min-[900px]:text-base">
                  {h.game}
                </p>
                <span className="absolute bottom-3 right-3.5 flex size-12 items-center justify-center rounded-full border border-white/30 bg-black/85 p-1.5 shadow-xl">
                  <img
                    src={trophyTierSrc(h.tier)}
                    alt={`${h.tier} trophy`}
                    className="h-full w-auto object-contain"
                  />
                </span>
              </div>

              <div
                className="flex flex-col gap-1 p-4 min-[900px]:p-5"
                style={{ backgroundColor: "var(--w-panel)" }}
              >
                <p className="truncate text-sm font-black min-[900px]:text-base">
                  {h.title}
                </p>
                <p
                  className="line-clamp-2 text-xs leading-snug min-[900px]:text-sm"
                  style={{ color: "var(--w-text-muted)" }}
                >
                  {h.desc}
                </p>
              </div>
            </div>
          ))}
        </WrappedCarousel>
      </WrappedReveal>

      <WrappedReveal seen={seen} index={2}>
        <p
          className="mt-3 text-xs font-semibold min-[900px]:text-sm"
          style={{ color: "var(--w-text-muted)" }}
        >
          <strong style={{ color: accent }}>
            {count} {count === 1 ? "trophy" : "trophies"} worth remembering
          </strong>
          {data.trophies.biggestHaulGame ? (
            <>
              {" · Biggest haul: "}
              <strong style={{ color: accent }}>
                {data.trophies.biggestHaulGame}
              </strong>
            </>
          ) : null}
        </p>
      </WrappedReveal>
    </div>
  );
}
