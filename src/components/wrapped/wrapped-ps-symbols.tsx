import type { CSSProperties } from "react";

type PsShape = "circle" | "cross" | "square" | "triangle";

type PsSymbolSpec = readonly [
  shape: PsShape,
  x: number,
  y: number,
  sizeVmin: number,
  dxVw: number,
  dyVh: number,
  r0: number,
  r1: number,
  s0: number,
  s1: number,
  peak: number,
  blurVmin: number,
  durS: number,
  delayS: number,
];

// Exact 56-symbol field (14 each of circle, cross, square, triangle) with
// balanced 360-degree drift, mixed depth trajectories, alternating CW/CCW spin,
// and staggered negative delays so density is steady from frame 0.
const PS_SYMBOLS: readonly PsSymbolSpec[] = [
  ["circle", 30.4, 64.0, 2.25, -15.3, -10.5, 19, 123, 0.98, 1.02, 0.36, 0.14, 20.6, -0.2],
  ["cross", 40.0, 20.8, 3.1, 20.7, 7.1, 17, 106, 0.79, 1.08, 0.75, 0.05, 21.7, -0.3],
  ["cross", 72.5, 38.7, 3.01, -2.6, 10.9, 13, -97, 1.09, 0.78, 0.64, 0.06, 14.3, -0.4],
  ["square", 67.0, 54.6, 4.46, 13.8, 2.9, -1, 69, 0.92, 0.94, 0.82, 0.14, 16.6, -1.3],
  ["circle", 31.1, 6.7, 2.64, 15.0, -0.2, 41, -67, 1.05, 1.06, 0.45, 0.14, 21.7, -1.8],
  ["square", 47.5, 88.7, 3.01, -17.9, -5.5, -9, -98, 0.97, 0.97, 0.7, 0.04, 22.6, -1.8],
  ["circle", 7.1, 25.9, 3.07, -9.8, 10.4, 31, -46, 0.89, 1.14, 0.67, 0.05, 25.3, -2.1],
  ["square", 43.2, 5.1, 4.23, 7.0, 14.4, 12, 73, 0.99, 0.95, 0.82, 0.11, 16.0, -2.2],
  ["triangle", 57.2, 10.6, 2.28, -6.9, 17.4, -40, 29, 0.88, 1.16, 0.45, 0.12, 17.7, -2.1],
  ["cross", 19.8, 93.7, 2.98, -14.0, -11.6, 15, -44, 0.84, 1.14, 0.62, 0.05, 24.6, -3.4],
  ["square", 87.7, 36.9, 2.82, 7.8, 11.1, 4, -52, 1.0, 1.01, 0.64, 0.05, 18.8, -3.6],
  ["cross", 17.7, 10.0, 3.9, 8.5, -12.4, -30, 78, 0.86, 1.07, 0.69, 0.1, 15.2, -2.6],
  ["cross", 89.7, 49.7, 2.25, -12.5, 2.9, 29, 130, 0.91, 0.88, 0.47, 0.13, 16.7, -3.5],
  ["circle", 83.2, 67.6, 2.96, -12.9, 0.9, 33, 83, 0.88, 1.13, 0.72, 0.06, 14.8, -3.3],
  ["square", 68.1, 25.2, 2.88, 15.2, -12.7, -38, 35, 0.99, 0.98, 0.79, 0.04, 23.2, -6.2],
  ["cross", 40.6, 50.4, 3.9, 13.4, -4.0, -22, 74, 1.14, 0.8, 0.69, 0.12, 15.3, -4.1],
  ["triangle", 60.4, 33.3, 2.46, 13.4, 12.5, -25, 85, 0.77, 1.2, 0.45, 0.13, 14.1, -4.3],
  ["cross", 41.3, 78.8, 3.28, 13.1, 5.4, -39, 69, 0.87, 1.21, 0.67, 0.05, 15.1, -4.3],
  ["cross", 21.7, 65.6, 3.47, -8.9, -11.7, 29, 96, 1.17, 0.81, 0.68, 0.06, 25.2, -8.0],
  ["triangle", 57.7, 65.9, 4.21, 14.3, -15.1, -6, -77, 0.99, 0.97, 0.78, 0.15, 23.5, -7.5],
  ["square", 18.3, 25.4, 2.52, -9.1, 15.6, -13, 96, 1.18, 0.88, 0.37, 0.15, 19.3, -6.8],
  ["triangle", 8.8, 67.1, 3.04, 19.5, 1.2, 0, 60, 0.77, 1.11, 0.76, 0.04, 22.2, -8.4],
  ["square", 94.8, 6.4, 3.17, 17.3, -9.1, 37, -42, 0.86, 1.11, 0.72, 0.05, 17.1, -7.1],
  ["square", 93.3, 66.5, 4.5, -14.5, -0.8, -34, 69, 1.17, 0.91, 0.66, 0.11, 25.1, -10.6],
  ["circle", 56.6, 74.2, 2.42, -13.2, 9.2, -21, -102, 0.82, 1.12, 0.43, 0.15, 16.1, -7.1],
  ["circle", 34.7, 38.6, 3.08, -9.6, -16.8, -22, -79, 0.99, 0.99, 0.77, 0.04, 21.0, -9.3],
  ["square", 16.0, 77.7, 3.21, -1.3, -13.6, -3, -85, 1.06, 0.79, 0.77, 0.04, 24.6, -10.9],
  ["circle", 10.4, 49.8, 4.37, 14.1, 2.2, -30, 21, 1.0, 0.99, 0.73, 0.12, 22.5, -11.2],
  ["triangle", 80.6, 49.8, 2.54, 1.8, -18.0, -19, -72, 1.11, 0.83, 0.44, 0.11, 18.7, -9.0],
  ["circle", 77.0, 5.0, 3.48, -23.1, -5.0, 32, 91, 0.97, 1.02, 0.74, 0.05, 17.1, -8.6],
  ["triangle", 80.3, 23.4, 3.35, -18.9, 7.6, -6, -91, 0.79, 1.14, 0.63, 0.04, 16.5, -9.1],
  ["square", 70.6, 75.2, 4.18, -14.2, -6.3, 36, 145, 1.2, 0.9, 0.7, 0.11, 26.6, -14.6],
  ["square", 89.5, 88.9, 2.65, 17.7, 9.3, -2, -90, 1.06, 0.87, 0.43, 0.12, 19.0, -11.3],
  ["cross", 18.7, 41.3, 2.93, 2.2, 10.4, 25, 88, 0.88, 1.16, 0.67, 0.05, 21.2, -12.6],
  ["square", 43.7, 61.4, 3.36, -7.3, 10.5, -15, -84, 1.07, 0.86, 0.73, 0.04, 25.1, -14.9],
  ["circle", 55.1, 20.1, 4.13, 2.1, -11.8, 3, -94, 0.83, 1.17, 0.83, 0.1, 25.0, -16.0],
  ["cross", 92.3, 22.5, 2.33, 10.9, 12.2, -31, -100, 1.07, 0.82, 0.41, 0.14, 15.0, -9.4],
  ["triangle", 78.9, 80.3, 3.27, 17.2, -11.8, 34, 85, 1.1, 0.79, 0.7, 0.03, 14.3, -9.2],
  ["triangle", 31.7, 75.7, 3.36, 6.6, 16.9, 6, 112, 1.15, 0.78, 0.6, 0.05, 16.9, -11.7],
  ["circle", 59.3, 54.1, 4.36, 13.7, 9.0, -36, 45, 1.14, 0.82, 0.82, 0.11, 16.6, -11.5],
  ["triangle", 29.8, 50.5, 2.61, 19.2, -3.7, 40, -44, 1.09, 0.76, 0.45, 0.12, 24.9, -17.8],
  ["triangle", 5.9, 6.0, 3.26, 14.2, -1.8, 3, 104, 1.07, 0.88, 0.63, 0.05, 15.6, -11.7],
  ["circle", 79.1, 94.6, 3.15, -23.6, -3.2, -34, -138, 0.77, 1.11, 0.8, 0.06, 14.4, -10.6],
  ["triangle", 59.5, 87.9, 4.47, -4.8, -18.2, -7, 69, 1.17, 0.88, 0.72, 0.14, 25.6, -19.5],
  ["cross", 70.9, 63.3, 2.29, -10.3, -10.6, -28, 68, 1.14, 0.83, 0.36, 0.12, 21.2, -16.4],
  ["circle", 76.7, 32.0, 3.48, -3.3, -9.6, -37, -137, 1.16, 0.84, 0.64, 0.05, 19.6, -16.0],
  ["cross", 66.9, 86.2, 3.21, 0.8, 17.6, 42, 136, 1.09, 0.91, 0.62, 0.05, 13.6, -11.1],
  ["circle", 4.7, 78.8, 4.13, 14.6, -6.0, 14, -36, 0.96, 0.95, 0.72, 0.14, 16.2, -13.6],
  ["circle", 30.1, 92.5, 2.69, 6.1, -16.2, 31, 98, 0.98, 1.0, 0.43, 0.13, 26.1, -22.1],
  ["square", 44.9, 31.6, 2.81, -20.2, 6.3, -43, 31, 1.14, 0.89, 0.64, 0.04, 21.9, -19.5],
  ["triangle", 29.8, 23.4, 3.11, -1.6, 14.2, 19, 96, 0.95, 0.99, 0.66, 0.04, 15.3, -13.6],
  ["triangle", 9.7, 91.2, 4.08, -18.7, 2.3, -42, 33, 0.83, 1.06, 0.68, 0.15, 24.8, -22.0],
  ["triangle", 11.3, 32.5, 2.58, 6.3, -11.5, 5, -51, 0.96, 0.95, 0.44, 0.12, 15.6, -14.3],
  ["cross", 63.9, 3.8, 3.03, -19.7, 10.6, 24, 94, 1.05, 1.0, 0.73, 0.03, 13.8, -13.0],
  ["cross", 94.7, 75.5, 3.29, -17.7, -10.2, -39, -137, 0.9, 1.14, 0.69, 0.06, 22.9, -22.5],
  ["square", 19.3, 49.0, 3.98, -14.4, 11.9, -27, 57, 1.08, 0.92, 0.8, 0.12, 13.4, 0.0],
];

