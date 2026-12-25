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
  const [parallaxOffsets, setParallaxOffsets] = useState<number[]>(() =>
    Array(count).fill(0),
  );

  const measure = useCallback(() => {
    const track = trackRef.current;
    if (!track || count === 0) return;
    const center = track.scrollLeft + track.clientWidth / 2;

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

  const useDots = count <= 8;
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
        <div className="mx-auto mt-3 flex max-w-sm items-center justify-center gap-3 px-3">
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

          <div className="flex flex-1 items-center justify-center">
            {useDots ? (
              <div className="flex items-center gap-1.5">
                {items.map((_, idx) => {
                  const active = idx === activeCard;
                  return (
                    <button
                      key={idx}
                      type="button"
                      aria-label={`${label} item ${idx + 1} of ${count}`}
                      aria-current={active ? "true" : undefined}
                      onClick={() => scrollToIndex(idx)}
                      className="inline-flex h-8 items-center justify-center px-0.5"
                    >
                      <span
                        className="block h-[7px] rounded-full transition-all duration-200"
                        style={{
                          width: active ? "22px" : "7px",
                          backgroundColor: active
                            ? progressColor
                            : `color-mix(in srgb, ${textCol} 28%, transparent)`,
                        }}
                      />
                    </button>
                  );
                })}
              </div>
            ) : (
              <span
                className="text-xs font-black tabular-nums"
                style={{ color: textCol }}
              >
                {activeCard + 1} / {count}
              </span>
            )}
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
        </div>
      )}
    </div>
  );
}
