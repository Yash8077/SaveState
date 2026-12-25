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
        <div className="mx-auto flex items-end justify-center">
          <img
            src={trophyTierSrc("platinum")}
            alt="Platinum trophy"
            className="z-10 h-28 w-auto object-contain drop-shadow-[0_0_24px_rgba(121,200,255,0.45)] min-[900px]:h-44"
          />
          <img
            src={trophyTierSrc("gold")}
            alt="Gold trophy"
            className="-ml-5 h-24 w-auto object-contain drop-shadow-[0_0_22px_rgba(245,197,66,0.45)] min-[900px]:-ml-7 min-[900px]:h-36"
          />
          <img
            src={trophyTierSrc("silver")}
            alt="Silver trophy"
            className="-ml-5 h-20 w-auto object-contain drop-shadow-[0_0_20px_rgba(205,215,227,0.4)] min-[900px]:-ml-7 min-[900px]:h-32"
          />
          <img
            src={trophyTierSrc("bronze")}
            alt="Bronze trophy"
            className="-ml-5 h-16 w-auto object-contain drop-shadow-[0_0_18px_rgba(212,138,91,0.4)] min-[900px]:-ml-6 min-[900px]:h-28"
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
