import { type WrappedData, type WrappedSlideId, type WrappedTopGame } from "@/lib/wrapped-derived";
import { type WrappedPalette } from "@/lib/wrapped-palette";
import { CoverSlide } from "./slides/cover-slide";
import { LookingBackSlide } from "./slides/looking-back-slide";
import { MostPlayedSlide } from "./slides/most-played-slide";
import { TopDetailsSlide } from "./slides/top-details-slide";
import { HallOfFameSlide } from "./slides/hall-of-fame-slide";
import { TopGenresSlide } from "./slides/top-genres-slide";
import { YearHappenedSlide } from "./slides/year-happened-slide";
import { YearGridSlide } from "./slides/year-grid-slide";
import { MonthlyBreakdownSlide } from "./slides/monthly-breakdown-slide";
import { RhythmSlide } from "./slides/rhythm-slide";
import { TrophiesHappenedSlide } from "./slides/trophies-happened-slide";
import { TrophyTiersSlide } from "./slides/trophy-tiers-slide";
import { TrophyHighlightsSlide } from "./slides/trophy-highlights-slide";
import { ThankYouSlide } from "./slides/thank-you-slide";

const ACCENT_TRIAD = [
  {
    accent: "var(--w-accent-a)",
    onAccent: "var(--w-on-accent-a)",
    heroAccent: "var(--w-hero-accent-a)",
  },
  {
    accent: "var(--w-accent-b)",
    onAccent: "var(--w-on-accent-b)",
    heroAccent: "var(--w-hero-accent-b)",
  },
  {
    accent: "var(--w-accent-c)",
    onAccent: "var(--w-on-accent-c)",
    heroAccent: "var(--w-hero-accent-c)",
  },
] as const;

export function WrappedSlideBody({
  id,
  slideIndex,
  data,
  palette,
  seen,
  resetKey,
  showHint,
  isTouchDevice,
  onSelectGame,
  onSelectMonth,
  onMonthlyReady,
  onReplay,
  onSelectYear,
}: {
  id: WrappedSlideId;
  slideIndex: number;
  data: WrappedData;
  palette: WrappedPalette;
  seen: boolean;
  resetKey: string;
  showHint: boolean;
  isTouchDevice: boolean;
  onSelectGame: (game: WrappedTopGame) => void;
  onSelectMonth: (monthIdx: number) => void;
  onMonthlyReady: (fn: (idx: number) => void) => void;
  onReplay: () => void;
  onSelectYear?: (year: number) => void;
}) {
  const roleIdx =
    (data.yearTheme.accentOrder[slideIndex % 3] ?? slideIndex) % 3;
  const role = ACCENT_TRIAD[Math.abs(roleIdx) % 3]!;

  switch (id) {
    case "cover":
      return (
        <CoverSlide
          data={data}
          seen={seen}
          showHint={showHint}
          isTouchDevice={isTouchDevice}
        />
      );
    case "looking-back":
      return (
        <LookingBackSlide
          data={data}
          seen={seen}
          resetKey={resetKey}
          heroAccent={role.heroAccent}
        />
      );
    case "most-played":
      return (
        <MostPlayedSlide
          data={data}
          seen={seen}
          resetKey={resetKey}
          accent={role.accent}
          onAccent={role.onAccent}
        />
      );
    case "top-details":
      return (
        <TopDetailsSlide
          data={data}
          seen={seen}
          accent={role.accent}
          onAccent={role.onAccent}
          heroAccent={role.heroAccent}
          onSelectGame={onSelectGame}
        />
      );
    case "hall-of-fame":
      return (
        <HallOfFameSlide
          data={data}
          seen={seen}
          accent={role.accent}
          onAccent={role.onAccent}
          onSelectYear={onSelectYear}
        />
      );
    case "top-genres":
      return <TopGenresSlide data={data} seen={seen} accent={role.accent} />;
    case "year-happened":
      return (
        <YearHappenedSlide
          data={data}
          seen={seen}
          resetKey={resetKey}
          heroAccent={role.heroAccent}
        />
      );
    case "how-it-played-out":
      return (
        <YearGridSlide
          data={data}
          seen={seen}
          accent={role.accent}
          onAccent={role.onAccent}
          onSelectMonth={onSelectMonth}
        />
      );
    case "monthly-breakdown":
      return (
        <MonthlyBreakdownSlide
          data={data}
          seen={seen}
          accent={role.accent}
          onCarouselReady={onMonthlyReady}
        />
      );
    case "your-rhythm":
      return <RhythmSlide data={data} seen={seen} accent={role.accent} />;
    case "trophies-happened":
      return (
        <TrophiesHappenedSlide
          data={data}
          seen={seen}
          resetKey={resetKey}
          heroAccent={role.heroAccent}
        />
      );
    case "you-earned-them":
      return (
        <TrophyTiersSlide
          data={data}
          seen={seen}
          resetKey={resetKey}
          accent={role.accent}
        />
      );
    case "remember-moments":
      return (
        <TrophyHighlightsSlide
          data={data}
          seen={seen}
          accent={role.accent}
        />
      );
    case "thank-you":
      return (
        <ThankYouSlide
          data={data}
          palette={palette}
          seen={seen}
          heroAccent={role.heroAccent}
          onReplay={onReplay}
        />
      );
  }
}
