import { Compass, Gamepad2, Shield, Sparkles } from "lucide-react";
import { type WrappedData } from "@/lib/wrapped-derived";
import {
  WrappedReveal,
  WrappedSpringBar,
  WrappedTypeHeading,
} from "../wrapped-motion";

const ACCENTS = [
  "var(--w-accent-a)",
  "var(--w-accent-b)",
  "var(--w-accent-c)",
  "var(--w-accent-a)",
];

function GenreIcon({ index }: { index: number }) {
  if (index === 0) return <Shield className="size-5" />;
  if (index === 1) return <Gamepad2 className="size-5" />;
  if (index === 2) return <Sparkles className="size-5" />;
  return <Compass className="size-5" />;
}

export function TopGenresSlide({
  data,
  active,
}: {
  data: WrappedData;
  active: boolean;
}) {
  const leadGenre = data.genres[0]?.name ?? "favorites";
  const secondGenre = data.genres[1]?.name ?? "adventures";

  return (
    <div className="w-full max-w-xl text-center">
      <WrappedTypeHeading text="YOUR TOP GENRES" active={active} />

      <div
        className="mx-auto mt-7 space-y-4 rounded-3xl border p-5 text-left sm:p-6"
        style={{
          backgroundColor: "var(--w-panel-high)",
          borderColor: "var(--w-border)",
        }}
      >
        {data.genres.map((genre, idx) => {
          const barColor = ACCENTS[idx % ACCENTS.length]!;
          return (
            <WrappedReveal key={genre.name} active={active} index={idx + 1}>
              <div className="space-y-1.5">
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-2.5 text-sm font-extrabold">
                    <span style={{ color: barColor }}>
                      <GenreIcon index={idx} />
                    </span>
                    <span>{genre.name}</span>
                  </div>
                  <span
                    className="text-sm font-black tabular-nums"
                    style={{ color: barColor }}
                  >
                    {genre.pct}%
                  </span>
                </div>
                <div
                  className="h-3.5 w-full overflow-hidden rounded-md"
                  style={{ backgroundColor: "var(--w-panel)" }}
                >
                  <WrappedSpringBar
                    value={genre.pct}
                    max={100}
                    active={active}
                    color={barColor}
                  />
                </div>
              </div>
            </WrappedReveal>
          );
        })}
      </div>

      <WrappedReveal active={active} index={5}>
        <p className="mt-5 text-sm" style={{ color: "var(--w-text-muted)" }}>
          You kept returning to{" "}
          <strong style={{ color: "var(--w-accent-a)" }}>{leadGenre}</strong>{" "}
          and{" "}
          <strong style={{ color: "var(--w-accent-b)" }}>{secondGenre}</strong>.
        </p>
      </WrappedReveal>
    </div>
  );
}
