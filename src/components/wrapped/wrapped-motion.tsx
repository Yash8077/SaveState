import { useEffect, useRef, useState, type ReactNode, type RefObject } from "react";
import { motion } from "motion/react";
import { useWrappedReducedMotion } from "./wrapped-hooks";
import { WRAPPED_MOTION } from "./wrapped-tokens";

export function WrappedTypeHeading({
  text,
  seen,
  onHero = false,
  accentColor,
  size = "default",
  className = "",
}: {
  text: string;
  seen: boolean;
  onHero?: boolean;
  accentColor?: string;
  size?: "default" | "large";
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
  const cursorCol =
    accentColor ?? (onHero ? "var(--w-hero-accent-a)" : "var(--w-accent-a)");

  return (
    <h2
      aria-label={`${cleanText}_`}
      data-wrapped-heading="true"
      className={`relative text-balance text-center font-black uppercase tracking-[0.06em] ${
        size === "large"
          ? "text-3xl sm:text-4xl min-[900px]:text-[56px] min-[900px]:leading-[1.06]"
          : "text-2xl sm:text-3xl min-[900px]:text-[44px] min-[900px]:leading-[1.12]"
      } ${className}`}
      style={{ color: onHero ? "var(--w-hero-text)" : "var(--w-text)" }}
    >
      {/* Reserve final multi-line heading height/width from frame 0 */}
      <span aria-hidden className="pointer-events-none block select-none opacity-0">
        {cleanText}_
      </span>
      <span aria-hidden className="absolute inset-0 block">
        <span>{shown}</span>
        <span
          className={reduced ? "inline-block" : "wrapped-cursor-blink inline-block"}
          style={{ color: cursorCol }}
        >
          _
        </span>
      </span>
    </h2>
  );
}

export function WrappedReveal({
  seen,
  index = 0,
  fadeOnly = false,
  children,
  className = "",
}: {
  seen: boolean;
  index?: number;
  fadeOnly?: boolean;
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
        fadeOnly
          ? { opacity: seen ? 1 : 0.25 }
          : seen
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
  const compact = size <= 64;
  const strokeWidth = compact ? 10 : 12;

  return (
    <div
      className="relative inline-flex shrink-0 items-center justify-center"
      style={{ width: size, height: size }}
    >
      <svg viewBox="0 0 88 88" className="size-full -rotate-90">
        <circle
          cx="44"
          cy="44"
          r={r}
          fill="none"
          stroke={onHero ? "rgba(255,255,255,0.22)" : "var(--w-border)"}
          strokeWidth={strokeWidth}
        />
        {reduced ? (
          <circle
            cx="44"
            cy="44"
            r={r}
            fill="none"
            stroke={color}
            strokeWidth={strokeWidth}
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
            strokeWidth={strokeWidth}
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
        className={`absolute font-black tabular-nums ${
          compact ? "text-[11px]" : "text-base min-[900px]:text-lg"
        }`}
        style={{ color: onHero ? "var(--w-hero-text)" : "var(--w-text)" }}
      >
        {percent}%
      </span>
    </div>
  );
}

export type WrappedWipeController = {
  setProgress: (frac: number) => void;
  settle: () => void;
};

const GLITCH_BANDS = {
  0: [
    { top: "10%", h: "15%", dir: 1 },
    { top: "48%", h: "12%", dir: -1 },
    { top: "68%", h: "14%", dir: 1 },
  ],
  1: [
    { top: "14%", h: "12%", dir: -1 },
    { top: "42%", h: "18%", dir: 1 },
    { top: "74%", h: "10%", dir: -1 },
  ],
  2: [
    { top: "22%", h: "16%", dir: 1 },
    { top: "54%", h: "14%", dir: -1 },
    { top: "82%", h: "8%", dir: 1 },
  ],
} as const;

/**
 * Scroll-linked RGB scanline wipe: opacity and band sweep are driven directly by
 * container scroll progress (`sin(frac * PI)`) and snap to exact 0 on settle/scrollend.
 */
export function WrappedScanlineWipe({
  controllerRef,
  glitchPattern,
  onHero,
}: {
  controllerRef: RefObject<WrappedWipeController | null>;
  glitchPattern: 0 | 1 | 2;
  onHero: boolean;
}) {
  const reduced = useWrappedReducedMotion();
  const overlayRef = useRef<HTMLDivElement>(null);
  const bandRefs = useRef<Array<HTMLDivElement | null>>([]);
  const bands = GLITCH_BANDS[glitchPattern];

  useEffect(() => {
    if (reduced) {
      controllerRef.current = {
        setProgress: () => {},
        settle: () => {
          if (overlayRef.current) overlayRef.current.style.opacity = "0";
        },
      };
      return () => {
        controllerRef.current = null;
      };
    }

    controllerRef.current = {
      setProgress: (frac: number) => {
        const overlay = overlayRef.current;
        if (!overlay) return;
        if (frac <= 0.018 || frac >= 0.982) {
          overlay.style.opacity = "0";
          return;
        }
        const intensity = Math.sin(frac * Math.PI);
        overlay.style.opacity = (intensity * 0.86).toFixed(3);
        for (let i = 0; i < bands.length; i++) {
          const el = bandRefs.current[i];
          if (!el) continue;
          const shift = (frac - 0.5) * 116 * bands[i]!.dir;
          el.style.transform = `translate3d(${shift.toFixed(1)}%, 0, 0)`;
        }
      },
      settle: () => {
        const overlay = overlayRef.current;
        if (overlay) overlay.style.opacity = "0";
      },
    };
    return () => {
      controllerRef.current = null;
    };
  }, [bands, controllerRef, reduced]);

  if (reduced) return null;

  const a = onHero ? "var(--w-hero-accent-a)" : "var(--w-accent-a)";
  const b = onHero ? "var(--w-hero-accent-b)" : "var(--w-accent-b)";
  const c = onHero ? "var(--w-hero-accent-c)" : "var(--w-accent-c)";
  const split = WRAPPED_MOTION.wipeRgbSplitPx;

  return (
    <div
      ref={overlayRef}
      data-wrapped-wipe-overlay="true"
      aria-hidden
      className="pointer-events-none fixed inset-0 z-50 overflow-hidden"
      style={{ opacity: 0 }}
    >
      {bands.map((band, i) => (
        <div
          key={i}
          ref={(el) => {
            bandRefs.current[i] = el;
          }}
          className="absolute inset-x-0"
          style={{ top: band.top, height: band.h, opacity: 0.82 }}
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
        </div>
      ))}
    </div>
  );
}