// Curated 19-symbol bokeh subset for content/chart slides (larger, softer, calmer).
const BOKEH_SYMBOLS: readonly PsSymbolSpec[] = PS_SYMBOLS.filter(
  (_, idx) => idx % 3 === 0,
);

const CLASSIC_COLORS: Record<PsShape, { c: string; glow: string; t?: string }> = {
  triangle: { c: "#a8ceff", glow: "rgba(130, 190, 255, 0.42)" },
  circle: { c: "#209aff", glow: "rgba(30, 155, 255, 0.74)", t: "0.145" },
  square: { c: "#4aa6ff", glow: "rgba(65, 165, 255, 0.44)", t: "0.125" },
  cross: { c: "#1c92ff", glow: "rgba(26, 145, 255, 0.70)", t: "22%" },
};

const DYNAMIC_COLORS: Record<PsShape, { c: string; glow: string; t?: string }> = {
  triangle: {
    c: "color-mix(in srgb, var(--w-hero-accent-a) 72%, white)",
    glow: "color-mix(in srgb, var(--w-hero-accent-a) 45%, transparent)",
  },
  circle: {
    c: "var(--w-hero-accent-a)",
    glow: "color-mix(in srgb, var(--w-hero-accent-a) 68%, transparent)",
    t: "0.145",
  },
  square: {
    c: "var(--w-hero-accent-c)",
    glow: "color-mix(in srgb, var(--w-hero-accent-c) 45%, transparent)",
    t: "0.125",
  },
  cross: {
    c: "var(--w-hero-accent-b)",
    glow: "color-mix(in srgb, var(--w-hero-accent-b) 62%, transparent)",
    t: "22%",
  },
};

