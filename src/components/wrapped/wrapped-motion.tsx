import { useEffect, useRef, useState, type ReactNode } from "react";
import { AnimatePresence, motion } from "motion/react";
import { useWrappedReducedMotion } from "./wrapped-hooks";
import { WRAPPED_MOTION } from "./wrapped-tokens";
export { WrappedHeroStack } from "./wrapped-hero-stack";

export function WrappedTypeHeading({
  text,
  seen,
  onHero = false,
  accentColor,
  className = "",
}: {
  text: string;
  seen: boolean;
  onHero?: boolean;
  accentColor?: string;
  className?: string;
}) {
  const reduced = useWrappedReducedMotion();
  const cleanText = text.endsWith("_") ? text.slice(0, -1) : text;
  const [visibleChars, setVisibleChars] = useState(() => cleanText.length);
  const hasTypedRef = useRef(false);
  const [typingActive, setTypingActive] = useState(false);

  useEffect(() => {
    if (reduced) {
      hasTypedRef.current = false;
      setTypingActive(false);
      setVisibleChars(cleanText.length);
      return;
    }
    if (!seen) {
      hasTypedRef.current = false;
      setTypingActive(false);
      setVisibleChars(cleanText.length);
      return;
    }
    if (hasTypedRef.current) return;

    hasTypedRef.current = true;
    setTypingActive(true);
    setVisibleChars(1);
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
  }, [seen, cleanText, reduced]);

  const count = reduced || !typingActive ? cleanText.length : visibleChars;
  const shown = cleanText.slice(0, count);
  const remainder = cleanText.slice(count);
  const cursorCol =
    accentColor ?? (onHero ? "var(--w-hero-accent-a)" : "var(--w-accent-a)");

  return (
    <h2
      className={`text-balance text-center text-2xl font-black uppercase tracking-[0.06em] sm:text-3xl min-[900px]:text-[40px] min-[900px]:leading-[1.12] ${className}`}
      style={{ color: onHero ? "var(--w-hero-text)" : "var(--w-text)" }}
    >
      <span>{shown}</span>
      <span
        aria-hidden
        className={reduced ? "inline-block" : "wrapped-cursor-blink inline-block"}
        style={{ color: cursorCol }}
      >
        _
      </span>
      {remainder && (
        <span aria-hidden className="pointer-events-none opacity-0 select-none">
          {remainder}
        </span>
      )}
    </h2>
  );
}

export function WrappedReveal({
  seen,
  index = 0,
  children,
  className = "",
}: {
  seen: boolean;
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
      initial={false}
      animate={
        seen
          ? { opacity: 1, y: 0 }
          : { opacity: 0.28, y: WRAPPED_MOTION.blockOffsetY }
      }
      transition={{
        duration: WRAPPED_MOTION.blockFadeMs / 1000,
        delay: seen ? (index * WRAPPED_MOTION.blockStaggerMs) / 1000 : 0,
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
  seen,
  color,
  vertical = false,
  className = "",
}: {
  value: number;
  max?: number;
  seen: boolean;
  color: string;
  vertical?: boolean;
  className?: string;
}) {
  const reduced = useWrappedReducedMotion();
  const ratio = max > 0 ? Math.max(0.06, Math.min(1, value / max)) : 0.06;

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
      initial={false}
      animate={
        seen
          ? vertical
            ? { scaleY: ratio }
            : { scaleX: ratio }
          : vertical
            ? { scaleY: 0.14 }
            : { scaleX: 0.14 }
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
  seen,
  size = 96,
  onHero = true,
}: {
  percent: number;
  color: string;
  seen: boolean;
  size?: number;
  onHero?: boolean;
}) {
  const reduced = useWrappedReducedMotion();
  const r = 34;
  const circ = 2 * Math.PI * r;
  const clamped = Math.max(2, Math.min(100, percent));
  const targetOffset = circ * (1 - clamped / 100);
  const startOffset = circ * 0.85;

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
            initial={false}
            animate={{ strokeDashoffset: seen ? targetOffset : startOffset }}
            transition={{
              duration: WRAPPED_MOTION.barGrowMs / 1000,
              ease: [...WRAPPED_MOTION.springBezier],
            }}
          />
        )}
      </svg>
      <span
        className="absolute text-base font-black tabular-nums min-[900px]:text-lg"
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
        initial={{ opacity: 0.92 }}
        animate={{ opacity: 0 }}
        exit={{ opacity: 0 }}
        transition={{ duration: WRAPPED_MOTION.wipeMs / 1000, ease: "easeOut" }}
      >
        {bands.map((band, i) => (
          <motion.div
            key={i}
            className="absolute inset-x-0"
            style={{ top: band.top, height: band.h }}
            initial={{ x: `${band.dir * 38}%`, opacity: 0.88 }}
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
