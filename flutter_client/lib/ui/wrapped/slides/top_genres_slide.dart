import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class TopGenresSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;
  final Color? accentColor;

  const TopGenresSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    this.resetToken = '',
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final accent = accentColor ?? palette.accentB;
    final accents = [palette.accentA, palette.accentB, palette.accentC, palette.accentA];
    final icons = [
      Icons.shield_outlined,
      Icons.sports_esports_outlined,
      Icons.auto_awesome_outlined,
      Icons.explore_outlined,
    ];
    final leadGenre = data.genres.isNotEmpty ? data.genres.first : null;
    final second = data.genres.length > 1 ? data.genres[1] : null;
    final leadCover = leadGenre?.topGameCover ??
        (data.topGames.isNotEmpty ? data.topGames.first.coverUrl : null);
    final genrePctSum = data.genres.fold<int>(0, (s, g) => s + g.pct);
    final otherPct = (100 - genrePctSum).clamp(0, 100);
    String fmtGenre(String name) => name.replaceAll('/', ' / ');

    final heroSignature = Column(
      crossAxisAlignment:
          desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        WrappedTypeHeading(
          text: 'YOUR TOP GENRES',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
          textAlign: desktop ? TextAlign.left : TextAlign.center,
        ),
        if (leadGenre != null) ...[
          const SizedBox(height: 18),
          WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 0,
            fadeOnly: true,
            child: Container(
              height: desktop ? 340 : 210,
              width: double.infinity,
              decoration: BoxDecoration(
                color: palette.heroBg,
                borderRadius: BorderRadius.circular(24),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                  width: 1.2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                  WrappedPoster(
                    title: data.topGames.isNotEmpty
                        ? data.topGames.first.title
                        : leadGenre.name,
                    coverUrl: leadCover,
                    showTitle: false,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.65),
                          Colors.black.withValues(alpha: 0.92),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(desktop ? 24 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icons[0], size: 22, color: accent),
                            const SizedBox(width: 8),
                            Text(
                              'SIGNATURE GENRE',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: desktop ? 13 : 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          leadGenre.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: desktop ? 36 : 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${leadGenre.pct}% of your ${data.year} sessions${second != null ? ', followed by ${fmtGenre(second.name)} (${second.pct}%)' : ''}.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: desktop ? 15 : 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ),
            ),
          ),
        ],
      ],
    );

    final barsPanel = Container(
      padding: EdgeInsets.all(desktop ? 26 : 18),
      decoration: BoxDecoration(
        color: palette.panelHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < data.genres.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == data.genres.length - 1 ? 0 : 18,
              ),
              child: WrappedReveal(
                active: active,
                resetToken: resetToken,
                index: i + 1,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: desktop ? 44 : 36,
                          height: desktop ? 44 : 36,
                          foregroundDecoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: palette.border),
                          ),
                          child: WrappedPoster(
                            title: data.genres[i].name,
                            coverUrl: data.genres[i].topGameCover ??
                                (i < data.topGames.length
                                    ? data.topGames[i].coverUrl
                                    : null),
                            compact: true,
                            showTitle: false,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          icons[i % icons.length],
                          size: desktop ? 24 : 20,
                          color: accents[i % accents.length],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fmtGenre(data.genres[i].name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.text,
                              fontSize: desktop ? 20 : 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          '${data.genres[i].pct}%',
                          style: TextStyle(
                            color: accents[i % accents.length],
                            fontSize: desktop ? 20 : 15,
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    WrappedSpringBar(
                      fraction: (data.genres[i].pct / 100).clamp(0.05, 1.0),
                      active: active,
                      resetToken: resetToken,
                      color: accents[i % accents.length],
                      trackColor: palette.panel,
                      thickness: desktop ? 18 : 14,
                    ),
                  ],
                ),
              ),
            ),
          if (otherPct >= 3) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Other genres · $otherPct%',
                style: TextStyle(
                  color: palette.textMuted,
                  fontSize: desktop ? 13 : 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 5, child: heroSignature),
          const SizedBox(width: 36),
          Expanded(flex: 7, child: barsPanel),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        heroSignature,
        const SizedBox(height: 18),
        barsPanel,
      ],
    );
  }
}
