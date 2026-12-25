import { trophyTierSrc } from "@/components/trophy-tier";
import { type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function TrophyTiersSlide({
  data,
  seen,
  resetKey,
  accent = "var(--w-accent-a)",
}: {
  data: WrappedData;
  seen: boolean;
  resetKey: string;
  accent?: string;
}) {
  const trophies = data.trophies;
  const plat = useCountUp(trophies?.tiers.platinum ?? 0, seen, resetKey);
  const gold = useCountUp(trophies?.tiers.gold ?? 0, seen, resetKey);
  const silver = useCountUp(trophies?.tiers.silver ?? 0, seen, resetKey);
  const bronze = useCountUp(trophies?.tiers.bronze ?? 0, seen, resetKey);
  if (!trophies) return null;

  const secondaryTiers = [
    {
      tier: "gold",
      label: "Gold",
      count: gold,
      colorVar: "var(--w-trophy-gold)",
    },
    {
      tier: "silver",
      label: "Silver",
      count: silver,
      colorVar: "var(--w-trophy-silver)",
    },
    {
      tier: "bronze",
      label: "Bronze",
      count: bronze,
      colorVar: "var(--w-trophy-bronze)",
    },
  ] as const;

  return (
    <div
      data-wrapped-hero="true"
      className="mx-auto flex w-full max-w-[560px] flex-col items-center text-center min-[900px]:max-w-[640px]"
    >
      <WrappedTypeHeading
        text="YOUR TROPHY BREAKDOWN"
        seen={seen}
        accentColor={accent}
      />

      {/* Centered Platinum hero */}
      <WrappedReveal seen={seen} index={0} fadeOnly className="mt-7 w-full">
        <div
          className="mx-auto flex max-w-[280px] flex-col items-center rounded-3xl border px-6 py-6 shadow-lg min-[900px]:max-w-[320px] min-[900px]:py-7"
          style={{
            backgroundColor: "var(--w-panel-high)",
            borderColor: "color-mix(in srgb, var(--w-trophy-platinum) 45%, transparent)",
          }}
        >
          <img
            src={trophyTierSrc("platinum")}
            alt="Platinum trophy"
            className="h-24 w-auto object-contain drop-shadow-2xl min-[900px]:h-28"
          />
          <p
            className="mt-3 text-5xl font-black leading-none tabular-nums min-[900px]:text-6xl"
            style={{ color: "var(--w-trophy-platinum)" }}
          >
            {plat.toLocaleString()}
          </p>
          <p
            className="mt-1.5 text-sm font-extrabold uppercase tracking-wider"
            style={{ color: "var(--w-text-muted)" }}
          >
            Platinum
          </p>
        </div>
      </WrappedReveal>

      {/* Compact 3-up row of upright chips, max 140px mobile / 180px desktop, PNG height 64px width auto */}
      <div className="mt-5 grid w-full grid-cols-3 justify-items-center gap-3 min-[900px]:gap-5">
        {secondaryTiers.map((row, idx) => (
          <WrappedReveal
            key={row.tier}
            seen={seen}
            index={idx + 1}
            className="flex w-full max-w-[140px] justify-center min-[900px]:max-w-[180px]"
          >
            <div
              className="flex w-full max-w-[140px] flex-col items-center rounded-2xl border px-3 py-4 text-center min-[900px]:max-w-[180px] min-[900px]:py-5"
              style={{
                backgroundColor: "var(--w-panel)",
                borderColor: "var(--w-border)",
              }}
            >
              <img
                src={trophyTierSrc(row.tier)}
                alt={`${row.label} trophy`}
                className="h-16 w-auto object-contain drop-shadow-md"
              />
              <p
                className="mt-2.5 text-2xl font-black leading-none tabular-nums min-[900px]:text-3xl"
                style={{ color: row.colorVar }}
              >
                {row.count.toLocaleString()}
              </p>
              <p
                className="mt-1.5 text-xs font-extrabold uppercase tracking-wider"
                style={{ color: "var(--w-text-muted)" }}
              >
                {row.label}
              </p>
            </div>
          </WrappedReveal>
        ))}
      </div>

      <WrappedReveal seen={seen} index={5} className="mt-6">
        <p
          className="text-sm font-medium min-[900px]:text-base"
          style={{ color: "var(--w-text-muted)" }}
        >
          Every tier counts toward your{" "}
          <strong className="font-black" style={{ color: accent }}>
            {trophies.total.toLocaleString()}
          </strong>{" "}
          trophies earned this year
          {trophies.growthPct !== null && trophies.growthPct > 0 ? (
            <>
              {" · Collection grew "}
              <strong className="font-black" style={{ color: accent }}>
                {trophies.growthPct}%
              </strong>
            </>
          ) : null}
          .
        </p>
      </WrappedReveal>
    </div>
  );
}
