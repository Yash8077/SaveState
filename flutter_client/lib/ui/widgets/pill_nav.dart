import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'expressive_motion.dart';

/// Extra scroll space so the last row can clear the floating pill.
double floatingPillClearance(BuildContext context) {
  if (MediaQuery.sizeOf(context).width >= 720) return 0;
  return 88;
}

class PillDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const PillDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

class PillNav extends StatelessWidget {
  final Axis axis;
  final int index;
  final List<PillDestination> destinations;
  final ValueChanged<int> onSelect;
  final Widget? account;
  final bool expanded;

  const PillNav({
    super.key,
    required this.axis,
    required this.index,
    required this.destinations,
    required this.onSelect,
    this.account,
    this.expanded = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final vertical = axis == Axis.vertical;
    final disabled = expressiveAnimationsDisabled(context);
    final isExpanded = vertical || expanded;

    final pill = Material(
      color: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh.withValues(alpha: 0.68),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: AnimatedPadding(
              duration: disabled
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: vertical ? 8 : (isExpanded ? 8 : 6),
                vertical: vertical ? 10 : (isExpanded ? 7 : 5),
              ),
              child: vertical
                  ? _buildVerticalRail(cs, disabled)
                  : _buildHorizontalPill(cs, disabled, isExpanded),
            ),
          ),
        ),
      ),
    );

    if (vertical) return pill;
    return AnimatedScale(
      scale: disabled || isExpanded ? 1.0 : 0.86,
      duration: disabled
          ? Duration.zero
          : Duration(milliseconds: isExpanded ? 380 : 300),
      curve: Curves.easeOutBack,
      child: pill,
    );
  }

  Widget _buildVerticalRail(ColorScheme cs, bool disabled) {
    const slotSize = 50.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (account != null) ...[
          Padding(
            padding: const EdgeInsets.all(4),
            child: account!,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: SizedBox(
              width: 22,
              height: 1,
              child: ColoredBox(
                color: cs.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
        SizedBox(
          width: slotSize,
          height: slotSize * destinations.length,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: disabled
                    ? Duration.zero
                    : const Duration(milliseconds: 340),
                curve: Curves.easeOutBack,
                top: index * slotSize + 2,
                left: 2,
                right: 2,
                height: slotSize - 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: cs.primary.withValues(alpha: 0.32),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    SizedBox(
                      width: slotSize,
                      height: slotSize,
                      child: _RailIconButton(
                        destination: destinations[i],
                        selected: i == index,
                        onTap: () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalPill(
    ColorScheme cs,
    bool disabled,
    bool showLabel,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (account != null) ...[
          Padding(
            padding: const EdgeInsets.all(4),
            child: account!,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: SizedBox(
              width: 1,
              height: 22,
              child: ColoredBox(
                color: cs.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
        for (var i = 0; i < destinations.length; i++)
          _HorizontalPillButton(
            destination: destinations[i],
            selected: i == index,
            showLabel: showLabel,
            disabled: disabled,
            onTap: () => onSelect(i),
          ),
      ],
    );
  }
}

class _RailIconButton extends StatelessWidget {
  final PillDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _RailIconButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disabled = expressiveAnimationsDisabled(context);
    return Tooltip(
      message: destination.label,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        customBorder: const CircleBorder(),
        child: Center(
          child: AnimatedScale(
            scale: disabled || !selected ? 1.0 : 1.12,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutBack,
            child: Icon(
              selected ? destination.selectedIcon : destination.icon,
              color: selected ? cs.primary : cs.onSurfaceVariant,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

class _HorizontalPillButton extends StatelessWidget {
  final PillDestination destination;
  final bool selected;
  final bool showLabel;
  final bool disabled;
  final VoidCallback onTap;

  const _HorizontalPillButton({
    required this.destination,
    required this.selected,
    required this.showLabel,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final revealLabel = selected && showLabel;
    return Tooltip(
      message: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: disabled
              ? Duration.zero
              : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          height: showLabel ? 44 : 40,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: EdgeInsets.symmetric(
            horizontal: selected ? (showLabel ? 13 : 9) : (showLabel ? 10 : 8),
          ),
          decoration: BoxDecoration(
            color: selected ? cs.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: disabled || !selected ? 1.0 : (showLabel ? 1.08 : 1.02),
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                  size: showLabel ? 22 : 21,
                ),
              ),
              AnimatedSize(
                duration: disabled
                    ? Duration.zero
                    : const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: revealLabel ? 1.0 : 0.0,
                  duration: disabled
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: revealLabel
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            destination.label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                            style: TextStyle(
                              color: cs.onPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.1,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