export function WrappedPsSymbols({
  classic = false,
  variant = "full",
  opacity = 1,
  accentTint,
}: {
  classic?: boolean;
  variant?: "full" | "bokeh";
  opacity?: number;
  accentTint?: string;
}) {
  const isBokeh = variant === "bokeh";
  const basePalette = classic ? CLASSIC_COLORS : DYNAMIC_COLORS;
  const list = isBokeh ? BOKEH_SYMBOLS : PS_SYMBOLS;

  return (
    <div
      aria-hidden
      className="wrapped-ps-symbols pointer-events-none absolute inset-0 overflow-hidden"
      style={{ opacity }}
    >
      {list.map(([shape, x, y, s, dx, dy, r0, r1, s0, s1, peak, blur, dur, delay], idx) => {
        const theme = basePalette[shape];
        const useAccent = isBokeh && accentTint && idx % 3 === 1;
        const sizeVal = isBokeh ? s * 1.75 : s;
        const blurVal = isBokeh ? Math.max(0.32, blur * 2.6) : blur;
        const peakVal = isBokeh ? Math.min(0.42, peak * 0.56) : peak;
        const durVal = isBokeh ? dur * 1.25 : dur;

        const style: CSSProperties = {
          ["--x" as string]: `${x}%`,
          ["--y" as string]: `${y}%`,
          ["--s" as string]: `${sizeVal.toFixed(2)}vmin`,
          ["--dx" as string]: `${dx}vw`,
          ["--dy" as string]: `${dy}vh`,
          ["--r0" as string]: `${r0}deg`,
          ["--r1" as string]: `${r1}deg`,
          ["--s0" as string]: s0,
          ["--s1" as string]: s1,
          ["--peak" as string]: Number(peakVal.toFixed(2)),
          ["--blur" as string]: `${blurVal.toFixed(2)}vmin`,
          ["--dur" as string]: `${durVal.toFixed(1)}s`,
          ["--delay" as string]: `${delay}s`,
          ["--c" as string]: useAccent ? accentTint : theme.c,
          ["--glow" as string]: useAccent
            ? `color-mix(in srgb, ${accentTint} 55%, transparent)`
            : theme.glow,
          ...(theme.t ? { ["--t" as string]: theme.t } : {}),
        };
        return <span key={idx} className={`wrapped-ps-sym ${shape}`} style={style} />;
      })}
    </div>
  );
}
