import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/wrapped_demo.dart';
import '../../models/wrapped_derived.dart';
import '../../models/wrapped_loader.dart';
import '../../services/api_client.dart';
import '../../state/theme_controller.dart';
import '../wrapped/wrapped_backdrop.dart';
import '../wrapped/wrapped_fx.dart';
import '../wrapped/wrapped_motion.dart';
import '../wrapped/wrapped_nav.dart';
import '../wrapped/wrapped_palette.dart';
import '../wrapped/wrapped_slide_switch.dart';
import '../wrapped/wrapped_states.dart';
import '../wrapped/wrapped_tokens.dart';

class WrappedScreen extends StatefulWidget {
  const WrappedScreen({super.key});

  @override
  State<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends State<WrappedScreen> {
  final PageController _pageController = PageController();
  WrappedFixtureVariant _variant =
      kDebugMode ? WrappedFixtureVariant.withTrophies : WrappedFixtureVariant.live;
  WrappedData? _data;
  bool _loading = true;
  String? _error;
  int _activeSlide = 0;
  Set<int> _seenSlides = {0};
  int _replayEpoch = 0;
  bool _hasMoved = false;
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);
  int _slideCount = 0;
  void Function(int index)? _monthlyJump;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(_variant));
  }

  void _onPageScroll() {
    if (!_pageController.hasClients || !mounted || _slideCount <= 0) return;
    final page = _pageController.page ?? _activeSlide.toDouble();
    final frac = page - page.floorToDouble();
    _scrollProgress.value = (frac <= 0.015 || frac >= 0.985) ? 0.0 : frac;

    final a = page.floor().clamp(0, _slideCount - 1).toInt();
    final b = page.ceil().clamp(0, _slideCount - 1).toInt();
    if (!_seenSlides.contains(a) || !_seenSlides.contains(b)) {
      setState(() {
        _seenSlides = {..._seenSlides, a, b};
      });
    }
  }

  Future<void> _load(WrappedFixtureVariant variant) async {
    setState(() {
      _loading = true;
      _error = null;
      _variant = variant;
    });
    try {
      final api = context.read<ApiClient>();
      final loaded = await loadWrappedLiveOrFixture(api: api, variant: variant);
      if (!mounted) return;
      setState(() {
        _data = loaded;
        _activeSlide = 0;
        _seenSlides = {0};
        _replayEpoch = 0;
        _hasMoved = false;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    _scrollProgress.dispose();
    super.dispose();
  }

  void _jumpToSlide(int index, int slideCount) {
    final target = index.clamp(0, slideCount - 1).toInt();
    if (wrappedAnimationsDisabled(context)) {
      _pageController.jumpToPage(target);
    } else {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 400),
        curve: WrappedMotionTokens.easeOutCubic,
      );
    }
  }

  void _jumpToMonth(int monthIdx, List<WrappedSlideId> ids) {
    final target = ids.indexOf(WrappedSlideId.monthlyBreakdown);
    if (target < 0) return;
    _jumpToSlide(target, ids.length);
    Future.delayed(const Duration(milliseconds: 360), () {
      if (mounted) _monthlyJump?.call(monthIdx);
    });
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/stats');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<ThemeController>();
    final palette = WrappedPalette.of(context, themeCtrl.wrappedColorMode);

    if (_loading) return WrappedLoadingState(palette: palette);
    if (_error != null || _data == null) {
      return WrappedErrorState(
        message: _error ?? 'No Wrap-Up data available.',
        palette: palette,
        onRetry: () => _load(
          _variant == WrappedFixtureVariant.error
              ? WrappedFixtureVariant.withTrophies
              : _variant,
        ),
        onBack: _leave,
      );
    }
    final data = _data!;
    if (data.isEmpty) {
      return WrappedEmptyState(
        year: data.year,
        palette: palette,
        onPreviewFull: () => _load(WrappedFixtureVariant.withTrophies),
        onBack: _leave,
      );
    }

    final ids = visibleSlideIds(data);
    _slideCount = ids.length;
    final stageCycle = palette.orderedAccents(data.yearTheme.accentOrder);
    final heroCycle =
        palette.orderedAccents(data.yearTheme.accentOrder, onHero: true);
    final navSlides = [
      for (var i = 0; i < ids.length; i++)
        WrappedNavSlide(
          id: ids[i].name,
          label: wrappedSlideMeta(ids[i]).$1,
          accent: (isHeroStageTheme(wrappedSlideMeta(ids[i]).$2)
              ? heroCycle
              : stageCycle)[i % 3],
        ),
    ];
    final currentId = ids[_activeSlide.clamp(0, ids.length - 1).toInt()];
    final onHero = isHeroStageTheme(wrappedSlideMeta(currentId).$2);
    final resetToken = '${_variant.name}-$_replayEpoch';

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _jumpToSlide(_activeSlide + 1, ids.length),
        const SingleActivator(LogicalKeyboardKey.pageDown): () =>
            _jumpToSlide(_activeSlide + 1, ids.length),
        const SingleActivator(LogicalKeyboardKey.space): () =>
            _jumpToSlide(_activeSlide + 1, ids.length),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _jumpToSlide(_activeSlide - 1, ids.length),
        const SingleActivator(LogicalKeyboardKey.pageUp): () =>
            _jumpToSlide(_activeSlide - 1, ids.length),
        const SingleActivator(LogicalKeyboardKey.home): () =>
            _jumpToSlide(0, ids.length),
        const SingleActivator(LogicalKeyboardKey.end): () =>
            _jumpToSlide(ids.length - 1, ids.length),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: palette.stageBg,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 660 &&
                  constraints.maxWidth > constraints.maxHeight;
              return Stack(
                children: [
                  NotificationListener<ScrollEndNotification>(
                    onNotification: (_) {
                      _scrollProgress.value = 0.0;
                      return false;
                    },
                    child: PageView.builder(
                      controller: _pageController,
                      scrollDirection: Axis.vertical,
                      itemCount: ids.length,
                      onPageChanged: (idx) => setState(() {
                        _activeSlide = idx;
                        _seenSlides = {..._seenSlides, idx};
                        if (idx > 0) _hasMoved = true;
                      }),
                      itemBuilder: (_, idx) {
                        final id = ids[idx];
                        final (label, theme) = wrappedSlideMeta(id);
                        final accentColor = navSlides[idx].accent;
                        return WrappedSlideFrame(
                          semanticLabel: '$label, slide ${idx + 1} of ${ids.length}',
                          theme: theme,
                          palette: palette,
                          heroAccent: accentColor,
                          child: buildWrappedSlideBody(
                            id: id,
                            data: data,
                            palette: palette,
                            active: _seenSlides.contains(idx),
                            resetToken: resetToken,
                            showHint: !_hasMoved,
                            accentColor: accentColor,
                            onSelectGame: (g) => showWrappedGameDetailDialog(
                              context,
                              data: data,
                              game: g,
                              palette: palette,
                            ),
                            onSelectMonth: (mIdx) => _jumpToMonth(mIdx, ids),
                            onMonthlyReady: (fn) => _monthlyJump = fn,
                            onReplay: () {
                              setState(() {
                                _seenSlides = {0};
                                _replayEpoch++;
                              });
                              _jumpToSlide(0, ids.length);
                            },
                            onBack: _leave,
                          ),
                        );
                      },
                    ),
                  ),
                  WrappedScanlineWipe(
                    scrollProgress: _scrollProgress,
                    glitchPattern: data.yearTheme.glitchPattern,
                    palette: palette,
                    onHero: onHero,
                  ),
                  WrappedNavOverlay(
                    slides: navSlides,
                    activeSlide: _activeSlide,
                    onSelectSlide: (idx) => _jumpToSlide(idx, ids.length),
                    onBack: _leave,
                    variant: _variant,
                    onChangeVariant: _load,
                    colorMode: themeCtrl.wrappedColorMode,
                    onToggleColorMode: () => themeCtrl.setWrappedColorMode(
                      themeCtrl.wrappedColorMode == WrappedColorMode.dynamic
                          ? WrappedColorMode.classic
                          : WrappedColorMode.dynamic,
                    ),
                    palette: palette,
                    onHero: onHero,
                    isWide: isWide,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
