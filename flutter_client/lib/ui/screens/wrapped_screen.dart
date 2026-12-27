import 'dart:async';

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
import '../wrapped/wrapped_motion.dart';
import '../wrapped/wrapped_nav.dart';
import '../wrapped/wrapped_palette.dart';
import '../wrapped/wrapped_slide_switch.dart';
import '../wrapped/wrapped_states.dart';
import '../wrapped/wrapped_tokens.dart';

class WrappedScreen extends StatefulWidget {
  final int? initialYear;
  const WrappedScreen({super.key, this.initialYear});

  @override
  State<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends State<WrappedScreen> {
  final PageController _pageController = PageController();
  WrappedFixtureVariant _variant = WrappedFixtureVariant.live;
  int? _targetYear;
  WrappedEnvelope? _envelope;
  WrappedData? _data;
  bool _loading = true;
  String? _error;
  int _activeSlide = 0;
  Set<int> _seenSlides = {0};
  int _replayEpoch = 0;
  bool _hasMoved = false;
  int _slideCount = 0;
  void Function(int index)? _monthlyJump;
  String _themeToastLabel = '';
  bool _themeToastVisible = false;
  Timer? _themeToastTimer;

  @override
  void initState() {
    super.initState();
    _targetYear = widget.initialYear;
    _pageController.addListener(_onPageScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(_variant));
  }

  @override
  void didUpdateWidget(covariant WrappedScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialYear != oldWidget.initialYear) {
      _targetYear = widget.initialYear;
      _load(WrappedFixtureVariant.live, year: widget.initialYear);
    }
  }

  void _onPageScroll() {
    if (!_pageController.hasClients || !mounted || _slideCount <= 0) return;
    final page = _pageController.page ?? _activeSlide.toDouble();
    final a = page.floor().clamp(0, _slideCount - 1).toInt();
    final b = page.ceil().clamp(0, _slideCount - 1).toInt();
    if (!_seenSlides.contains(a) || !_seenSlides.contains(b)) {
      setState(() {
        _seenSlides = {..._seenSlides, a, b};
      });
    }
  }

