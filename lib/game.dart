import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'data.dart';
import 'services.dart';

class Balloon {
  Balloon({
    required this.x,
    required this.y,
    required this.speed,
    required this.r,
    required this.color,
    required this.item,
    required this.phase,
  });
  double x; // 0..1 of screen width
  double y; // pixels from top (body centre)
  final double speed;
  final double r;
  final Color color;
  final Item item;
  final double phase;
  double wiggle = 0;
  TextPainter? tp;
}

class Particle {
  Particle(this.p, this.v, this.c, this.life, this.size, {this.spin = 0});
  Offset p;
  Offset v;
  final Color c;
  double life;
  final double size;
  final double spin;
  double rot = 0;
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.info});
  final ModeInfo info;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static const goal = 6;

  late final Ticker _ticker;
  final _rnd = Random();
  final List<Balloon> _balloons = [];
  final List<Particle> _parts = [];
  Size _size = Size.zero;
  Duration _last = Duration.zero;
  double _time = 0;
  double _spawnT = 0;
  double _wrongSay = 0;
  Item? _target;
  int _got = 0;
  int _pops = 0;
  bool _done = false;

  bool get _free => widget.info.mode == Mode.free;
  bool get _eng => widget.info.mode == Mode.letters;
  bool get _hindi => Store.hindi && !_eng;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    if (_free) {
      Voice.say(Store.hindi ? 'गुब्बारे फोड़ो!' : 'Pop the balloons!');
    } else {
      _newTarget();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  // ---------- words ----------
  String _name(Item it) => _hindi ? it.hi : it.en;

  String _prompt(Item t) {
    final h = _hindi;
    switch (widget.info.mode) {
      case Mode.colors:
        return h ? '${t.hi} गुब्बारा फोड़ो!' : 'Pop the ${t.en} balloon!';
      case Mode.numbers:
        return h ? 'नंबर ${t.hi} ढूंढो!' : 'Find number ${t.en}!';
      case Mode.letters:
        return 'Find the letter ${t.label}!';
      case Mode.animals:
        return h ? '${t.hi} ढूंढो!' : 'Find the ${t.en}!';
      case Mode.free:
        return '';
    }
  }

  String _praise() {
    final list = _hindi
        ? const ['शाबाश!', 'बहुत बढ़िया!', 'वाह!', 'सही जवाब!']
        : const ['Great!', 'Super!', 'Well done!', 'Yay!'];
    return list[_rnd.nextInt(list.length)];
  }

  // ---------- game logic ----------
  void _newTarget({String lead = ''}) {
    final items = widget.info.items;
    Item t;
    do {
      t = items[_rnd.nextInt(items.length)];
    } while (items.length > 1 && identical(t, _target));
    _target = t;
    _spawnT = 0;
    Voice.say('$lead ${_prompt(t)}'.trim(), english: _eng);
  }

  Offset centerOf(Balloon b) =>
      Offset(b.x * _size.width + sin(_time * 1.6 + b.phase) * b.r * 0.15, b.y);

  void _spawn({Item? force}) {
    final w = _size.width, h = _size.height;
    final r = (min(w, h) * 0.12).clamp(40.0, 72.0).toDouble();
    final items = widget.info.items;
    final item = force ?? items[_rnd.nextInt(items.length)];
    final color = item.color ?? kPalette[_rnd.nextInt(kPalette.length)];
    var x = 0.15 + _rnd.nextDouble() * 0.7;
    for (var k = 0; k < 8; k++) {
      final cand = 0.15 + _rnd.nextDouble() * 0.7;
      final clear = _balloons.every(
          (b) => (b.x - cand).abs() * w > r * 1.9 || b.y < h - r * 2.6);
      if (clear) {
        x = cand;
        break;
      }
    }
    _balloons.add(Balloon(
      x: x,
      y: h + r * 1.3,
      speed: h / (7.0 + _rnd.nextDouble() * 3.5),
      r: r,
      color: color,
      item: item,
      phase: _rnd.nextDouble() * 6.28,
    ));
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 0.016
        : ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05).toDouble();
    _last = elapsed;
    if (_size == Size.zero || !mounted) return;
    _time += dt;
    final h = _size.height;

    if (!_done) {
      _spawnT -= dt;
      if (_spawnT <= 0 && _balloons.length < 9) {
        _spawnT = _free ? 0.8 : 1.05;
        final t = _target;
        final targetShowing = t != null &&
            _balloons.any((b) => identical(b.item, t) && b.y > h * 0.3);
        if (t != null && (!targetShowing || _rnd.nextDouble() < 0.3)) {
          _spawn(force: t);
        } else {
          _spawn();
        }
      }
    }

    for (final b in _balloons) {
      b.y -= b.speed * dt;
      if (b.wiggle > 0) b.wiggle = max(0.0, b.wiggle - dt);
    }
    _balloons.removeWhere((b) => b.y < -b.r * 3.5);

    for (final p in _parts) {
      p.life -= dt;
      p.p += p.v * dt;
      p.v = Offset(p.v.dx * 0.98, p.v.dy + (p.spin != 0 ? 60 : 420) * dt);
      p.rot += p.spin * dt;
    }
    _parts.removeWhere((p) => p.life <= 0 || p.p.dy > h + 40);
    if (_done && _parts.length < 160) _confetti(2);

    _wrongSay = max(0.0, _wrongSay - dt);
    setState(() {});
  }

  void _onTap(Offset pos) {
    if (_done) return;
    for (var i = _balloons.length - 1; i >= 0; i--) {
      final b = _balloons[i];
      final c = centerOf(b);
      if ((pos - c).distance < b.r * 1.2) {
        _hit(b, c);
        return;
      }
    }
  }

  void _hit(Balloon b, Offset c) {
    final t = _target;
    final correct = _free || t == null || identical(b.item, t);
    if (!correct) {
      b.wiggle = 0.5;
      Sfx.play('boop');
      if (_wrongSay <= 0) {
        _wrongSay = 1.5;
        Voice.say(_name(b.item), english: _eng);
      }
      return;
    }
    _balloons.remove(b);
    _burst(c, b.color);
    Sfx.play('pop');
    _pops++;
    if (_free) {
      Voice.say(_name(b.item));
      if (_pops % 10 == 0) {
        Store.addStars(1);
        Sfx.play('star');
        _confetti(40);
      }
      return;
    }
    _got++;
    if (_got >= goal) {
      _finish();
    } else {
      Sfx.play('ding');
      _newTarget(lead: _praise());
    }
  }

  void _finish() {
    _done = true;
    _target = null;
    Store.addStars(3);
    Ads.roundFinished();
    Sfx.play('win');
    Voice.say(_hindi ? 'शाबाश! तुमने कर दिखाया!' : 'Great job! You did it!',
        english: _eng);
    for (final b in List.of(_balloons)) {
      _burst(centerOf(b), b.color);
    }
    _balloons.clear();
  }

  void _restart() {
    setState(() {
      _done = false;
      _got = 0;
      _parts.clear();
    });
    _newTarget();
  }

  void _burst(Offset c, Color col) {
    for (var k = 0; k < 16; k++) {
      final a = _rnd.nextDouble() * pi * 2;
      final s = 120 + _rnd.nextDouble() * 260;
      _parts.add(Particle(
        c,
        Offset(cos(a) * s, sin(a) * s - 80),
        k.isEven ? col : Colors.white,
        0.6 + _rnd.nextDouble() * 0.4,
        4 + _rnd.nextDouble() * 6,
      ));
    }
  }

  void _confetti(int n) {
    for (var k = 0; k < n; k++) {
      _parts.add(Particle(
        Offset(_rnd.nextDouble() * _size.width, -10),
        Offset((_rnd.nextDouble() - 0.5) * 80, 120 + _rnd.nextDouble() * 120),
        kPalette[_rnd.nextInt(kPalette.length)],
        6,
        8 + _rnd.nextDouble() * 6,
        spin: (_rnd.nextDouble() - 0.5) * 10,
      ));
    }
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, cons) {
        _size = Size(cons.maxWidth, cons.maxHeight);
        return Stack(children: [
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => _onTap(e.localPosition),
              child: CustomPaint(painter: _Painter(this)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _topBar(),
            ),
          ),
          if (_done) Positioned.fill(child: _celebration()),
        ]);
      }),
    );
  }

  Widget _topBar() {
    final t = _target;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _roundBtn(Icons.arrow_back_rounded, () => Navigator.of(context).pop()),
      const SizedBox(width: 10),
      Expanded(
        child: _free
            ? Align(alignment: Alignment.centerLeft, child: _freeChip())
            : (t == null ? const SizedBox() : _promptChip(t)),
      ),
    ]);
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, size: 30, color: const Color(0xFF5D4037)),
          ),
        ),
      );

  BoxDecoration get _chipDeco => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))
        ],
      );

  Widget _freeChip() {
    final toNext = 10 - (_pops % 10);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: _chipDeco,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Text('🎈', style: TextStyle(fontSize: 28)),
        const SizedBox(width: 8),
        Text('$_pops',
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF4E342E))),
        const SizedBox(width: 14),
        const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 26),
        Text(' $toNext',
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF8D6E63))),
      ]),
    );
  }

  Widget _promptChip(Item t) {
    return GestureDetector(
      onTap: () => Voice.say(_prompt(t), english: _eng),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: _chipDeco,
        child: Row(children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.color ?? const Color(0xFFFFF3E0),
              shape: BoxShape.circle,
            ),
            child: Text(t.label,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF5D4037))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_prompt(t),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4E342E))),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(
                    goal,
                    (i) => Icon(
                      i < _got ? Icons.star_rounded : Icons.star_border_rounded,
                      color: const Color(0xFFFFB300),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.volume_up_rounded, color: Color(0xFFFF7043)),
        ]),
      ),
    );
  }

  Widget _bigBtn(String text, IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 62,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 30),
        label: Text(text,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _celebration() {
    final h = _hindi;
    return Container(
      color: const Color(0x55000000),
      alignment: Alignment.center,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.3, end: 1.0),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (context, s, child) => Transform.scale(scale: s, child: child),
        child: Container(
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 64),
                Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 84),
                Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 64),
              ],
            ),
            Text(h ? 'शाबाश!' : 'Great job!',
                style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFF7043))),
            const SizedBox(height: 4),
            Text(h ? '+3 सितारे मिले' : 'You earned 3 stars',
                style: const TextStyle(fontSize: 18, color: Color(0xFF6D4C41))),
            const SizedBox(height: 20),
            _bigBtn(h ? 'फिर से खेलो' : 'Play again', Icons.replay_rounded,
                const Color(0xFF43A047), _restart),
            const SizedBox(height: 12),
            _bigBtn(h ? 'होम' : 'Home', Icons.home_rounded,
                const Color(0xFFFF7043), () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter(this.s);
  final _GameScreenState s;

  @override
  void paint(Canvas canvas, Size size) {
    _sky(canvas, size);
    for (final b in s._balloons) {
      _balloon(canvas, b);
    }
    for (final p in s._parts) {
      final a = p.life.clamp(0.0, 1.0).toDouble();
      final paint = Paint()..color = p.c.withAlpha((a * 255).round());
      if (p.spin != 0) {
        canvas.save();
        canvas.translate(p.p.dx, p.p.dy);
        canvas.rotate(p.rot);
        canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
            paint);
        canvas.restore();
      } else {
        canvas.drawCircle(p.p, p.size * (0.4 + a * 0.6), paint);
      }
    }
  }

  void _sky(Canvas c, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    c.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6CCBFF), Color(0xFFBDE9FF), Color(0xFFFFF3D1)],
        ).createShader(rect),
    );
    final sun = Offset(w * 0.82, h * 0.2);
    c.drawCircle(sun, 74, Paint()..color = const Color(0x40FFE082));
    c.drawCircle(sun, 48, Paint()..color = const Color(0xFFFFE082));

    final cloud = Paint()..color = const Color(0xE6FFFFFF);
    for (var i = 0; i < 4; i++) {
      final speed = 10.0 + i * 6;
      final span = w + 240;
      final x = ((i * 280 + s._time * speed) % span) - 120;
      final y = h * (0.16 + i * 0.17);
      final k = 1.0 - i * 0.12;
      c.drawCircle(Offset(x, y), 26 * k, cloud);
      c.drawCircle(Offset(x + 30 * k, y - 12 * k), 32 * k, cloud);
      c.drawCircle(Offset(x + 62 * k, y), 24 * k, cloud);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 20 * k, y, 104 * k, 24 * k), Radius.circular(12 * k)),
          cloud);
    }

    final back = Path()
      ..moveTo(0, h * 0.86)
      ..quadraticBezierTo(w * 0.3, h * 0.77, w * 0.62, h * 0.87)
      ..quadraticBezierTo(w * 0.86, h * 0.93, w, h * 0.83)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    c.drawPath(back, Paint()..color = const Color(0xFF9BDB74));
    final front = Path()
      ..moveTo(0, h * 0.93)
      ..quadraticBezierTo(w * 0.45, h * 0.86, w, h * 0.94)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    c.drawPath(front, Paint()..color = const Color(0xFF6CC24A));
  }

  void _balloon(Canvas c, Balloon b) {
    final ctr = s.centerOf(b);
    final r = b.r;
    final wig = b.wiggle > 0 ? sin(b.wiggle * 40) * 0.25 * (b.wiggle / 0.5) : 0.0;
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.rotate(wig + sin(s._time * 1.6 + b.phase) * 0.05);

    final string = Path()
      ..moveTo(0, r * 1.05)
      ..quadraticBezierTo(r * 0.3 * sin(s._time * 2 + b.phase), r * 1.6, 0, r * 2.2);
    c.drawPath(
        string,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x99555555));

    final knot = Path()
      ..moveTo(-r * 0.11, r * 1.1)
      ..lineTo(r * 0.11, r * 1.1)
      ..lineTo(0, r * 0.96)
      ..close();
    c.drawPath(knot, Paint()..color = Color.lerp(b.color, Colors.black, 0.2)!);

    final body = Rect.fromCenter(center: Offset.zero, width: r * 1.75, height: r * 2.05);
    c.drawOval(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 0.9,
          colors: [
            Color.lerp(b.color, Colors.white, 0.45)!,
            b.color,
            Color.lerp(b.color, Colors.black, 0.22)!,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(body),
    );
    c.drawOval(
        Rect.fromCenter(
            center: Offset(-r * 0.4, -r * 0.5), width: r * 0.3, height: r * 0.55),
        Paint()..color = const Color(0x88FFFFFF));

    if (b.item.label.isNotEmpty) {
      final tp = b.tp ??= (TextPainter(
        text: TextSpan(
          text: b.item.label,
          style: TextStyle(
            fontSize: r * 0.85,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            shadows: const [
              Shadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout());
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
