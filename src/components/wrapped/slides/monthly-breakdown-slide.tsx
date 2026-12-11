import {
  TrophyTierIcon,
  trophyTiers,
} from "@/components/trophy-tier";
import {
  hasTrophySection,
  monthFullName,
  type WrappedData,
} from "@/lib/wrapped-derived";
import { WrappedCarousel } from "../wrapped-carousel";
import { WrappedPoster } from "../wrapped-poster";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function MonthlyBreakdownSlide({
  data,
  active,
  onCarouselReady,
}: {
  data: WrappedData;
  active: boolean;
  onCarouselReady: (jump: (idx: number) => void) => void;
}) {
  const showTrophies = hasTrophySection(data);

  return (
    <div className="w-full max-w-4xl text-center">
      <WrappedTypeHeading text="YOUR MONTHLY BREAKDOWN" active={active} />

      <WrappedReveal active={active} index={1} className="mt-6">
        <WrappedCarousel
          label="Monthly breakdown"
          progressColor="var(--w-accent-b)"
          onReady={onCarouselReady}
        >
          {data.months.map((m) => (
            <div
              key={m.month}
              className="flex w-[274px] flex-col text-left sm:w-[298px]"
            >
              <p className="mb-2 text-xs font-black uppercase tracking-[0.14em]">
                {monthFullName(m.month)}
              </p>
              <div
                className="flex flex-1 flex-col overflow-hidden rounded-2xl border-2"
                style={{
                  borderColor: "var(--w-accent-b)",
                  backgroundColor: "var(--w-panel-high)",
                }}
              >
                <div className="relative h-40 w-full overflow-hidden">
                  <WrappedPoster
                    title={m.topGame.title}
                    coverUrl={m.topGame.coverUrl}
                    className="size-full"
                  />
                  <div
                    className="absolute inset-0"
                    style={{
                      background:
                        "linear-gradient(180deg, transparent 25%, rgba(0,0,0,0.88) 100%)",
                    }}
                  />
                  <div className="absolute inset-x-3 bottom-3 flex items-end justify-between gap-2 text-white">
                    <div className="min-w-0">
                      <p className="text-[10px] font-semibold uppercase tracking-wider text-white/75">
                        Your top game
                      </p>
                      <p className="line-clamp-2 text-xs font-extrabold leading-snug">
                        {m.topGame.title}
                      </p>
                    </div>
                    <span className="shrink-0 text-xs font-black tabular-nums">
                      {m.topGame.hours}h
                    </span>
                  </div>
                </div>

                <div className="flex flex-1 flex-col justify-between gap-2.5 p-4 text-xs">
                  <div className="flex items-center justify-between">
                    <span style={{ color: "var(--w-text-muted)" }}>
                      Total Hours Played
                    </span>
                    <span className="font-black tabular-nums">{m.hours}</span>
                  </div>
                  <div className="flex items-center justify-between">
                    <span style={{ color: "var(--w-text-muted)" }}>
                      Games Played
                    </span>
                    <span className="font-black tabular-nums">
                      {m.gamesPlayed}
                    </span>
                  </div>

                  {showTrophies && m.trophies && (
                    <>
                      <div className="flex items-center justify-between">
                        <span style={{ color: "var(--w-text-muted)" }}>
                          Trophies Earned
                        </span>
                        <span className="font-black tabular-nums">
                          {m.trophies.total}
                        </span>
                      </div>
                      <div
                        className="mt-1 grid grid-cols-4 gap-1 border-t pt-2.5 text-center"
                        style={{ borderColor: "var(--w-border)" }}
                      >
                        {trophyTiers.map((tier) => (
                          <div
                            key={tier}
                            className="flex flex-col items-center gap-1"
                          >
                            <TrophyTierIcon type={tier} size={20} />
                            <span className="text-[11px] font-black tabular-nums">
                              {m.trophies![tier]}
                            </span>
                          </div>
                        ))}
                      </div>
                    </>
                  )}
                </div>
              </div>
            </div>
          ))}
        </WrappedCarousel>
      </WrappedReveal>

      <WrappedReveal active={active} index={2}>
        <p className="mt-3 text-xs font-medium" style={{ color: "var(--w-text-muted)" }}>
          Every month had its own momentum.
        </p>
      </WrappedReveal>
    </div>
  );
}