  Future<void> _load(WrappedFixtureVariant variant, {int? year}) async {
    final effectiveYear = year ?? _targetYear;
    setState(() {
      _loading = true;
      _error = null;
      _variant = variant;
      if (year != null) _targetYear = year;
    });
    try {
      final api = context.read<ApiClient>();
      final env = await loadWrappedEnvelope(
        api: api,
        variant: variant,
        year: effectiveYear,
      );
      if (!mounted) return;
      setState(() {
        _envelope = env;
        _data = env.data;
        _activeSlide = 0;
        _seenSlides = {0};
        _replayEpoch = 0;
        _hasMoved = false;
        _loading = false;
      });
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _selectYear(int year) {
    final themeCtrl = context.read<ThemeController>();
    // Tapping a year opens it in its own saved signature theme.
    if (themeCtrl.wrappedColorMode != WrappedColorMode.year) {
      themeCtrl.setWrappedColorMode(WrappedColorMode.year);
    }
    _load(WrappedFixtureVariant.live, year: year);
  }

  void _cycleColorMode(ThemeController themeCtrl, String? activeThemeId) {
    final next = switch (themeCtrl.wrappedColorMode) {
      WrappedColorMode.year => WrappedColorMode.dynamic,
      WrappedColorMode.dynamic => WrappedColorMode.classic,
      WrappedColorMode.classic => WrappedColorMode.year,
    };
    themeCtrl.setWrappedColorMode(next);
    final label = switch (next) {
      WrappedColorMode.year => yearThemeLabel(activeThemeId),
      WrappedColorMode.dynamic => 'Dynamic',
      WrappedColorMode.classic => 'Classic PS',
    };
    _themeToastTimer?.cancel();
    setState(() {
      _themeToastLabel = label;
      _themeToastVisible = true;
    });
    _themeToastTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _themeToastVisible = false);
      }
    });
  }

  @override
  void dispose() {
    _themeToastTimer?.cancel();
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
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
    final activeThemeId = _data?.themeId ?? _envelope?.themeId;
    final palette = WrappedPalette.of(
      context,
      themeCtrl.wrappedColorMode,
      themeId: activeThemeId,
    );
    final paletteLabel = switch (themeCtrl.wrappedColorMode) {
      WrappedColorMode.year => yearThemeLabel(activeThemeId),
      WrappedColorMode.dynamic => 'Dynamic',
      WrappedColorMode.classic => 'Classic PS',
    };

    if (_loading) return WrappedLoadingState(palette: palette);
    if (_error != null) {
      return WrappedErrorState(
        message: _error!,
        palette: palette,
        onRetry: () => _load(
          _variant == WrappedFixtureVariant.error
              ? WrappedFixtureVariant.real2026
              : _variant,
        ),
        onBack: _leave,
      );
    }

    if (_variant == WrappedFixtureVariant.live &&
        _envelope?.status == 'not_ready') {
      return WrappedNotReadyState(
        year: _envelope!.year,
        availableAt: _envelope!.availableAt,
        palette: palette,
        availableYears:
            _envelope!.availableYears.map((y) => y.year).toList(),
        onSelectYear: _selectYear,
        onPreviewFull: () => _load(WrappedFixtureVariant.real2026),
        onBack: _leave,
      );
    }

    final data = _data;
    if (data == null || data.isEmpty) {
      return WrappedEmptyState(
        year: _envelope?.year ?? data?.year ?? DateTime.now().year,
        palette: palette,
        onPreviewFull: () => _load(WrappedFixtureVariant.real2026),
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
    final resetToken = '${_variant.name}-${data.year}-$_replayEpoch';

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
              // Covers tablet portrait (>=720dp), tablet landscape, and laptop.
              final isWide = constraints.maxWidth >= 720 ||
                  (constraints.maxWidth >= 660 &&
                      constraints.maxWidth > constraints.maxHeight);
              return Stack(
                children: [
                  PageView.builder(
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
                          onSelectYear: _selectYear,
                        ),
                      );
                    },
                  ),
                  WrappedNavOverlay(
                    slides: navSlides,
                    activeSlide: _activeSlide,
                    onSelectSlide: (idx) => _jumpToSlide(idx, ids.length),
                    onBack: _leave,
                    variant: _variant,
                    onChangeVariant: (v) => _load(v),
                    colorMode: themeCtrl.wrappedColorMode,
                    paletteLabel: paletteLabel,
                    onCycleColorMode: () =>
                        _cycleColorMode(themeCtrl, activeThemeId),
                    palette: palette,
                    onHero: onHero,
                    isWide: isWide,
                    year: data.year,
                    statusLabel: data.status == 'so_far'
                        ? 'So far'
                        : data.status == 'provisional'
                            ? 'Updating'
                            : null,
                    availableYears: _envelope?.availableYears
                            .map((y) => y.year)
                            .toList() ??
                        const [],
                    onSelectYear: _selectYear,
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsets.only(top: isWide ? 62 : 56),
                          child: Center(
                            child: AnimatedSlide(
                              offset: _themeToastVisible
                                  ? Offset.zero
                                  : const Offset(0, -0.35),
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              child: AnimatedOpacity(
                                opacity: _themeToastVisible ? 1 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (onHero
                                            ? palette.heroBg
                                            : palette.panelHigh)
                                        .withValues(alpha: 0.94),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: navSlides[_activeSlide
                                              .clamp(0, navSlides.length - 1)
                                              .toInt()]
                                          .accent
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: navSlides[_activeSlide
                                                  .clamp(0, navSlides.length - 1)
                                                  .toInt()]
                                              .accent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Theme: $_themeToastLabel',
                                        style: TextStyle(
                                          color: onHero
                                              ? palette.heroText
                                              : palette.text,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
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
