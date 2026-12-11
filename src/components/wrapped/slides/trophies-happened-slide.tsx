import { Star } from "lucide-react";
import { trophyTierSrc } from "@/components/trophy-tier";
import { type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function TrophiesHappenedSlide({
  data,
  active,
  resetKey,
}: {
  data: WrappedData;
  active: boolean;
  resetKey: string;
}) {
  const trophies = data.trophies;
  const totalCount = useCountUp(trophies?.total ?? 0, active, resetKey);
  if (!trophies) return null;

  return (
    <div className="flex w-full max-w-2xl flex-col items-center text-center">
      <WrappedTypeHeading text="TROPHIES HAPPENED" active={active} onHero />

      <div className="mt-8 grid w-full grid-cols-1 items-center gap-8 sm:grid-cols-2">
        <WrappedReveal active={active} index={1}>
          <div className="mx-auto flex items-end justify-center gap-1">
            <img
              src={trophyTierSrc("platinum")}
              alt="Platinum trophy"
              className="z-10 size-22 drop-shadow-2xl"
            />
            <img
              src={trophyTierSrc("gold")}
              alt="Gold trophy"
              className="-ml-5 size-18 drop-shadow-xl"
            />
            <img
              src={trophyTierSrc("silver")}
              alt="Silver trophy"
              className="-ml-5 size-16 drop-shadow-xl"
            />
            <img
              src={trophyTierSrc("bronze")}
              alt="Bronze trophy"
              className="-ml-5 size-14 drop-shadow-lg"
            />
          </div>
        </WrappedReveal>

        <WrappedReveal active={active} index={2}>
          <p
            className="text-xs font-bold uppercase tracking-[0.2em]"
            style={{ color: "var(--w-hero-muted)" }}
          >
            You earned
          </p>
          <p
            className="mt-1 text-6xl font-black leading-none tabular-nums sm:text-7xl"
            style={{ color: "var(--w-hero-accent-c)" }}
          >
            {totalCount.toLocaleString()}
          </p>
          <p
            className="mt-1 text-lg font-extrabold"
            style={{ color: "var(--w-hero-text)" }}
          >
            of them!
          </p>
        </WrappedReveal>
      </div>

      <WrappedReveal active={active} index={3} className="mt-8">
        <div
          className="inline-flex items-center gap-2 rounded-full border px-4 py-2 text-sm font-medium"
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
          <span>And your trophy level climbed to</span>
          <strong
            className="font-black tabular-nums"
            style={{ color: "var(--w-hero-accent-c)" }}
          >
            {trophies.level}
          </strong>
        </div>
      </WrappedReveal>
    </div>
  );
}
