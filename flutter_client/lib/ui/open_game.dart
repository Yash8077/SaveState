import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/types.dart';
import '../services/api_client.dart';

/// Optional route payload carrying both a preview game and a unique Hero tag
/// so duplicate appearances across rails never collide during transitions.
class GameRouteArgs {
  final CatalogGame? preview;
  final String? heroTag;

  const GameRouteArgs({this.preview, this.heroTag});
}

void openGame(BuildContext context, CatalogGame game, {String? heroTag}) {
  context.read<ApiClient>().prefetchGameDetails(game.id);
  context.push(
    '/game/${game.id}',
    extra: GameRouteArgs(preview: game, heroTag: heroTag),
  );
}

void openGameId(
  BuildContext context,
  String id, {
  String? title,
  String? coverUrl,
  String? headerUrl,
  String? heroTag,
}) {
  final preview = title == null
      ? null
      : CatalogGame(
          id: id,
          title: title,
          coverUrl: coverUrl,
          headerUrl: headerUrl,
        );
  context.read<ApiClient>().prefetchGameDetails(id);
  context.push(
    '/game/$id',
    extra: GameRouteArgs(preview: preview, heroTag: heroTag),
  );
}
