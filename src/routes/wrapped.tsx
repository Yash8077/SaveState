import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { createFileRoute, Link } from "@tanstack/react-router";
import {
  ArrowLeft,
  Cloud,
  LayoutGrid,
  Plus,
  RotateCcw,
  Shield,
  Sparkles,
  X,
  Zap,
} from "lucide-react";
import { BrandMark } from "@/components/brand-mark";
import {
  TrophyTierIcon,
  trophyTierSrc,
  trophyTiers,
} from "@/components/trophy-tier";
import {
  WrappedArtwork,
  WrappedBackdrop,
  WrappedCarousel,
  WrappedControllerArt,
  WrappedLevelStar,
  WrappedMascotArt,
  WrappedNextButton,
  WrappedPieChart,
  WrappedSectionHeading,
  type WrappedStageTheme,
} from "@/components/wrapped/wrapped-visuals";
import {
  WRAPPED_DEMO_2026,
  type WrappedTopGame,
} from "@/lib/wrapped-demo";
import { cn } from "@/lib/utils";

export const Route = createFileRoute("/wrapped")({ component: WrappedDemoPage });

const SLIDE_LABELS = [
  "Cover",
  "Games",
  "Hours",
  "Most Played",
  "Top Details",
  "Top Genres",
  "Year Grid",
  "Monthly",
  "Trophy Total",
  "Trophy Tiers",
  "Milestones",
  "Hall of Fame",
  "Community",
  "Thank You",
] as const;

function SlideFrame({
  index,
  theme,
  outroUrl,
  onNext,
  hideNext = false,
  setRef,
  children,
}: {
  index: number;
  theme: WrappedStageTheme;
  outroUrl?: string;
  onNext: () => void;
  hideNext?: boolean;
  setRef: (el: HTMLElement | null) => void;
  children: ReactNode;
}) {
  return (
    <section
      ref={setRef}
      data-slide-index={index}
      aria-label={`${SLIDE_LABELS[index]} (${index + 1} of ${SLIDE_LABELS.length})`}
      className="relative flex min-h-dvh w-full snap-start flex-col items-center overflow-hidden border-b border-white/[0.04]"
    >
      <WrappedBackdrop theme={theme} outroUrl={outroUrl} />
      <div className="relative z-10 mx-auto flex w-full max-w-[960px] flex-1 flex-col items-center justify-between px-4 pt-16 pb-5 sm:px-8 sm:pt-18 sm:pb-6">
        <div className="flex w-full flex-1 flex-col items-center justify-center">
          {children}
        </div>
        {!hideNext ? (
          <div className="mt-3 pt-1">
            <WrappedNextButton
              label={`Next section: ${SLIDE_LABELS[index + 1] ?? "Continue"}`}
              onClick={onNext}
            />
          </div>
        ) : (
          <div className="h-6" />
        )}
      </div>
    </section>
  );
}

