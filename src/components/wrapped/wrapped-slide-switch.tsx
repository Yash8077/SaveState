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
import { MilestonesSlide } from "./slides/milestones-slide";
import { ThankYouSlide } from "./slides/thank-you-slide";

export function WrappedSlideBody({
  id,
  data,
  palette,
  active,
  resetKey,
  showHint,
  isTouchDevice,
  onSelectGame,
  onSelectMonth,
  onMonthlyReady,
  onReplay,
}: {
  id: WrappedSlideId;
  data: WrappedData;
  palette: WrappedPalette;
  active: boolean;
  resetKey: string;
  showHint: boolean;
  isTouchDevice: boolean;
  onSelectGame: (game: WrappedTopGame) => void;
  onSelectMonth: (monthIdx: number) => void;
  onMonthlyReady: (fn: (idx: number) => void) => void;
  onReplay: () => void;
}) {
  switch (id) {
    case "cover":
      return (
        <CoverSlide
          data={data}
          active={active}
          showHint={showHint}
          isTouchDevice={isTouchDevice}
        />
      );
    case "looking-back":
      return (
        <LookingBackSlide data={data} active={active} resetKey={resetKey} />
      );
    case "most-played":
      return (
        <MostPlayedSlide data={data} active={active} resetKey={resetKey} />
      );
    case "top-details":
      return (
        <TopDetailsSlide
          data={data}
          active={active}
          onSelectGame={onSelectGame}
        />
      );
    case "hall-of-fame":
      return <HallOfFameSlide data={data} active={active} />;
    case "top-genres":
      return <TopGenresSlide data={data} active={active} />;
    case "year-happened":
      return (
        <YearHappenedSlide data={data} active={active} resetKey={resetKey} />
      );
    case "how-it-played-out":
      return (
        <YearGridSlide
          data={data}
          active={active}
          onSelectMonth={onSelectMonth}
        />
      );
    case "monthly-breakdown":
      return (
        <MonthlyBreakdownSlide
          data={data}
          active={active}
          onCarouselReady={onMonthlyReady}
        />
      );
    case "your-rhythm":
      return <RhythmSlide data={data} active={active} />;
    case "trophies-happened":
      return (
        <TrophiesHappenedSlide
          data={data}
          active={active}
          resetKey={resetKey}
        />
      );
    case "you-earned-them":
      return (
        <TrophyTiersSlide data={data} active={active} resetKey={resetKey} />
      );
    case "remember-moments":
      return <MilestonesSlide data={data} active={active} />;
    case "thank-you":
      return (
        <ThankYouSlide
          data={data}
          palette={palette}
          active={active}
          onReplay={onReplay}
        />
      );
  }
}
