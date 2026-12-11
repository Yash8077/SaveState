import { trophyTierSrc } from "@/components/trophy-tier";
import { type WrappedData } from "@/lib/wrapped-derived";
import { useCountUp } from "../wrapped-hooks";
import { WrappedReveal, WrappedTypeHeading } from "../wrapped-motion";

export function TrophyTiersSlide({
  data,
  active,
  resetKey,
}: {
  data: WrappedData;
  active: boolean;
  resetKey: string;
}) {
  const trophies = data.trophies;
  const plat = useCountUp(trophies?.tiers.platinum ?? 0, active, resetKey);
  const gold = useCountUp(trophies?.tiers.gold ?? 0, active, resetKey);
  const silver = useCountUp(trophies?.tiers.silver ?? 0, active, resetKey);
  const bronze = useCountUp(trophies?.tiers.bronze ?? 0, active, resetKey);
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
    <div className="flex w-full max-w-xl flex-col items-center text-center">
      <WrappedTypeHeading text="YOU EARNED THEM" active={active} />

      <div className="mt-8 grid w-full grid-cols-1 items-center gap-8 sm:grid-cols-2">
        <WrappedReveal active={active} index={1}>
          <div
            className="flex flex-col items-center rounded-3xl border p-6"
            style={{
              backgroundColor: "var(--w-panel-high)",
              borderColor: "var(--w-border)",
            }}
          >
            <img
              src={trophyTierSrc("platinum")}
              alt="Platinum trophy"
              className="size-24 drop-shadow-2xl"
            />
            <p
              className="mt-2 text-5xl font-black tabular-nums"
              style={{ color: "var(--w-trophy-platinum)" }}
            >
              +{plat.toLocaleString()}
            </p>
            <p className="text-sm font-bold" style={{ color: "var(--w-text-muted)" }}>
              Platinum
            </p>
          </div>
        </WrappedReveal>

        <div className="space-y-3">
          {secondaryTiers.map((row, idx) => (
            <WrappedReveal key={row.tier} active={active} index={idx + 2}>
              <div
                className="flex items-center gap-4 rounded-2xl border p-3.5 text-left"
                style={{
                  backgroundColor: "var(--w-panel)",
                  borderColor: "var(--w-border)",
                }}
              >
                <img
                  src={trophyTierSrc(row.tier)}
                  alt={`${row.label} trophy`}
                  className="size-13 shrink-0"
                />
                <div>
                  <p
                    className="text-2xl font-black tabular-nums"
                    style={{ color: row.colorVar }}
                  >
                    +{row.count.toLocaleString()}
                  </p>
                  <p
                    className="text-xs font-bold"
                    style={{ color: "var(--w-text-muted)" }}
                  >
                    {row.label}
                  </p>
                </div>
              </div>
            </WrappedReveal>
          ))}
        </div>
      </div>

      <WrappedReveal active={active} index={5} className="mt-7">
        <p className="text-sm" style={{ color: "var(--w-text-muted)" }}>
          Your trophy collection grew by{" "}
          <strong style={{ color: "var(--w-accent-c)" }}>
            {trophies.growthPct}%
          </strong>{" "}
          this year.
        </p>
      </WrappedReveal>
    </div>
  );
}
