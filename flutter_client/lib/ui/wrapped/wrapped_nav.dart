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

  void _openSlideSheet(BuildContext context) {
    final total = slides.length;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.panelHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Jump to slide',
                style: TextStyle(
                  color: palette.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: total,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (_, i) {
                    final s = slides[i];
                    final isCurrent = i == activeSlide;
                    return Material(
                      color: isCurrent
                          ? s.accent.withValues(alpha: 0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          onSelectSlide(i);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: s.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 24,
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: palette.textMuted,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  s.label,
                                  style: TextStyle(
                                    color: isCurrent ? s.accent : palette.text,
                                    fontSize: 14,
                                    fontWeight: isCurrent
                                        ? FontWeight.w900
                                        : FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (isCurrent)
                                Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: s.accent,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(isWide ? 14 : 10, 6, isWide ? 14 : 10, 0),
            child: isWide
                ? _buildWideHeader(
                    total: total,
                    activeAccent: activeAccent,
                    surfaceBg: surfaceBg,
                    borderCol: borderCol,
                    textCol: textCol,
                  )
                : _buildCompactPhoneHeader(
                    context: context,
                    total: total,
                    activeAccent: activeAccent,
                    surfaceBg: surfaceBg,
                    borderCol: borderCol,
                    textCol: textCol,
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

  /// Single sleek ~44dp phone header: ← | 13 micro-segments | palette | 4/13 sheet trigger.
  Widget _buildCompactPhoneHeader({
    required BuildContext context,
    required int total,
    required Color activeAccent,
    required Color surfaceBg,
    required Color borderCol,
    required Color textCol,
  }) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          _circleButton(
            tooltip: 'Back to Stats',
            icon: Icons.arrow_back_rounded,
            bg: surfaceBg,
            border: borderCol,
            fg: textCol,
            onTap: onBack,
          ),
          if (kDebugMode) ...[
            const SizedBox(width: 4),
            PopupMenuButton<WrappedFixtureVariant>(
              tooltip: 'Preview fixture',
              initialValue: variant,
              onSelected: onChangeVariant,
              itemBuilder: (_) => _fixtureItems(),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: surfaceBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderCol),
                ),
                child: Icon(Icons.tune_rounded, size: 15, color: activeAccent),
              ),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: total > 1
                ? Semantics(
                    label: 'Slide progress, slide ${activeSlide + 1} of $total',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _openSlideSheet(context),
                      child: SizedBox(
                        height: 40,
                        child: Row(
                          children: [
                            for (var i = 0; i < total; i++) ...[
                              if (i > 0) const SizedBox(width: 2),
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  height: i == activeSlide ? 5 : 3.5,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: i == activeSlide
                                        ? slides[i].accent
                                        : i < activeSlide
                                            ? slides[i]
                                                .accent
                                                .withValues(alpha: 0.65)
                                            : textCol.withValues(alpha: 0.24),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
          _circleButton(
            tooltip: colorMode == WrappedColorMode.dynamic
                ? 'Switch to Classic PS colors'
                : 'Switch to Dynamic colors',
            icon: Icons.palette_outlined,
            bg: surfaceBg,
            border: borderCol,
            fg: activeAccent,
            onTap: onToggleColorMode,
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: 'Slide ${activeSlide + 1} of $total. Tap to jump to any slide.',
            child: Material(
              color: surfaceBg,
              shape: StadiumBorder(side: BorderSide(color: borderCol)),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => _openSlideSheet(context),
                child: Container(
                  height: 36,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${activeSlide + 1}/$total',
                        style: TextStyle(
                          color: textCol,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 14,
                        color: textCol.withValues(alpha: 0.78),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideHeader({
    required int total,
    required Color activeAccent,
    required Color surfaceBg,
    required Color borderCol,
    required Color textCol,
  }) {
    return Row(
      children: [
        _pillButton(
          onTap: onBack,
          bg: surfaceBg,
          border: borderCol,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back_rounded, size: 18, color: textCol),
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
            itemBuilder: (_) => _fixtureItems(),
            child: _pillBox(
              bg: surfaceBg,
              border: borderCol,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tune_rounded, size: 16, color: activeAccent),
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
              Icon(Icons.palette_outlined, size: 16, color: activeAccent),
              const SizedBox(width: 6),
              Text(
                colorMode == WrappedColorMode.dynamic ? 'Dynamic' : 'Classic PS',
                style: TextStyle(
                  color: textCol,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
    );
  }

  List<PopupMenuEntry<WrappedFixtureVariant>> _fixtureItems() => const [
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
      ];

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

  Widget _circleButton({
    required String tooltip,
    required IconData icon,
    required Color bg,
    required Color border,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: CircleBorder(side: BorderSide(color: border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 17, color: fg),
          ),
        ),
      ),
    );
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
