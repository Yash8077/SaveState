import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/wrapped_demo.dart';
import '../../models/wrapped_derived.dart';
import 'slides/cover_slide.dart';
import 'slides/hall_of_fame_slide.dart';
import 'slides/looking_back_slide.dart';
import 'slides/trophy_highlights_slide.dart';
import 'slides/monthly_breakdown_slide.dart';
import 'slides/most_played_slide.dart';
import 'slides/rhythm_slide.dart';
import 'slides/thank_you_slide.dart';
import 'slides/top_details_slide.dart';
import 'slides/top_genres_slide.dart';
import 'slides/trophies_happened_slide.dart';
import 'slides/trophy_tiers_slide.dart';
import 'slides/year_grid_slide.dart';
import 'slides/year_happened_slide.dart';
import 'wrapped_backdrop.dart';
import 'wrapped_palette.dart';
import 'wrapped_poster.dart';
import 'wrapped_tokens.dart';

(String, WrappedStageTheme) wrappedSlideMeta(WrappedSlideId id) => switch (id) {
      WrappedSlideId.cover => ('Cover', WrappedStageTheme.cobalt),
      WrappedSlideId.lookingBack => ('Looking Back', WrappedStageTheme.glitch),
      WrappedSlideId.mostPlayed => ('Most Played', WrappedStageTheme.dots),
      WrappedSlideId.topDetails => ('Top Details', WrappedStageTheme.dots),
      WrappedSlideId.hallOfFame => ('Through the Years', WrappedStageTheme.dots),
      WrappedSlideId.topGenres => ('Top Genres', WrappedStageTheme.dots),
      WrappedSlideId.yearHappened => ('Hours Played', WrappedStageTheme.glitch),
      WrappedSlideId.howItPlayedOut => ('Year Grid', WrappedStageTheme.shards),
      WrappedSlideId.monthlyBreakdown => ('Monthly', WrappedStageTheme.shards),
      WrappedSlideId.yourRhythm => ('Your Rhythm', WrappedStageTheme.dots),
      WrappedSlideId.trophiesHappened => (
          'Trophies Happened',
          WrappedStageTheme.glitch,
        ),
      WrappedSlideId.youEarnedThem => ('Trophy Tiers', WrappedStageTheme.waves),
      WrappedSlideId.rememberMoments => ('Highlights', WrappedStageTheme.waves),
      WrappedSlideId.thankYou => ('Thank You', WrappedStageTheme.outro),
    };

