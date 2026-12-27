import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/theme_controller.dart';

/// SaveState 2x2 PlayStation memory-card mark following the selected app icon.
class SaveStateMark extends StatelessWidget {
  const SaveStateMark({super.key, this.size = 32, this.iconId});

  final double size;
  final AppIconId? iconId;

  @override
  Widget build(BuildContext context) {
    final resolved = iconId ?? _watchIconOrDefault(context);
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: Image.asset(
          resolved.assetPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          semanticLabel: 'SaveState',
        ),
      ),
    );
  }

  AppIconId _watchIconOrDefault(BuildContext context) {
    try {
      return context.watch<ThemeController>().appIconId;
    } on ProviderNotFoundException {
      return AppIconId.flagships;
    }
  }
}
