import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../models/wrapped_loader.dart';
import '../../state/theme_controller.dart';
import 'wrapped_palette.dart';
import 'wrapped_tokens.dart';

class WrappedNavSlide {
  final String id;
  final String label;
  final Color accent;

  const WrappedNavSlide({
    required this.id,
    required this.label,
    required this.accent,
  });
}

class WrappedNavOverlay extends StatelessWidget {
  final List<WrappedNavSlide> slides;
  final int activeSlide;
  final ValueChanged<int> onSelectSlide;
  final VoidCallback onBack;
  final WrappedFixtureVariant variant;
  final ValueChanged<WrappedFixtureVariant> onChangeVariant;
  final WrappedColorMode colorMode;
  final VoidCallback onToggleColorMode;
  final WrappedPalette palette;
  final bool onHero;
  final bool isWide;

  const WrappedNavOverlay({
    super.key,
    required this.slides,
    required this.activeSlide,
    required this.onSelectSlide,
    required this.onBack,
    required this.variant,
    required this.onChangeVariant,
    required this.colorMode,
    required this.onToggleColorMode,
    required this.palette,
    required this.onHero,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    final total = slides.length;
    final activeAccent =
        slides.isNotEmpty ? slides[activeSlide].accent : palette.accentA;
    final surfaceBg = (onHero ? palette.heroBg : palette.panelHigh)
        .withValues(alpha: 0.86);
    final borderCol = onHero ? palette.heroBorder : palette.border;
    final textCol = onHero ? palette.heroText : palette.text;

    return Stack(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _pillButton(
                      onTap: onBack,
                      bg: surfaceBg,
                      border: borderCol,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back_rounded,
                              size: 18, color: textCol),
                          const SizedBox(width: 6),
                          Text(
                            'Stats',
                            style: TextStyle(
                              color: textCol,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(width: 8),
                      PopupMenuButton<WrappedFixtureVariant>(
                        tooltip: 'Preview fixture',
                        initialValue: variant,
                        onSelected: onChangeVariant,
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: WrappedFixtureVariant.live,
                            child: Text('Live 2026 Data'),
                          ),
                          PopupMenuItem(
                            value: WrappedFixtureVariant.real2026,
                            child: Text('2026 (Gated)'),
                          ),
                          PopupMenuItem(
                            value: WrappedFixtureVariant.trophiesPreview,
                            child: Text('Trophies Preview'),
                          ),
                          PopupMenuItem(
                            value: WrappedFixtureVariant.empty,
                            child: Text('Empty State'),
                          ),
                          PopupMenuItem(
                            value: WrappedFixtureVariant.error,
                            child: Text('Error State'),
                          ),
                        ],
                        child: _pillBox(
                          bg: surfaceBg,
                          border: borderCol,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.tune_rounded,
                                  size: 16, color: activeAccent),
                              const SizedBox(width: 6),
                              Text(
                                _variantLabel(variant),
                                style: TextStyle(
                                  color: textCol,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    _pillButton(
                      onTap: onToggleColorMode,
                      bg: surfaceBg,
                      border: borderCol,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.palette_outlined,
                              size: 16, color: activeAccent),
                          if (isWide) ...[
                            const SizedBox(width: 6),
                            Text(
                              colorMode == WrappedColorMode.dynamic
                                  ? 'Dynamic'
                                  : 'Classic PS',
                              style: TextStyle(
                                color: textCol,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      label: 'slide ${activeSlide + 1} of $total',
                      child: _pillBox(
                        bg: surfaceBg,
                        border: borderCol,
                        child: Text(
                          '${activeSlide + 1} / $total',
                          style: TextStyle(
                            color: textCol,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isWide && total > 1)
                  Semantics(
                    label: 'Slide progress, slide ${activeSlide + 1} of $total',
                    child: SizedBox(
                      height: WrappedMotionTokens.minTapTarget,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final segW = ((constraints.maxWidth) / total)
                              .clamp(48.0, 96.0);
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (var i = 0; i < total; i++)
                                  SizedBox(
                                    width: segW,
                                    height: WrappedMotionTokens.minTapTarget,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => onSelectSlide(i),
                                      child: Semantics(
                                        button: true,
                                        label:
                                            'Jump to ${slides[i].label}, slide ${i + 1} of $total',
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                            vertical: 20,
                                          ),
                                          child: AnimatedContainer(
                                            duration:
                                                const Duration(milliseconds: 220),
                                            height: 5,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              color: i == activeSlide
                                                  ? slides[i].accent
                                                  : i < activeSlide
                                                      ? slides[i]
                                                          .accent
                                                          .withValues(alpha: 0.6)
                                                      : textCol.withValues(
                                                          alpha: 0.24),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (isWide && total > 1)
          Align(
            alignment: Alignment.centerRight,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: surfaceBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < total; i++)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelectSlide(i),
                        child: Semantics(
                          button: true,
                          label:
                              '${slides[i].label}, slide ${i + 1} of $total',
                          child: SizedBox(
                            width: WrappedMotionTokens.minTapTarget,
                            height: WrappedMotionTokens.minTapTarget * 0.72,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 8,
                                height: i == activeSlide ? 22 : 8,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  color: i == activeSlide
                                      ? slides[i].accent
                                      : i < activeSlide
                                          ? slides[i]
                                              .accent
                                              .withValues(alpha: 0.55)
                                          : textCol.withValues(alpha: 0.28),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _variantLabel(WrappedFixtureVariant v) {
    switch (v) {
      case WrappedFixtureVariant.live:
        return 'Live';
      case WrappedFixtureVariant.real2026:
        return '2026 (Gated)';
      case WrappedFixtureVariant.trophiesPreview:
        return 'Trophies Preview';
      case WrappedFixtureVariant.empty:
        return 'Empty';
      case WrappedFixtureVariant.error:
        return 'Error';
    }
  }

  Widget _pillBox({
    required Color bg,
    required Color border,
    required Widget child,
  }) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: WrappedMotionTokens.minTapTarget,
        minHeight: WrappedMotionTokens.minTapTarget,
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }

  Widget _pillButton({
    required VoidCallback onTap,
    required Color bg,
    required Color border,
    required Widget child,
  }) {
    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: WrappedMotionTokens.minTapTarget,
            minHeight: WrappedMotionTokens.minTapTarget,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: child,
        ),
      ),
    );
  }
}
