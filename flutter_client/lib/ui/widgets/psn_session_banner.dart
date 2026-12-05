import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/psn_auth.dart';
import '../../state/psn_auth_controller.dart';
import '../../state/theme_controller.dart';

class PsnSessionBanner extends StatelessWidget {
  const PsnSessionBanner({super.key, this.padding});

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final psn = context.watch<PsnAuthController>();
    final text = psnBannerText(psn.status);
    if (text == null || psn.hidden) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final expired = psn.status.state == 'expired';
    final tone = expired ? scheme.error : ThemeController.accents[3];
    final on = expired ? scheme.onErrorContainer : scheme.onSurface;

    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Material(
        color: tone.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  expired
                      ? Icons.error_outline_rounded
                      : Icons.schedule_rounded,
                  color: tone,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: on, height: 1.35),
                ),
              ),
              IconButton(
                tooltip: 'Dismiss',
                visualDensity: VisualDensity.compact,
                onPressed: () => context.read<PsnAuthController>().dismiss(),
                icon: Icon(Icons.close_rounded, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
