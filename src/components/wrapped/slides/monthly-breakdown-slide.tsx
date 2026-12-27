import {
  trophyTierSrc,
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
  seen,
  accent = "var(--w-accent-b)",
  onCarouselReady,
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
  onCarouselReady: (jump: (idx: number) => void) => void;
}) {
  const showTrophies = hasTrophySection(data);

  return (
    <div className="w-full max-w-[1240px] text-center">
      <WrappedTypeHeading
        text="YOUR MONTHLY BREAKDOWN"
        seen={seen}
        accentColor={accent}
      />

      <WrappedReveal seen={seen} index={0} fadeOnly className="mt-5 min-[900px]:mt-7">
        <div data-wrapped-hero="true">
          <WrappedCarousel
            label="Monthly breakdown"
            progressColor={accent}
            onReady={onCarouselReady}
          >
            {data.months.map((m) => (
              <div
                key={m.month}
                className="flex aspect-[3/4] max-h-[55dvh] w-[80vw] max-w-[340px] flex-col text-left min-[900px]:aspect-auto min-[900px]:h-[504px] min-[900px]:max-h-none min-[900px]:w-[310px] min-[900px]:max-w-none min-[1280px]:w-[336px]"
              >
                <p className="mb-2 text-sm font-black uppercase tracking-[0.14em] min-[900px]:text-base">
                  {monthFullName(m.month)}
                </p>
              <div
                className="flex flex-1 flex-col overflow-hidden rounded-3xl border"
                style={{
                  borderColor: "var(--w-border)",
                  backgroundColor: "var(--w-panel-high)",
                }}
              >
                <div className="relative flex-1 overflow-hidden">
                  <WrappedPoster
                    title={m.topGame.title}
                    coverUrl={m.topGame.coverUrl}
                    enableParallax
                    showTitle={false}
                    className="size-full"
                  />
                  <div
                    className="absolute inset-0"
                    style={{
                      background:
                        "linear-gradient(180deg, transparent 25%, rgba(0,0,0,0.92) 100%)",
                    }}
                  />
                  <div className="absolute inset-x-4 bottom-3.5 flex items-end justify-between gap-2 text-white">
                    <div className="min-w-0">
                      <p className="text-[10px] font-bold uppercase tracking-wider text-white/80">
                        Your top game
                      </p>
                      <p className="line-clamp-2 text-sm font-black leading-snug min-[900px]:text-base">
                        {m.topGame.title}
                      </p>
                    </div>
                    <span className="shrink-0 text-sm font-black tabular-nums">
                      {m.topGame.hours}h
                    </span>
                  </div>
                </div>

                <div className="flex flex-col justify-between gap-2.5 p-4 text-sm min-[900px]:p-5 min-[900px]:text-base">
                  <div className="flex items-center justify-between">
                    <span style={{ color: "var(--w-text-muted)" }}>
                      Total Hours Played
                    </span>
                    <span className="font-black tabular-nums">{m.hours}h</span>
                  </div>
                  <div className="flex items-center justify-between">
                    <span style={{ color: "var(--w-text-muted)" }}>
                      Games Played
                    </span>
                    <span className="font-black tabular-nums">
                      {m.gamesPlayed}
                    </span>
                  </div>

                  {showTrophies && (
                    <>
                      <div className="flex items-center justify-between">
                        <span style={{ color: "var(--w-text-muted)" }}>
                          Trophies Earned
                        </span>
                        <span className="font-black tabular-nums">
                          {m.trophies?.total ?? 0}
                        </span>
                      </div>
                      {m.trophies && (
                        <div
                          className="mt-1 flex items-center justify-between gap-2 border-t pt-3.5"
                          style={{ borderColor: "var(--w-border)" }}
                        >
                          {trophyTiers.map((tier) => (
                            <div
                              key={tier}
                              className="flex items-center gap-1 min-[900px]:gap-1.5"
                            >
                              <img
                                src={trophyTierSrc(tier)}
                                alt={tier}
                                className="h-7 w-auto shrink-0 object-contain min-[900px]:h-8"
                              />
                              <span className="text-sm font-black tabular-nums min-[900px]:text-base">
                                {m.trophies![tier]}
                              </span>
                            </div>
                          ))}
                        </div>
                      )}
                    </>
                  )}
                </div>
              </div>
            </div>
          ))}
          </WrappedCarousel>
        </div>
      </WrappedReveal>

      <WrappedReveal seen={seen} index={2}>
        <p
          className="mt-3 text-xs font-medium min-[900px]:text-sm"
          style={{ color: "var(--w-text-muted)" }}
        >
          Every month had its own momentum.
        </p>
      </WrappedReveal>
    </div>
  );
}
