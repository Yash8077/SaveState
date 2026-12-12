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
  if (index === 0) return <Shield className="size-5 min-[900px]:size-6" />;
  if (index === 1) return <Gamepad2 className="size-5 min-[900px]:size-6" />;
  if (index === 2) return <Sparkles className="size-5 min-[900px]:size-6" />;
  return <Compass className="size-5 min-[900px]:size-6" />;
}

export function TopGenresSlide({
  data,
  seen,
  accent = "var(--w-accent-b)",
}: {
  data: WrappedData;
  seen: boolean;
  accent?: string;
}) {
  const lead = data.genres[0];
  const second = data.genres[1];

  return (
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-8 text-center min-[900px]:grid-cols-12 min-[900px]:gap-10 min-[900px]:text-left">
      <div className="flex flex-col items-center min-[900px]:col-span-5 min-[900px]:items-start">
        <WrappedTypeHeading
          text="YOUR TOP GENRES"
          seen={seen}
          accentColor={accent}
          className="min-[900px]:text-left"
        />

        {lead && (
          <WrappedReveal seen={seen} index={1} className="mt-5 w-full">
            <div
              className="rounded-3xl border-2 p-5 text-left min-[900px]:p-6"
              style={{
                backgroundColor: "var(--w-panel-high)",
                borderColor: accent,
              }}
            >
              <p
                className="text-xs font-extrabold uppercase tracking-[0.18em]"
                style={{ color: "var(--w-text-muted)" }}
              >
                Signature genre
              </p>
              <p
                className="mt-2 text-3xl font-black tracking-tight min-[900px]:text-4xl"
                style={{ color: accent }}
              >
                {lead.name}
              </p>
              <p
                className="mt-2 text-sm min-[900px]:text-base"
                style={{ color: "var(--w-text-muted)" }}
              >
                {lead.pct}% of your {data.year} sessions
                {second ? `, followed by ${second.name} (${second.pct}%)` : ""}.
              </p>
            </div>
          </WrappedReveal>
        )}
      </div>

      <div
        className="mx-auto w-full space-y-4 rounded-3xl border p-5 text-left min-[900px]:col-span-7 min-[900px]:space-y-5 min-[900px]:p-7"
        style={{
          backgroundColor: "var(--w-panel-high)",
          borderColor: "var(--w-border)",
        }}
      >
        {data.genres.map((genre, idx) => {
          const barColor = ACCENTS[idx % ACCENTS.length]!;
          return (
            <WrappedReveal key={genre.name} seen={seen} index={idx + 1}>
              <div className="space-y-2">
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-2.5 text-sm font-extrabold min-[900px]:text-lg">
                    <span style={{ color: barColor }}>
                      <GenreIcon index={idx} />
                    </span>
                    <span>{genre.name}</span>
                  </div>
                  <span
                    className="text-sm font-black tabular-nums min-[900px]:text-lg"
                    style={{ color: barColor }}
                  >
                    {genre.pct}%
                  </span>
                </div>
                <div
                  className="h-4 w-full overflow-hidden rounded-md min-[900px]:h-5"
                  style={{ backgroundColor: "var(--w-panel)" }}
                >
                  <WrappedSpringBar
                    value={genre.pct}
                    max={100}
                    seen={seen}
                    color={barColor}
                  />
                </div>
              </div>
            </WrappedReveal>
          );
        })}
      </div>
    </div>
  );
}
