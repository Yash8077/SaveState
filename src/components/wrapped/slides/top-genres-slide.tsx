import { Compass, Gamepad2, Shield, Sparkles } from "lucide-react";
import { type WrappedData } from "@/lib/wrapped-derived";
import {
  WrappedReveal,
  WrappedSpringBar,
  WrappedTypeHeading,
} from "../wrapped-motion";
import { WrappedPoster } from "../wrapped-poster";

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
  const leadCover = lead?.topGameCover ?? data.topGames[0]?.coverUrl ?? null;
  const genrePctSum = data.genres.reduce((s, g) => s + g.pct, 0);
  const otherPct = Math.max(0, 100 - genrePctSum);
  const fmtGenre = (name: string) => name.replaceAll("/", " / ");

  return (
    <div className="grid w-full max-w-6xl grid-cols-1 items-center gap-6 text-center min-[900px]:grid-cols-12 min-[900px]:gap-10 min-[900px]:text-left">
      <div className="flex flex-col items-center min-[900px]:col-span-5 min-[900px]:items-start">
        <WrappedTypeHeading
          text="YOUR TOP GENRES"
          seen={seen}
          accentColor={accent}
          className="min-[900px]:text-left"
        />

        {lead && (
          <WrappedReveal seen={seen} index={0} fadeOnly className="mt-5 w-full">
            <div
              data-wrapped-hero="true"
              className="relative flex min-h-[220px] w-full flex-col justify-end overflow-hidden rounded-3xl border border-white/15 p-5 text-left shadow-xl min-[900px]:min-h-[340px] min-[900px]:p-6"
              style={{
                backgroundColor: "var(--w-hero-bg)",
              }}
            >
              <WrappedPoster
                title={data.topGames[0]?.title ?? lead.name}
                coverUrl={leadCover}
                showTitle={false}
                className="absolute inset-0 size-full"
              />
              <div
                aria-hidden
                className="absolute inset-0"
                style={{
                  background:
                    "linear-gradient(180deg, rgba(0,0,0,0.22) 0%, rgba(0,0,0,0.62) 48%, rgba(0,0,0,0.92) 100%)",
                }}
              />

              <div className="relative z-10 flex items-center gap-2">
                <span
                  className="inline-flex size-9 items-center justify-center rounded-xl border text-white"
                  style={{
                    backgroundColor: "rgba(0,0,0,0.6)",
                    borderColor: accent,
                    color: accent,
                  }}
                >
                  <GenreIcon index={0} />
                </span>
                <p className="text-xs font-extrabold uppercase tracking-[0.18em] text-white/90 min-[900px]:text-sm">
                  Signature genre
                </p>
              </div>
              <p className="relative z-10 mt-2 text-3xl font-black tracking-tight text-white min-[900px]:text-5xl">
                {lead.name}
              </p>
              <p className="relative z-10 mt-2 text-sm text-white/90 min-[900px]:text-base">
                {lead.pct}% of your {data.year} sessions
                {second ? `, followed by ${fmtGenre(second.name)} (${second.pct}%)` : ""}.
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
          const rowCover = genre.topGameCover ?? data.topGames[idx]?.coverUrl ?? null;
          return (
            <WrappedReveal key={genre.name} seen={seen} index={idx + 1}>
              <div className="space-y-2">
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-3 text-base font-extrabold min-[900px]:text-xl">
                    <div
                      className="size-10 shrink-0 overflow-hidden rounded-lg border min-[900px]:size-12"
                      style={{ borderColor: "var(--w-border)" }}
                    >
                      <WrappedPoster
                        title={genre.name}
                        coverUrl={rowCover}
                        showTitle={false}
                        compact
                        className="size-full"
                      />
                    </div>
                    <span style={{ color: barColor }}>
                      <GenreIcon index={idx} />
                    </span>
                    <span className="truncate">{fmtGenre(genre.name)}</span>
                  </div>
                  <span
                    className="text-base font-black tabular-nums min-[900px]:text-xl"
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
        {otherPct >= 3 && (
          <p
            className="text-right text-xs font-bold min-[900px]:text-sm"
            style={{ color: "var(--w-text-muted)" }}
          >
            Other genres · {otherPct}%
          </p>
        )}
      </div>
    </div>
  );
}
