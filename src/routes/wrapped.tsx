import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { createFileRoute } from "@tanstack/react-router";
import { useAppearance } from "@/components/appearance-provider";
import { WrappedSlideFrame } from "@/components/wrapped/wrapped-backdrop";
import { WrappedDetailModal } from "@/components/wrapped/wrapped-detail-modal";
import {
  isHeroStageTheme,
  useWrappedReducedMotion,
  WRAPPED_SLIDE_META,
} from "@/components/wrapped/wrapped-hooks";
import {
  WrappedScanlineWipe,
  type WrappedWipeController,
} from "@/components/wrapped/wrapped-motion";
import { WrappedNav, type WrappedNavSlide } from "@/components/wrapped/wrapped-nav";
import { WrappedSlideBody } from "@/components/wrapped/wrapped-slide-switch";
import {
  WrappedEmptyState,
  WrappedErrorState,
  WrappedLoadingSkeleton,
} from "@/components/wrapped/wrapped-states";
import { isDarkAppearance } from "@/lib/appearance";
import {
  fetchLiveWrapped,
  loadWrappedFixture,
  type WrappedFixtureVariant,
} from "@/lib/wrapped-demo";
import {
  isEmptyWrapped,
  visibleSlideIds,
  type WrappedData,
  type WrappedTopGame,
} from "@/lib/wrapped-derived";
import {
  orderedAccents,
  paletteToCssVars,
  resolveWrappedPalette,
} from "@/lib/wrapped-palette";

export const Route = createFileRoute("/wrapped")({ component: WrappedPage });

const HERO_VAR_POOL = [
  "var(--w-hero-accent-a)",
  "var(--w-hero-accent-b)",
  "var(--w-hero-accent-c)",
] as const;

