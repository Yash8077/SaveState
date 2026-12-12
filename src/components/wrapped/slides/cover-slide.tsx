import { Star } from "lucide-react";
import { motion } from "motion/react";
import { BrandMark } from "@/components/brand-mark";
import { hasTrophySection, type WrappedData } from "@/lib/wrapped-derived";
import { useWrappedReducedMotion } from "../wrapped-hooks";
import { WrappedPoster } from "../wrapped-poster";
import { WRAPPED_MOTION } from "../wrapped-tokens";
import { WrappedReveal } from "../wrapped-motion";

export function CoverSlide({
  data,
  seen,
  showHint,
  isTouchDevice,
}: {
  data: WrappedData;
  seen: boolean;
  showHint: boolean;
  isTouchDevice: boolean;
}) {
  const reduced = useWrappedReducedMotion();
  const showTrophies = hasTrophySection(data);
  const posters = data.topGames.slice(0, 4);

  return (
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-6 py-4 text-center min-[900px]:grid-cols-12 min-[900px]:gap-10 min-[900px]:text-left">
      <div className="flex flex-col items-center min-[900px]:col-span-6 min-[900px]:items-start">
        <WrappedReveal seen={seen} index={0}>
          <div className="flex flex-col items-center min-[900px]:items-start">
            <div
              className="mb-3 grid size-13 place-items-center rounded-2xl border p-2.5 min-[900px]:size-16"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-border)",
                color: "var(--w-hero-text)",
              }}
            >
              <BrandMark className="size-8 min-[900px]:size-10" title="SaveState" />
            </div>
            <span
              className="mb-3 inline-flex items-center rounded-full border px-3.5 py-1 text-xs font-black uppercase tracking-[0.2em] min-[900px]:text-sm"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-accent-a)",
                color: "var(--w-hero-accent-a)",
              }}
            >
              {data.yearTheme.word}
            </span>
            <h1
              className="text-4xl font-black uppercase tracking-[0.04em] sm:text-5xl min-[900px]:text-[68px] min-[900px]:leading-[1.02]"
              style={{ color: "var(--w-hero-text)" }}
            >
              {data.year} WRAP-UP_
            </h1>
          </div>
        </WrappedReveal>

        <WrappedReveal seen={seen} index={1}>
          <div className="mt-6 flex flex-col items-center gap-4 min-[900px]:mt-8 min-[900px]:flex-row">
            <div
              className="grid size-24 place-items-center overflow-hidden rounded-full border-4 shadow-2xl sm:size-28 min-[900px]:size-32"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-accent-b)",
              }}
            >
              <img
                src={data.profile.avatarAsset}
                alt={data.profile.name}
                className="size-full object-cover"
              />
            </div>

            <div>
              <p
                className="text-2xl font-black tracking-tight min-[900px]:text-3xl"
                style={{ color: "var(--w-hero-text)" }}
              >
                {data.profile.name}
              </p>
              <div
                className="mt-1.5 flex flex-wrap items-center justify-center gap-x-4 gap-y-1 text-sm font-semibold min-[900px]:justify-start min-[900px]:text-base"
                style={{ color: "var(--w-hero-muted)" }}
              >
                {data.profile.joinedYear !== null && (
                  <span>Joined {data.profile.joinedYear}</span>
                )}
                {showTrophies && data.trophies && (
                  <span className="inline-flex items-center gap-1.5">
                    <Star
                      className="size-4 fill-current"
                      style={{ color: "var(--w-trophy-gold)" }}
                    />
                    <span>Level {data.trophies.level}</span>
                  </span>
                )}
              </div>
            </div>
          </div>
        </WrappedReveal>

        {showHint && (
          <div className="mt-7 min-[900px]:mt-9">
            <span
              className="inline-flex h-11 items-center rounded-full border px-5 text-xs font-bold tracking-wide min-[900px]:text-sm"
              style={{
                backgroundColor: "var(--w-hero-bg)",
                borderColor: "var(--w-hero-border)",
                color: "var(--w-hero-accent-a)",
              }}
            >
              {isTouchDevice
                ? "Swipe up to start"
                : "Scroll or press the down key"}
            </span>
          </div>
        )}
      </div>

      {/* Poster collage showcase: wide min(88vw, 420px) on phone, 2-3x bigger 2x2 showcase on desktop */}
      <div className="mx-auto grid w-[min(88vw,420px)] grid-cols-2 gap-3 min-[900px]:col-span-6 min-[900px]:w-full min-[900px]:max-w-[540px] min-[900px]:gap-5">
        {posters.map((game, idx) => {
          const tilt =
            idx % 2 === 0
              ? -WRAPPED_MOTION.introTiltDeg
              : WRAPPED_MOTION.introTiltDeg;
          const xOffset = idx % 2 === 0 ? -24 : 24;
          return (
            <motion.div
              key={game.rank}
              className={!reduced && seen && idx < 2 ? "wrapped-float-idle" : ""}
              initial={false}
              animate={
                seen
                  ? { opacity: 0.96, x: 0, rotate: idx < 2 ? tilt * 0.5 : -tilt * 0.4 }
                  : { opacity: 0.72, x: xOffset, rotate: tilt }
              }
              transition={{
                duration: 0.68,
                delay: seen ? idx * 0.06 : 0,
                ease: [...WRAPPED_MOTION.easeOutCubic],
              }}
            >
              <div
                className="aspect-[3/4] w-full overflow-hidden rounded-2xl border-2 shadow-2xl"
                style={{
                  borderColor:
                    idx === 0
                      ? "var(--w-hero-accent-a)"
                      : idx === 1
                        ? "var(--w-hero-accent-b)"
                        : "var(--w-hero-border)",
                }}
              >
                <WrappedPoster
                  title={game.title}
                  coverUrl={game.coverUrl}
                  showTitle={false}
                  className="size-full"
                />
              </div>
            </motion.div>
          );
        })}
      </div>
    </div>
  );
}
