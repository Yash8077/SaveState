import { useEffect, useState } from "react";
import { titlePosterSpec } from "@/lib/wrapped-derived";

export function WrappedPoster({
  title,
  coverUrl,
  className = "",
  parallaxX = 0,
  enableParallax = false,
  compact = false,
  showTitle = true,
}: {
  title: string;
  coverUrl: string | null | undefined;
  className?: string;
  parallaxX?: number;
  enableParallax?: boolean;
  compact?: boolean;
  showTitle?: boolean;
}) {
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    setFailed(false);
  }, [coverUrl]);

  const showImg = Boolean(coverUrl && !failed);
  const spec = titlePosterSpec(title || "SaveState");
  const baseHue = spec.hue;
  const shiftHue = (spec.hue + 38) % 360;

  const hasPos = /\b(?:absolute|fixed|sticky)\b/.test(className);

  return (
    <div
      className={`${hasPos ? "" : "relative "}overflow-hidden ${className}`}
      style={{
        background: `linear-gradient(150deg, hsl(${baseHue} 62% 24%), hsl(${shiftHue} 56% 12%))`,
      }}
    >
      {showImg ? (
        <img
          src={coverUrl!}
          alt=""
          loading="lazy"
          decoding="async"
          referrerPolicy="no-referrer"
          onError={() => setFailed(true)}
          className="size-full object-cover object-top transition-transform duration-200 ease-out"
          style={{
            transform: enableParallax
              ? parallaxX !== 0
                ? `scale(1.06) translate3d(${parallaxX}px, 0, 0)`
                : "scale(1.06) translate3d(var(--card-parallax, 0px), 0, 0)"
              : undefined,
          }}
        />
      ) : (
        <div
          className="relative flex size-full flex-col justify-between p-3 text-left transition-transform duration-200 ease-out"
          style={{
            transform:
              parallaxX !== 0
                ? `translate3d(${parallaxX}px, 0, 0)`
                : "translate3d(var(--card-parallax, 0px), 0, 0)",
          }}
        >
          <svg
            aria-hidden
            viewBox="0 0 120 160"
            className="pointer-events-none absolute inset-0 size-full opacity-25"
            preserveAspectRatio="xMidYMid slice"
          >
            {spec.motif === "circle" ? (
              <>
                <circle
                  cx="96"
                  cy="34"
                  r="46"
                  fill="none"
                  stroke={`hsl(${baseHue} 82% 76%)`}
                  strokeWidth="8"
                />
                <circle
                  cx="20"
                  cy="132"
                  r="28"
                  fill={`hsl(${shiftHue} 78% 66%)`}
                />
              </>
            ) : (
              <>
                <line
                  x1="-12"
                  y1="145"
                  x2="132"
                  y2="25"
                  stroke={`hsl(${baseHue} 84% 76%)`}
                  strokeWidth="12"
                />
                <line
                  x1="-12"
                  y1="180"
                  x2="132"
                  y2="60"
                  stroke={`hsl(${shiftHue} 78% 66%)`}
                  strokeWidth="5"
                />
              </>
            )}
          </svg>

          {compact && !showTitle ? (
            <span
              className="relative z-10 m-auto inline-flex rounded-md px-2 py-1 text-xs font-black tracking-widest"
              style={{
                backgroundColor: `hsl(${baseHue} 75% 78% / 0.22)`,
                color: `hsl(${baseHue} 90% 94%)`,
              }}
            >
              {spec.monogram}
            </span>
          ) : (
            <>
              {!compact && (
                <span
                  className="relative z-10 inline-flex w-fit rounded-sm px-1.5 py-0.5 text-[10px] font-black tracking-widest"
                  style={{
                    backgroundColor: `hsl(${baseHue} 75% 78% / 0.2)`,
                    color: `hsl(${baseHue} 90% 90%)`,
                  }}
                >
                  {spec.monogram}
                </span>
              )}

              {showTitle && title ? (
                <span
                  className={`relative z-10 line-clamp-3 font-black uppercase leading-tight tracking-tight ${
                    compact ? "text-[10px]" : "text-sm sm:text-base min-[900px]:text-lg"
                  }`}
                  style={{ color: `hsl(${baseHue} 30% 96%)` }}
                >
                  {title}
                </span>
              ) : (
                <span />
              )}
            </>
          )}
        </div>
      )}
    </div>
  );
}
