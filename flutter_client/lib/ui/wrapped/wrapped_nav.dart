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
  final String paletteLabel;
  final VoidCallback onCycleColorMode;
  final WrappedPalette palette;
  final bool onHero;
  final bool isWide;
  final int year;
  final String? statusLabel;
  final List<int> availableYears;
  final ValueChanged<int>? onSelectYear;

  const WrappedNavOverlay({
    super.key,
    required this.slides,
    required this.activeSlide,
    required this.onSelectSlide,
    required this.onBack,
    required this.variant,
    required this.onChangeVariant,
    required this.colorMode,
    required this.paletteLabel,
    required this.onCycleColorMode,
    required this.palette,
    required this.onHero,
    required this.isWide,
    required this.year,
    this.statusLabel,
    this.availableYears = const [],
    this.onSelectYear,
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

  void _scrubToLocalX(double localX, double width, int total) {
    if (total <= 1 || width <= 0) return;
    final frac = (localX / width).clamp(0.0, 0.9999);
    final idx = (frac * total).floor();
    if (idx != activeSlide) {
      onSelectSlide(idx);
    }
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
                    context: context,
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
        // Subtle right-edge scroll indicator rail on phone portrait
        if (!isWide && total > 1)
          Align(
            alignment: Alignment.centerRight,
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.only(right: 5),
                width: 3.5,
                height: 112,
                decoration: BoxDecoration(
                  color: textCol.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: LayoutBuilder(
                  builder: (_, box) {
                    final thumbH = (box.maxHeight / total).clamp(14.0, 32.0);
                    final travel = (box.maxHeight - thumbH).clamp(0.0, box.maxHeight);
                    final top = total > 1
                        ? (activeSlide / (total - 1)) * travel
                        : 0.0;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          top: top,
                          left: 0,
                          right: 0,
                          height: thumbH,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: activeAccent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        // Tablet (portrait & landscape) + laptop vertical dot rail with prev/next step controls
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
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Previous slide',
                      icon: Icon(
                        Icons.arrow_upward_rounded,
                        size: 15,
                        color: activeSlide > 0
                            ? textCol
                            : textCol.withValues(alpha: 0.28),
                      ),
                      onPressed: activeSlide > 0
                          ? () => onSelectSlide(activeSlide - 1)
                          : null,
                    ),
                    for (var i = 0; i < total; i++)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelectSlide(i),
                        child: Semantics(
                          button: true,
                          label:
                              '${slides[i].label}, slide ${i + 1} of $total',
                          child: SizedBox(
                            width: 36,
                            height: 20,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 6.5,
                                height: i == activeSlide ? 16 : 6.5,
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
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Next slide',
                      icon: Icon(
                        Icons.arrow_downward_rounded,
                        size: 15,
                        color: activeSlide < total - 1
                            ? textCol
                            : textCol.withValues(alpha: 0.28),
                      ),
                      onPressed: activeSlide < total - 1
                          ? () => onSelectSlide(activeSlide + 1)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Single sleek ~44dp phone header: ← | drag-scrubbable segments | palette | list counter pill.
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
                ? LayoutBuilder(
                    builder: (_, box) => Semantics(
                      label:
                          'Slide progress rail, slide ${activeSlide + 1} of $total. Drag or tap to jump.',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => _scrubToLocalX(
                          d.localPosition.dx,
                          box.maxWidth,
                          total,
                        ),
                        onHorizontalDragUpdate: (d) => _scrubToLocalX(
                          d.localPosition.dx,
                          box.maxWidth,
                          total,
                        ),
                        child: SizedBox(
                          height: 40,
                          child: Row(
                            children: [
                              for (var i = 0; i < total; i++) ...[
                                if (i > 0) const SizedBox(width: 2),
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    height: i == activeSlide ? 6 : 3.5,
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
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
          _circleButton(
            tooltip: 'Theme: $paletteLabel',
            icon: Icons.palette_outlined,
            bg: surfaceBg,
            border: borderCol,
            fg: activeAccent,
            onTap: onCycleColorMode,
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label:
                'Slide ${activeSlide + 1} of $total. Tap to open slide list.',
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
                      Icon(
                        Icons.format_list_bulleted_rounded,
                        size: 13.5,
                        color: textCol.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${activeSlide + 1}/$total',
                        style: TextStyle(
                          color: textCol,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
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
    required BuildContext context,
    required int total,
    required Color activeAccent,
    required Color surfaceBg,
    required Color borderCol,
    required Color textCol,
  }) {
    final showYearPicker = onSelectYear != null && availableYears.length > 1;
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
        const SizedBox(width: 8),
        if (showYearPicker)
          PopupMenuButton<int>(
            tooltip: 'Switch Wrapped year',
            initialValue: year,
            onSelected: onSelectYear,
            itemBuilder: (_) => [
              for (final y in availableYears)
                PopupMenuItem(value: y, child: Text('$y')),
            ],
            child: _pillBox(
              bg: surfaceBg,
              border: statusLabel != null ? activeAccent : borderCol,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$year',
                    style: TextStyle(
                      color: textCol,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (statusLabel != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: activeAccent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusLabel!.toUpperCase(),
                        style: TextStyle(
                          color: onHero ? palette.heroBg : palette.onAccentA,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          )
        else
          _pillBox(
            bg: surfaceBg,
            border: statusLabel != null ? activeAccent : borderCol,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$year',
                  style: TextStyle(
                    color: textCol,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (statusLabel != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: activeAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel!.toUpperCase(),
                      style: TextStyle(
                        color: onHero ? palette.heroBg : palette.onAccentA,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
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
          onTap: onCycleColorMode,
          bg: surfaceBg,
          border: borderCol,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.palette_outlined, size: 16, color: activeAccent),
              const SizedBox(width: 6),
              Text(
                paletteLabel,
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
        _pillButton(
          onTap: () => _openSlideSheet(context),
          bg: surfaceBg,
          border: borderCol,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.format_list_bulleted_rounded,
                size: 15,
                color: textCol.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 6),
              Text(
                '${activeSlide + 1} / $total',
                style: TextStyle(
                  color: textCol,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<PopupMenuEntry<WrappedFixtureVariant>> _fixtureItems() => const [
        PopupMenuItem(
          value: WrappedFixtureVariant.live,
          child: Text('Live (date-gated)'),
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
