import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/wrapped_loader.dart';
import '../../services/api_client.dart';
import '../../state/auth_controller.dart';
import '../../state/home_layout_controller.dart';
import '../../state/theme_controller.dart';
import '../widgets/pill_nav.dart';
import '../widgets/profile_editor.dart';
import '../widgets/save_state_mark.dart';
import '../widgets/update_sheet.dart';
import '../wrapped/wrapped_palette.dart';
import 'sync_health_page.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _tile(
            context,
            icon: Icons.auto_awesome_outlined,
            title: 'Wrapped',
            hint: 'Your yearly summaries and archive',
            page: const _WrappedArchivePage(),
          ),
          _tile(
            context,
            icon: Icons.palette_outlined,
            title: 'Appearance',
            hint: 'Theme, accent, Material You',
            page: const _AppearancePage(),
          ),
          _tile(
            context,
            icon: Icons.view_agenda_outlined,
            title: 'Order in Home',
            hint: 'Playing, wishlist, recommended, PlayStation',
            page: const _OrderPage(LayoutSurface.home),
          ),
          _tile(
            context,
            icon: Icons.explore_outlined,
            title: 'Order in Discover',
            hint: 'Carousel, Steam rails, PlayStation',
            page: const _OrderPage(LayoutSurface.discover),
          ),
          _tile(
            context,
            icon: Icons.archive_outlined,
            title: 'Backup',
            hint: 'Export and import your library',
            page: const _BackupPage(),
          ),
          _tile(
            context,
            icon: Icons.gamepad_outlined,
            title: 'PS5 Activity',
            hint: 'Log completed PS5 play sessions and daily hours',
            page: const _Ps5ActivityPage(),
          ),
          _tile(
            context,
            icon: Icons.health_and_safety_outlined,
            title: 'Sync & Health',
            hint: 'PS5 session and trophy synchronization',
            page: const SyncHealthPage(),
          ),
          _tile(
            context,
            icon: Icons.person_outline,
            title: 'Account',
            hint: 'Name, avatar, and password',
            page: const _AccountPage(),
          ),
          const _UpdateTile(),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Tap a row. Back returns here.',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String hint,
    required Widget page,
  }) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.primary,
        child: Icon(icon, size: 20),
      ),
      title: Text(title),
      subtitle: Text(hint),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => page),
      ),
    );
  }
}

class _WrappedArchivePage extends StatefulWidget {
  const _WrappedArchivePage();

  @override
  State<_WrappedArchivePage> createState() => _WrappedArchivePageState();
}

