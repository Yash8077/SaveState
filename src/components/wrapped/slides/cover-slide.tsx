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
  active,
  showHint,
  isTouchDevice,
}: {
  data: WrappedData;
  active: boolean;
  showHint: boolean;
  isTouchDevice: boolean;
}) {
  const reduced = useWrappedReducedMotion();
  const showTrophies = hasTrophySection(data);
  const posters = data.topGames.slice(0, 4);

  return (
    <div className="relative flex w-full flex-col items-center justify-center py-6 text-center">
      {/* Intro floating collage cards drifting from alternating sides with +-6deg rotation */}
      <div className="pointer-events-none relative mb-3 flex w-full max-w-3xl items-center justify-between gap-2 px-1 sm:mb-5">
        <div className="flex items-center gap-2">
          {posters[0] && (
            <motion.div
              className={!reduced && active ? "wrapped-float-idle" : ""}
              initial={
                reduced
                  ? false
                  : { opacity: 0, x: -48, rotate: -WRAPPED_MOTION.introTiltDeg }
              }
              animate={
                active
                  ? { opacity: 0.92, x: 0, rotate: -WRAPPED_MOTION.introTiltDeg }
                  : undefined
              }
              transition={{
                duration: 0.72,
                ease: [...WRAPPED_MOTION.easeOutCubic],
              }}
            >
              <div
                className="h-24 w-18 overflow-hidden rounded-lg border shadow-2xl sm:h-32 sm:w-24"
                style={{ borderColor: "var(--w-hero-border)" }}
              >
                <WrappedPoster
                  title={posters[0].title}
                  coverUrl={posters[0].coverUrl}
                  compact
                  className="size-full"
                />
              </div>
            </motion.div>
          )}
          {posters[2] && (
            <motion.div
              className="hidden sm:block"
              initial={
                reduced
                  ? false
                  : { opacity: 0, x: -32, rotate: WRAPPED_MOTION.introTiltDeg }
              }
              animate={
                active
                  ? { opacity: 0.8, x: 0, rotate: WRAPPED_MOTION.introTiltDeg }
                  : undefined
              }
              transition={{
                duration: 0.78,
                delay: 0.1,
                ease: [...WRAPPED_MOTION.easeOutCubic],
              }}
            >
              <div
                className="h-24 w-18 overflow-hidden rounded-lg border shadow-xl"
                style={{ borderColor: "var(--w-hero-border)" }}
              >
                <WrappedPoster
                  title={posters[2].title}
                  coverUrl={posters[2].coverUrl}
                  compact
                  className="size-full"
                />
              </div>
            </motion.div>
          )}
        </div>

        <div className="flex items-center gap-2">
          {posters[3] && (
            <motion.div
              className="hidden sm:block"
              initial={
                reduced
                  ? false
                  : { opacity: 0, x: 32, rotate: -WRAPPED_MOTION.introTiltDeg }
              }
              animate={
                active
                  ? { opacity: 0.8, x: 0, rotate: -WRAPPED_MOTION.introTiltDeg }
                  : undefined
              }
              transition={{
                duration: 0.78,
                delay: 0.1,
                ease: [...WRAPPED_MOTION.easeOutCubic],
              }}
            >
              <div
                className="h-24 w-18 overflow-hidden rounded-lg border shadow-xl"
                style={{ borderColor: "var(--w-hero-border)" }}
              >
                <WrappedPoster
                  title={posters[3].title}
                  coverUrl={posters[3].coverUrl}
                  compact
                  className="size-full"
                />
              </div>
            </motion.div>
          )}
          {posters[1] && (
            <motion.div
              className={!reduced && active ? "wrapped-float-idle" : ""}
              initial={
                reduced
                  ? false
                  : { opacity: 0, x: 48, rotate: WRAPPED_MOTION.introTiltDeg }
              }
              animate={
                active
                  ? { opacity: 0.92, x: 0, rotate: WRAPPED_MOTION.introTiltDeg }
                  : undefined
              }
              transition={{
                duration: 0.72,
                ease: [...WRAPPED_MOTION.easeOutCubic],
              }}
            >
              <div
                className="h-24 w-18 overflow-hidden rounded-lg border shadow-2xl sm:h-32 sm:w-24"
                style={{ borderColor: "var(--w-hero-border)" }}
              >
                <WrappedPoster
                  title={posters[1].title}
                  coverUrl={posters[1].coverUrl}
                  compact
                  className="size-full"
                />
              </div>
            </motion.div>
          )}
        </div>
      </div>

      <WrappedReveal active={active} index={0}>
        <div className="flex flex-col items-center">
          <div
            className="mb-3 grid size-12 place-items-center rounded-2xl border p-2"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-border)",
              color: "var(--w-hero-text)",
            }}
          >
            <BrandMark className="size-7" title="SaveState" />
          </div>
          <span
            className="mb-2 inline-flex items-center rounded-full border px-3 py-0.5 text-[11px] font-black uppercase tracking-[0.2em]"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-accent-a)",
              color: "var(--w-hero-accent-a)",
            }}
          >
            {data.yearTheme.word}
          </span>
          <h1
            className="text-4xl font-black uppercase tracking-[0.04em] sm:text-5xl md:text-6xl"
            style={{ color: "var(--w-hero-text)" }}
          >
            {data.year} WRAP-UP_
          </h1>
        </div>
      </WrappedReveal>

      <WrappedReveal active={active} index={1}>
        <div
          className="mt-6 grid size-28 place-items-center overflow-hidden rounded-full border-4 shadow-2xl sm:size-32"
          style={{
            backgroundColor: "var(--w-hero-bg)",
            borderColor: "var(--w-hero-accent-a)",
          }}
        >
          <img
            src={data.profile.avatarAsset}
            alt={data.profile.name}
            className="size-full object-cover"
          />
        </div>
      </WrappedReveal>

      <WrappedReveal active={active} index={2}>
        <p
          className="mt-4 text-xl font-extrabold tracking-tight"
          style={{ color: "var(--w-hero-text)" }}
        >
          {data.profile.name}
        </p>

        <div
          className="mt-2 flex flex-wrap items-center justify-center gap-x-4 gap-y-1 text-sm font-medium"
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
      </WrappedReveal>

      {showHint && (
        <div className="mt-8">
          <span
            className="inline-flex h-11 items-center rounded-full border px-4 text-xs font-bold tracking-wide"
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
  );
}
