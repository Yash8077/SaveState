import { useEffect, useRef, useState } from "react";
import { useReducedMotion } from "motion/react";
import { type WrappedSlideId } from "@/lib/wrapped-derived";
import { WRAPPED_MOTION } from "./wrapped-tokens";

export type WrappedStageTheme =
  | "cobalt"
  | "glitch"
  | "dots"
  | "shards"
  | "waves"
  | "outro";

export const WRAPPED_SLIDE_META: Record<
  WrappedSlideId,
  { label: string; theme: WrappedStageTheme }
> = {
  cover: { label: "Cover", theme: "cobalt" },
  "looking-back": { label: "Looking Back", theme: "glitch" },
  "most-played": { label: "Most Played", theme: "dots" },
  "top-details": { label: "Top Details", theme: "dots" },
  "hall-of-fame": { label: "Through the Years", theme: "dots" },
  "top-genres": { label: "Top Genres", theme: "dots" },
  "year-happened": { label: "Hours Played", theme: "glitch" },
  "how-it-played-out": { label: "Year Grid", theme: "shards" },
  "monthly-breakdown": { label: "Monthly", theme: "shards" },
  "your-rhythm": { label: "Your Rhythm", theme: "dots" },
  "trophies-happened": { label: "Trophies Happened", theme: "glitch" },
  "you-earned-them": { label: "Trophy Tiers", theme: "waves" },
  "remember-moments": { label: "Highlights", theme: "waves" },
  "thank-you": { label: "Thank You", theme: "outro" },
};

export function isHeroStageTheme(theme: WrappedStageTheme): boolean {
  return theme === "cobalt" || theme === "glitch" || theme === "outro";
}

export function useWrappedReducedMotion(): boolean {
  return useReducedMotion() === true;
}

export function useCountUp(
  target: number,
  seen: boolean,
  resetKey?: string | number,
): number {
  const reduced = useWrappedReducedMotion();
  const completedRef = useRef(false);
  const keyRef = useRef(resetKey);
  const [value, setValue] = useState(() => (reduced ? target : target));

  if (keyRef.current !== resetKey) {
    keyRef.current = resetKey;
    completedRef.current = false;
  }

  useEffect(() => {
    if (reduced) {
      setValue(target);
      completedRef.current = true;
      return;
    }
    if (!seen) {
      return;
    }
    if (completedRef.current) {
      setValue(target);
      return;
    }

    completedRef.current = true;
    setValue(0);
    let raf = 0;
    const start = performance.now();
    const tick = (now: number) => {
      const elapsed = now - start;
      const t = Math.min(1, elapsed / WRAPPED_MOTION.countUpMs);
      const eased = 1 - Math.pow(1 - t, 3);
      setValue(Math.round(target * eased));
      if (t < 1) {
        raf = requestAnimationFrame(tick);
      }
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [seen, reduced, target, resetKey]);

  return reduced ? target : value;
}
