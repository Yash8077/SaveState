import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/wrapped_demo.dart';
import 'wrapped_palette.dart';
import 'wrapped_share_preview.dart';
import 'wrapped_tokens.dart';

enum _ShareFormat { story, square }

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
  _ShareFormat _format = _ShareFormat.story;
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
      final name = 'savestate-wrapped-${widget.data.year}-1080x$hPx.png';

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
    final variants = buildWrappedShareVariants(widget.palette);
    final active = variants[_variantIdx % variants.length];
    final isStory = _format == _ShareFormat.story;
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isStory ? (desktop ? 370 : 320) : (desktop ? 440 : 350),
          ),
          child: RepaintBoundary(
            key: _boundaryKey,
            child: WrappedSharePreviewCanvas(
              data: widget.data,
              variant: active,
              isStory: isStory,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Story 9:16'),
              selected: isStory,
              onSelected: (_) => setState(() => _format = _ShareFormat.story),
            ),
            ChoiceChip(
              label: const Text('Square 1:1'),
              selected: !isStory,
              onSelected: (_) => setState(() => _format = _ShareFormat.square),
            ),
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
                label: Text(
                  _busy
                      ? 'Rendering PNG...'
                      : 'Share ${isStory ? '1080×1920' : '1080×1080'}',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
