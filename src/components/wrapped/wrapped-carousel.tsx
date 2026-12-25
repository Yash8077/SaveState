import {
  Children,
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  type KeyboardEvent,
  type ReactNode,
} from "react";
import { ArrowLeft, ArrowRight } from "lucide-react";
import { useWrappedReducedMotion } from "./wrapped-hooks";
import { WRAPPED_MOTION } from "./wrapped-tokens";

export function WrappedCarousel({
  label,
  showProgressBar = true,
  progressColor = "var(--w-accent-a)",
  onHero = false,
  onReady,
  children,
}: {
  label: string;
  showProgressBar?: boolean;
  progressColor?: string;
  onHero?: boolean;
  onReady?: (scrollToIndex: (idx: number) => void) => void;
  children: ReactNode;
}) {
  const reduced = useWrappedReducedMotion();
  const trackRef = useRef<HTMLDivElement>(null);
  const items = useMemo(() => Children.toArray(children), [children]);
  const count = items.length;
  const [activeCard, setActiveCard] = useState(0);
  const [progress, setProgress] = useState(0);
  const [parallaxOffsets, setParallaxOffsets] = useState<number[]>(() =>
    Array(count).fill(0),
  );

  const measure = useCallback(() => {
    const track = trackRef.current;
    if (!track || count === 0) return;
    const center = track.scrollLeft + track.clientWidth / 2;
    const maxScroll = track.scrollWidth - track.clientWidth;
    setProgress(maxScroll > 0 ? track.scrollLeft / maxScroll : 0);

    const cardEls = Array.from(
      track.querySelectorAll<HTMLElement>("[data-carousel-item]"),
    );
    let closestIdx = 0;
    let minDist = Infinity;
    const nextParallax = cardEls.map((el, idx) => {
      const cardCenter = el.offsetLeft + el.offsetWidth / 2;
      const dist = cardCenter - center;
      if (Math.abs(dist) < minDist) {
        minDist = Math.abs(dist);
        closestIdx = idx;
      }
      if (reduced || el.offsetWidth === 0) return 0;
      const norm = Math.max(-1, Math.min(1, dist / el.offsetWidth));
      return Number((-norm * WRAPPED_MOTION.carouselParallaxPx).toFixed(2));
    });
    setActiveCard(closestIdx);
    setParallaxOffsets(nextParallax);
  }, [count, reduced]);

  const scrollToIndex = useCallback(
    (idx: number) => {
      const track = trackRef.current;
      if (!track || count === 0) return;
      const clamped = Math.max(0, Math.min(count - 1, idx));
      const el = track.querySelectorAll<HTMLElement>("[data-carousel-item]")[
        clamped
      ];
      if (!el) return;
      const targetLeft =
        el.offsetLeft - (track.clientWidth - el.offsetWidth) / 2;
      track.scrollTo({
        left: Math.max(0, targetLeft),
        behavior: reduced ? "auto" : "smooth",
      });
    },
    [count, reduced],
  );

  useEffect(() => {
    onReady?.(scrollToIndex);
  }, [onReady, scrollToIndex]);

  useEffect(() => {
    const timer = window.setTimeout(measure, 40);
    window.addEventListener("resize", measure, { passive: true });
    return () => {
      window.clearTimeout(timer);
      window.removeEventListener("resize", measure);
    };
  }, [measure]);

  const onKeyDown = (e: KeyboardEvent<HTMLDivElement>) => {
    if (e.key === "ArrowLeft") {
      e.preventDefault();
      scrollToIndex(activeCard - 1);
    } else if (e.key === "ArrowRight") {
      e.preventDefault();
      scrollToIndex(activeCard + 1);
    } else if (e.key === "Home") {
      e.preventDefault();
      scrollToIndex(0);
    } else if (e.key === "End") {
      e.preventDefault();
      scrollToIndex(count - 1);
    }
  };

  const remaining = Math.max(0, count - 1 - activeCard);
  const borderCol = onHero ? "var(--w-hero-border)" : "var(--w-border)";
  const panelCol = onHero ? "var(--w-hero-bg)" : "var(--w-panel-high)";
  const textCol = onHero ? "var(--w-hero-text)" : "var(--w-text)";

  return (
    <div className="wrapped-carousel-container relative w-full select-none">
      <div className="sr-only" aria-live="polite">
        {label}: card {activeCard + 1} of {count}
      </div>

      <div className="relative flex items-center">
        <div
          ref={trackRef}
          tabIndex={0}
          role="region"
          aria-roledescription="carousel"
          aria-label={label}
          onScroll={measure}
          onKeyDown={onKeyDown}
          className="wrapped-carousel-track flex w-full gap-3 overflow-x-auto px-[13vw] py-3 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-4 min-[900px]:gap-5 min-[900px]:px-6"
          style={{ outlineColor: progressColor }}
        >
          {items.map((child, idx) => {
            const isCenter = idx === activeCard;
            const px = parallaxOffsets[idx] ?? 0;
            return (
              <div
                key={idx}
                data-carousel-item
                data-carousel-active={isCenter ? "true" : "false"}
                onClick={() => {
                  if (!isCenter) scrollToIndex(idx);
                }}
                className="shrink-0 snap-center transition-all duration-300 ease-out"
                style={
                  {
                    transform: reduced
                      ? undefined
                      : `scale(${isCenter ? WRAPPED_MOTION.carouselCenterScale : WRAPPED_MOTION.carouselNeighborScale})`,
                    opacity: isCenter
                      ? 1
                      : WRAPPED_MOTION.carouselNeighborOpacity,
                    "--card-parallax": `${px}px`,
                  } as React.CSSProperties
                }
              >
                {child}
              </div>
            );
          })}
        </div>
      </div>

      {showProgressBar && count > 1 && (
        <div className="mx-auto mt-3 flex max-w-md items-center justify-center gap-2 px-3">
          <button
            type="button"
            aria-label={`Previous ${label}`}
            disabled={activeCard === 0}
            onClick={() => scrollToIndex(activeCard - 1)}
            className="inline-flex size-11 shrink-0 items-center justify-center rounded-full border transition disabled:opacity-35"
            style={{
              backgroundColor: panelCol,
              borderColor: borderCol,
              color: textCol,
            }}
          >
            <ArrowLeft className="size-4" />
          </button>

          <div
            className="relative h-1.5 flex-1 overflow-hidden rounded-full"
            style={{
              backgroundColor: `color-mix(in srgb, ${borderCol} 70%, transparent)`,
            }}
          >
            <div
              className="h-full rounded-full transition-all duration-200"
              style={{
                width: `${Math.max(16, Math.round(progress * 100))}%`,
                backgroundColor: progressColor,
              }}
            />
          </div>

          <button
            type="button"
            aria-label={`Forward ${label}`}
            disabled={activeCard >= count - 1}
            onClick={() => scrollToIndex(activeCard + 1)}
            className="inline-flex size-11 shrink-0 items-center justify-center rounded-full border transition disabled:opacity-35"
            style={{
              backgroundColor: panelCol,
              borderColor: borderCol,
              color: textCol,
            }}
          >
            <ArrowRight className="size-4" />
          </button>

          {remaining > 0 && (
            <button
              type="button"
              onClick={() => scrollToIndex(activeCard + 1)}
              aria-label={`${remaining} unseen cards remaining, advance`}
              className="relative inline-flex h-11 min-w-11 items-center justify-center rounded-full border px-2.5 text-xs font-black tabular-nums"
              style={{
                backgroundColor: panelCol,
                borderColor: progressColor,
                color: textCol,
                boxShadow: `-2px 0 0 var(--w-accent-a), 2px 0 0 var(--w-accent-c)`,
              }}
            >
              +{remaining}
            </button>
          )}
        </div>
      )}
    </div>
  );
}
