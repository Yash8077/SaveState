import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

/// August–December 2026 log. Same figures as the web wrap.
class WrapUpScreen extends StatefulWidget {
  const WrapUpScreen({super.key});

  @override
  State<WrapUpScreen> createState() => _WrapUpScreenState();
}

class _Tone {
  const _Tone({required this.a1, required this.a2, required this.a3, required this.cb});
  final Color a1;
  final Color a2;
  final Color a3;
  final Color cb;
}

class _WrapUpScreenState extends State<WrapUpScreen> {
  final _page = PageController();
  final _shareKey = GlobalKey();
  int _index = 0;
  int _palette = 0;
  bool _square = false;
  int? _open;

  static const _bg = Color(0xFF090B10);
  static const _sh = Color(0xFF1B202B);
  static const _ol = Color(0xFF2B3243);
  static const _tx = Color(0xFFF4F6FB);
  static const _mu = Color(0xFF9AA3B8);

  static const _palettes = <_Tone>[
    _Tone(a1: Color(0xFF4FD8FF), a2: Color(0xFFC93CFF), a3: Color(0xFFB8F53C), cb: Color(0xFF1535B5)),
    _Tone(a1: Color(0xFF5EE0D0), a2: Color(0xFF7AA2FF), a3: Color(0xFFB6E07A), cb: Color(0xFF0E6B62)),
    _Tone(a1: Color(0xFFC9A6FF), a2: Color(0xFFFF8AD4), a3: Color(0xFF9AD7FF), cb: Color(0xFF4A2C86)),
    _Tone(a1: Color(0xFFFFB15A), a2: Color(0xFFFF7A90), a3: Color(0xFFFFE08A), cb: Color(0xFF8A3E12)),
    _Tone(a1: Color(0xFFFF8CB8), a2: Color(0xFFFFB070), a3: Color(0xFFFFD0E0), cb: Color(0xFF7A2348)),
  ];

  _Tone get tone => _palettes[_palette];