export function WrappedPage() {
  const { appearance, setAppearance, dynamicAccent } = useAppearance();
  const reduced = useWrappedReducedMotion();
  const isDark = isDarkAppearance(appearance);
  const palette = useMemo(
    () =>
      resolveWrappedPalette(
        appearance.wrappedPalette,
        appearance,
        isDark,
        dynamicAccent,
      ),
    [appearance, dynamicAccent, isDark],
  );
  const rootVars = useMemo(() => paletteToCssVars(palette), [palette]);

  const [variant, setVariant] = useState<WrappedFixtureVariant>(() =>
    import.meta.env.DEV ? "real-2026" : "live",
  );
  const [data, setData] = useState<WrappedData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [activeSlide, setActiveSlide] = useState(0);
  const [seenSlides, setSeenSlides] = useState<Set<number>>(() => new Set([0]));
  const [replayEpoch, setReplayEpoch] = useState(0);
  const [hasMoved, setHasMoved] = useState(false);
  const [fontsReady, setFontsReady] = useState(() =>
    typeof document === "undefined" || !("fonts" in document)
      ? true
      : document.fonts.status === "loaded",
  );
  const [selectedGame, setSelectedGame] = useState<WrappedTopGame | null>(null);
  const [isTouchDevice, setIsTouchDevice] = useState(false);

  const trackRef = useRef<HTMLDivElement>(null);
  const slideRefs = useRef<Array<HTMLElement | null>>([]);
  const monthlyJumpRef = useRef<((index: number) => void) | null>(null);
  const wipeControllerRef = useRef<WrappedWipeController | null>(null);
  const prevSlideRef = useRef(0);
  const pendingTargetRef = useRef<number | null>(null);
  const pendingTimerRef = useRef<number | null>(null);

  useEffect(() => {
    if (fontsReady || typeof document === "undefined" || !("fonts" in document)) {
      return;
    }
    let cancelled = false;
    const fallback = window.setTimeout(() => {
      if (!cancelled) setFontsReady(true);
    }, 600);
    void document.fonts.ready.then(() => {
      if (!cancelled) setFontsReady(true);
    });
    return () => {
      cancelled = true;
      window.clearTimeout(fallback);
    };
  }, [fontsReady]);

  const markSeen = useCallback((idx: number) => {
    setSeenSlides((prev) => {
      if (prev.has(idx)) return prev;
      const next = new Set(prev);
      next.add(idx);
      return next;
    });
  }, []);

  const loadData = useCallback(async (nextVariant: WrappedFixtureVariant) => {
    setLoading(true);
    setError(null);
    setSelectedGame(null);
    try {
      let next: WrappedData;
      if (nextVariant === "live" || !import.meta.env.DEV) {
        try {
          next = await fetchLiveWrapped(2026);
        } catch (err) {
          if (!import.meta.env.DEV) throw err;
          next = await loadWrappedFixture("real-2026");
        }
      } else {
        next = await loadWrappedFixture(nextVariant);
      }
      setData(next);
      setActiveSlide(0);
      setSeenSlides(new Set([0]));
      prevSlideRef.current = 0;
      pendingTargetRef.current = null;
      setHasMoved(false);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load Wrap-Up.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadData(variant);
  }, [loadData, variant]);

  useEffect(() => {
    setIsTouchDevice(
      typeof window !== "undefined" &&
        window.matchMedia("(pointer: coarse)").matches,
    );
  }, []);

  const slideIds = useMemo(() => (data ? visibleSlideIds(data) : []), [data]);

  const navSlides: WrappedNavSlide[] = useMemo(() => {
    if (!data) return [];
    const stageCycle = orderedAccents(palette, data.yearTheme.accentOrder, false);
    const heroCycle = orderedAccents(palette, data.yearTheme.accentOrder, true);
    return slideIds.map((id, idx) => {
      const meta = WRAPPED_SLIDE_META[id];
      const pool = isHeroStageTheme(meta.theme) ? heroCycle : stageCycle;
      return { id, label: meta.label, accent: pool[idx % pool.length]! };
    });
  }, [data, palette, slideIds]);

  const clearPendingTarget = useCallback(() => {
    pendingTargetRef.current = null;
    if (pendingTimerRef.current !== null) {
      window.clearTimeout(pendingTimerRef.current);
      pendingTimerRef.current = null;
    }
  }, []);

  useEffect(() => () => clearPendingTarget(), [clearPendingTarget]);

  const jumpToSlide = useCallback(
    (index: number) => {
      const clamped = Math.max(0, Math.min(slideIds.length - 1, index));
      markSeen(clamped);
      pendingTargetRef.current = clamped;
      if (pendingTimerRef.current !== null) {
        window.clearTimeout(pendingTimerRef.current);
      }
      pendingTimerRef.current = window.setTimeout(() => {
        pendingTargetRef.current = null;
        pendingTimerRef.current = null;
      }, 750);
      slideRefs.current[clamped]?.scrollIntoView({
        block: "start",
        behavior: reduced ? "auto" : "smooth",
      });
      if (clamped !== prevSlideRef.current) {
        setHasMoved(true);
        // Let IntersectionObserver update activeSlide during smooth scroll so
        // the header counter/accent don't jump before the slide actually moves.
        if (reduced) {
          prevSlideRef.current = clamped;
          setActiveSlide(clamped);
          clearPendingTarget();
        }
      } else {
        clearPendingTarget();
      }
    },
    [clearPendingTarget, markSeen, reduced, slideIds.length],
  );

  const handleReplay = useCallback(() => {
    clearPendingTarget();
    prevSlideRef.current = 0;
    setActiveSlide(0);
    setSeenSlides(new Set([0]));
    setReplayEpoch((n) => n + 1);
    setHasMoved(false);
    wipeControllerRef.current?.settle();
    slideRefs.current[0]?.scrollIntoView({
      block: "start",
      behavior: reduced ? "auto" : "smooth",
    });
  }, [clearPendingTarget, reduced]);

  const jumpToMonth = useCallback(
    (monthIdx: number) => {
      const targetIdx = slideIds.indexOf("monthly-breakdown");
      if (targetIdx < 0) return;
      jumpToSlide(targetIdx);
      window.setTimeout(
        () => monthlyJumpRef.current?.(monthIdx),
        reduced ? 20 : 300,
      );
    },
    [jumpToSlide, reduced, slideIds],
  );

  useEffect(() => {
    const track = trackRef.current;
    if (!track || slideIds.length === 0) return;
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (!entry.isIntersecting) continue;
          const idx = Number(
            (entry.target as HTMLElement).dataset.slideIndex ?? 0,
          );
          if (Number.isNaN(idx)) continue;
          // Latch `seen` immediately on partial entry (6%) so scrolling never reveals a blank slide.
          if (entry.intersectionRatio >= 0.06) {
            markSeen(idx);
          }
          if (entry.intersectionRatio >= 0.55 && idx !== prevSlideRef.current) {
            prevSlideRef.current = idx;
            setActiveSlide(idx);
            if (pendingTargetRef.current === idx) {
              clearPendingTarget();
            }
            if (idx > 0) setHasMoved(true);
          }
        }
      },
      { root: track, threshold: [0.06, 0.55] },
    );
    for (const el of slideRefs.current) {
      if (el) observer.observe(el);
    }
    return () => observer.disconnect();
  }, [clearPendingTarget, markSeen, slideIds]);

  useEffect(() => {
    const track = trackRef.current;
    if (!track || slideIds.length === 0) return;
    let settleTimer: number | null = null;

    const handleScroll = () => {
      const h = track.clientHeight || 1;
      const rawPage = track.scrollTop / h;
      const frac = rawPage - Math.floor(rawPage);
      wipeControllerRef.current?.setProgress(frac);

      // Latch seen on destination slide the instant scrolling starts toward it.
      if (frac > 0.03 && frac < 0.97) {
        markSeen(Math.floor(rawPage));
        markSeen(Math.ceil(rawPage));
      }

      if (settleTimer !== null) window.clearTimeout(settleTimer);
      settleTimer = window.setTimeout(() => {
        wipeControllerRef.current?.settle();
      }, 120);
    };

    const handleScrollEnd = () => {
      if (settleTimer !== null) {
        window.clearTimeout(settleTimer);
        settleTimer = null;
      }
      clearPendingTarget();
      wipeControllerRef.current?.settle();
    };

    const refHandle = wipeControllerRef;
    track.addEventListener("scroll", handleScroll, { passive: true });
    track.addEventListener("scrollend", handleScrollEnd, { passive: true });
    return () => {
      track.removeEventListener("scroll", handleScroll);
      track.removeEventListener("scrollend", handleScrollEnd);
      if (settleTimer !== null) window.clearTimeout(settleTimer);
      refHandle.current?.settle();
    };
  }, [clearPendingTarget, markSeen, slideIds]);

  useEffect(() => {
    function onKeyDown(e: KeyboardEvent) {
      if (selectedGame) {
        if (e.key === "Escape") setSelectedGame(null);
        return;
      }
      const tag = (e.target as HTMLElement | null)?.tagName;
      if (tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT") return;
      if (e.key === " " && (tag === "BUTTON" || tag === "A")) return;
      const baseSlide = pendingTargetRef.current ?? activeSlide;
      if (e.key === "ArrowDown" || e.key === "PageDown" || e.key === " ") {
        e.preventDefault();
        jumpToSlide(baseSlide + 1);
      } else if (e.key === "ArrowUp" || e.key === "PageUp") {
        e.preventDefault();
        jumpToSlide(baseSlide - 1);
      } else if (e.key === "Home") {
        e.preventDefault();
        jumpToSlide(0);
      } else if (e.key === "End") {
        e.preventDefault();
        jumpToSlide(slideIds.length - 1);
      }
    }
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [activeSlide, jumpToSlide, selectedGame, slideIds.length]);

  if (loading || !fontsReady) {
    return (
      <div className="wrapped-root" style={rootVars}>
        <WrappedLoadingSkeleton />
      </div>
    );
  }

  if (error || !data) {
    return (
      <div className="wrapped-root" style={rootVars}>
        <WrappedErrorState
          message={error ?? "No Wrap-Up data available."}
          onRetry={() => {
            if (variant === "error") setVariant("real-2026");
            else void loadData(variant);
          }}
        />
      </div>
    );
  }

  if (isEmptyWrapped(data)) {
    return (
      <div className="wrapped-root" style={rootVars}>
        <WrappedEmptyState
          year={data.year}
          onPreviewSample={() => setVariant("real-2026")}
        />
      </div>
    );
  }

  const activeId = slideIds[activeSlide] ?? "cover";
  const activeTheme = WRAPPED_SLIDE_META[activeId].theme;
  const onHero = isHeroStageTheme(activeTheme);
  const rootBg =
    activeTheme === "cobalt" || activeTheme === "outro"
      ? "var(--w-intro-bg)"
      : activeTheme === "glitch"
        ? "var(--w-hero-bg)"
        : "var(--w-stage-bg)";

  return (
    <div
      className="wrapped-root relative h-dvh w-full overflow-hidden transition-colors duration-200 ease-out"
      style={{
        ...rootVars,
        backgroundColor: rootBg,
        color: "var(--w-text)",
      }}
    >
      <WrappedNav
        slides={navSlides}
        activeSlide={activeSlide}
        onSelectSlide={jumpToSlide}
        fixtureVariant={variant}
        onChangeVariant={setVariant}
        paletteMode={appearance.wrappedPalette}
        onTogglePalette={() =>
          setAppearance({
            ...appearance,
            wrappedPalette:
              appearance.wrappedPalette === "dynamic" ? "classic" : "dynamic",
          })
        }
        onHero={onHero}
      />

      <WrappedScanlineWipe
        controllerRef={wipeControllerRef}
        glitchPattern={data.yearTheme.glitchPattern}
        onHero={onHero}
      />

      <main
        ref={trackRef}
        aria-label={`${data.year} Wrap-Up stories`}
        className="wrapped-vertical-track h-dvh w-full overflow-y-auto"
      >
        {slideIds.map((id, index) => {
          const meta = WRAPPED_SLIDE_META[id];
          const heroIdx =
            (data.yearTheme.accentOrder[index % 3] ?? index) % 3;
          return (
            <WrappedSlideFrame
              key={id}
              index={index}
              totalSlides={slideIds.length}
              label={meta.label}
              theme={meta.theme}
              heroAccent={HERO_VAR_POOL[Math.abs(heroIdx) % 3]}
              setRef={(el) => {
                slideRefs.current[index] = el;
              }}
            >
              <WrappedSlideBody
                id={id}
                slideIndex={index}
                data={data}
                palette={palette}
                seen={seenSlides.has(index)}
                resetKey={`${variant}-${replayEpoch}`}
                showHint={index === 0 && !hasMoved}
                isTouchDevice={isTouchDevice}
                onSelectGame={setSelectedGame}
                onSelectMonth={jumpToMonth}
                onMonthlyReady={(fn) => {
                  monthlyJumpRef.current = fn;
                }}
                onReplay={handleReplay}
              />
            </WrappedSlideFrame>
          );
        })}
      </main>

      <WrappedDetailModal
        data={data}
        game={selectedGame}
        onClose={() => setSelectedGame(null)}
      />
    </div>
  );
}
