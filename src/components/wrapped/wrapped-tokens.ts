export const WRAPPED_MOTION = {
  headingCharMs: 28,
  cursorBlinkMs: 1100,
  blockFadeMs: 420,
  blockStaggerMs: 60,
  blockOffsetY: 14,
  countUpMs: 1100,
  barGrowMs: 900,
  springBezier: [0.34, 1.45, 0.64, 1] as const,
  springCss: "cubic-bezier(0.34, 1.45, 0.64, 1)",
  easeOutCubic: [0.215, 0.61, 0.355, 1] as const,
  easeOutCubicCss: "cubic-bezier(0.215, 0.61, 0.355, 1)",
  wipeMs: 280,
  wipeRgbSplitPx: 3,
  introFloatMs: 6000,
  introTiltDeg: 6,
  carouselCenterScale: 1,
  carouselNeighborScale: 0.94,
  carouselNeighborOpacity: 0.85,
  carouselParallaxPx: 8,
} as const;

export const TROPHY_TIER_COLORS = {
  platinum: "#79c8ff",
  gold: "#f5c542",
  silver: "#cdd7e3",
  bronze: "#d48a5b",
} as const;
