import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:http/http.dart' as http;
import 'package:install_plugin/install_plugin.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../services/update_checker.dart';
import 'm3_progress.dart';

bool _autoPromptShown = false;

Future<void> checkAndShowUpdate(
  BuildContext context, {
  bool manual = false,
}) async {
  if (kIsWeb) {
    if (manual && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Updates are for the Android app.')),
      );
    }
    return;
  }
  if (!manual && _autoPromptShown) return;

  try {
    final update = await fetchLatestAppUpdate();
    if (!context.mounted) return;
    if (update == null) {
      if (manual) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You are on the latest version.')),
        );
      }
      return;
    }
    if (!manual) _autoPromptShown = true;
    await showUpdateSheet(context, update);
  } catch (error) {
    if (manual && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not check for updates: $error')),
      );
    }
  }
}

Future<void> showUpdateSheet(BuildContext context, AppUpdate update) {
  final wide = MediaQuery.sizeOf(context).width >= 720;
  if (wide) {
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (ctx) {
        final height = MediaQuery.sizeOf(ctx).height;
        return Dialog(
          backgroundColor: Theme.of(ctx).colorScheme.surface,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 480,
              maxHeight: height * 0.86,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: _UpdateCard(update: update),
            ),
          ),
        );
      },
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final bottom = MediaQuery.paddingOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottom),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Theme.of(ctx).colorScheme.outline.withOpacity(0.1),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
            child: _UpdateCard(update: update, showHandle: true),
          ),
        ),
      );
    },
  );
}

class _UpdateCard extends StatefulWidget {
  final AppUpdate update;
  final bool showHandle;

  const _UpdateCard({required this.update, this.showHandle = false});

  @override
  State<_UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<_UpdateCard>
    with SingleTickerProviderStateMixin {
  bool _downloading = false;
  double _progress = 0;
  String _status = '';
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _downloadAndInstall() async {
    setState(() {
      _downloading = true;
      _progress = 0;
      _status = 'Preparing download...';
    });

    try {
      final temp = await getTemporaryDirectory();
      final savePath = '${temp.path}/SaveState-update.apk';
      await _downloadApk(widget.update.apkUrl, savePath);

      if (!mounted) return;
      setState(() => _status = 'Installing...');

      final status = await Permission.requestInstallPackages.request();
      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Install permission is required.')),
          );
        }
        return;
      }

      final info = await PackageInfo.fromPlatform();
      final result = await InstallPlugin.installApk(
        savePath,
        appId: info.packageName,
      );
      final ok = result is Map
          ? result['isSuccess'] == true
          : result == true;
      if (ok) {
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: Icon(
              Icons.check_circle_outline,
              color: Theme.of(ctx).colorScheme.primary,
              size: 32,
            ),
            title: const Text('Installation started'),
            content: const Text('Follow the Android prompts to finish the update.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        final reason = result is Map
            ? (result['errorMessage'] ?? 'Installation failed')
            : 'Installation failed';
        throw Exception(reason);
      }
    } catch (error) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.error_outline, color: Colors.red, size: 32),
          title: const Text('Download failed'),
          content: Text('$error'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _downloading = false;
          _progress = 0;
          _status = '';
        });
      }
    }
  }

  Future<void> _downloadApk(String url, String savePath) async {
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(url));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw Exception('Download failed (${response.statusCode})');
      }

      final total = response.contentLength ?? widget.update.apkBytes ?? 0;
      final file = File(savePath);
      final sink = file.openWrite();
      var received = 0;

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (!mounted) continue;
        final progress = total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
        setState(() {
          _progress = progress;
          _status = total > 0
              ? 'Downloaded ${_mb(received)} MB / ${_mb(total)} MB'
              : 'Downloaded ${_mb(received)} MB';
        });
      }
      await sink.close();
    } finally {
      client.close();
    }
  }

  String _mb(int bytes) => (bytes / 1024 / 1024).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final update = widget.update;
    final changelog = update.changelog.isEmpty
        ? 'No notes for this build.'
        : update.changelog;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHandle)
          Center(
            child: Container(
              width: 36,
              height: 3.5,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: cs.onSurface.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        Row(
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                final scale = 0.85 + (_pulse.value * 0.15);
                return Transform.scale(scale: scale, child: child);
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withOpacity(0.6),
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.primary.withOpacity(0.3)),
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  size: 26,
                  color: cs.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New Version Available',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 0,
                    runSpacing: 6,
                    children: [
                      _VersionChip(
                        label: _v(update.currentVersion),
                        filled: false,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(Icons.arrow_forward_rounded, size: 14),
                      ),
                      _VersionChip(
                        label: _v(update.latestVersion),
                        filled: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: cs.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              "What's New",
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height < 520 ? 140 : 240,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: cs.surfaceContainerHigh.withOpacity(0.5),
              border: Border.all(color: cs.outline.withOpacity(0.15)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: MarkdownBody(
                data: changelog,
                selectable: true,
                styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                  p: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: cs.onSurface,
                  ),
                  h2: theme.textTheme.titleSmall?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  h3: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 14,
                    color: cs.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  listBullet: theme.textTheme.bodySmall,
                ),
              ),
            ),
          ),
        ),
        if (_downloading) ...[
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: BoxDecoration(
              color: cs.primaryContainer.withOpacity(0.25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.primary.withOpacity(0.3)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: M3Loading(size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _status,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        '${(_progress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: M3LinearProgress(
                      value: _progress,
                      minHeight: 6,
                      color: cs.primary,
                      backgroundColor: cs.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _downloading ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Later'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: _downloading ? null : _downloadAndInstall,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.download_rounded, size: 20),
                label: Text(_downloading ? 'Downloading...' : 'Download & Install'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _v(String version) => version.startsWith('v') ? version : 'v$version';
}

class _VersionChip extends StatelessWidget {
  final String label;
  final bool filled;

  const _VersionChip({required this.label, required this.filled});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? cs.primary.withOpacity(0.15) : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: filled ? Border.all(color: cs.primary.withOpacity(0.3)) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: filled ? FontWeight.bold : FontWeight.w600,
          color: filled ? cs.primary : cs.onSurfaceVariant,
        ),
      ),
    );
  }
}
