import { useEffect, useState, type ReactNode } from "react";
import { AnimatePresence, motion } from "motion/react";
import { TrophyTierIcon } from "@/components/trophy-tier";
import { type WrappedTopGame } from "@/lib/wrapped-derived";
import { useWrappedReducedMotion } from "./wrapped-hooks";
import { WrappedPoster } from "./wrapped-poster";
import { WRAPPED_MOTION } from "./wrapped-tokens";

export function WrappedTypeHeading({
  text,
  active,
  onHero = false,
  className = "",
}: {
  text: string;
  active: boolean;
  onHero?: boolean;
  className?: string;
}) {
  const reduced = useWrappedReducedMotion();
  const cleanText = text.endsWith("_") ? text.slice(0, -1) : text;
  const [visibleChars, setVisibleChars] = useState(() =>
    reduced ? cleanText.length : 0,
  );

  useEffect(() => {
    if (reduced) {
      setVisibleChars(cleanText.length);
      return;
    }
    if (!active) return;

    setVisibleChars(0);
    const id = window.setInterval(() => {
      setVisibleChars((prev) => {
        if (prev >= cleanText.length) {
          window.clearInterval(id);
          return prev;
        }
        return prev + 1;
      });
    }, WRAPPED_MOTION.headingCharMs);
    return () => window.clearInterval(id);
  }, [active, cleanText, reduced]);

  const shown = reduced ? cleanText : cleanText.slice(0, visibleChars);

  return (
    <h2
      className={`text-center text-2xl font-black uppercase tracking-[0.06em] sm:text-3xl ${className}`}
      style={{ color: onHero ? "var(--w-hero-text)" : "var(--w-text)" }}
    >
      <span>{shown}</span>
      <span
        aria-hidden
        className={reduced ? "inline-block" : "wrapped-cursor-blink inline-block"}
        style={{
          color: onHero ? "var(--w-hero-accent-a)" : "var(--w-accent-a)",
        }}
      >
        _
      </span>
    </h2>
  );
}

export function WrappedReveal({
  active,
  index = 0,
  children,
  className = "",
}: {
  active: boolean;
  index?: number;
  children: ReactNode;
  className?: string;
}) {
  const reduced = useWrappedReducedMotion();
  if (reduced) {
    return <div className={className}>{children}</div>;
  }

  return (
    <motion.div
      className={className}
      initial={{ opacity: 0, y: WRAPPED_MOTION.blockOffsetY }}
      animate={
        active
          ? { opacity: 1, y: 0 }
          : { opacity: 0, y: WRAPPED_MOTION.blockOffsetY }
      }
      transition={{
        duration: WRAPPED_MOTION.blockFadeMs / 1000,
        delay: (index * WRAPPED_MOTION.blockStaggerMs) / 1000,
        ease: [...WRAPPED_MOTION.easeOutCubic],
      }}
    >
      {children}
    </motion.div>
  );
}

export function WrappedSpringBar({
  value,
  max = 100,
  active,
  color,
  vertical = false,
  className = "",
}: {
  value: number;
  max?: number;
  active: boolean;
  color: string;
  vertical?: boolean;
  className?: string;
}) {
  const reduced = useWrappedReducedMotion();
  const ratio = max > 0 ? Math.max(0, Math.min(1, value / max)) : 0;

  if (reduced) {
    return (
      <div
        className={`rounded-[3px] ${className}`}
        style={{
          backgroundColor: color,
          width: vertical ? "100%" : `${ratio * 100}%`,
          height: vertical ? `${ratio * 100}%` : "100%",
        }}
      />
    );
  }

  return (
    <motion.div
      className={`rounded-[3px] ${className}`}
      style={{
        backgroundColor: color,
        width: "100%",
        height: "100%",
        transformOrigin: vertical ? "bottom center" : "left center",
      }}
      initial={vertical ? { scaleY: 0 } : { scaleX: 0 }}
      animate={
        active
          ? vertical
            ? { scaleY: ratio }
            : { scaleX: ratio }
          : vertical
            ? { scaleY: 0 }
            : { scaleX: 0 }
      }
      transition={{
        duration: WRAPPED_MOTION.barGrowMs / 1000,
        ease: [...WRAPPED_MOTION.springBezier],
      }}
    />
  );
}

