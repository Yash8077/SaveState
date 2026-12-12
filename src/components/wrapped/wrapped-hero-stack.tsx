import { motion } from "motion/react";
import { trophyTierSrc } from "@/components/trophy-tier";
import { type WrappedTopGame } from "@/lib/wrapped-derived";
import { useWrappedReducedMotion } from "./wrapped-hooks";
import { WrappedPoster } from "./wrapped-poster";
import { WRAPPED_MOTION } from "./wrapped-tokens";

export function WrappedHeroStack({
  games,
  trophiesAvailable,
  seen,
  accentColor = "var(--w-hero-accent-a)",
}: {
  games: readonly WrappedTopGame[];
  trophiesAvailable: boolean;
  seen: boolean;
  accentColor?: string;
}) {
  const reduced = useWrappedReducedMotion();
  const lead = games[0];
  const second = games[1] ?? lead;
  const third = games[2] ?? second;
  if (!lead) return null;

  return (
    <div
      className={`relative mx-auto flex h-64 w-[min(88vw,420px)] items-center justify-center min-[900px]:h-[390px] min-[900px]:w-[460px] ${
        !reduced && seen ? "wrapped-float-idle" : ""
      }`}
    >
      {third && (
        <motion.div
          className="absolute left-2 top-6 h-48 w-36 overflow-hidden rounded-2xl border shadow-2xl min-[900px]:left-0 min-[900px]:h-72 min-[900px]:w-52"
          style={{ borderColor: "var(--w-hero-border)" }}
          initial={false}
          animate={
            seen
              ? { opacity: 0.9, rotate: -9, x: 0 }
              : { opacity: 0.6, rotate: -14, x: -12 }
          }
          transition={{ duration: 0.55, ease: [...WRAPPED_MOTION.easeOutCubic] }}
        >
          <WrappedPoster
            title={third.title}
            coverUrl={third.coverUrl}
            showTitle={false}
            className="size-full"
          />
        </motion.div>
      )}

      {second && (
        <motion.div
          className="absolute right-2 top-6 h-48 w-36 overflow-hidden rounded-2xl border shadow-2xl min-[900px]:right-0 min-[900px]:h-72 min-[900px]:w-52"
          style={{ borderColor: "var(--w-hero-border)" }}
          initial={false}
          animate={
            seen
              ? { opacity: 0.9, rotate: 8, x: 0 }
              : { opacity: 0.6, rotate: 14, x: 12 }
          }
          transition={{ duration: 0.55, ease: [...WRAPPED_MOTION.easeOutCubic] }}
        >
          <WrappedPoster
            title={second.title}
            coverUrl={second.coverUrl}
            showTitle={false}
            className="size-full"
          />
        </motion.div>
      )}

      <motion.div
        className="relative z-10 h-56 w-42 overflow-hidden rounded-2xl border-2 shadow-2xl min-[900px]:h-80 min-[900px]:w-60"
        style={{ borderColor: accentColor }}
        initial={false}
        animate={seen ? { opacity: 1, scale: 1 } : { opacity: 0.78, scale: 0.92 }}
        transition={{ duration: 0.5, ease: [...WRAPPED_MOTION.easeOutCubic] }}
      >
        <WrappedPoster
          title={lead.title}
          coverUrl={lead.coverUrl}
          showTitle={false}
          className="size-full"
        />
      </motion.div>

      {trophiesAvailable && (
        <>
          <div
            className="absolute -bottom-1 left-12 z-20 flex size-12 items-center justify-center rounded-full border p-2 backdrop-blur-md min-[900px]:left-16 min-[900px]:size-14"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-border)",
            }}
          >
            <img
              src={trophyTierSrc("platinum")}
              alt=""
              className="h-7 w-auto object-contain min-[900px]:h-9"
            />
          </div>
          <div
            className="absolute -bottom-1 right-12 z-20 flex size-12 items-center justify-center rounded-full border p-2 backdrop-blur-md min-[900px]:right-16 min-[900px]:size-14"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-border)",
            }}
          >
            <img
              src={trophyTierSrc("gold")}
              alt=""
              className="h-7 w-auto object-contain min-[900px]:h-9"
            />
          </div>
        </>
      )}
    </div>
  );
}
