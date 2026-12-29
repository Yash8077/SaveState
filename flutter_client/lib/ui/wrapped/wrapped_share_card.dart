import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/wrapped_demo.dart';
import '../../models/wrapped_derived.dart';
import 'wrapped_palette.dart';
import 'wrapped_share_preview.dart';
import 'wrapped_share_summary.dart';
import 'wrapped_tokens.dart';

enum _ShareFormat { story, square }

enum _ShareLayout { summary, poster }

class WrappedShareCard extends StatefulWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final Widget? headerSlot;
  final Widget? bottomSlot;
  final VoidCallback? onReplayMobile;
  final VoidCallback? onBackMobile;

  const WrappedShareCard({
    super.key,
    required this.data,
    required this.palette,
    this.headerSlot,
    this.bottomSlot,
    this.onReplayMobile,
    this.onBackMobile,
  });

  @override
  State<WrappedShareCard> createState() => _WrappedShareCardState();
}

class _WrappedShareCardState extends State<WrappedShareCard> {
  final _boundaryKey = GlobalKey();
  int _variantIdx = 0;
  _ShareFormat _format = _ShareFormat.story;
  _ShareLayout _layout = _ShareLayout.summary;
  bool _busy = false;

  Future<void> _exportPng() async {
    setState(() => _busy = true);
    try {
      final renderObj = _boundaryKey.currentContext?.findRenderObject();
      final boundary =
          renderObj is RenderRepaintBoundary ? renderObj : null;
      if (boundary == null) return;
      final widthPx = boundary.size.width;
      final pixelRatio = widthPx > 0 ? 1080.0 / widthPx : 3.0;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final hPx = _format == _ShareFormat.story ? 1920 : 1080;
      final name =
          'savestate-wrapped-${widget.data.year}-${_layout.name}-1080x$hPx.png';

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

  Future<void> _copySummary() async {
    final top = widget.data.topGames.isNotEmpty
        ? widget.data.topGames.first.title
        : 'my games';
    final summary =
        '${widget.data.profile.name}\'s ${widget.data.year} SaveState Wrap-Up: '
        '${widget.data.totals.hours}h across ${widget.data.totals.gamesPlayed} games '
        '(${widget.data.rhythm.daysPlayed} days played, '
        '${streakLabel(widget.data.rhythm.longestStreak)}). Top game: $top.';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied Wrap-Up stats to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final variants = buildWrappedShareVariants(widget.palette);
    final active = variants[_variantIdx % variants.length];
    final isStory = _format == _ShareFormat.story;
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final desktop = size.width >= 900;

    // Render share cards at a canonical design size and scale via FittedBox so
    // preview typography never squishes on phone AND exports exact 1080p PNGs.
    final double canvasW = isStory ? 360.0 : 420.0;
    final double canvasH = isStory ? 640.0 : 420.0;

    // Safe available vertical space inside WrappedSlideFrame so portrait never
    // overflows into SingleChildScrollView and traps vertical swipe-up back to slide 12.
    final isWide = size.width >= 720 ||
        (size.width >= 660 && size.width > size.height);
    final frameTop = isWide ? 60.0 : 54.0;
    final framePadH = isWide ? 156.0 : 32.0;
    final mobileAvailH =
        (size.height - mq.padding.top - mq.padding.bottom - frameTop - 24.0)
            .clamp(380.0, 960.0);
    // Reserve extra room when segRow1 wraps onto two rows on narrow phones.
    final controlsReserve = size.width < 430 ? 276.0 : 232.0;
    final mobilePreviewMaxH = (mobileAvailH - controlsReserve)
        .clamp(210.0, isWide ? 480.0 : 440.0);
    final mobilePreviewMaxW = (size.width - framePadH).clamp(220.0, 600.0);

    final canonicalCard = SizedBox(
      width: canvasW,
      height: canvasH,
      child: RepaintBoundary(
        key: _boundaryKey,
        child: _layout == _ShareLayout.summary
            ? WrappedShareSummaryCanvas(
                data: widget.data,
                variant: active,
                isStory: isStory,
              )
            : WrappedSharePreviewCanvas(
                data: widget.data,
                variant: active,
                isStory: isStory,
              ),
      ),
    );

    final previewBox = ConstrainedBox(
      constraints: desktop
          ? BoxConstraints(
              maxHeight:
                  (size.height - mq.padding.top - mq.padding.bottom - 160.0)
                      .clamp(360.0, 560.0),
              maxWidth: isStory ? 390.0 : 540.0,
            )
          : BoxConstraints(
              maxWidth: mobilePreviewMaxW,
              maxHeight: mobilePreviewMaxH,
            ),
      child: FittedBox(
        fit: BoxFit.contain,
        child: canonicalCard,
      ),
    );

    final segRow1 = Wrap(
      alignment: desktop ? WrapAlignment.start : WrapAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        _segmentedGroup(
          widget.palette,
          children: [
            _segBtn(
              label: 'Summary',
              active: _layout == _ShareLayout.summary,
              bg: widget.palette.heroAccentC,
              fg: widget.palette.onAccentC,
              textCol: widget.palette.heroText,
              compact: !desktop,
              onTap: () => setState(() => _layout = _ShareLayout.summary),
            ),
            _segBtn(
              label: 'Poster',
              active: _layout == _ShareLayout.poster,
              bg: widget.palette.heroAccentC,
              fg: widget.palette.onAccentC,
              textCol: widget.palette.heroText,
              compact: !desktop,
              onTap: () => setState(() => _layout = _ShareLayout.poster),
            ),
          ],
        ),
        _segmentedGroup(
          widget.palette,
          children: [
            _segBtn(
              label: 'Story',
              active: isStory,
              bg: widget.palette.heroAccentB,
              fg: widget.palette.onAccentB,
              textCol: widget.palette.heroText,
              compact: !desktop,
              onTap: () => setState(() => _format = _ShareFormat.story),
            ),
            _segBtn(
              label: 'Square',
              active: !isStory,
              bg: widget.palette.heroAccentB,
              fg: widget.palette.onAccentB,
              textCol: widget.palette.heroText,
              compact: !desktop,
              onTap: () => setState(() => _format = _ShareFormat.square),
            ),
          ],
        ),
      ],
    );

    final segRow2 = _segmentedGroup(
      widget.palette,
      children: [
        for (var i = 0; i < variants.length; i++)
          _variantBtn(
            label: variants[i].label,
            dot: variants[i].accent,
            active: i == _variantIdx,
            chipBg: variants[i].chipBg,
            chipText: variants[i].chipText,
            textCol: widget.palette.heroText,
            compact: !desktop,
            onTap: () => setState(() => _variantIdx = i),
          ),
      ],
    );

    final actionRow = desktop
        ? Wrap(
            alignment: WrapAlignment.start,
            spacing: 10,
            runSpacing: 8,
            children: [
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
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(_busy ? 'Rendering PNG...' : 'Save image'),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: WrappedMotionTokens.minTapTarget,
                  minHeight: WrappedMotionTokens.minTapTarget,
                ),
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _copySummary,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: widget.palette.heroText,
                    side: BorderSide(color: widget.palette.heroBorder),
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy'),
                ),
              ),
            ],
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 38,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _exportPng,
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.palette.heroAccentA,
                      foregroundColor: widget.palette.onAccentA,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(
                      _busy ? 'Saving...' : 'Save',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  height: 38,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _copySummary,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: widget.palette.heroText,
                      side: BorderSide(color: widget.palette.heroBorder),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 15),
                    label: const Text(
                      'Copy',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (widget.onReplayMobile != null) ...[
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      onPressed: widget.onReplayMobile,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: widget.palette.heroText,
                        side: BorderSide(color: widget.palette.heroBorder),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 15),
                      label: const Text(
                        'Replay',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
                if (widget.onBackMobile != null) ...[
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 38,
                    child: OutlinedButton(
                      onPressed: widget.onBackMobile,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: widget.palette.heroText,
                        side: BorderSide(color: widget.palette.heroBorder),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text(
                        'Stats',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );

    if (desktop) {
      final controlsCol = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.headerSlot != null) ...[
            widget.headerSlot!,
            const SizedBox(height: 16),
          ],
          segRow1,
          const SizedBox(height: 8),
          segRow2,
          const SizedBox(height: 14),
          actionRow,
        ],
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 6, child: Center(child: previewBox)),
              const SizedBox(width: 40),
              Expanded(flex: 6, child: controlsCol),
            ],
          ),
          if (widget.bottomSlot != null) ...[
            const SizedBox(height: 18),
            widget.bottomSlot!,
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.headerSlot != null) ...[
          widget.headerSlot!,
          const SizedBox(height: 8),
        ],
        previewBox,
        const SizedBox(height: 10),
        segRow1,
        const SizedBox(height: 6),
        segRow2,
        const SizedBox(height: 8),
        actionRow,
      ],
    );
  }

  Widget _segmentedGroup(
    WrappedPalette palette, {
    required List<Widget> children,
  }) =>
      Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: palette.heroBg.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.heroBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      );

  Widget _segBtn({
    required String label,
    required bool active,
    required Color bg,
    required Color fg,
    required Color textCol,
    required bool compact,
    required VoidCallback onTap,
  }) =>
      Material(
        color: active ? bg : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(
              minHeight: compact ? 32 : 38,
              minWidth: compact ? 44 : WrappedMotionTokens.minTapTarget,
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: compact ? 11 : 13),
            child: Text(
              label,
              style: TextStyle(
                color: active ? fg : textCol,
                fontSize: compact ? 11.5 : 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      );

  Widget _variantBtn({
    required String label,
    required Color dot,
    required bool active,
    required Color chipBg,
    required Color chipText,
    required Color textCol,
    required bool compact,
    required VoidCallback onTap,
  }) =>
      Material(
        color: active ? chipBg : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(
              minHeight: compact ? 32 : 38,
              minWidth: compact ? 44 : WrappedMotionTokens.minTapTarget,
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: compact ? 9 : 10,
                  height: compact ? 9 : 10,
                  decoration: BoxDecoration(
                    color: dot,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? chipText : textCol,
                    fontSize: compact ? 11 : 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