export function WrappedPieChart({
  percent,
  color,
  active,
  size = 90,
  onHero = true,
}: {
  percent: number;
  color: string;
  active: boolean;
  size?: number;
  onHero?: boolean;
}) {
  const reduced = useWrappedReducedMotion();
  const r = 34;
  const circ = 2 * Math.PI * r;
  const clamped = Math.max(2, Math.min(100, percent));
  const targetOffset = circ * (1 - clamped / 100);

  return (
    <div
      className="relative inline-flex items-center justify-center"
      style={{ width: size, height: size }}
    >
      <svg viewBox="0 0 88 88" className="size-full -rotate-90">
        <circle
          cx="44"
          cy="44"
          r={r}
          fill="none"
          stroke={onHero ? "var(--w-hero-border)" : "var(--w-border)"}
          strokeWidth="12"
        />
        {reduced ? (
          <circle
            cx="44"
            cy="44"
            r={r}
            fill="none"
            stroke={color}
            strokeWidth="12"
            strokeDasharray={circ}
            strokeDashoffset={targetOffset}
            strokeLinecap="round"
          />
        ) : (
          <motion.circle
            cx="44"
            cy="44"
            r={r}
            fill="none"
            stroke={color}
            strokeWidth="12"
            strokeDasharray={circ}
            strokeLinecap="round"
            initial={{ strokeDashoffset: circ }}
            animate={{ strokeDashoffset: active ? targetOffset : circ }}
            transition={{
              duration: WRAPPED_MOTION.barGrowMs / 1000,
              ease: [...WRAPPED_MOTION.springBezier],
            }}
          />
        )}
      </svg>
      <span
        className="absolute text-base font-black tabular-nums"
        style={{ color: onHero ? "var(--w-hero-text)" : "var(--w-text)" }}
      >
        {percent}%
      </span>
    </div>
  );
}

export function WrappedScanlineWipe({
  wipeId,
  glitchPattern,
  onHero,
}: {
  wipeId: number;
  glitchPattern: 0 | 1 | 2;
  onHero: boolean;
}) {
  const reduced = useWrappedReducedMotion();
  if (reduced || wipeId === 0) return null;

  const bands =
    glitchPattern === 1
      ? [
          { top: "14%", h: "12%", dir: -1 },
          { top: "42%", h: "18%", dir: 1 },
          { top: "74%", h: "10%", dir: -1 },
        ]
      : glitchPattern === 2
        ? [
            { top: "22%", h: "16%", dir: 1 },
            { top: "54%", h: "14%", dir: -1 },
            { top: "82%", h: "8%", dir: 1 },
          ]
        : [
            { top: "10%", h: "15%", dir: 1 },
            { top: "48%", h: "12%", dir: -1 },
            { top: "68%", h: "14%", dir: 1 },
          ];

  const a = onHero ? "var(--w-hero-accent-a)" : "var(--w-accent-a)";
  const b = onHero ? "var(--w-hero-accent-b)" : "var(--w-accent-b)";
  const c = onHero ? "var(--w-hero-accent-c)" : "var(--w-accent-c)";
  const split = WRAPPED_MOTION.wipeRgbSplitPx;

  return (
    <AnimatePresence>
      <motion.div
        key={wipeId}
        aria-hidden
        className="pointer-events-none fixed inset-0 z-50 overflow-hidden"
        initial={{ opacity: 0.95 }}
        animate={{ opacity: 0 }}
        exit={{ opacity: 0 }}
        transition={{ duration: WRAPPED_MOTION.wipeMs / 1000, ease: "easeOut" }}
      >
        {bands.map((band, i) => (
          <motion.div
            key={i}
            className="absolute inset-x-0"
            style={{ top: band.top, height: band.h }}
            initial={{ x: `${band.dir * 38}%`, opacity: 0.9 }}
            animate={{ x: `${band.dir * -108}%`, opacity: 0 }}
            transition={{
              duration: WRAPPED_MOTION.wipeMs / 1000,
              ease: [...WRAPPED_MOTION.easeOutCubic],
            }}
          >
            <div
              className="absolute inset-0 opacity-75"
              style={{
                backgroundColor: a,
                transform: `translateX(${-split}px)`,
              }}
            />
            <div
              className="absolute inset-0 opacity-80"
              style={{ backgroundColor: b }}
            />
            <div
              className="absolute inset-0 opacity-75"
              style={{
                backgroundColor: c,
                transform: `translateX(${split}px)`,
              }}
            />
          </motion.div>
        ))}
      </motion.div>
    </AnimatePresence>
  );
}

