import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../models/wrapped_demo.dart';
import '../widgets/save_state_mark.dart';
import '../widgets/trophy_tier.dart';
import '../widgets/wrapped_visuals.dart';

class WrappedScreen extends StatefulWidget {
  const WrappedScreen({super.key});

  @override
  State<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends State<WrappedScreen> {
  final PageController _pageController = PageController();
  int _activeSlide = 0;
  void Function(int index)? _monthlyJump;

  static const _slideCount = 14;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToSlide(int index) {
    final target = index.clamp(0, _slideCount - 1);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _jumpToMonth(int monthIndex) {
    _jumpToSlide(7);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _monthlyJump?.call(monthIndex);
    });
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/stats');
    }
  }

  void _openGameDetail(WrappedTopGame game) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF16191E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withOpacity(0.14)),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    WrappedArtwork(
                      url: game.headerUrl,
                      fallbackLabel: game.title,
                    ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(ctx).pop(),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Color(0xFF121212),
                            ),
                          ),
                        ),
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
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _detailRow('Play time', '${game.hours}'),
                    const Divider(color: Colors.white12, height: 18),
                    _detailRow('Gaming Sessions', '${game.sessions}'),
                    const Divider(color: Colors.white12, height: 18),
                    _detailRow('Trophies Earned', '${game.trophiesEarned}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF48D2FF),
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = wrappedDemo2026;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _jumpToSlide(_activeSlide + 1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _jumpToSlide(_activeSlide - 1),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: const Color(0xFF070709),
          body: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: _slideCount,
                onPageChanged: (idx) => setState(() => _activeSlide = idx),
                itemBuilder: (context, index) => _buildSlide(index, data),
              ),
              SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _pillButton(
                            onTap: _leave,
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.arrow_back_rounded,
                                    size: 16, color: Colors.white),
                                SizedBox(width: 5),
                                Text(
                                  'Stats',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _pillBox(
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.auto_awesome,
                                    size: 14, color: Color(0xFF48D2FF)),
                                SizedBox(width: 5),
                                Text(
                                  'Demo Stats',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      _pillBox(
                        child: Text(
                          '${_activeSlide + 1} / $_slideCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillBox({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.16)),
      ),
      child: child,
    );
  }

  Widget _pillButton({required VoidCallback onTap, required Widget child}) {
    return Material(
      color: Colors.black.withOpacity(0.55),
      shape: StadiumBorder(
        side: BorderSide(color: Colors.white.withOpacity(0.16)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: child,
        ),
      ),
    );
  }

  Widget _slideScaffold({
    required int index,
    required WrappedStageTheme theme,
    String? outroUrl,
    bool hideNext = false,
    Widget? stageDecor,
    required Widget Function(bool isWide, double width, double height) builder,
  }) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WrappedBackdrop(theme: theme, outroUrl: outroUrl),
        if (stageDecor != null)
          Positioned.fill(child: IgnorePointer(child: stageDecor)),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 660 &&
                      constraints.maxWidth > constraints.maxHeight;
                  return Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              isWide ? 28 : 16,
                              48,
                              isWide ? 28 : 16,
                              12,
                            ),
                            child: builder(
                              isWide,
                              constraints.maxWidth,
                              constraints.maxHeight,
                            ),
                          ),
                        ),
                      ),
                      if (!hideNext)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14, top: 4),
                          child: Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            elevation: 6,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _jumpToSlide(index + 1),
                              child: const Padding(
                                padding: EdgeInsets.all(9),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 22,
                                  color: Color(0xFF121212),
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 18),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heading(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildSlide(int index, WrappedDemoData data) {
    switch (index) {
      case 0:
        return _buildCoverSlide(data);
      case 1:
        return _buildGamesSlide(data);
      case 2:
        return _buildHoursSlide(data);
      case 3:
        return _buildMostPlayedSlide(data);
      case 4:
        return _buildTopDetailsSlide(data);
      case 5:
        return _buildGenresSlide(data);
      case 6:
        return _buildYearGridSlide(data);
      case 7:
        return _buildMonthlySlide(data);
      case 8:
        return _buildTrophyTotalSlide(data);
      case 9:
        return _buildTrophyTiersSlide(data);
      case 10:
        return _buildMilestonesSlide(data);
      case 11:
        return _buildHallOfFameSlide(data);
      case 12:
        return _buildCommunitySlide(data);
      default:
        return _buildOutroSlide(data);
    }
  }

  Widget _buildCoverSlide(WrappedDemoData data) {
    Widget cornerTile(String url, bool wide) => ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            width: wide ? 156 : 108,
            height: wide ? 92 : 64,
            child: Opacity(
              opacity: 0.88,
              child: WrappedArtwork(url: url, fallbackLabel: ''),
            ),
          ),
        );

    return _slideScaffold(
      index: 0,
      theme: WrappedStageTheme.cobalt,
      stageDecor: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 58),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 660;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      cornerTile(data.coverArtTiles[0], wide),
                      cornerTile(data.coverArtTiles[3], wide),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
      builder: (isWide, width, height) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const SaveStateMark(size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            '${data.year} WRAP-UP',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: isWide ? 46 : 36,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: isWide ? 142 : 126,
            height: isWide ? 142 : 126,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.28),
                width: 3,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(data.avatarAsset, fit: BoxFit.cover),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                data.handle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 5),
              const Text(
                '+',
                style: TextStyle(
                  color: Color(0xFFF5C542),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Joined ${data.joinedYear}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              const WrappedLevelStar(size: 16),
              const SizedBox(width: 5),
              Text(
                'Level ${data.level}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGamesSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 1,
      theme: WrappedStageTheme.glitch,
      builder: (isWide, _, __) {
        final copy = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            const Text(
              'You played',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${data.gamesPlayed}',
              style: const TextStyle(
                color: Color(0xFF45D9FF),
                fontSize: 68,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
            const Text(
              'games',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('LOOKING BACK_'),
            SizedBox(height: isWide ? 36 : 24),
            if (isWide)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const WrappedMascotArt(),
                  const SizedBox(width: 48),
                  copy,
                ],
              )
            else ...[
              const WrappedMascotArt(),
              const SizedBox(height: 18),
              copy,
            ],
            SizedBox(height: isWide ? 40 : 28),
            const Icon(Icons.grid_view_rounded, color: Colors.white, size: 22),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                children: [
                  const TextSpan(text: 'and your collection kept growing with '),
                  TextSpan(
                    text: '${data.gamesAdded} titles',
                    style: const TextStyle(
                      color: Color(0xFF45D9FF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: ' added this year'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  Widget _buildHoursSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 2,
      theme: WrappedStageTheme.glitch,
      builder: (isWide, _, __) {
        final copy = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            const Text(
              'You put in',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${data.totalHours}',
              style: const TextStyle(
                color: Color(0xFFB4F43C),
                fontSize: 66,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
            const Text(
              'hours on PlayStation & SaveState',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('WHERE YOUR YEAR HAPPENED_'),
            SizedBox(height: isWide ? 36 : 24),
            if (isWide)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const WrappedControllerArt(),
                  const SizedBox(width: 40),
                  copy,
                ],
              )
            else ...[
              const WrappedControllerArt(),
              const SizedBox(height: 18),
              copy,
            ],
            SizedBox(height: isWide ? 38 : 26),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.cloud_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${data.remoteHours}h',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMostPlayedSlide(WrappedDemoData data) {
    final top = data.topGames.first;
    final rest = data.topGames.skip(1).take(4).toList();

    final hero = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: WrappedArtwork(
              url: top.headerUrl,
              fallbackLabel: top.title,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const Text(
                '1',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    top.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${top.hours} hours',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    final list = Column(
      children: [
        for (final g in rest)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '${g.rank}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: WrappedArtwork(
                      url: g.coverUrl,
                      fallbackLabel: g.title,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${g.hours} hours',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return _slideScaffold(
      index: 3,
      theme: WrappedStageTheme.dots,
      builder: (isWide, _, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _heading('YOUR MOST-PLAYED GAMES_'),
          const SizedBox(height: 24),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: hero),
                const SizedBox(width: 28),
                Expanded(flex: 10, child: list),
              ],
            )
          else ...[
            hero,
            const SizedBox(height: 20),
            list,
          ],
        ],
      ),
    );
  }

  Widget _buildTopDetailsSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 4,
      theme: WrappedStageTheme.dots,
      builder: (isWide, _, __) {
        final cardW = isWide ? 236.0 : 218.0;
        final cardH = isWide ? 256.0 : 240.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('YOUR TOP GAMES IN DETAIL_'),
            const SizedBox(height: 24),
            WrappedCarousel(
              itemCount: data.topGames.length,
              itemWidth: cardW,
              height: cardH,
              itemBuilder: (context, idx) {
                final g = data.topGames[idx];
                return SizedBox(
                  width: cardW,
                  child: Material(
                    color: const Color(0xFF181B20),
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openGameDetail(g),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFF48D2FF).withOpacity(0.7),
                            width: 1.4,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            WrappedArtwork(
                              url: g.coverUrl,
                              fallbackLabel: g.title,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.38),
                                    Colors.black.withOpacity(0.48),
                                    Colors.black.withOpacity(0.92),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              top: 10,
                              child: Text(
                                '${g.rank}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 10,
                              top: 10,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: Color(0xFF121212),
                                ),
                              ),
                            ),
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 18),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    WrappedPieChart(
                                      percent: g.sharePercent,
                                      color: g.accent,
                                      size: 86,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${g.sharePercent}% of your total playtime',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 12,
                              right: 12,
                              bottom: 12,
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: SizedBox(
                                      width: 34,
                                      height: 34,
                                      child: WrappedArtwork(
                                        url: g.coverUrl,
                                        fallbackLabel: g.title,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      g.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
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
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Select a game to see your playtime, sessions, trophies and more.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGenresSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 5,
      theme: WrappedStageTheme.dots,
      builder: (isWide, _, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _heading('YOUR TOP GENRES_'),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                for (final genre in data.genres)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 150,
                          child: Row(
                            children: [
                              Icon(
                                genre.id == 'rpg'
                                    ? Icons.shield_outlined
                                    : Icons.flash_on_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  genre.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 13,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: genre.percent / 100,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: genre.color,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text.rich(
            TextSpan(
              style: TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
              children: [
                TextSpan(text: 'You kept coming back for '),
                TextSpan(
                  text: 'epic RPGs',
                  style: TextStyle(
                    color: Color(0xFF5CE2FF),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(text: ' and '),
                TextSpan(
                  text: 'adrenaline-fuelled action.',
                  style: TextStyle(
                    color: Color(0xFF5CE2FF),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const Text(
            'More of what you love, right this way',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          WrappedCarousel(
            itemCount: data.recommendations.length,
            itemWidth: isWide ? 290 : 250,
            height: 78,
            itemBuilder: (context, idx) {
              final rec = data.recommendations[idx];
              return Container(
                width: isWide ? 290 : 250,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF48D2FF).withOpacity(0.6),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: SizedBox(
                        width: 48,
                        height: 56,
                        child: WrappedArtwork(
                          url: rec.coverUrl,
                          fallbackLabel: rec.title,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rec.tag,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            rec.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildYearGridSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 6,
      theme: WrappedStageTheme.shards,
      builder: (isWide, _, __) {
        final cols = isWide ? 4 : 3;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('HOW IT PLAYED OUT_'),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 470 : 340),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data.months.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.84,
                ),
                itemBuilder: (context, idx) {
                  final m = data.months[idx];
                  return Material(
                    color: const Color(0xFF1C1F24),
                    borderRadius: BorderRadius.circular(4),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _jumpToMonth(idx),
                      child: Column(
                        children: [
                          Expanded(
                            child: SizedBox.expand(
                              child: WrappedArtwork(
                                url: m.topGameCoverUrl,
                                fallbackLabel: m.topGameTitle,
                              ),
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            color: const Color(0xFFB5F343),
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text(
                              m.month,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF0E1503),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text.rich(
              TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                children: [
                  const TextSpan(text: 'You showed up on '),
                  TextSpan(
                    text: '${data.activeDays} days',
                    style: const TextStyle(
                      color: Color(0xFFB5F343),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: '. Your longest streak was '),
                  TextSpan(
                    text: '${data.longestStreakDays} days',
                    style: const TextStyle(
                      color: Color(0xFFB5F343),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMonthlySlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 7,
      theme: WrappedStageTheme.shards,
      builder: (isWide, _, __) {
        final cardW = isWide ? 292.0 : 264.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('YOUR MONTHLY BREAKDOWN_'),
            const SizedBox(height: 18),
            WrappedCarousel(
              itemCount: data.months.length,
              itemWidth: cardW,
              height: 356,
              showProgressBar: true,
              progressColor: const Color(0xFF96CB4B),
              onReady: (fn) => _monthlyJump = fn,
              itemBuilder: (context, idx) {
                final m = data.months[idx];
                return SizedBox(
                  width: cardW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.month.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF16191D),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF96CB4B),
                              width: 1.3,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              SizedBox(
                                height: 140,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    WrappedArtwork(
                                      url: m.topGameHeaderUrl,
                                      fallbackLabel: m.topGameTitle,
                                    ),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.15),
                                            Colors.black.withOpacity(0.55),
                                            const Color(0xFF16191D),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 12,
                                      right: 12,
                                      bottom: 10,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: SizedBox(
                                              width: 44,
                                              height: 44,
                                              child: WrappedArtwork(
                                                url: m.topGameCoverUrl,
                                                fallbackLabel: m.topGameTitle,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'Your top game',
                                                  style: TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                                Text(
                                                  m.topGameTitle,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${m.topGameHours}h',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 6, 14, 10),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _monthRow(
                                        'Total Hours Played',
                                        '${m.totalHours}',
                                      ),
                                      _monthRow(
                                        'Games Played',
                                        '${m.gamesPlayed}',
                                      ),
                                      _monthRow(
                                        'Trophies Earned',
                                        '${m.trophiesEarned}',
                                      ),
                                      const Divider(
                                        color: Colors.white12,
                                        height: 6,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _tierMini('platinum', m.platinum),
                                          _tierMini('gold', m.gold),
                                          _tierMini('silver', m.silver),
                                          _tierMini('bronze', m.bronze),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'Every month had its own story.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        );
      },
    );
  }

  Widget _monthRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _tierMini(String tier, int count) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrophyTierIcon(type: tier, size: 22),
        const SizedBox(height: 3),
        Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildTrophyTotalSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 8,
      theme: WrappedStageTheme.glitch,
      builder: (isWide, _, __) {
        final lineup = Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Image.asset(trophyTierAsset('platinum'), width: 90, height: 90),
            Transform.translate(
              offset: const Offset(-10, 0),
              child: Image.asset(trophyTierAsset('gold'), width: 76, height: 76),
            ),
            Transform.translate(
              offset: const Offset(-18, 0),
              child:
                  Image.asset(trophyTierAsset('silver'), width: 68, height: 68),
            ),
            Transform.translate(
              offset: const Offset(-26, 0),
              child:
                  Image.asset(trophyTierAsset('bronze'), width: 60, height: 60),
            ),
          ],
        );

        final copy = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            const Text(
              'You earned',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${data.totalTrophies}',
              style: const TextStyle(
                color: Color(0xFFD346FF),
                fontSize: 66,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
            const Text(
              'of them!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('TROPHIES HAPPENED_'),
            SizedBox(height: isWide ? 36 : 24),
            if (isWide)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [lineup, const SizedBox(width: 24), copy],
              )
            else ...[
              lineup,
              const SizedBox(height: 18),
              copy,
            ],
            SizedBox(height: isWide ? 40 : 28),
            const WrappedLevelStar(size: 28),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                children: [
                  const TextSpan(text: 'And your trophy level increased to '),
                  TextSpan(
                    text: '${data.level}',
                    style: const TextStyle(
                      color: Color(0xFFD346FF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  Widget _buildTrophyTiersSlide(WrappedDemoData data) {
    final plat = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(trophyTierAsset('platinum'), width: 108, height: 108),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '+${data.platinum}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Platinum',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );

    final others = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tierDetailRow('gold', 'Gold', '+${data.gold}'),
        const SizedBox(height: 14),
        _tierDetailRow('silver', 'Silver', '+${data.silver}'),
        const SizedBox(height: 14),
        _tierDetailRow('bronze', 'Bronze', '+${data.bronze}'),
      ],
    );

    return _slideScaffold(
      index: 9,
      theme: WrappedStageTheme.waves,
      builder: (isWide, _, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _heading('YOU EARNED THEM_'),
          SizedBox(height: isWide ? 36 : 24),
          if (isWide)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [plat, const SizedBox(width: 56), others],
            )
          else ...[
            plat,
            const SizedBox(height: 24),
            others,
          ],
          SizedBox(height: isWide ? 40 : 28),
          Text.rich(
            TextSpan(
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              children: [
                const TextSpan(text: 'Your trophy collection grew by '),
                TextSpan(
                  text: '${data.trophyGrowthPercent}%',
                  style: const TextStyle(
                    color: Color(0xFFD346FF),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const TextSpan(text: ' this year.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _tierDetailRow(String tier, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(trophyTierAsset(tier), width: 52, height: 52),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMilestonesSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 10,
      theme: WrappedStageTheme.waves,
      builder: (isWide, _, __) {
        final cardW = isWide ? 278.0 : 254.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('REMEMBER THE MOMENTS_'),
            const SizedBox(height: 18),
            WrappedCarousel(
              itemCount: data.milestones.length,
              itemWidth: cardW,
              height: 332,
              showProgressBar: true,
              progressColor: const Color(0xFF9639C8),
              itemBuilder: (context, idx) {
                final m = data.milestones[idx];
                return SizedBox(
                  width: cardW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF16191D),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF9639C8),
                              width: 1.4,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    WrappedArtwork(
                                      url: m.coverUrl,
                                      fallbackLabel: m.gameTitle,
                                    ),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.15),
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.85),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 12,
                                      bottom: 10,
                                      child: Text(
                                        m.date,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 10,
                                      bottom: 8,
                                      child: Image.asset(
                                        trophyTierAsset(m.tier),
                                        width: 40,
                                        height: 40,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.15),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: TrophyTierIcon(
                                        type: m.tier,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.trophyName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            m.trophyDetail,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Text.rich(
              TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                children: [
                  const TextSpan(text: 'You hit '),
                  TextSpan(
                    text: '${data.milestonesCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(
                    text:
                        ' trophy milestones this year. Your biggest trophy haul was in ',
                  ),
                  TextSpan(
                    text: data.biggestHaulGame,
                    style: const TextStyle(
                      color: Color(0xFFC64DFF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  Widget _buildHallOfFameSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 11,
      theme: WrappedStageTheme.dots,
      builder: (isWide, _, __) {
        final tileW = isWide ? 102.0 : 88.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('YOUR TOP GAME HALL OF FAME_'),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final entry in data.hallOfFame)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: SizedBox(
                        width: tileW,
                        child: Column(
                          children: [
                            SizedBox(
                              width: tileW,
                              height: tileW,
                              child: WrappedArtwork(
                                url: entry.coverUrl,
                                fallbackLabel: entry.title,
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              color: const Color(0xFF69D9F5),
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                '${entry.year}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF041D2B),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text.rich(
              TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                children: [
                  const TextSpan(text: "You've been crushing it since "),
                  TextSpan(
                    text: '${data.joinedYear}',
                    style: const TextStyle(
                      color: Color(0xFF69D9F5),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: '!'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCommunitySlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 12,
      theme: WrappedStageTheme.dots,
      builder: (isWide, _, __) {
        final cardW = isWide ? 440.0 : 284.0;
        final cardH = isWide ? 276.0 : 196.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heading('COMMUNITY DATA FOUND_'),
            const SizedBox(height: 24),
            WrappedCarousel(
              itemCount: data.community.length,
              itemWidth: cardW,
              height: cardH,
              showProgressBar: true,
              progressColor: const Color(0xFFA9F042),
              itemBuilder: (context, idx) {
                final item = data.community[idx];
                return SizedBox(
                  width: cardW,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 16,
                        top: 16,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFB4F43C),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        right: 16,
                        bottom: 16,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              WrappedArtwork(
                                url: item.imageUrl,
                                fallbackLabel: item.gameTitle,
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.35),
                                      Colors.black.withOpacity(0.9),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 14,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.lead,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      item.headline,
                                      style: TextStyle(
                                        color: const Color(0xFFB4F43C),
                                        fontSize: isWide ? 42 : 34,
                                        fontWeight: FontWeight.w900,
                                        height: 1.05,
                                      ),
                                    ),
                                    Text(
                                      '${item.detail} ${item.gameTitle}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildOutroSlide(WrappedDemoData data) {
    return _slideScaffold(
      index: 13,
      theme: WrappedStageTheme.outro,
      outroUrl: data.outroBackdropUrl,
      hideNext: true,
      builder: (isWide, _, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'THANK YOU',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: isWide ? 46 : 36,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Previewing SaveState ${data.year} Wrap-Up with demo stats.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 28),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF121212),
                ),
                onPressed: () => _jumpToSlide(0),
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text('Replay from start'),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withOpacity(0.35)),
                ),
                onPressed: _leave,
                child: const Text('Back to Stats'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