  void _go(int i) {
    final next = i.clamp(0, 10);
    _page.animateToPage(next, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  Future<void> _save() async {
    final boundary = _shareKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return;
    await Share.shareXFiles([
      XFile.fromData(
        bytes.buffer.asUint8List(),
        mimeType: 'image/png',
        name: _square ? 'savestate-2026-square.png' : 'savestate-2026-story.png',
      ),
    ]);
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final land = size.width > size.height;
    final pages = [
      _intro,
      _games,
      _most,
      _detail,
      _genres,
      _hours,
      _months,
      _rhythm,
      _trophies,
      _highlights,
      _share,
    ];
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          PageView.builder(
            controller: _page,
            scrollDirection: Axis.vertical,
            itemCount: pages.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => pages[i](context, land),
          ),
          Positioned(
            left: 8,
            right: 8,
            top: MediaQuery.paddingOf(context).top + 4,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.canPop() ? context.pop() : context.go('/stats'),
                  icon: const Icon(Icons.arrow_back, color: _tx),
                  tooltip: 'Back',
                ),
                const Spacer(),
                for (var i = 0; i < _palettes.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: GestureDetector(
                      onTap: () => setState(() => _palette = i),
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _palettes[i].a1,
                          border: Border.all(color: _palette == i ? Colors.white : Colors.transparent, width: 2),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 10),
                Text('${_index + 1} / 11', style: const TextStyle(color: _tx, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
              ],
            ),
          ),
          if (!land)
            Positioned(
              left: 12,
              right: 12,
              top: MediaQuery.paddingOf(context).top + 2,
              child: Row(
                children: [
                  for (var i = 0; i < 11; i++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _go(i),
                        child: Container(
                          height: 28,
                          alignment: Alignment.center,
                          child: Container(
                            height: 3,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            color: i == _index ? Colors.white : i < _index ? tone.a1 : Colors.white24,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (_open != null) _sheet(_open!),
        ],
      ),
    );
  }

  Widget _slide(bool glitch, bool blue, Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: blue
            ? LinearGradient(colors: [tone.cb, const Color(0xFF05070E)], begin: Alignment.topLeft, end: Alignment.bottomRight)
            : null,
        color: blue || glitch ? null : _bg,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 52, 20, 16),
          child: child,
        ),
      ),
    );
  }

  Widget _h(String text) => Text(
        text.toUpperCase(),
        style: const TextStyle(color: _tx, fontSize: 28, fontWeight: FontWeight.w800, height: 1, letterSpacing: -0.4),
      );

  Widget _cover(String? key, {double? width, double radius = 16}) {
    final asset = switch (key) {
      'unc' => 'assets/wrap/unc.jpg',
      'gow' => 'assets/wrap/gow.jpg',
      'astro' => 'assets/wrap/astro.jpg',
      'spid' => 'assets/wrap/spid.jpg',
      _ => null,
    };
    if (asset == null) {
      return Container(
        width: width,
        alignment: Alignment.bottomLeft,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(colors: [Color(0xFF8C1E2C), Color(0xFF1A0C10)]),
        ),
        child: const Text('007\nFirst Light', style: TextStyle(color: Color(0xFFFFF5F4), fontWeight: FontWeight.w800)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(asset, width: width, fit: BoxFit.cover),
    );
  }

  Widget _intro(BuildContext context, bool land) {
    final copy = Column(
      crossAxisAlignment: land ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _chip('SAVESTATE · 2026'),
        const SizedBox(height: 12),
        Text('2026\nWRAP-UP_', textAlign: land ? TextAlign.left : TextAlign.center, style: TextStyle(color: _tx, fontSize: land ? 40 : 52, fontWeight: FontWeight.w800, height: 0.9)),
        const SizedBox(height: 8),
        const Text('Yash Mishra · 15 games · 126 hours', style: TextStyle(color: Color(0xFFD7E2FF))),
      ],
    );
    final fan = SizedBox(height: land ? 160 : 210, child: _fan(const ['astro', 'gow', 'unc', 'spid']));
    return _slide(false, true, land ? Row(children: [Expanded(child: copy), Expanded(child: fan)]) : Column(mainAxisAlignment: MainAxisAlignment.center, children: [copy, const SizedBox(height: 18), fan]));
  }

  Widget _fan(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final key in keys)
          Transform.rotate(
            angle: (keys.indexOf(key) - 1.5) * 0.08,
            child: SizedBox(width: 78, height: 110, child: _cover(key, radius: 14)),
          ),
      ],
    );
  }

  Widget _games(BuildContext context, bool land) {
    final copy = Column(
      crossAxisAlignment: land ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        _h('Looking back_'),
        const Text('You played', style: TextStyle(color: _mu)),
        Text('15', style: TextStyle(color: tone.a3, fontSize: land ? 72 : 96, fontWeight: FontWeight.w800, height: 0.9)),
        const Text('GAMES IN 2026', style: TextStyle(color: _tx, fontWeight: FontWeight.w800, fontSize: 22)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [_chip('49 days played'), _chip('7-day best streak')]),
      ],
    );
    final fan = _fan(const ['gow', 'unc', 'astro']);
    return _slide(true, false, land ? Row(children: [Expanded(child: fan), const SizedBox(width: 16), Expanded(child: copy)]) : Column(mainAxisAlignment: MainAxisAlignment.center, children: [fan, const SizedBox(height: 16), copy]));
  }

  Widget _most(BuildContext context, bool land) {
    final hero = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(aspectRatio: land ? 1 : 1.4, child: _cover('unc')),
        const SizedBox(height: 8),
        const Text('1 · Uncharted: The Nathan Drake Collection', style: TextStyle(color: _tx, fontWeight: FontWeight.w800)),
        Text('44h', style: TextStyle(color: tone.a2, fontWeight: FontWeight.w800)),
      ],
    );
    final rest = Column(
      children: [
        _rank(2, 'gow', 'God of War', 34, 34),
        _rank(3, 'astro', 'ASTRO BOT', 24, 34),
        _rank(4, 'spid', "Marvel's Spider-Man 2", 12, 34),
        _rank(5, '007', '007 First Light', 3, 34),
      ],
    );
    return _slide(
      false,
      false,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _h('Your most-played games_'),
          const SizedBox(height: 12),
          Expanded(child: land ? Row(children: [Expanded(child: hero), const SizedBox(width: 16), Expanded(child: SingleChildScrollView(child: rest))]) : SingleChildScrollView(child: Column(children: [hero, const SizedBox(height: 10), rest]))),
        ],
      ),
    );
  }

  Widget _rank(int n, String key, String title, int hours, int max) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 42, height: 56, child: _cover(key, radius: 8)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$n · $title', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _tx, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: hours / max, color: tone.a2, backgroundColor: _ol, minHeight: 6, borderRadius: BorderRadius.circular(8)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('${hours}h', style: const TextStyle(color: _tx, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, bool land) {
    final games = [
      ('unc', 'Uncharted: The Nathan Drake Collection', 44, 35, 28, 0),
      ('gow', 'God of War', 34, 27, 10, 1),
      ('astro', 'ASTRO BOT', 24, 19, 36, 2),
      ('spid', "Marvel's Spider-Man 2", 12, 10, 8, 3),
    ];
    return _slide(
      false,
      false,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _h('Your top games in detail_'),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: games.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final g = games[i];
                return SizedBox(
                  width: land ? 220 : 250,
                  child: Material(
                    color: _sh,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => setState(() => _open = g.$6),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _cover(g.$1)),
                            const SizedBox(height: 8),
                            Text(g.$2, maxLines: 2, style: const TextStyle(color: _tx, fontWeight: FontWeight.w800)),
                            Text('${g.$3}h · ${g.$5} sessions · ${g.$4}%', style: const TextStyle(color: _mu)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Text('Tap a card for hours, sessions and trophies.', style: TextStyle(color: _mu)),
        ],
      ),
    );
  }

  Widget _genres(BuildContext context, bool land) {
    const genres = [('Adventure', 37), ('Role-playing (RPG)', 24), ('Hack and slash', 24), ('Action', 10)];
    final hero = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: tone.a3), color: _sh),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SIGNATURE GENRE', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800)),
          Text('Adventure', style: TextStyle(color: tone.a3, fontSize: 32, fontWeight: FontWeight.w800)),
          const Text('37% of your 2026 sessions, led by Uncharted.', style: TextStyle(color: _mu)),
        ],
      ),
    );
    final bars = Column(
      children: [
        for (final g in genres)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                Row(children: [Expanded(child: Text(g.$1, style: const TextStyle(color: _tx, fontWeight: FontWeight.w700))), Text('${g.$2}%', style: const TextStyle(color: _tx, fontWeight: FontWeight.w800))]),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: (g.$2 * 2.4).clamp(0, 100) / 100, color: tone.a1, backgroundColor: _ol, minHeight: 8, borderRadius: BorderRadius.circular(8)),
              ],
            ),
          ),
      ],
    );
    return _slide(false, false, land ? Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_h('Your top genres_'), const SizedBox(height: 12), hero])), const SizedBox(width: 16), Expanded(child: bars)]) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_h('Your top genres_'), const SizedBox(height: 12), hero, const SizedBox(height: 12), bars]));
  }

  Widget _hours(BuildContext context, bool land) {
    final art = Image.asset('assets/wrap/ps5.webp', height: land ? 180 : 220, fit: BoxFit.contain);
    final copy = Column(
      crossAxisAlignment: land ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        _h('Where your year happened_'),
        const Text('Across 15 games you logged', style: TextStyle(color: _mu)),
        Text('126', style: TextStyle(color: tone.a2, fontSize: land ? 72 : 96, fontWeight: FontWeight.w800, height: 0.85)),
        const Text('HOURS ON PS5', style: TextStyle(color: _tx, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _chip('Averaging 2.6h every active day'),
      ],
    );
    return _slide(true, false, land ? Row(children: [Expanded(child: art), Expanded(child: copy)]) : Column(mainAxisAlignment: MainAxisAlignment.center, children: [art, const SizedBox(height: 12), copy]));
  }

  Widget _months(BuildContext context, bool land) {
    const months = [
      ('August', 72, 7, 'gow', 'God of War', 34),
      ('September', 22, 4, 'unc', 'Uncharted', 18),
      ('October', 6, 3, 'unc', 'Uncharted', 5),
      ('November', 10, 4, 'unc', 'Uncharted', 6),
      ('December', 16, 8, 'spid', 'Spider-Man 2', 12),
    ];
    return _slide(
      false,
      false,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _h('Every month had its own story_'),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: months.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final m = months[i];
                return Container(
                  width: land ? 180 : 230,
                  decoration: BoxDecoration(color: _sh, borderRadius: BorderRadius.circular(22), border: Border.all(color: tone.a3, width: 2)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _cover(m.$4, radius: 0)),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.$1.toUpperCase(), style: TextStyle(color: tone.a3, fontWeight: FontWeight.w800, fontSize: 12)),
                            Text('Top game · ${m.$5} (${m.$6}h)', style: const TextStyle(color: _tx, fontWeight: FontWeight.w700)),
                            Text('${m.$2}h · ${m.$3} games', style: const TextStyle(color: _mu)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _rhythm(BuildContext context, bool land) {
    const days = [('Mon', 8), ('Tue', 30), ('Wed', 20), ('Thu', 14), ('Fri', 3), ('Sat', 27), ('Sun', 23)];
    final bars = SizedBox(
      height: land ? 120 : 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in days)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${d.$2}h', style: const TextStyle(color: _mu, fontSize: 10)),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: d.$2 / 30,
                          widthFactor: 1,
                          child: DecoratedBox(decoration: BoxDecoration(color: d.$2 == 30 ? tone.a2 : _ol, borderRadius: BorderRadius.circular(8))),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(d.$1, style: const TextStyle(color: _tx, fontWeight: FontWeight.w800, fontSize: 11)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    final notes = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: const [
        _Note('Busiest weekday', 'Tuesday', '30h · 24%'),
        _Note('Biggest single day', '29 Aug · 15h', 'Uncharted'),
        _Note('Most returned to', 'ASTRO BOT', '18 days'),
        _Note('Busiest month', 'August', '72h · God of War'),
      ],
    );
    return _slide(false, false, land ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [_h('Your rhythm_'), const SizedBox(height: 8), bars])), const SizedBox(width: 12), Expanded(child: SingleChildScrollView(child: notes))]) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_h('Your rhythm_'), const SizedBox(height: 8), bars, const SizedBox(height: 12), Expanded(child: SingleChildScrollView(child: notes))]));
  }

  Widget _trophies(BuildContext context, bool land) {
    Widget tier(String asset, String n, String label, {bool big = false}) {
      return Column(
        children: [
          Image.asset(asset, height: big ? (land ? 72 : 110) : (land ? 40 : 56), fit: BoxFit.contain),
          Text(n, style: TextStyle(color: big ? tone.a1 : _tx, fontWeight: FontWeight.w800, fontSize: big ? 36 : 22)),
          Text(label, style: const TextStyle(color: _mu, fontSize: 12)),
        ],
      );
    }

    return _slide(
      true,
      false,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _h('Trophies happened_'),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              tier('assets/wrap/platinum.png', '1', 'Platinum', big: true),
              tier('assets/wrap/gold.png', '5', 'Gold'),
              tier('assets/wrap/silver.png', '27', 'Silver'),
              tier('assets/wrap/bronze.png', '125', 'Bronze'),
            ],
          ),
          const SizedBox(height: 12),
          const Text.rich(TextSpan(style: TextStyle(color: _mu), children: [TextSpan(text: 'Every tier counts toward your '), TextSpan(text: '158', style: TextStyle(color: Color(0xFFB8F53C), fontWeight: FontWeight.w800)), TextSpan(text: ' tracked trophies.')])),
        ],
      ),
    );
  }

  Widget _highlights(BuildContext context, bool land) {
    const items = [
      ('astro', 'assets/wrap/platinum.png', 'Astro-nomical!', "Earned all Trophies. Well done and see you in Astro's next adventure!"),
      ('unc', 'assets/wrap/gold.png', 'Master Thief Collection', 'Find all Treasures and the Strange Relic'),
      ('gow', 'assets/wrap/gold.png', 'Last Wish', 'Spread the ashes'),
    ];
    return _slide(
      false,
      false,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _h('Trophies worth remembering_'),
          const SizedBox(height: 12),
          Expanded(
            child: land
                ? Row(children: [for (final item in items) Expanded(child: Padding(padding: const EdgeInsets.only(right: 8), child: _highlight(item.$1, item.$2, item.$3, item.$4)))])
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => SizedBox(width: 240, child: _highlight(items[i].$1, items[i].$2, items[i].$3, items[i].$4)),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _highlight(String art, String cup, String title, String detail) {
    return Container(
      decoration: BoxDecoration(color: _sh, borderRadius: BorderRadius.circular(20), border: Border.all(color: tone.a2, width: 2)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _cover(art, radius: 0),
                Positioned(right: 8, bottom: 8, child: Image.asset(cup, height: 36, fit: BoxFit.contain)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: _tx, fontWeight: FontWeight.w800)),
              Text(detail, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _mu, fontSize: 12)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _share(BuildContext context, bool land) {
    final card = RepaintBoundary(
      key: _shareKey,
      child: AspectRatio(
        aspectRatio: _square ? 1 : 9 / 16,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            image: const DecorationImage(image: AssetImage('assets/wrap/unc.jpg'), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SAVESTATE · 2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              const Spacer(),
              const Text('HOURS PLAYED', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text('126', style: TextStyle(color: tone.a3, fontSize: 48, fontWeight: FontWeight.w800, height: 0.9)),
              const Text('49 days · 7-day streak · 15 games', style: TextStyle(color: Colors.white, fontSize: 12)),
              const Spacer(),
              const Text('1 platinum · 5 gold · 27 silver · 125 bronze', style: TextStyle(color: Colors.white, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
    final controls = Column(
      crossAxisAlignment: land ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        _h('Thank you_'),
        const Text('Every hour from your 2026 log, ready to share.', style: TextStyle(color: Color(0xFFD7E2FF))),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(onPressed: () => setState(() => _square = false), child: const Text('Story 9:16')),
            OutlinedButton(onPressed: () => setState(() => _square = true), child: const Text('Square 1:1')),
            FilledButton(onPressed: _save, child: const Text('Save image')),
          ],
        ),
      ],
    );
    return _slide(
      false,
      true,
      land
          ? Row(children: [Expanded(child: Center(child: card)), const SizedBox(width: 16), Expanded(child: controls)])
          : Column(mainAxisAlignment: MainAxisAlignment.center, children: [SizedBox(width: 180, child: card), const SizedBox(height: 16), controls]),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: _ol), color: Colors.white10),
        child: Text(text, style: const TextStyle(color: _tx, fontWeight: FontWeight.w700, fontSize: 12)),
      );

  Widget _sheet(int index) {
    const rows = [
      ('unc', 'Uncharted: The Nathan Drake Collection', '44h (35%)', '28', '51'),
      ('gow', 'God of War', '34h (27%)', '10', null),
      ('astro', 'ASTRO BOT', '24h (19%)', '36', null),
      ('spid', "Marvel's Spider-Man 2", '12h (10%)', '8', null),
    ];
    final g = rows[index];
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _open = null),
        child: ColoredBox(
          color: Colors.black54,
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: 360,
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: _sh, borderRadius: BorderRadius.circular(24)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(aspectRatio: 16 / 10, child: _cover(g.$1, radius: 0)),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.$2, style: const TextStyle(color: _tx, fontWeight: FontWeight.w800, fontSize: 18)),
                          const SizedBox(height: 8),
                          Text('Play time  ${g.$3}', style: const TextStyle(color: _mu)),
                          Text('Sessions  ${g.$4}', style: const TextStyle(color: _mu)),
                          if (g.$5 != null) Text('Trophies  ${g.$5}', style: const TextStyle(color: _mu)),
                          const SizedBox(height: 12),
                          FilledButton(onPressed: () => setState(() => _open = null), child: const Text('Close')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.kicker, this.title, this.detail);
  final String kicker;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: const Color(0xFF1B202B), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF2B3243))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kicker.toUpperCase(), style: const TextStyle(color: Color(0xFF9AA3B8), fontSize: 10, fontWeight: FontWeight.w800)),
          Text(title, style: const TextStyle(color: Color(0xFFF4F6FB), fontWeight: FontWeight.w800)),
          Text(detail, style: const TextStyle(color: Color(0xFF9AA3B8), fontSize: 12)),
        ],
      ),
    );
  }
}
