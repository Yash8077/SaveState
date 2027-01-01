import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../models/artwork_resolver.dart';
import '../../models/types.dart';
import '../open_game.dart';
import 'expressive_motion.dart';

class GameCardWidget extends StatefulWidget {
  final CatalogGame game;

  const GameCardWidget({
    super.key,
    required this.game,
  });

  @override
  State<GameCardWidget> createState() => _GameCardWidgetState();
}

class _GameCardWidgetState extends State<GameCardWidget> {
  static int _nextHeroSeq = 0;
  late final String _heroTag = 'gc-${_nextHeroSeq++}-${widget.game.id}';

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final disabled = expressiveAnimationsDisabled(context);

    final artwork = resolveGameArtwork(
      coverUrl: game.coverUrl,
      headerUrl: game.headerUrl,
      capsuleUrl: game.capsuleUrl,
      catalogId: game.id,
    );
    final coverUrl = artwork.coverUrl;
    BoxFit fitFor(String url) =>
        isLandscapeArt(url) ? BoxFit.contain : BoxFit.cover;

    Widget missingArt(Color bg) => Container(
          color: bg,
          child: Center(
            child: Icon(
              Icons.videogame_asset_outlined,
              color: cs.onSurfaceVariant,
              size: 32,
            ),
          ),
        );

    final radius = BorderRadius.circular(16);

    final coverImage = coverUrl != null && coverUrl.isNotEmpty
        ? CachedNetworkImage(
            imageUrl: coverUrl,
            fit: fitFor(coverUrl),
            memCacheWidth: 360,
            fadeInDuration: disabled
                ? Duration.zero
                : const Duration(milliseconds: 220),
            placeholder: (_, __) => const ExpressiveImagePlaceholder(),
            errorWidget: (context, url, error) {
              final fallbacks = artwork.coverCandidates
                  .where((u) => u != url)
                  .toList(growable: false);
              final next = fallbacks.isEmpty ? null : fallbacks.first;
              if (next != null) {
                return CachedNetworkImage(
                  imageUrl: next,
                  fit: fitFor(next),
                  errorWidget: (context, failed, __) {
                    final remaining = fallbacks
                        .where((u) => u != failed)
                        .toList(growable: false);
                    if (remaining.isNotEmpty) {
                      return CachedNetworkImage(
                        imageUrl: remaining.first,
                        fit: fitFor(remaining.first),
                        errorWidget: (context, _, ___) =>
                            missingArt(cs.surfaceContainerHighest),
                      );
                    }
                    return missingArt(cs.surfaceContainerHighest);
                  },
                );
              }
              return missingArt(cs.surfaceContainerHighest);
            },
          )
        : missingArt(cs.surfaceContainerHighest);

    final heroCover = AspectRatio(
      aspectRatio: 3 / 4,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: _heroTag,
              createRectTween: coverHeroRectTween,
              flightShuttleBuilder: coverHeroFlightShuttle(
                cardRadius: radius,
                detailsRadius: BorderRadius.circular(14),
              ),
              child: coverImage,
            ),
            if (game.metacritic != null)
              RatingBadge(score: game.metacritic!),
          ],
        ),
      ),
    );

    return SizedBox(
      width: 130,
      child: ExpressivePressable(
        pressedScale: 0.955,
        haptic: true,
        onTap: () => openGame(context, game, heroTag: _heroTag),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            heroCover,
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
              child: Text(
                game.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RatingBadge extends StatelessWidget {
  final int score;
  final Color? accent;
  final Color? onAccent;

  const RatingBadge({
    super.key,
    required this.score,
    this.accent,
    this.onAccent,
  });

  static String labelFor(int score) {
    final ten = score > 10 ? score / 10.0 : score.toDouble();
    return ten.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = accent ?? cs.primary;
    final fg = onAccent ?? cs.onPrimary;
    return Positioned(
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 4, 8, 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, size: 13, color: fg),
            const SizedBox(width: 3),
            Text(
              labelFor(score),
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