void showWrappedGameDetailDialog(
  BuildContext context, {
  required WrappedData data,
  required WrappedTopGame game,
  required WrappedPalette palette,
}) {
  final pct = game.pctOfTotal > 0
      ? game.pctOfTotal
      : computeSharePct(game.hours, data.totals.hours);
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.75),
    builder: (ctx) => Dialog(
      backgroundColor: palette.panelHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WrappedPoster(
                    title: game.title,
                    coverUrl: game.coverUrl,
                    showTitle: false,
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: IconButton(
                      tooltip: 'Close game details',
                      onPressed: () => Navigator.of(ctx).pop(),
                      constraints: const BoxConstraints(
                        minWidth: WrappedMotionTokens.minTapTarget,
                        minHeight: WrappedMotionTokens.minTapTarget,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: palette.panelHigh,
                        foregroundColor: palette.text,
                        side: BorderSide(color: palette.border),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _detailRow(palette, 'Play time', '${game.hours}h ($pct%)'),
                  if (game.sessions != null) ...[
                    Divider(color: palette.border, height: 18),
                    _detailRow(palette, 'Gaming Sessions', '${game.sessions}'),
                  ],
                  if (data.hasTrophies && game.trophies != null) ...[
                    Divider(color: palette.border, height: 18),
                    _detailRow(palette, 'Trophies Earned', '${game.trophies}'),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        final id = game.catalogId;
                        if (id != null && id.isNotEmpty) {
                          context.push('/game/$id');
                        } else {
                          // Use go() because /discover lives inside ShellRoute while /wrapped is on _rootKey.
                          final q = game.title
                              .replaceAll(RegExp(r'[™®]'), '')
                              .trim();
                          context.go('/discover?q=${Uri.encodeComponent(q)}');
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.accentA,
                        foregroundColor: palette.onAccentA,
                      ),
                      icon: Icon(
                        game.catalogId != null && game.catalogId!.isNotEmpty
                            ? Icons.open_in_new_rounded
                            : Icons.search_rounded,
                        size: 18,
                      ),
                      label: Text(
                        game.catalogId != null && game.catalogId!.isNotEmpty
                            ? 'Open game'
                            : 'Search in Discover',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _detailRow(WrappedPalette p, String label, String val) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: p.textMuted, fontSize: 14)),
        Text(
          val,
          style: TextStyle(
            color: p.accentA,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );

Widget buildWrappedSlideBody({
  required WrappedSlideId id,
  required WrappedData data,
  required WrappedPalette palette,
  required bool active,
  required String resetToken,
  required bool showHint,
  required Color accentColor,
  required ValueChanged<WrappedTopGame> onSelectGame,
  required ValueChanged<int> onSelectMonth,
  required void Function(void Function(int idx) fn) onMonthlyReady,
  required VoidCallback onReplay,
  required VoidCallback onBack,
  ValueChanged<int>? onSelectYear,
}) {
  return switch (id) {
    WrappedSlideId.cover => CoverSlide(
        data: data,
        palette: palette,
        active: active,
        showHint: showHint,
        accentColor: accentColor,
        resetToken: resetToken,
      ),
    WrappedSlideId.lookingBack => LookingBackSlide(
        data: data,
        palette: palette,
        active: active,
        resetToken: resetToken,
        accentColor: accentColor,
      ),
    WrappedSlideId.mostPlayed => MostPlayedSlide(
        data: data,
        palette: palette,
        active: active,
        resetToken: resetToken,
        accentColor: accentColor,
      ),
    WrappedSlideId.topDetails => TopDetailsSlide(
        data: data,
        palette: palette,
        active: active,
        onSelectGame: onSelectGame,
        accentColor: accentColor,
        resetToken: resetToken,
      ),
    WrappedSlideId.hallOfFame => HallOfFameSlide(
        data: data,
        palette: palette,
        active: active,
        accentColor: accentColor,
        resetToken: resetToken,
        onSelectYear: onSelectYear,
      ),
    WrappedSlideId.topGenres => TopGenresSlide(
        data: data,
        palette: palette,
        active: active,
        resetToken: resetToken,
        accentColor: accentColor,
      ),
    WrappedSlideId.yearHappened => YearHappenedSlide(
        data: data,
        palette: palette,
        active: active,
        resetToken: resetToken,
        accentColor: accentColor,
      ),
    WrappedSlideId.howItPlayedOut => YearGridSlide(
        data: data,
        palette: palette,
        active: active,
        onSelectMonth: onSelectMonth,
        accentColor: accentColor,
        resetToken: resetToken,
      ),
    WrappedSlideId.monthlyBreakdown => MonthlyBreakdownSlide(
        data: data,
        palette: palette,
        active: active,
        onCarouselReady: onMonthlyReady,
        accentColor: accentColor,
        resetToken: resetToken,
      ),
    WrappedSlideId.yourRhythm => RhythmSlide(
        data: data,
        palette: palette,
        active: active,
        accentColor: accentColor,
        resetToken: resetToken,
      ),
    WrappedSlideId.trophiesHappened => TrophiesHappenedSlide(
        data: data,
        palette: palette,
        active: active,
        resetToken: resetToken,
        accentColor: accentColor,
      ),
    WrappedSlideId.youEarnedThem => TrophyTiersSlide(
        data: data,
        palette: palette,
        active: active,
        resetToken: resetToken,
        accentColor: accentColor,
      ),
    WrappedSlideId.rememberMoments => TrophyHighlightsSlide(
        data: data,
        palette: palette,
        active: active,
        accentColor: accentColor,
        resetToken: resetToken,
      ),
    WrappedSlideId.thankYou => ThankYouSlide(
        data: data,
        palette: palette,
        active: active,
        onReplay: onReplay,
        onBack: onBack,
        accentColor: accentColor,
        resetToken: resetToken,
      ),
  };
}
