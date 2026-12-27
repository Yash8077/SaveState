import { Star } from "lucide-react";
import { trophyTierSrc } from "@/components/trophy-tier";
import { type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function TrophiesHappenedSlide({
  data,
  seen,
  resetKey,
  heroAccent = "var(--w-hero-accent-c)",
}: {
  data: WrappedData;
  seen: boolean;
  resetKey: string;
  heroAccent?: string;
}) {
  const trophies = data.trophies;
  const totalCount = useCountUp(trophies?.total ?? 0, seen, resetKey);
  if (!trophies) return null;

  return (
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-8 text-center min-[900px]:grid-cols-12 min-[900px]:gap-12 min-[900px]:text-left">
      <WrappedReveal
        seen={seen}
        index={1}
        className="flex justify-center min-[900px]:col-span-6"
      >
        {/* Stepped overlapping fan matching the PlayStation reference (shared flat bottom baseline) */}
        <div className="relative mx-auto h-[158px] w-[288px] min-[900px]:h-[234px] min-[900px]:w-[426px]">
          <img
            src={trophyTierSrc("bronze")}
            alt="Bronze trophy"
            className="absolute bottom-0 left-[208px] z-10 h-[92px] w-auto object-contain drop-shadow-[0_0_18px_rgba(212,138,91,0.3)] min-[900px]:left-[308px] min-[900px]:h-[136px]"
          />
          <img
            src={trophyTierSrc("silver")}
            alt="Silver trophy"
            className="absolute bottom-0 left-[146px] z-20 h-[108px] w-auto object-contain drop-shadow-[0_0_20px_rgba(205,215,227,0.32)] min-[900px]:left-[216px] min-[900px]:h-[160px]"
          />
          <img
            src={trophyTierSrc("gold")}
            alt="Gold trophy"
            className="absolute bottom-0 left-[74px] z-30 h-[128px] w-auto object-contain drop-shadow-[0_0_22px_rgba(245,197,66,0.36)] min-[900px]:left-[110px] min-[900px]:h-[189px]"
          />
          <img
            src={trophyTierSrc("platinum")}
            alt="Platinum trophy"
            className="absolute bottom-0 left-0 z-40 h-[152px] w-auto object-contain drop-shadow-[0_0_28px_rgba(121,200,255,0.48)] min-[900px]:h-[225px]"
          />
        </div>
      </WrappedReveal>

      <div className="flex flex-col items-center min-[900px]:col-span-6 min-[900px]:items-start">
        <WrappedTypeHeading
          text="TROPHIES EARNED"
          seen={seen}
          onHero
          accentColor={heroAccent}
          className="min-[900px]:text-left"
        />

        <WrappedReveal seen={seen} index={2} className="mt-6">
          <p
            className="text-xs font-bold uppercase tracking-[0.2em] min-[900px]:text-sm"
            style={{ color: "var(--w-hero-muted)" }}
          >
            Total earned across synced games
          </p>
          <p
            className="mt-2 text-7xl font-black leading-none tabular-nums min-[900px]:text-9xl"
            style={{ color: heroAccent }}
          >
            {totalCount.toLocaleString()}
          </p>
          <p
            className="mt-2 text-xl font-extrabold min-[900px]:text-3xl"
            style={{ color: "var(--w-hero-text)" }}
          >
            trophies unlocked
          </p>
        </WrappedReveal>

        {trophies.level !== null && (
          <WrappedReveal seen={seen} index={3} className="mt-6">
            <div
              className="inline-flex items-center gap-2 rounded-full border px-5 py-2.5 text-sm font-medium min-[900px]:text-base"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-border)",
                color: "var(--w-hero-muted)",
              }}
            >
              <Star
                className="size-4 fill-current"
                style={{ color: "var(--w-trophy-gold)" }}
              />
              <span>Current trophy level</span>
              <strong
                className="font-black tabular-nums min-[900px]:text-lg"
                style={{ color: heroAccent }}
              >
                {trophies.level}
              </strong>
            </div>
          </WrappedReveal>
        )}
      </div>
    </div>
  );
}