export function WrappedHeroStack({
  games,
  trophiesAvailable,
  active,
}: {
  games: readonly WrappedTopGame[];
  trophiesAvailable: boolean;
  active: boolean;
}) {
  const reduced = useWrappedReducedMotion();
  const lead = games[0];
  const second = games[1] ?? lead;
  const third = games[2] ?? second;
  if (!lead) return null;

  return (
    <div
      className={`relative mx-auto my-2 flex h-44 w-64 items-center justify-center sm:h-48 sm:w-72 ${
        !reduced && active ? "wrapped-float-idle" : ""
      }`}
    >
      {third && (
        <motion.div
          className="absolute left-3 top-5 h-32 w-24 overflow-hidden rounded-xl border shadow-xl"
          style={{ borderColor: "var(--w-hero-border)" }}
          initial={reduced ? false : { opacity: 0, rotate: -14, x: -12 }}
          animate={{ opacity: 0.85, rotate: -9, x: 0 }}
          transition={{ duration: 0.55, ease: [...WRAPPED_MOTION.easeOutCubic] }}
        >
          <WrappedPoster title={third.title} coverUrl={third.coverUrl} className="size-full" />
        </motion.div>
      )}

      {second && (
        <motion.div
          className="absolute right-3 top-5 h-32 w-24 overflow-hidden rounded-xl border shadow-xl"
          style={{ borderColor: "var(--w-hero-border)" }}
          initial={reduced ? false : { opacity: 0, rotate: 14, x: 12 }}
          animate={{ opacity: 0.85, rotate: 8, x: 0 }}
          transition={{ duration: 0.55, ease: [...WRAPPED_MOTION.easeOutCubic] }}
        >
          <WrappedPoster title={second.title} coverUrl={second.coverUrl} className="size-full" />
        </motion.div>
      )}

      <motion.div
        className="relative z-10 h-38 w-28 overflow-hidden rounded-2xl border-2 shadow-2xl"
        style={{ borderColor: "var(--w-hero-accent-a)" }}
        initial={reduced ? false : { opacity: 0, scale: 0.88 }}
        animate={{ opacity: 1, scale: 1 }}
        transition={{ duration: 0.5, ease: [...WRAPPED_MOTION.easeOutCubic] }}
      >
        <WrappedPoster title={lead.title} coverUrl={lead.coverUrl} className="size-full" />
      </motion.div>

      {trophiesAvailable && (
        <>
          <div
            className="absolute -bottom-1 left-9 z-20 rounded-full border p-1.5 backdrop-blur-md"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-border)",
            }}
          >
            <TrophyTierIcon type="platinum" size={24} graded={false} />
          </div>
          <div
            className="absolute -bottom-1 right-9 z-20 rounded-full border p-1.5 backdrop-blur-md"
            style={{
              backgroundColor: "var(--w-hero-bg)",
              borderColor: "var(--w-hero-border)",
            }}
          >
            <TrophyTierIcon type="gold" size={22} graded={false} />
          </div>
        </>
      )}
    </div>
  );
}
