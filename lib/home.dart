import 'package:flutter/material.dart';

import 'data.dart';
import 'game.dart';
import 'parent.dart';
import 'services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  Future<void> _open(ModeInfo m) async {
    Sfx.play('pop');
    Voice.say(Store.hindi ? m.hi : m.en);
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => GameScreen(info: m)));
    if (!mounted) return;
    setState(() {});
    Ads.maybeShowInterstitial();
  }

  Future<void> _parents() async {
    await openParents(context);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hi = Store.hindi;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6CCBFF), Color(0xFFBDE9FF), Color(0xFFFFF3D1)],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 30),
                    const SizedBox(width: 4),
                    Text('${Store.stars}',
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF4E342E))),
                  ]),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  tooltip: 'Parents',
                  onPressed: _parents,
                  icon: const Icon(Icons.lock_rounded),
                ),
              ]),
            ),
            AnimatedBuilder(
              animation: _bob,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, -10 * _bob.value),
                child: child,
              ),
              child: const Text('🎈', style: TextStyle(fontSize: 72)),
            ),
            const Text('Balloon Pop',
                style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFE65100),
                    height: 1.05)),
            Text(hi ? 'खेलो और सीखो!' : 'Play and learn!',
                style: const TextStyle(fontSize: 18, color: Color(0xFF6D4C41))),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(children: [
                  SizedBox(height: 130, width: double.infinity, child: _card(kModes[0], big: true)),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.1,
                    children: [for (final m in kModes.skip(1)) _card(m)],
                  ),
                ]),
              ),
            ),
            const BannerSlot(),
          ]),
        ),
      ),
    );
  }

  Widget _card(ModeInfo m, {bool big = false}) {
    final title = Store.hindi ? m.hi : m.en;
    return Material(
      color: m.color,
      borderRadius: BorderRadius.circular(28),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => _open(m),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: big
              ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(m.emoji, style: const TextStyle(fontSize: 60)),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                  ),
                ])
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(m.emoji, style: const TextStyle(fontSize: 52)),
                  const SizedBox(height: 6),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                ]),
        ),
      ),
    );
  }
}
