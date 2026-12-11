import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/wrapped_demo.dart';
import '../widgets/save_state_mark.dart';
import 'wrapped_palette.dart';
import 'wrapped_poster.dart';
import 'wrapped_tokens.dart';

class WrappedShareCard extends StatefulWidget {
  final WrappedData data;
  final WrappedPalette palette;

  const WrappedShareCard({
    super.key,
    required this.data,
    required this.palette,
  });

  @override
  State<WrappedShareCard> createState() => _WrappedShareCardState();
}

class _WrappedShareCardState extends State<WrappedShareCard> {
  final _boundaryKey = GlobalKey();
  int _variantIdx = 0;
  bool _busy = false;
  final _fmt = NumberFormat.decimalPattern();

  List<_ShareVariant> _variants(WrappedPalette p) => [
        _ShareVariant(
          label: 'Primary',
          bg: p.introBg,
          cardBg: p.heroBg,
          border: p.heroBorder,
          accent: p.heroAccentA,
          text: p.heroText,
          muted: p.heroMuted,
          chipBg: p.accentA,
          chipText: p.onAccentA,
        ),
        _ShareVariant(
          label: 'Editorial',
          bg: p.panelHigh,
          cardBg: p.panel,
          border: p.border,
          accent: p.accentB,
          text: p.text,
          muted: p.textMuted,
          chipBg: p.accentB,
          chipText: p.onAccentB,
        ),
        _ShareVariant(
          label: 'Signal',
          bg: p.heroBg,
          cardBg: p.introBg,
          border: p.heroAccentC,
          accent: p.heroAccentC,
          text: p.heroText,
          muted: p.heroMuted,
          chipBg: p.accentC,
          chipText: p.onAccentC,
        ),
      ];

  Future<void> _exportPng() async {
    setState(() => _busy = true);
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final name = 'savestate-wrapped-${widget.data.year}.png';

      await Share.shareXFiles(
        [XFile.fromData(bytes, mimeType: 'image/png', name: name)],
        text:
            '${widget.data.profile.name}\'s ${widget.data.year} SaveState Wrap-Up',
        fileNameOverrides: [name],
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not export card: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final variants = _variants(widget.palette);
    final active = variants[_variantIdx % variants.length];
    final lead = widget.data.topGames.isNotEmpty ? widget.data.topGames.first : null;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        children: [
          RepaintBoundary(
            key: _boundaryKey,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: active.cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: active.border, width: 1.5),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 430;
                  final statsSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: active.chipBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SaveStateMark(size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'SAVESTATE ${widget.data.year}',
                              style: TextStyle(
                                color: active.chipText,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${widget.data.profile.name}\'s ${widget.data.year} Wrap-Up',
                        style: TextStyle(
                          color: active.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1.85,
                        children: [
                          _tile(
                            active,
                            'HOURS',
                            _fmt.format(widget.data.totals.hours),
                          ),
                          _tile(
                            active,
                            'GAMES',
                            '${widget.data.totals.gamesPlayed}',
                          ),
                          _tile(
                            active,
                            'DAYS PLAYED',
                            '${widget.data.rhythm.daysPlayed}',
                          ),
                          _tile(
                            active,
                            'LONGEST STREAK',
                            '${widget.data.rhythm.longestStreak}d',
                          ),
                        ],
                      ),
                    ],
                  );

                  final posterBox = lead == null
                      ? const SizedBox.shrink()
                      : Container(
                          width: wide ? 148 : double.infinity,
                          height: wide ? 196 : 132,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: active.accent, width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              WrappedPoster(
                                title: lead.title,
                                coverUrl: lead.coverUrl,
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.86),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 10,
                                right: 10,
                                bottom: 10,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '#1 GAME',
                                      style: TextStyle(
                                        color: active.accent,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                    Text(
                                      lead.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: statsSection),
                        if (lead != null) ...[
                          const SizedBox(width: 14),
                          posterBox,
                        ],
                      ],
                    );
                  }
                  return Column(
                    children: [
                      statsSection,
                      if (lead != null) ...[
                        const SizedBox(height: 12),
                        posterBox,
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < variants.length; i++)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: WrappedMotionTokens.minTapTarget,
                    minHeight: WrappedMotionTokens.minTapTarget,
                  ),
                  child: ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: variants[i].accent),
                    label: Text(variants[i].label),
                    selected: i == _variantIdx,
                    onSelected: (_) => setState(() => _variantIdx = i),
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: WrappedMotionTokens.minTapTarget,
                  minHeight: WrappedMotionTokens.minTapTarget,
                ),
                child: FilledButton.icon(
                  onPressed: _busy ? null : _exportPng,
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.palette.heroAccentA,
                    foregroundColor: widget.palette.onAccentA,
                  ),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(_busy ? 'Rendering PNG...' : 'Share PNG'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(_ShareVariant v, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: v.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: v.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: v.accent,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: v.muted,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareVariant {
  final String label;
  final Color bg;
  final Color cardBg;
  final Color border;
  final Color accent;
  final Color text;
  final Color muted;
  final Color chipBg;
  final Color chipText;

  const _ShareVariant({
    required this.label,
    required this.bg,
    required this.cardBg,
    required this.border,
    required this.accent,
    required this.text,
    required this.muted,
    required this.chipBg,
    required this.chipText,
  });
}
