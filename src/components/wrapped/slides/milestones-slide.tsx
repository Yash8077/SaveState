import { TrophyTierIcon, trophyTierSrc } from "@/components/trophy-tier";
import { type WrappedData } from "@/lib/wrapped-derived";
import { WrappedCarousel } from "../wrapped-carousel";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function MilestonesSlide({
  data,
  active,
}: {
  data: WrappedData;
  active: boolean;
}) {
  const trophies = data.trophies;
  if (!trophies) return null;

  return (
    <div className="w-full max-w-4xl text-center">
      <WrappedTypeHeading text="REMEMBER THE MOMENTS" active={active} />

      <WrappedReveal active={active} index={1} className="mt-6">
        <WrappedCarousel
          label="Trophy milestones"
          progressColor="var(--w-accent-c)"
        >
          {trophies.milestones.map((m) => (
            <div
              key={`${m.num}-${m.title}`}
              className="flex w-[264px] flex-col text-left sm:w-[292px]"
            >
              <p className="mb-2 text-xs font-black uppercase tracking-[0.14em]">
                #{m.num}
              </p>
              <div
                className="overflow-hidden rounded-2xl border-2"
                style={{
                  borderColor: "var(--w-accent-c)",
                  backgroundColor: "var(--w-panel-high)",
                }}
              >
                <div className="relative h-48 w-full overflow-hidden">
                  <WrappedPoster
                    title={m.game}
                    coverUrl={null}
                    className="size-full"
                  />
                  <div
                    className="absolute inset-0"
                    style={{
                      background:
                        "linear-gradient(180deg, transparent 35%, rgba(0,0,0,0.88) 100%)",
                    }}
                  />
                  <span className="absolute bottom-3 left-3 text-xs font-bold text-white/95">
                    {m.date}
                  </span>
                  <img
                    src={trophyTierSrc(m.tier)}
                    alt={`${m.tier} trophy`}
                    className="absolute bottom-2 right-3 size-11 drop-shadow-xl"
                  />
                </div>

                <div
                  className="flex items-center gap-3 p-3.5"
                  style={{ backgroundColor: "var(--w-panel)" }}
                >
                  <div
                    className="grid size-10 shrink-0 place-items-center rounded-lg border"
                    style={{
                      borderColor: "var(--w-border)",
                      backgroundColor: "var(--w-panel-high)",
                    }}
                  >
                    <TrophyTierIcon type={m.tier} size={20} graded={false} />
                  </div>
                  <div className="min-w-0">
                    <p className="truncate text-xs font-extrabold">{m.title}</p>
                    <p
                      className="line-clamp-2 text-[11px] leading-snug"
                      style={{ color: "var(--w-text-muted)" }}
                    >
                      {m.desc}
                    </p>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </WrappedCarousel>
      </WrappedReveal>

      <WrappedReveal active={active} index={2}>
        <p className="mt-3 text-xs" style={{ color: "var(--w-text-muted)" }}>
          You hit{" "}
          <strong style={{ color: "var(--w-accent-c)" }}>
            {trophies.milestoneCount}
          </strong>{" "}
          trophy milestones this year. Biggest haul:{" "}
          <strong style={{ color: "var(--w-accent-c)" }}>
            {trophies.biggestHaulGame}
          </strong>
          .
        </p>
      </WrappedReveal>
    </div>
  );
}