function WrappedDemoPage() {
  const data = WRAPPED_DEMO_2026;
  const trackRef = useRef<HTMLDivElement>(null);
  const slideRefs = useRef<Array<HTMLElement | null>>([]);
  const monthlyCarouselJumpRef = useRef<((index: number) => void) | null>(null);
  const [activeSlide, setActiveSlide] = useState(0);
  const [selectedGame, setSelectedGame] = useState<WrappedTopGame | null>(null);

  const jumpToSlide = useCallback((index: number) => {
    const clamped = Math.max(0, Math.min(SLIDE_LABELS.length - 1, index));
    const el = slideRefs.current[clamped];
    if (el) {
      el.scrollIntoView({ block: "start" });
      setActiveSlide(clamped);
    }
  }, []);

  const jumpToMonth = useCallback(
    (monthIndex: number) => {
      jumpToSlide(7);
      window.setTimeout(() => {
        monthlyCarouselJumpRef.current?.(monthIndex);
      }, 280);
    },
    [jumpToSlide],
  );

  useEffect(() => {
    const track = trackRef.current;
    if (!track) return;
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting && entry.intersectionRatio >= 0.5) {
            const idx = Number(
              (entry.target as HTMLElement).dataset.slideIndex ?? 0,
            );
            if (!Number.isNaN(idx)) setActiveSlide(idx);
          }
        }
      },
      { root: track, threshold: [0.55] },
    );
    for (const el of slideRefs.current) {
      if (el) observer.observe(el);
    }
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    function onKeyDown(e: KeyboardEvent) {
      if (selectedGame) {
        if (e.key === "Escape") setSelectedGame(null);
        return;
      }
      const tag = (e.target as HTMLElement | null)?.tagName;
      if (tag === "INPUT" || tag === "TEXTAREA" || tag === "BUTTON") return;
      if (e.key === "ArrowDown" || e.key === "PageDown") {
        e.preventDefault();
        jumpToSlide(activeSlide + 1);
      } else if (e.key === "ArrowUp" || e.key === "PageUp") {
        e.preventDefault();
        jumpToSlide(activeSlide - 1);
      }
    }
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [activeSlide, jumpToSlide, selectedGame]);

  const setSlideRef = (index: number) => (el: HTMLElement | null) => {
    slideRefs.current[index] = el;
  };

  return (
    <div className="relative h-dvh w-full overflow-hidden bg-[#070709] text-white">
      {/* Floating top navigation bar */}
      <header className="pointer-events-none fixed inset-x-0 top-0 z-40 flex items-center justify-between gap-2 px-3 pt-[max(0.65rem,env(safe-area-inset-top))] sm:px-6">
        <div className="pointer-events-auto flex items-center gap-2">
          <Link
            to="/stats"
            className="inline-flex h-9 items-center gap-1.5 rounded-full border border-white/15 bg-black/55 px-3 text-xs font-semibold text-white backdrop-blur-md transition hover:bg-black/80"
          >
            <ArrowLeft className="size-3.5" />
            <span>Stats</span>
          </Link>
          <span className="inline-flex h-9 items-center gap-1.5 rounded-full border border-white/15 bg-black/45 px-3 text-xs font-semibold text-white/85 backdrop-blur-md">
            <Sparkles className="size-3.5 text-[#48d2ff]" />
            <span>Demo Stats</span>
          </span>
        </div>

        <div className="pointer-events-auto flex items-center gap-2 rounded-full border border-white/15 bg-black/55 px-3 py-1.5 backdrop-blur-md">
          <div className="hidden items-center gap-1 md:flex">
            {SLIDE_LABELS.map((label, idx) => (
              <button
                key={label}
                type="button"
                aria-label={`Jump to ${label}`}
                title={label}
                onClick={() => jumpToSlide(idx)}
                className={cn(
                  "h-1.5 rounded-full transition-all",
                  activeSlide === idx
                    ? "w-4 bg-[#48d2ff]"
                    : "w-1.5 bg-white/30 hover:bg-white/60",
                )}
              />
            ))}
          </div>
          <span className="text-[11px] font-bold tabular-nums text-white/85">
            {activeSlide + 1} / {SLIDE_LABELS.length}
          </span>
        </div>
      </header>

      {/* Main vertical snap track */}
      <div
        ref={trackRef}
        className="wrapped-vertical-track h-dvh w-full overflow-y-auto"
      >
        {/* 1. COVER / INTRO */}
        <SlideFrame
          index={0}
          theme="cobalt"
          setRef={setSlideRef(0)}
          onNext={() => jumpToSlide(1)}
        >
          {/* Floating game art corner accents matching PlayStation cover */}
          <div className="pointer-events-none absolute inset-x-0 bottom-8 flex items-end justify-between px-1 sm:px-4">
            <div className="flex items-end gap-2 opacity-90">
              <div className="h-20 w-32 overflow-hidden rounded-sm shadow-2xl sm:h-28 sm:w-44">
                <WrappedArtwork
                  src={data.coverArtTiles[0] ?? ""}
                  alt=""
                  className="size-full"
                />
              </div>
              <div className="hidden h-14 w-20 overflow-hidden rounded-sm shadow-xl sm:block">
                <WrappedArtwork
                  src={data.coverArtTiles[1] ?? ""}
                  alt=""
                  className="size-full"
                />
              </div>
            </div>
            <div className="flex items-end gap-2 opacity-90">
              <div className="hidden h-20 w-36 overflow-hidden rounded-sm shadow-xl sm:block">
                <WrappedArtwork
                  src={data.coverArtTiles[2] ?? ""}
                  alt=""
                  className="size-full"
                />
              </div>
              <div className="h-16 w-28 overflow-hidden rounded-sm shadow-2xl sm:h-24 sm:w-40">
                <WrappedArtwork
                  src={data.coverArtTiles[3] ?? ""}
                  alt=""
                  className="size-full"
                />
              </div>
            </div>
          </div>

          <div className="relative z-10 flex flex-col items-center text-center">
            <div className="mb-3 grid size-12 place-items-center rounded-2xl bg-white/10 p-2 backdrop-blur-sm">
              <BrandMark className="size-8 text-white" title="SaveState" />
            </div>
            <h1 className="text-4xl font-black uppercase tracking-[0.04em] text-white sm:text-5xl md:text-6xl">
              <span className="font-semibold tracking-tight">{data.year}</span>{" "}
              WRAP-UP
            </h1>

            <div className="mt-7 grid size-32 place-items-center overflow-hidden rounded-full border-4 border-white/25 bg-black/25 shadow-[0_20px_50px_rgba(0,0,0,0.45)] sm:size-36">
              <img
                src={data.avatarUrl}
                alt={data.handle}
                className="size-full object-cover"
              />
            </div>

            <p className="mt-5 flex items-center gap-1.5 text-lg font-extrabold tracking-tight text-white">
              <span>{data.handle}</span>
              <span className="text-base font-black text-[#f5c542]">+</span>
            </p>
            <div className="mt-1.5 flex items-center gap-2 text-xs font-medium text-white/85 sm:text-sm">
              <span>Joined {data.joinedYear}</span>
              <WrappedLevelStar size={17} />
              <span>Level {data.level}</span>
            </div>
          </div>
        </SlideFrame>

        {/* 2. LOOKING BACK_ (Games played) */}
        <SlideFrame
          index={1}
          theme="glitch"
          setRef={setSlideRef(1)}
          onNext={() => jumpToSlide(2)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>LOOKING BACK_</WrappedSectionHeading>
            <div className="mt-8 grid w-full max-w-2xl grid-cols-1 items-center justify-items-center gap-6 md:mt-12 md:grid-cols-2 md:gap-10">
              <WrappedMascotArt />
              <div className="text-center md:text-left">
                <p className="text-base font-bold text-white sm:text-lg">
                  You played
                </p>
                <p className="mt-1 text-6xl font-black leading-none tracking-tight text-[#45d9ff] sm:text-7xl">
                  {data.gamesPlayed}
                </p>
                <p className="mt-2 text-lg font-bold text-white sm:text-xl">
                  games
                </p>
              </div>
            </div>
            <div className="mt-10 flex flex-col items-center gap-2 text-center text-xs text-white/85 sm:mt-14 sm:text-sm">
              <LayoutGrid className="size-6 text-white/90" />
              <p>
                and your collection kept growing with{" "}
                <strong className="font-extrabold text-[#45d9ff]">
                  {data.gamesAdded} titles
                </strong>{" "}
                added this year
              </p>
            </div>
          </div>
        </SlideFrame>

        {/* 3. WHERE YOUR YEAR HAPPENED_ (Hours) */}
        <SlideFrame
          index={2}
          theme="glitch"
          setRef={setSlideRef(2)}
          onNext={() => jumpToSlide(3)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>WHERE YOUR YEAR HAPPENED_</WrappedSectionHeading>
            <div className="mt-8 grid w-full max-w-2xl grid-cols-1 items-center justify-items-center gap-6 md:mt-12 md:grid-cols-2 md:gap-10">
              <WrappedControllerArt />
              <div className="text-center md:text-left">
                <p className="text-base font-bold text-white sm:text-lg">
                  You put in
                </p>
                <p className="mt-1 text-6xl font-black leading-none tracking-tight text-[#b4f43c] sm:text-7xl">
                  {data.totalHours}
                </p>
                <p className="mt-2 text-lg font-bold text-white sm:text-xl">
                  hours on PlayStation &amp; SaveState
                </p>
              </div>
            </div>
            <div className="mt-10 flex flex-col items-center gap-1.5 sm:mt-14">
              <div className="grid size-12 place-items-center rounded-full bg-white/10 text-white backdrop-blur-sm">
                <Cloud className="size-6" />
              </div>
              <span className="text-xs font-bold text-white/90">
                {data.remoteHours}h
              </span>
            </div>
          </div>
        </SlideFrame>

        {/* 4. YOUR MOST-PLAYED GAMES_ */}
        <SlideFrame
          index={3}
          theme="dots"
          setRef={setSlideRef(3)}
          onNext={() => jumpToSlide(4)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>YOUR MOST-PLAYED GAMES_</WrappedSectionHeading>
            {data.topGames[0] ? (
              <div className="mt-6 grid w-full max-w-3xl grid-cols-1 items-start gap-6 md:mt-10 md:grid-cols-[1.08fr_1fr] md:gap-8">
                {/* #1 Hero Game */}
                <div>
                  <div className="overflow-hidden rounded-lg border border-white/15 bg-black/40 shadow-2xl">
                    <div className="aspect-[16/10] w-full overflow-hidden">
                      <WrappedArtwork
                        src={data.topGames[0].headerUrl}
                        alt={data.topGames[0].title}
                        className="size-full"
                      />
                    </div>
                  </div>
                  <div className="mt-3 flex items-start gap-3">
                    <span className="grid size-9 shrink-0 place-items-center rounded-md bg-white/10 text-lg font-black tabular-nums">
                      1
                    </span>
                    <div className="min-w-0">
                      <p className="text-base font-extrabold leading-snug text-white sm:text-lg">
                        {data.topGames[0].title}
                      </p>
                      <p className="mt-0.5 text-xs font-medium text-white/70">
                        {data.topGames[0].hours} hours
                      </p>
                    </div>
                  </div>
                </div>

                {/* #2 - #5 List */}
                <ol className="space-y-3 sm:space-y-4">
                  {data.topGames.slice(1, 5).map((game) => (
                    <li key={game.rank} className="flex items-center gap-3">
                      <span className="w-5 shrink-0 text-center text-lg font-black tabular-nums text-white/90">
                        {game.rank}
                      </span>
                      <div className="size-13 shrink-0 overflow-hidden rounded-md border border-white/10 bg-white/5 sm:size-14">
                        <WrappedArtwork
                          src={game.coverUrl}
                          alt={game.title}
                          className="size-full"
                        />
                      </div>
                      <div className="min-w-0 flex-1">
                        <p className="line-clamp-2 text-sm font-bold leading-snug text-white">
                          {game.title}
                        </p>
                        <p className="mt-0.5 text-xs text-white/65">
                          {game.hours} hours
                        </p>
                      </div>
                    </li>
                  ))}
                </ol>
              </div>
            ) : null}
          </div>
        </SlideFrame>

        {/* 5. YOUR TOP GAMES IN DETAIL_ */}
        <SlideFrame
          index={4}
          theme="dots"
          setRef={setSlideRef(4)}
          onNext={() => jumpToSlide(5)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>
              YOUR TOP GAMES IN DETAIL_
            </WrappedSectionHeading>
            <div className="mt-6 w-full md:mt-10">
              <WrappedCarousel label="Top games in detail" itemCount={data.topGames.length}>
                {data.topGames.map((game) => (
                  <div
                    key={game.rank}
                    role="group"
                    aria-roledescription="slide"
                    aria-label={`${game.rank} of ${data.topGames.length}`}
                    className="relative w-56 shrink-0 snap-center overflow-hidden rounded-2xl border border-[#48d2ff]/70 bg-[#181b20] shadow-[0_14px_34px_rgba(0,0,0,0.55)] sm:w-60"
                  >
                    <button
                      type="button"
                      onClick={() => setSelectedGame(game)}
                      className="group relative block aspect-[4/4.3] w-full text-left"
                    >
                      <WrappedArtwork
                        src={game.coverUrl}
                        alt={game.title}
                        className="absolute inset-0 size-full transition duration-500 group-hover:scale-105"
                      />
                      <div className="absolute inset-0 bg-gradient-to-t from-black/90 via-black/45 to-black/35" />

                      <span className="absolute left-3.5 top-2.5 text-2xl font-black tabular-nums text-white drop-shadow">
                        {game.rank}
                      </span>

                      <span
                        aria-hidden="true"
                        className="absolute right-3 top-3 grid size-8 place-items-center rounded-full bg-white text-[#121212] shadow-md transition group-hover:scale-105"
                      >
                        <Plus className="size-4 stroke-[2.8]" />
                      </span>

                      <div className="absolute inset-0 flex flex-col items-center justify-center px-3 pb-4">
                        <WrappedPieChart
                          percent={game.sharePercent}
                          color={game.accent}
                          size={92}
                        />
                        <p className="mt-2 text-center text-xs font-bold text-white drop-shadow">
                          {game.sharePercent}% of your total playtime
                        </p>
                      </div>

                      <div className="absolute inset-x-3 bottom-3 flex items-center gap-2.5">
                        <div className="size-9 shrink-0 overflow-hidden rounded-md border border-white/20 bg-black/50">
                          <WrappedArtwork
                            src={game.coverUrl}
                            alt=""
                            className="size-full"
                          />
                        </div>
                        <p className="line-clamp-2 text-xs font-extrabold leading-tight text-white">
                          {game.title}
                        </p>
                      </div>
                    </button>
                  </div>
                ))}
              </WrappedCarousel>
            </div>
            <p className="mt-6 text-center text-xs text-white/75 sm:text-sm">
              Select a game to see your playtime, sessions, trophies and more.
            </p>
          </div>
        </SlideFrame>

        {/* 6. YOUR TOP GENRES_ */}
        <SlideFrame
          index={5}
          theme="dots"
          setRef={setSlideRef(5)}
          onNext={() => jumpToSlide(6)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>YOUR TOP GENRES_</WrappedSectionHeading>

            <div className="mt-7 w-full max-w-md space-y-4 sm:mt-9">
              {data.genres.map((genre) => (
                <div
                  key={genre.id}
                  className="grid grid-cols-[minmax(8.5rem,auto)_1fr] items-center gap-3 sm:gap-5"
                >
                  <div className="flex items-center gap-2.5">
                    <span className="grid size-8 shrink-0 place-items-center text-white">
                      {genre.id === "rpg" ? (
                        <Shield className="size-6" />
                      ) : (
                        <Zap className="size-6" />
                      )}
                    </span>
                    <span className="text-sm font-extrabold text-white">
                      {genre.name}
                    </span>
                  </div>
                  <div className="h-3.5 w-full overflow-hidden rounded-xs bg-white/10">
                    <div
                      className="h-full rounded-xs"
                      style={{
                        width: `${genre.percent}%`,
                        backgroundColor: genre.color,
                      }}
                    />
                  </div>
                </div>
              ))}
            </div>

            <p className="mt-6 max-w-md text-center text-sm leading-relaxed text-white/90 sm:text-base">
              You kept coming back for{" "}
              <strong className="font-bold text-[#5ce2ff]">epic RPGs</strong> and{" "}
              <strong className="font-bold text-[#5ce2ff]">
                adrenaline-fuelled action.
              </strong>
            </p>

            <div className="mt-7 w-full">
              <p className="mb-3 text-center text-xs font-extrabold text-white/90">
                More of what you love, right this way
              </p>
              <WrappedCarousel
                label="Genre recommendations"
                itemCount={data.recommendations.length}
              >
                {data.recommendations.map((rec) => (
                  <div
                    key={rec.title}
                    role="group"
                    aria-roledescription="slide"
                    className="flex w-72 shrink-0 snap-center items-center gap-3 rounded-xl border border-[#48d2ff]/60 bg-[#1a1d22]/90 p-3 sm:w-80"
                  >
                    <div className="size-14 shrink-0 overflow-hidden rounded-lg bg-white/5">
                      <WrappedArtwork
                        src={rec.coverUrl}
                        alt={rec.title}
                        className="size-full"
                      />
                    </div>
                    <div className="min-w-0 flex-1">
                      <p className="truncate text-[11px] text-white/70">
                        {rec.tag}
                      </p>
                      <p className="mt-0.5 truncate text-sm font-extrabold text-white">
                        {rec.title}
                      </p>
                    </div>
                  </div>
                ))}
              </WrappedCarousel>
            </div>
          </div>
        </SlideFrame>

        {/* 7. HOW IT PLAYED OUT_ (12-Month Grid) */}
        <SlideFrame
          index={6}
          theme="shards"
          setRef={setSlideRef(6)}
          onNext={() => jumpToSlide(7)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>HOW IT PLAYED OUT_</WrappedSectionHeading>
            <div className="mt-6 grid w-full max-w-md grid-cols-3 gap-2 sm:max-w-lg sm:grid-cols-4 sm:gap-2.5">
              {data.months.map((m, idx) => (
                <button
                  key={m.month}
                  type="button"
                  onClick={() => jumpToMonth(idx)}
                  className="group overflow-hidden rounded-xs border border-white/10 bg-[#1c1f24] text-left transition hover:scale-[1.03] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#b5f343]"
                >
                  <div className="aspect-square w-full overflow-hidden">
                    <WrappedArtwork
                      src={m.topGameCoverUrl}
                      alt={`${m.month}: ${m.topGameTitle}`}
                      className="size-full transition duration-300 group-hover:scale-105"
                    />
                  </div>
                  <div className="bg-[#b5f343] px-1.5 py-0.5 text-center text-[11px] font-bold text-[#0e1503]">
                    {m.shortLabel}
                  </div>
                </button>
              ))}
            </div>
            <p className="mt-6 text-center text-xs text-white/85 sm:text-sm">
              You showed up on{" "}
              <strong className="font-extrabold text-[#b5f343]">
                {data.activeDays} days
              </strong>
              . Your longest streak was{" "}
              <strong className="font-extrabold text-[#b5f343]">
                {data.longestStreakDays} days
              </strong>
              .
            </p>
          </div>
        </SlideFrame>

        {/* 8. YOUR MONTHLY BREAKDOWN_ */}
        <SlideFrame
          index={7}
          theme="shards"
          setRef={setSlideRef(7)}
          onNext={() => jumpToSlide(8)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>
              YOUR MONTHLY BREAKDOWN_
            </WrappedSectionHeading>
            <div className="mt-5 w-full md:mt-7">
              <WrappedCarousel
                label="Monthly breakdown"
                itemCount={data.months.length}
                showProgressBar
                progressColor="#96cb4b"
                activeIndexRef={monthlyCarouselJumpRef}
              >
                {data.months.map((m) => (
                  <div
                    key={m.month}
                    role="group"
                    aria-roledescription="slide"
                    className="w-[17rem] shrink-0 snap-center sm:w-[19.5rem]"
                  >
                    <p className="mb-1.5 text-xs font-extrabold uppercase tracking-[0.08em] text-white sm:text-sm">
                      {m.month}
                    </p>
                    <div className="overflow-hidden rounded-2xl border border-[#96cb4b] bg-[#16191d] shadow-[0_14px_34px_rgba(0,0,0,0.55)]">
                      {/* Header visual */}
                      <div className="relative h-36 overflow-hidden sm:h-40">
                        <WrappedArtwork
                          src={m.topGameHeaderUrl}
                          alt={m.topGameTitle}
                          className="size-full object-cover"
                        />
                        <div className="absolute inset-0 bg-gradient-to-t from-[#16191d] via-black/45 to-black/15" />
                        <div className="absolute inset-x-3 bottom-3 flex items-end gap-2.5">
                          <div className="size-12 shrink-0 overflow-hidden rounded-md border border-white/20 bg-black/50">
                            <WrappedArtwork
                              src={m.topGameCoverUrl}
                              alt=""
                              className="size-full"
                            />
                          </div>
                          <div className="min-w-0 flex-1">
                            <p className="text-[10px] font-medium text-white/75">
                              Your top game
                            </p>
                            <p className="line-clamp-2 text-xs font-extrabold leading-tight text-white">
                              {m.topGameTitle}
                            </p>
                          </div>
                          <span className="shrink-0 text-xs font-bold tabular-nums text-white/90">
                            {m.topGameHours}h
                          </span>
                        </div>
                      </div>

                      {/* Monthly stat rows */}
                      <div className="space-y-2.5 px-4 pt-2 pb-4 text-xs">
                        <div className="flex items-center justify-between text-white/85">
                          <span>Total Hours Played</span>
                          <span className="font-bold tabular-nums text-white">
                            {m.totalHours}
                          </span>
                        </div>
                        <div className="flex items-center justify-between text-white/85">
                          <span>Games Played</span>
                          <span className="font-bold tabular-nums text-white">
                            {m.gamesPlayed}
                          </span>
                        </div>
                        <div className="flex items-center justify-between text-white/85">
                          <span>Trophies Earned</span>
                          <span className="font-bold tabular-nums text-white">
                            {m.trophiesEarned}
                          </span>
                        </div>

                        <div className="grid grid-cols-4 gap-1 border-t border-white/10 pt-3">
                          {trophyTiers.map((tier) => (
                            <div
                              key={tier}
                              className="flex flex-col items-center gap-1"
                            >
                              <TrophyTierIcon type={tier} size={22} />
                              <span className="text-xs font-bold tabular-nums text-white">
                                {m[tier]}
                              </span>
                            </div>
                          ))}
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </WrappedCarousel>
            </div>
            <p className="mt-4 text-center text-xs text-white/75">
              Every month had its own story.
            </p>
          </div>
        </SlideFrame>

        {/* 9. TROPHIES HAPPENED_ */}
        <SlideFrame
          index={8}
          theme="glitch"
          setRef={setSlideRef(8)}
          onNext={() => jumpToSlide(9)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>TROPHIES HAPPENED_</WrappedSectionHeading>
            <div className="mt-8 grid w-full max-w-2xl grid-cols-1 items-center justify-items-center gap-8 md:mt-12 md:grid-cols-2 md:gap-10">
              {/* 4 repo trophy PNGs lined up in PlayStation showcase order */}
              <div className="flex items-end justify-center -space-x-2">
                {trophyTiers.map((tier) => (
                  <img
                    key={tier}
                    src={trophyTierSrc(tier)}
                    alt={tier}
                    className={cn(
                      "object-contain drop-shadow-[0_14px_26px_rgba(0,0,0,0.65)]",
                      tier === "platinum"
                        ? "z-40 size-24 sm:size-28"
                        : tier === "gold"
                          ? "z-30 size-20 sm:size-24"
                          : tier === "silver"
                            ? "z-20 size-18 sm:size-22"
                            : "z-10 size-16 sm:size-20",
                    )}
                  />
                ))}
              </div>

              <div className="text-center md:text-left">
                <p className="text-base font-bold text-white sm:text-lg">
                  You earned
                </p>
                <p className="mt-1 text-6xl font-black leading-none tracking-tight text-[#d346ff] sm:text-7xl">
                  {data.totalTrophies}
                </p>
                <p className="mt-2 text-lg font-bold text-white sm:text-xl">
                  of them!
                </p>
              </div>
            </div>

            <div className="mt-10 flex flex-col items-center gap-2 text-center text-xs text-white/85 sm:mt-14 sm:text-sm">
              <WrappedLevelStar size={28} />
              <p>
                And your trophy level increased to{" "}
                <strong className="font-extrabold text-[#d346ff]">
                  {data.level}
                </strong>
              </p>
            </div>
          </div>
        </SlideFrame>

        {/* 10. YOU EARNED THEM_ */}
        <SlideFrame
          index={9}
          theme="waves"
          setRef={setSlideRef(9)}
          onNext={() => jumpToSlide(10)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>YOU EARNED THEM_</WrappedSectionHeading>
            <div className="mt-8 grid w-full max-w-xl grid-cols-1 items-center gap-8 sm:mt-12 sm:grid-cols-2">
              <div className="flex items-center justify-center gap-4">
                <img
                  src={trophyTierSrc("platinum")}
                  alt="Platinum"
                  className="size-28 object-contain drop-shadow-[0_14px_30px_rgba(0,0,0,0.6)] sm:size-32"
                />
                <div>
                  <p className="text-4xl font-black leading-none tabular-nums text-white sm:text-5xl">
                    +{data.trophiesByTier.platinum}
                  </p>
                  <p className="mt-1.5 text-sm font-bold text-white/85">
                    Platinum
                  </p>
                </div>
              </div>

              <div className="mx-auto space-y-4 sm:mx-0">
                {(["gold", "silver", "bronze"] as const).map((tier) => (
                  <div key={tier} className="flex items-center gap-4">
                    <img
                      src={trophyTierSrc(tier)}
                      alt={tier}
                      className="size-14 object-contain drop-shadow-lg"
                    />
                    <div>
                      <p className="text-xl font-black tabular-nums text-white sm:text-2xl">
                        +{data.trophiesByTier[tier].toLocaleString()}
                      </p>
                      <p className="text-xs font-semibold capitalize text-white/75">
                        {tier}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <p className="mt-10 text-center text-xs text-white/85 sm:mt-14 sm:text-sm">
              Your trophy collection grew by{" "}
              <strong className="font-extrabold text-[#d346ff]">
                {data.trophyGrowthPercent}%
              </strong>{" "}
              this year.
            </p>
          </div>
        </SlideFrame>

        {/* 11. REMEMBER THE MOMENTS_ (Trophy Milestones) */}
        <SlideFrame
          index={10}
          theme="waves"
          setRef={setSlideRef(10)}
          onNext={() => jumpToSlide(11)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>REMEMBER THE MOMENTS_</WrappedSectionHeading>
            <div className="mt-5 w-full md:mt-7">
              <WrappedCarousel
                label="Trophy milestones"
                itemCount={data.milestones.length}
                showProgressBar
                progressColor="#9639c8"
              >
                {data.milestones.map((m) => (
                  <div
                    key={`${m.badge}-${m.trophyName}`}
                    role="group"
                    aria-roledescription="slide"
                    className="w-[16.5rem] shrink-0 snap-center sm:w-[18.5rem]"
                  >
                    <p className="mb-1.5 text-xs font-extrabold uppercase tracking-[0.08em] text-white sm:text-sm">
                      {m.badge}
                    </p>
                    <div className="overflow-hidden rounded-2xl border border-[#9639c8] bg-[#16191d] shadow-[0_14px_34px_rgba(0,0,0,0.55)]">
                      <div className="relative aspect-[1/0.92] w-full overflow-hidden">
                        <WrappedArtwork
                          src={m.coverUrl}
                          alt={m.gameTitle}
                          className="size-full"
                        />
                        <div className="absolute inset-0 bg-gradient-to-t from-black/85 via-transparent to-black/15" />
                        <span className="absolute bottom-3 left-3.5 text-xs font-bold text-white">
                          {m.date}
                        </span>
                        <img
                          src={trophyTierSrc(m.tier)}
                          alt={m.tier}
                          className="absolute bottom-2.5 right-3 size-11 object-contain drop-shadow-lg"
                        />
                      </div>

                      <div className="flex items-start gap-3 px-3.5 py-3">
                        <div className="grid size-11 shrink-0 place-items-center rounded-md border border-white/15 bg-white/5">
                          <TrophyTierIcon type={m.tier} size={24} />
                        </div>
                        <div className="min-w-0 flex-1">
                          <p className="truncate text-xs font-extrabold text-white">
                            {m.trophyName}
                          </p>
                          <p className="mt-0.5 line-clamp-2 text-[11px] leading-snug text-white/70">
                            {m.trophyDetail}
                          </p>
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </WrappedCarousel>
            </div>
            <p className="mt-4 max-w-md text-center text-xs leading-relaxed text-white/85">
              You hit{" "}
              <strong className="font-extrabold text-white">
                {data.milestonesCount}
              </strong>{" "}
              trophy milestones this year. Your biggest trophy haul was in{" "}
              <strong className="font-bold text-[#c64dff]">
                {data.biggestHaulGame}
              </strong>
              .
            </p>
          </div>
        </SlideFrame>

        {/* 12. YOUR TOP GAME HALL OF FAME_ */}
        <SlideFrame
          index={11}
          theme="dots"
          setRef={setSlideRef(11)}
          onNext={() => jumpToSlide(12)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>
              YOUR TOP GAME HALL OF FAME_
            </WrappedSectionHeading>
            <div className="mt-7 flex max-w-xl flex-wrap items-start justify-center gap-2.5 sm:mt-10 sm:gap-3">
              {data.hallOfFame.map((entry) => (
                <div
                  key={entry.year}
                  className="w-24 overflow-hidden rounded-xs border border-white/10 bg-[#1a1d24] shadow-lg sm:w-28"
                >
                  <div className="aspect-square w-full overflow-hidden">
                    <WrappedArtwork
                      src={entry.coverUrl}
                      alt={`${entry.year}: ${entry.title}`}
                      className="size-full"
                    />
                  </div>
                  <div className="bg-[#69d9f5] py-0.5 text-center text-xs font-extrabold tabular-nums text-[#041d2b]">
                    {entry.year}
                  </div>
                </div>
              ))}
            </div>
            <p className="mt-7 text-center text-xs text-white/85 sm:mt-10 sm:text-sm">
              You&apos;ve been crushing it since{" "}
              <strong className="font-extrabold text-[#69d9f5]">
                {data.joinedYear}
              </strong>
              !
            </p>
          </div>
        </SlideFrame>

        {/* 13. COMMUNITY DATA FOUND_ */}
        <SlideFrame
          index={12}
          theme="dots"
          setRef={setSlideRef(12)}
          onNext={() => jumpToSlide(13)}
        >
          <div className="flex w-full flex-col items-center">
            <WrappedSectionHeading>COMMUNITY DATA FOUND_</WrappedSectionHeading>
            <div className="mt-7 w-full md:mt-10">
              <WrappedCarousel
                label="Community highlights"
                itemCount={data.community.length}
                showProgressBar
                progressColor="#a9f042"
              >
                {data.community.map((item) => (
                  <div
                    key={item.gameTitle}
                    role="group"
                    aria-roledescription="slide"
                    className="relative w-[19rem] shrink-0 snap-center pb-4 pr-4 sm:w-[29rem] sm:pb-6 sm:pr-6"
                  >
                    <div className="absolute bottom-0 right-0 left-5 top-5 rounded-xs bg-[#b4f43c]" />
                    <div className="relative aspect-[16/10] w-full overflow-hidden rounded-xs border border-white/15 bg-[#12151c] shadow-2xl">
                      <WrappedArtwork
                        src={item.imageUrl}
                        alt={item.gameTitle}
                        className="size-full"
                      />
                      <div className="absolute inset-0 bg-gradient-to-t from-black/90 via-black/35 to-transparent" />
                      <div className="absolute inset-x-4 bottom-4 sm:inset-x-6 sm:bottom-5">
                        <p className="text-xs font-bold text-white/90 sm:text-sm">
                          {item.lead}
                        </p>
                        <p className="mt-0.5 text-4xl font-black leading-none tracking-tight text-[#b4f43c] sm:text-5xl">
                          {item.headline}
                        </p>
                        <p className="mt-1.5 text-xs font-bold text-white sm:text-sm">
                          {item.detail}{" "}
                          <span className="text-white/80">{item.gameTitle}</span>
                        </p>
                      </div>
                    </div>
                  </div>
                ))}
              </WrappedCarousel>
            </div>
          </div>
        </SlideFrame>

        {/* 14. THANK YOU */}
        <SlideFrame
          index={13}
          theme="outro"
          outroUrl={data.outroBackdropUrl}
          hideNext
          setRef={setSlideRef(13)}
          onNext={() => jumpToSlide(0)}
        >
          <div className="flex flex-col items-center text-center">
            <h2 className="text-4xl font-black uppercase tracking-[0.06em] text-white drop-shadow-[0_6px_24px_rgba(0,0,0,0.6)] sm:text-5xl">
              THANK YOU
            </h2>
            <p className="mt-3 max-w-sm text-sm text-white/80">
              Previewing SaveState {data.year} Wrap-Up with demo stats.
            </p>
            <div className="mt-8 flex flex-wrap items-center justify-center gap-3">
              <button
                type="button"
                onClick={() => jumpToSlide(0)}
                className="inline-flex h-11 items-center gap-2 rounded-full bg-white px-5 text-sm font-bold text-[#121212] shadow-lg transition hover:scale-105 active:scale-95"
              >
                <RotateCcw className="size-4" />
                Replay from start
              </button>
              <Link
                to="/stats"
                className="inline-flex h-11 items-center rounded-full border border-white/25 bg-black/45 px-5 text-sm font-semibold text-white backdrop-blur-md transition hover:bg-black/70"
              >
                Back to Stats
              </Link>
            </div>
          </div>
        </SlideFrame>
      </div>

      {/* Slide 5 Interactive Game Detail Modal */}
      {selectedGame ? (
        <div
          className="fixed inset-0 z-50 grid place-items-center bg-black/75 p-4 backdrop-blur-xs"
          onClick={() => setSelectedGame(null)}
        >
          <div
            role="dialog"
            aria-modal="true"
            aria-label={selectedGame.title}
            className="w-full max-w-lg overflow-hidden rounded-2xl border border-white/15 bg-[#16191e] shadow-2xl"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="relative aspect-[16/10] w-full overflow-hidden bg-black">
              <WrappedArtwork
                src={selectedGame.headerUrl}
                alt={selectedGame.title}
                className="size-full"
              />
              <button
                type="button"
                aria-label="Close details"
                onClick={() => setSelectedGame(null)}
                className="absolute right-3 top-3 grid size-8 place-items-center rounded-full bg-white text-[#121212] shadow-md transition hover:scale-105"
              >
                <X className="size-4 stroke-[2.5]" />
              </button>
            </div>

            <div className="p-5 sm:p-6">
              <h3 className="text-lg font-extrabold text-white sm:text-xl">
                {selectedGame.title}
              </h3>
              <dl className="mt-5 space-y-3.5 text-sm">
                <div className="flex items-center justify-between border-b border-white/10 pb-2.5">
                  <dt className="text-white/75">Play time</dt>
                  <dd className="font-extrabold tabular-nums text-[#48d2ff]">
                    {selectedGame.hours}
                  </dd>
                </div>
                <div className="flex items-center justify-between border-b border-white/10 pb-2.5">
                  <dt className="text-white/75">Gaming Sessions</dt>
                  <dd className="font-extrabold tabular-nums text-[#48d2ff]">
                    {selectedGame.sessions}
                  </dd>
                </div>
                <div className="flex items-center justify-between">
                  <dt className="text-white/75">Trophies Earned</dt>
                  <dd className="font-extrabold tabular-nums text-[#48d2ff]">
                    {selectedGame.trophiesEarned}
                  </dd>
                </div>
              </dl>
            </div>
          </div>
        </div>
      ) : null}
    </div>
  );
}