class _WrappedArchivePageState extends State<_WrappedArchivePage> {
  WrappedEnvelope? _env;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final raw = await api.getWrapped();
      if (!mounted) return;
      setState(() {
        _env = WrappedEnvelope.fromJson(raw);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final years = _env?.availableYears ?? const <WrappedYearSummary>[];
    final hoursFmt = NumberFormat.decimalPattern();

    return Scaffold(
      appBar: AppBar(title: const Text('Wrapped')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _load,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : years.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor: cs.primaryContainer,
                                foregroundColor: cs.primary,
                                child: const Icon(Icons.event_available_rounded),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _env?.nextAvailableLabel ??
                                          'Arrives 15 December',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Each year opens on 15 December as "Y so far", updates through 7 January, and locks on 8 January at 00:00 IST.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      itemCount: years.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final item = years[i];
                        final accent = yearThemeAccent(item.themeId);
                        final badge = item.status == 'so_far'
                            ? 'SO FAR'
                            : item.status == 'provisional'
                                ? 'UPDATING'
                                : '${item.year}';
                        return Material(
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () =>
                                context.push('/wrapped?year=${item.year}'),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 48,
                                      height: 64,
                                      child: item.coverUrl != null
                                          ? Image.network(
                                              item.coverUrl!,
                                              fit: BoxFit.cover,
                                              alignment: Alignment.topCenter,
                                              errorBuilder: (_, __, ___) =>
                                                  ColoredBox(
                                                color: cs.surfaceContainerHighest,
                                                child: Center(
                                                  child: Text(
                                                    '${item.year}',
                                                    style: TextStyle(
                                                      color: accent,
                                                      fontWeight: FontWeight.w900,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : ColoredBox(
                                              color: cs.surfaceContainerHighest,
                                              child: Center(
                                                child: Text(
                                                  '${item.year}',
                                                  style: TextStyle(
                                                    color: accent,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                item.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: accent.withValues(
                                                  alpha: 0.18,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                badge,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                  color: accent,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${item.topGameTitle.isNotEmpty ? '${item.topGameTitle} · ' : ''}${hoursFmt.format(item.hours)}h',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

class _UpdateTile extends StatefulWidget {
  const _UpdateTile();

  @override
  State<_UpdateTile> createState() => _UpdateTileState();
}

class _UpdateTileState extends State<_UpdateTile> {
  String _hint = 'Download the latest APK if one is out';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (!mounted) return;
      setState(() => _hint = 'Installed ${info.version}');
    });
  }

  Future<void> _check() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await checkAndShowUpdate(context, manual: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.primary,
        child: _busy
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: cs.primary,
                ),
              )
            : const Icon(Icons.system_update_rounded, size: 20),
      ),
      title: const Text('App update'),
      subtitle: Text(_hint),
      trailing: const Icon(Icons.download_rounded),
      onTap: _busy ? null : _check,
    );
  }
}

class _AppearancePage extends StatelessWidget {
  const _AppearancePage();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'Theme',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _modeCard(
                context,
                label: 'Light',
                subtitle: 'Paper',
                selected: theme.mode == AppThemeMode.light,
                preview: const LinearGradient(
                  colors: [Color(0xFFF3F6F7), Colors.white],
                ),
                onTap: () => theme.setMode(AppThemeMode.light),
              ),
              const SizedBox(width: 8),
              _modeCard(
                context,
                label: 'Dark',
                subtitle: 'Charcoal',
                selected: theme.mode == AppThemeMode.dark,
                preview: LinearGradient(
                  colors: [cs.surfaceContainerHighest, cs.surface],
                ),
                onTap: () => theme.setMode(AppThemeMode.dark),
              ),
              const SizedBox(width: 8),
              _modeCard(
                context,
                label: 'System',
                subtitle: 'Device',
                selected: theme.mode == AppThemeMode.system,
                preview: const LinearGradient(
                  colors: [Color(0xFFF3F6F7), Color(0xFF1A2326)],
                ),
                onTap: () => theme.setMode(AppThemeMode.system),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _modeCard(
                context,
                label: 'OLED',
                subtitle: 'True black',
                selected: theme.oled && theme.mode != AppThemeMode.light,
                preview: const LinearGradient(
                  colors: [Colors.black, Color(0xFF111111)],
                ),
                onTap: theme.mode == AppThemeMode.light
                    ? () {}
                    : () => theme.setOled(!theme.oled),
              ),
              const SizedBox(width: 8),
              _modeCard(
                context,
                label: 'Dynamic',
                subtitle: 'Material You',
                selected: theme.useDynamicColor,
                preview: const LinearGradient(
                  colors: [Color(0xFF4FD8C4), Color(0xFF8EC8FF)],
                ),
                onTap: () => theme.setDynamicColor(!theme.useDynamicColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Material(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            child: SwitchListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              secondary: Icon(Icons.auto_awesome_rounded, color: cs.primary),
              title: const Text(
                'Per-game dynamic color',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Tint game cards and re-theme Game Details from each game\'s cover art.',
                style: TextStyle(fontSize: 12),
              ),
              value: theme.perGameDynamicColor,
              onChanged: theme.setPerGameDynamicColor,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Accent',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(ThemeController.accents.length, (i) {
              final selected = theme.accentIndex == i;
              return ChoiceChip(
                avatar: CircleAvatar(
                  backgroundColor: ThemeController.accents[i],
                ),
                label: Text(ThemeController.accentLabels[i]),
                selected: selected,
                onSelected: (_) => theme.setAccentIndex(i),
              );
            }),
          ),
          const SizedBox(height: 22),
          Text(
            'Wrap-Up colors',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _modeCard(
                context,
                label: 'Year',
                subtitle: 'Signature',
                selected: theme.wrappedColorMode == WrappedColorMode.year,
                preview: const LinearGradient(
                  colors: [
                    Color(0xFF12296B),
                    Color(0xFF54D8FF),
                    Color(0xFFB599FF),
                  ],
                ),
                onTap: () => theme.setWrappedColorMode(WrappedColorMode.year),
              ),
              const SizedBox(width: 8),
              _modeCard(
                context,
                label: 'Dynamic',
                subtitle: 'Material You',
                selected:
                    theme.wrappedColorMode == WrappedColorMode.dynamic,
                preview: LinearGradient(
                  colors: [cs.primary, cs.tertiary],
                ),
                onTap: () =>
                    theme.setWrappedColorMode(WrappedColorMode.dynamic),
              ),
              const SizedBox(width: 8),
              _modeCard(
                context,
                label: 'Classic PS',
                subtitle: 'Cobalt & neon',
                selected:
                    theme.wrappedColorMode == WrappedColorMode.classic,
                preview: LinearGradient(
                  colors: [
                    WrappedPalette.classic(isDark: true).introBg,
                    WrappedPalette.classic(isDark: true).heroAccentA,
                  ],
                ),
                onTap: () =>
                    theme.setWrappedColorMode(WrappedColorMode.classic),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'App icon',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Changes the SaveState icon inside the app and switches your Android launcher icon (some launchers take a moment to refresh).',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final cols = width >= 860 ? 5 : (width >= 540 ? 3 : 2);
              final wide = cols >= 3;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: AppIconId.values.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: wide ? 140 : 132,
                ),
                itemBuilder: (context, index) {
                  final icon = AppIconId.values[index];
                  final selected = theme.appIconId == icon;
                  return Material(
                    color: selected
                        ? cs.primary.withValues(alpha: 0.12)
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        final applied = await theme.setAppIcon(icon);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              applied
                                  ? 'App icon set to ${icon.label}'
                                  : 'In-app icon set to ${icon.label}',
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: wide ? 12 : 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            width: selected ? 2 : 1,
                            color: selected ? cs.primary : cs.outlineVariant,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SaveStateMark(size: wide ? 56 : 48, iconId: icon),
                            const SizedBox(height: 6),
                            Text(
                              icon.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: selected ? cs.primary : cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              icon.games,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                height: 1.2,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 18),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: cs.surfaceContainerHighest,
              child: const SaveStateMark(size: 32),
            ),
            title: const Text('Material You'),
            subtitle: const Text(
              'Colors follow your wallpaper when Dynamic is on. On Android 13+ enable Themed icons in wallpaper settings to tint the home-screen memory-card icon too.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeCard(
    BuildContext context, {
    required String label,
    required String subtitle,
    required bool selected,
    required Gradient preview,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: selected
            ? cs.primary.withOpacity(0.12)
            : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                width: selected ? 2 : 1,
                color: selected ? cs.primary : cs.outlineVariant,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: preview,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? cs.primary : cs.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderPage extends StatelessWidget {
  const _OrderPage(this.surface);
  final LayoutSurface surface;

  @override
  Widget build(BuildContext context) {
    final layout = context.watch<HomeLayoutController>();
    final cs = Theme.of(context).colorScheme;
    final sections = layout.sectionsFor(surface);
    final home = surface == LayoutSurface.home;
    return Scaffold(
      appBar: AppBar(
        title: Text(home ? 'Order in Home' : 'Order in Discover'),
        actions: [
          TextButton(
            onPressed: () => layout.reset(surface),
            child: const Text('Reset'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              home
                  ? 'Show, hide, and drag to reorder Home. Empty lists stay hidden.'
                  : 'Show, hide, and drag to reorder Discover. Empty lists stay hidden.',
            ),
          ),
          if (!home)
            SwitchListTile(
              title: const Text('Auto-play carousel'),
              subtitle: const Text('Rotate featured games on Discover'),
              value: layout.heroAutoplay,
              onChanged: layout.setHeroAutoplay,
            ),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sections.length,
            onReorder: (from, to) => layout.reorder(surface, from, to),
            itemBuilder: (context, index) {
              final row = sections[index];
              return ListTile(
                key: ValueKey(row.id),
                leading: Icon(Icons.drag_handle, color: cs.onSurfaceVariant),
                title: Text(homeSectionTitles[row.id] ?? row.id),
                subtitle: Text(homeSectionHints[row.id] ?? 'Catalog rail'),
                trailing: Switch(
                  value: row.enabled,
                  onChanged: (value) => layout.toggle(surface, row.id, value),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AccountPage extends StatelessWidget {
  const _AccountPage();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: auth.isSignedIn
          ? LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    32 + floatingPillClearance(context),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: const ProfileEditor(),
                  ),
                );
              },
            )
          : Center(
              child: FilledButton(
                onPressed: () => context.push('/login'),
                child: const Text('Sign in'),
              ),
            ),
    );
  }
}

class _Ps5ActivityPage extends StatefulWidget {
  const _Ps5ActivityPage();

  @override
  State<_Ps5ActivityPage> createState() => _Ps5ActivityPageState();
}

class _Ps5ActivityPageState extends State<_Ps5ActivityPage> {
  bool _loading = true;
  bool _busy = false;
  Map<String, dynamic>? _device;
  Map<String, dynamic>? _freshResult;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final devices = await context.read<ApiClient>().getPs5Devices();
      if (mounted) {
        setState(() => _device = devices.isNotEmpty ? devices.first : null);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await context.read<ApiClient>().createPs5Device();
      if (mounted) setState(() => _freshResult = result);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reissue() async {
    final existing = _device;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (existing != null) {
        await context.read<ApiClient>().deletePs5Device(existing['id'] as String);
      }
      final result = await context.read<ApiClient>().createPs5Device();
      if (mounted) {
        setState(() {
          _device = null;
          _freshResult = result;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final token = _freshResult?['token'] as String?;
    final id = _freshResult?['id'] as String?;

    return Scaffold(
      appBar: AppBar(title: const Text('PS5 Activity')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.sync_rounded, color: cs.onPrimaryContainer, size: 28),
                      const SizedBox(height: 14),
                      Text(
                        'SaveState can keep a history of what you actually played.',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No PC, Raspberry Pi, FTP polling, or LAN bridge is needed. A one-shot payload reads completed PS5 sessions and uploads only new history.',
                        style: TextStyle(color: cs.onPrimaryContainer.withOpacity(.82), height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (_error != null) ...[
                  Text(_error!, style: TextStyle(color: cs.error)),
                  const SizedBox(height: 12),
                ],
                if (_device != null && token == null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.check_circle_rounded, color: cs.primary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'PS5 connection set up',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Device: ${_device!['name'] ?? 'PS5'}',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                          if (_device!['lastSeenAt'] != null)
                            Text(
                              'Last seen: ${_device!['lastSeenAt']}',
                              style: TextStyle(color: cs.onSurfaceVariant),
                            )
                          else
                            Text(
                              'Not seen yet — run the payload on your PS5',
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _reissue,
                    icon: _busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label: Text(_busy ? 'Working…' : 'Lost the token? Reissue it'),
                  ),
                ],
                if (_device == null && token == null)
                  FilledButton.icon(
                    onPressed: _busy ? null : _create,
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_rounded),
                    label: Text(_busy ? 'Creating…' : 'Create PS5 connection'),
                  ),
                if (token != null && id != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'One-time setup values',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'This token will not be shown again — copy it now.',
                            style: TextStyle(color: cs.error, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          const SelectableText(
                            'ENDPOINT=https://save-state-jade.vercel.app/api/activity/ingest',
                          ),
                          const SizedBox(height: 8),
                          SelectableText('DEVICE_ID=$id'),
                          const SizedBox(height: 8),
                          SelectableText('TOKEN=$token'),
                          const SizedBox(height: 14),
                          Text(
                            'Put these three lines in /data/savestate-sync/config on the PS5. The payload harvests completed sessions and exits when it is caught up.',
                            style: TextStyle(color: cs.onSurfaceVariant, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _BackupPage extends StatefulWidget {
  const _BackupPage();

  @override
  State<_BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<_BackupPage> {
  bool _busy = false;

  String _filename(String ext) {
    final now = DateTime.now();
    final dd = now.day.toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    return 'savestate-library-$dd-$mm-${now.year}.$ext';
  }

  Future<void> _export(String ext) async {
    final auth = context.read<AuthController>();
    if (!auth.isSignedIn) {
      context.push('/login');
      return;
    }
    setState(() => _busy = true);
    try {
      final backup = await context.read<ApiClient>().exportBackup();
      final name = _filename(ext);
      final body = ext == 'csv'
          ? _toCsv(backup)
          : const JsonEncoder.withIndent('  ').convert(backup);
      await Share.shareXFiles([
        XFile.fromData(
          utf8.encode(body),
          mimeType: ext == 'csv' ? 'text/csv' : 'application/json',
          name: name,
        ),
      ], fileNameOverrides: [name]);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _toCsv(Map<String, dynamic> backup) {
    final entries = backup['entries'];
    final rows = <String>[
      'catalogId,title,status,score,hours,favorite,notes,startedAt,finishedAt',
    ];
    if (entries is List) {
      for (final raw in entries) {
        if (raw is! Map) continue;
        String cell(Object? v) {
          final text = v?.toString() ?? '';
          if (text.contains(',') || text.contains('\"') || text.contains('\n')) {
            return '\"${text.replaceAll('\"', '\"\"')}\"';
          }
          return text;
        }
        rows.add([
          cell(raw['catalogId']),
          cell(raw['title']),
          cell(raw['status']),
          cell(raw['score']),
          cell(raw['hours']),
          cell(raw['favorite']),
          cell(raw['notes']),
          cell(raw['startedAt']),
          cell(raw['finishedAt']),
        ].join(','));
      }
    }
    return '${rows.join('\n')}\n';
  }

  Future<void> _import() async {
    final auth = context.read<AuthController>();
    if (!auth.isSignedIn) {
      context.push('/login');
      return;
    }
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json', 'csv'],
      withData: true,
    );
    final file = picked?.files.single;
    if (file == null) return;
    final bytes = file.bytes;
    if (bytes == null) return;
    setState(() => _busy = true);
    try {
      final text = utf8.decode(bytes);
      Object body = text;
      try {
        body = jsonDecode(text);
      } catch (_) {}
      final result = await context.read<ApiClient>().importBackup(body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${result.added} new, updated ${result.updated}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Backup')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            auth.isSignedIn
                ? 'Download a copy of your library, or restore from a previous SaveState file. Import merges by game — it does not delete anything already on this account.'
                : 'Sign in to export or restore your library.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : () => _export('json'),
            child: Text(_busy ? 'Working…' : 'Export JSON'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _busy ? null : () => _export('csv'),
            child: const Text('Export CSV'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _busy ? null : _import,
            child: const Text('Import JSON or CSV'),
          ),
        ],
      ),
    );
  }
}
