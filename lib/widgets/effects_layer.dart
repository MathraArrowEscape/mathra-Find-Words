import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../models/effects.dart';

/// Draws an animated effect. Every particle position is a pure function of
/// time, so there is no particle state to manage.
class EffectLayer extends StatefulWidget {
  final GameEffect effect;
  final Color color;
  final bool lightBackground;

  const EffectLayer({
    super.key,
    required this.effect,
    required this.color,
    this.lightBackground = false,
  });

  @override
  State<EffectLayer> createState() => _EffectLayerState();
}

class _EffectLayerState extends State<EffectLayer>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier(0);
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) => _time.value = d.inMicroseconds / 1e6)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.effect == GameEffect.none) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _EffectPainter(
            _time,
            widget.effect,
            widget.color,
            widget.lightBackground,
          ),
        ),
      ),
    );
  }
}

class _EffectPainter extends CustomPainter {
  final ValueNotifier<double> time;
  final GameEffect effect;
  final Color color;
  final bool light;

  _EffectPainter(this.time, this.effect, this.color, this.light)
      : super(repaint: time);

  static final List<List<double>> _seed = () {
    final r = Random(7);
    return List.generate(160, (_) => List.generate(6, (_) => r.nextDouble()));
  }();

  static final Map<String, TextPainter> _glyphs = {};

  static const _party = [
    Color(0xFFFF4757),
    Color(0xFF00CEC9),
    Color(0xFFFFA502),
    Color(0xFF9B59B6),
    Color(0xFF2ECC71),
    Color(0xFF0984E3),
    Color(0xFFE84393),
  ];

  /// Snow, stars etc. are white on dark themes and theme coloured on light ones.
  Color get _pale => light ? color : Colors.white;

  double _wrap(double v) => v - v.floorToDouble();

  Paint _fill(Color c, double a) =>
      Paint()..color = c.withValues(alpha: a.clamp(0.0, 1.0));

  Paint _line(Color c, double a, double w) => _fill(c, a)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = w;

  void _glyph(Canvas canvas, String g, Offset at, double size, Color c) {
    final key = '$g${size.round()}${c.toARGB32()}';
    final tp = _glyphs.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: g,
          style: TextStyle(fontSize: size.roundToDouble(), color: c, fontWeight: FontWeight.w900),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  /// Position of a particle drifting down (dir = 1) or up (dir = -1).
  Offset _drift(Size s, List<double> p, double t, double speed, int dir,
      [double sway = 18]) {
    final v = speed * (0.6 + p[2] * 0.8);
    var y = _wrap(p[1] + t * v);
    if (dir < 0) y = 1 - y;
    return Offset(
      p[0] * s.width + sin(t * (0.6 + p[3]) + p[4] * 6.28) * sway,
      y * (s.height + 60) - 30,
    );
  }

  void _rotated(Canvas canvas, Offset o, double angle, VoidCallback draw) {
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(angle);
    draw();
    canvas.restore();
  }

  Path _heart(double r) => Path()
    ..moveTo(0, r)
    ..cubicTo(-r * 1.6, -r * 0.1, -r * 0.8, -r * 1.3, 0, -r * 0.4)
    ..cubicTo(r * 0.8, -r * 1.3, r * 1.6, -r * 0.1, 0, r)
    ..close();

  Path _star(double r) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final d = i.isEven ? r : r * 0.28;
      final a = i * pi / 4;
      final pt = Offset(cos(a) * d, sin(a) * d);
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width;
    final h = size.height;

    switch (effect) {
      case GameEffect.none:
        break;
      case GameEffect.snow:
        for (final p in _seed.take(90)) {
          canvas.drawCircle(_drift(size, p, t, 0.07, 1), 1.5 + p[5] * 3, _fill(_pale, 0.35 + p[3] * 0.5));
        }
      case GameEffect.rain:
        final c = light ? color : const Color(0xFFB9DCFF);
        for (final p in _seed.take(110)) {
          final o = _drift(size, p, t, 0.7, 1, 0);
          canvas.drawLine(o, o + Offset(-3, 12 + p[5] * 10), _line(c, 0.4, 1.4));
        }
      case GameEffect.confetti:
        for (var i = 0; i < 70; i++) {
          final p = _seed[i];
          _rotated(canvas, _drift(size, p, t, 0.11, 1, 30), t * (1 + p[5] * 3), () {
            canvas.drawRect(
              Rect.fromCenter(center: Offset.zero, width: 9, height: 4 + 5 * sin(t * 4 + p[3] * 6).abs()),
              _fill(_party[i % _party.length], 0.85),
            );
          });
        }
      case GameEffect.stars:
        for (final p in _seed.take(80)) {
          final a = 0.2 + 0.8 * sin(t * (0.8 + p[2] * 2) + p[3] * 6.28).abs();
          _rotated(canvas, Offset(p[0] * w, p[1] * h), 0, () {
            canvas.drawPath(_star(2 + p[4] * p[4] * 7), _fill(_pale, a * 0.85));
          });
        }
      case GameEffect.fireflies:
        for (final p in _seed.take(35)) {
          final o = Offset(
            p[0] * w + sin(t * (0.3 + p[2]) + p[3] * 9) * 40,
            p[1] * h + cos(t * (0.3 + p[4]) + p[5] * 9) * 40,
          );
          final a = 0.35 + 0.65 * sin(t * 2 + p[3] * 9).abs();
          final c = light ? const Color(0xFFB45309) : const Color(0xFFFFF176);
          canvas.drawCircle(o, 8, _fill(c, a * 0.2));
          canvas.drawCircle(o, 2.5, _fill(c, a));
        }
      case GameEffect.bubbles:
        for (final p in _seed.take(35)) {
          final o = _drift(size, p, t, 0.06, -1);
          final r = 5 + p[5] * 18;
          canvas.drawCircle(o, r, _fill(_pale, 0.07));
          canvas.drawCircle(o, r, _line(_pale, 0.45, 1.3));
          canvas.drawCircle(o + Offset(-r * 0.35, -r * 0.35), r * 0.18, _fill(_pale, 0.7));
        }
      case GameEffect.hearts:
        for (final p in _seed.take(32)) {
          _rotated(canvas, _drift(size, p, t, 0.06, -1), sin(t + p[4] * 6) * 0.3, () {
            canvas.drawPath(_heart(6 + p[5] * 9), _fill(Color.lerp(const Color(0xFFFF2D75), const Color(0xFFFF8FAB), p[3])!, 0.75));
          });
        }
      case GameEffect.sakura:
      case GameEffect.leaves:
        final leaf = effect == GameEffect.leaves;
        for (final p in _seed.take(45)) {
          _rotated(canvas, _drift(size, p, t, 0.07, 1, 45), t * (0.5 + p[5]) + p[4] * 6, () {
            final r = 5 + p[3] * 6;
            final c = leaf
                ? Color.lerp(const Color(0xFFE85D04), const Color(0xFFFFBA08), p[2])!
                : Color.lerp(const Color(0xFFFF8FAB), const Color(0xFFFFC2D1), p[2])!;
            canvas.drawPath(
              Path()
                ..moveTo(-r, 0)
                ..quadraticBezierTo(0, -r * 0.9, r, 0)
                ..quadraticBezierTo(0, r * 0.9, -r, 0),
              _fill(c, 0.85),
            );
            if (leaf) canvas.drawLine(Offset(-r, 0), Offset(r, 0), _line(const Color(0xFF7A2E00), 0.6, 1));
          });
        }
      case GameEffect.fireworks:
        for (var i = 0; i < 4; i++) {
          final cycle = t / 2.2 + i * 0.27;
          final k = _wrap(cycle);
          final p = _seed[(cycle.floor() * 4 + i) % _seed.length];
          final center = Offset(w * (0.15 + p[0] * 0.7), h * (0.1 + p[1] * 0.5));
          final c = _party[(cycle.floor() + i) % _party.length];
          final spread = (1 - pow(1 - k, 3)) * (60 + p[2] * 60);
          for (var j = 0; j < 26; j++) {
            final a = j * 2 * pi / 26;
            final o = center + Offset(cos(a), sin(a)) * spread * (j.isEven ? 1 : 0.65) + Offset(0, k * k * 40);
            canvas.drawCircle(o, 2.8 * (1 - k) + 0.5, _fill(c, 1 - k));
          }
        }
      case GameEffect.matrix:
      case GameEffect.letterRain:
        final matrix = effect == GameEffect.matrix;
        const columns = 16;
        for (var i = 0; i < columns; i++) {
          final p = _seed[i];
          final head = _wrap(p[1] + t * (0.08 + p[2] * 0.14)) * (h + 220);
          final length = matrix ? 9 : 3;
          for (var j = 0; j < length; j++) {
            final y = head - j * (matrix ? 17 : 60);
            if (y < -20 || y > h + 20) continue;
            final code = 65 + ((i * 7 + j * 13 + (matrix ? (t * 4).floor() : 0)) % 26);
            final fade = ((1 - j / length) * 8).ceil() / 8;
            final base = matrix ? (light ? const Color(0xFF047857) : const Color(0xFF39FF14)) : _party[(i + j) % _party.length];
            _glyph(canvas, String.fromCharCode(code), Offset((i + 0.5) * w / columns, y), matrix ? 15.0 : 20.0,
                base.withValues(alpha: fade * 0.7));
          }
        }
      case GameEffect.meteors:
        for (var i = 0; i < 9; i++) {
          final p = _seed[i];
          final k = _wrap(p[1] + t * (0.18 + p[2] * 0.2));
          final head = Offset(w * (p[0] * 1.6) - k * w * 0.7, k * h * 1.2 - 60);
          for (var j = 0; j < 12; j++) {
            canvas.drawCircle(head + Offset(j * 6.0, -j * 7.0), 3.0 * (1 - j / 12), _fill(_pale, 0.9 * (1 - j / 12)));
          }
        }
      case GameEffect.sparkles:
        for (var i = 0; i < 40; i++) {
          final cycle = t * 0.7 + _seed[i][2] * 5;
          final k = _wrap(cycle);
          final p = _seed[(i + cycle.floor() * 40) % _seed.length];
          final s = sin(k * pi);
          _rotated(canvas, Offset(p[0] * w, p[1] * h), k * 2, () {
            canvas.drawPath(_star(12 * s), _fill(i.isEven ? const Color(0xFFFFD166) : _pale, s));
          });
        }
      case GameEffect.aurora:
        const cols = [Color(0xFF00F5A0), Color(0xFF00D9F5), Color(0xFFB517FF)];
        for (var band = 0; band < 3; band++) {
          final path = Path()..moveTo(0, 0);
          for (var x = 0.0; x <= w + 20; x += 20) {
            path.lineTo(x, h * (0.18 + band * 0.12) + sin(x / 70 + t * 0.6 + band * 2) * 40);
          }
          path
            ..lineTo(w + 20, 0)
            ..close();
          canvas.drawPath(path, _fill(cols[band], 0.13)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24));
        }
      case GameEffect.fog:
        for (final p in _seed.take(9)) {
          final x = _wrap(p[0] + t * 0.015 * (0.5 + p[2])) * (w + 300) - 150;
          canvas.drawCircle(Offset(x, p[1] * h), 70 + p[3] * 80,
              _fill(_pale, 0.1)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40));
        }
      case GameEffect.embers:
        for (final p in _seed.take(70)) {
          final o = _drift(size, p, t, 0.09, -1, 22);
          final a = (o.dy / h).clamp(0.0, 1.0);
          canvas.drawCircle(o, 1.2 + p[5] * 2.8,
              _fill(Color.lerp(const Color(0xFFFF3D00), const Color(0xFFFFC400), p[3])!, a));
        }
      case GameEffect.lightning:
        final cycle = (t / 1.8).floor();
        final k = _wrap(t / 1.8);
        if (k < 0.18) {
          final p = _seed[cycle % _seed.length];
          final a = 1 - k / 0.18;
          canvas.drawRect(Offset.zero & size, _fill(_pale, a * 0.08));
          var pt = Offset(w * (0.15 + p[0] * 0.7), 0);
          final bolt = Path()..moveTo(pt.dx, 0);
          for (var j = 1; j <= 10; j++) {
            pt = Offset(pt.dx + (_seed[(cycle + j * 11) % _seed.length][1] - 0.5) * 70, h * 0.07 * j);
            bolt.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(bolt, _line(color, a * 0.6, 8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
          canvas.drawPath(bolt, _line(_pale, a, 2));
        }
      case GameEffect.galaxy:
        final center = Offset(w / 2, h / 2);
        for (var i = 0; i < 160; i++) {
          final p = _seed[i];
          final r = p[0] * w * 0.75;
          final a = (i % 3) * 2 * pi / 3 + r / 55 + t * 0.25 + p[1] * 0.6;
          canvas.drawCircle(center + Offset(cos(a) * r, sin(a) * r * 1.25), 0.8 + p[2] * 2,
              _fill(Color.lerp(_pale, color, p[3])!, 0.8));
        }
      case GameEffect.ripples:
        for (var i = 0; i < 6; i++) {
          final cycle = t / 3 + i / 6;
          final k = _wrap(cycle);
          final p = _seed[(cycle.floor() * 6 + i) % _seed.length];
          final o = Offset(p[0] * w, p[1] * h);
          canvas.drawCircle(o, k * 90, _line(_pale, (1 - k) * 0.5, 2));
          canvas.drawCircle(o, k * 55, _line(color, (1 - k) * 0.6, 2));
        }
      case GameEffect.balloons:
        for (var i = 0; i < 16; i++) {
          final p = _seed[i];
          final o = _drift(size, p, t, 0.05, -1, 14);
          final c = _party[i % _party.length];
          canvas.drawLine(o + const Offset(0, 18), o + Offset(sin(t * 2 + i) * 5, 46), _line(_pale, 0.4, 1));
          canvas.drawOval(Rect.fromCenter(center: o, width: 28, height: 36), _fill(c, 0.75));
          canvas.drawCircle(o + const Offset(-6, -8), 3.5, _fill(Colors.white, 0.6));
        }
      case GameEffect.butterflies:
        for (var i = 0; i < 12; i++) {
          final p = _seed[i];
          final o = Offset(
            _wrap(p[0] + t * 0.025 * (0.5 + p[2])) * (w + 60) - 30,
            p[1] * h + sin(t * (0.8 + p[3]) + i) * 45,
          );
          final flap = 0.25 + sin(t * 9 + i).abs() * 0.75;
          final c = _party[i % _party.length];
          for (final side in const [-1.0, 1.0]) {
            canvas.drawOval(Rect.fromCenter(center: o + Offset(side * 8 * flap, -5), width: 16 * flap, height: 13), _fill(c, 0.85));
            canvas.drawOval(Rect.fromCenter(center: o + Offset(side * 6 * flap, 5), width: 11 * flap, height: 9), _fill(c, 0.65));
          }
          canvas.drawLine(o + const Offset(0, -8), o + const Offset(0, 9), _line(_pale, 0.8, 2));
        }
      case GameEffect.music:
        const notes = ['♪', '♫', '♬', '♩'];
        for (var i = 0; i < 28; i++) {
          final p = _seed[i];
          _glyph(canvas, notes[i % 4], _drift(size, p, t, 0.055, -1, 25), 18 + (i % 4) * 5,
              _party[i % _party.length].withValues(alpha: 0.8));
        }
      case GameEffect.diamonds:
        for (var i = 0; i < 35; i++) {
          final p = _seed[i];
          final spin = cos(t * (1 + p[5] * 2) + i);
          final r = 6 + p[3] * 8;
          final o = _drift(size, p, t, 0.06, 1);
          final path = Path()
            ..moveTo(o.dx, o.dy - r)
            ..lineTo(o.dx + r * 0.7 * spin, o.dy)
            ..lineTo(o.dx, o.dy + r)
            ..lineTo(o.dx - r * 0.7 * spin, o.dy)
            ..close();
          canvas.drawPath(path, _fill(const Color(0xFF7DE2FF), 0.35 + spin.abs() * 0.4));
          canvas.drawPath(path, _line(_pale, 0.7, 1));
        }
      case GameEffect.neonWaves:
        for (var i = 0; i < 4; i++) {
          final c = _party[(i * 2 + 1) % _party.length];
          final path = Path();
          for (var x = 0.0; x <= w + 10; x += 10) {
            final y = h * (0.62 + i * 0.09) + sin(x / (45 + i * 12) + t * (1.2 + i * 0.3)) * (22 + i * 6);
            x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
          }
          canvas.drawPath(path, _line(c, 0.35, 8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
          canvas.drawPath(path, _line(c, 0.85, 2));
        }
      case GameEffect.fish:
        for (var i = 0; i < 14; i++) {
          final p = _seed[i];
          final dir = i.isEven ? 1.0 : -1.0;
          final k = _wrap(p[0] + t * (0.03 + p[2] * 0.04));
          final x = (dir > 0 ? k : 1 - k) * (w + 100) - 50;
          final o = Offset(x, h * (0.1 + p[1] * 0.85) + sin(t * 2 + i) * 8);
          final r = 9 + p[3] * 10;
          final c = _party[i % _party.length];
          final tail = sin(t * 8 + i) * r * 0.25;
          canvas.drawOval(Rect.fromCenter(center: o, width: r * 2.2, height: r * 1.2), _fill(c, 0.8));
          canvas.drawPath(
            Path()
              ..moveTo(o.dx - dir * r, o.dy)
              ..lineTo(o.dx - dir * r * 1.9, o.dy - r * 0.6 + tail)
              ..lineTo(o.dx - dir * r * 1.9, o.dy + r * 0.6 + tail)
              ..close(),
            _fill(c, 0.7),
          );
          canvas.drawCircle(o + Offset(dir * r * 0.55, -r * 0.15), r * 0.16, _fill(Colors.white, 0.95));
        }
        for (final p in _seed.skip(20).take(20)) {
          canvas.drawCircle(_drift(size, p, t, 0.05, -1, 8), 2 + p[5] * 4, _line(_pale, 0.4, 1));
        }
      case GameEffect.waves:
        const cols = [Color(0xFF48CAE4), Color(0xFF0096C7), Color(0xFF0077B6), Color(0xFF023E8A)];
        for (var i = 0; i < 4; i++) {
          final base = h * (0.72 + i * 0.07);
          final path = Path()..moveTo(0, h);
          for (var x = 0.0; x <= w + 10; x += 10) {
            path.lineTo(x, base + sin(x / (60 + i * 15) + t * (1.4 - i * 0.2) + i * 2) * 16);
          }
          path
            ..lineTo(w + 10, h)
            ..close();
          canvas.drawPath(path, _fill(cols[i], 0.6));
        }
      case GameEffect.moon:
        for (final p in _seed.take(70)) {
          final a = 0.2 + 0.7 * sin(t * (0.6 + p[2] * 2) + p[3] * 6.28).abs();
          canvas.drawCircle(Offset(p[0] * w, p[1] * h), 0.8 + p[4] * 1.6, _fill(_pale, a));
        }
        final m = Offset(w * 0.8, h * 0.12);
        const glow = Color(0xFFFFF3B0);
        canvas.drawCircle(m, 55 + sin(t) * 5, _fill(glow, 0.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20));
        canvas.drawCircle(m, 32, _fill(glow, 0.95));
        canvas.drawCircle(m + const Offset(-9, -6), 7, _fill(const Color(0xFFE0D48A), 0.6));
        canvas.drawCircle(m + const Offset(10, 10), 5, _fill(const Color(0xFFE0D48A), 0.6));
        final k = _wrap(t / 4);
        if (k < 0.25) {
          final head = Offset(w * (0.9 - k * 3), h * (0.05 + k * 1.2));
          canvas.drawLine(head, head + const Offset(50, -20), _line(_pale, 1 - k * 4, 2));
        }
      case GameEffect.clouds:
        for (var i = 0; i < 7; i++) {
          final p = _seed[i];
          final x = _wrap(p[0] + t * (0.01 + p[2] * 0.02)) * (w + 240) - 120;
          final o = Offset(x, h * (0.05 + p[1] * 0.85));
          final r = 18 + p[3] * 20;
          final path = Path()
            ..addOval(Rect.fromCircle(center: o, radius: r))
            ..addOval(Rect.fromCircle(center: o + Offset(r, r * 0.25), radius: r * 0.75))
            ..addOval(Rect.fromCircle(center: o + Offset(-r, r * 0.3), radius: r * 0.7));
          canvas.drawPath(path, _fill(_pale, 0.3));
        }
      case GameEffect.synthwave:
        const pink = Color(0xFFFF2BD6);
        final horizon = h * 0.62;
        canvas.drawCircle(Offset(w / 2, horizon - 40), 70, _fill(const Color(0xFFFF9E00), 0.5));
        canvas.drawLine(Offset(0, horizon), Offset(w, horizon), _line(pink, 0.8, 2));
        for (var i = -8; i <= 8; i++) {
          canvas.drawLine(Offset(w / 2 + i * w * 0.04, horizon), Offset(w / 2 + i * w * 0.25, h), _line(pink, 0.45, 1.2));
        }
        for (var i = 0; i < 10; i++) {
          final k = _wrap(i / 10 + t * 0.12);
          final y = horizon + (h - horizon) * k * k;
          canvas.drawLine(Offset(0, y), Offset(w, y), _line(const Color(0xFF00F0FF), 0.15 + k * 0.5, 1.2));
        }
      case GameEffect.jellyfish:
        for (var i = 0; i < 9; i++) {
          final p = _seed[i];
          final pulse = sin(t * 2.5 + i);
          final o = _drift(size, p, t, 0.025, -1, 30);
          final r = 14 + p[5] * 16;
          final c = i.isEven ? const Color(0xFFC77DFF) : const Color(0xFF48CAE4);
          final rw = r * (1 + pulse * 0.15);
          canvas.drawArc(Rect.fromCenter(center: o, width: rw * 2, height: r * 1.8), pi, pi, true, _fill(c, 0.55));
          for (var j = -2; j <= 2; j++) {
            final x = o.dx + j * rw * 0.35;
            canvas.drawPath(
              Path()
                ..moveTo(x, o.dy)
                ..quadraticBezierTo(x + sin(t * 3 + j + i) * 9, o.dy + r, x, o.dy + r * 1.9),
              _line(c, 0.5, 1.5),
            );
          }
        }
      case GameEffect.lanterns:
        for (var i = 0; i < 16; i++) {
          final p = _seed[i];
          final o = _drift(size, p, t, 0.035, -1, 20);
          final s = 10 + p[5] * 10;
          final c = _party[i % _party.length];
          canvas.drawCircle(o, s * 1.8, _fill(c, 0.2 + sin(t * 3 + i).abs() * 0.12)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: s * 1.4, height: s * 1.7), Radius.circular(s * 0.4)), _fill(c, 0.85));
          canvas.drawCircle(o, s * 0.3, _fill(const Color(0xFFFFF3B0), 0.95));
          for (var j = -1; j <= 1; j++) {
            canvas.drawLine(o + Offset(j * s * 0.45, s * 0.85), o + Offset(j * s * 0.45 + sin(t * 2 + i) * 3, s * 2), _line(c, 0.7, 1.5));
          }
        }
      case GameEffect.planets:
        for (final p in _seed.take(60)) {
          canvas.drawCircle(Offset(_wrap(p[0] - t * 0.008) * w, p[1] * h), 0.6 + p[2] * 1.5, _fill(_pale, 0.6));
        }
        for (var i = 0; i < 4; i++) {
          final p = _seed[i + 60];
          final o = Offset(w * (0.12 + i * 0.25), h * (0.15 + p[1] * 0.7) + sin(t * 0.5 + i) * 25);
          final r = 14 + p[3] * 18;
          final c = _party[(i * 2) % _party.length];
          canvas.drawCircle(o, r, _fill(c, 0.75));
          canvas.drawCircle(o + Offset(-r * 0.3, -r * 0.3), r * 0.35, _fill(Colors.white, 0.25));
          if (i.isEven) {
            _rotated(canvas, o, -0.35, () {
              canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 3.2, height: r * 0.8), _line(_pale, 0.55, 2.5));
            });
          }
        }
      case GameEffect.rainbow:
        final center = Offset(w / 2, h * 0.55);
        for (var i = 0; i < _party.length; i++) {
          canvas.drawArc(Rect.fromCircle(center: center, radius: w * 0.62 - i * 13), pi, pi, false,
              _line(_party[i], 0.25 + sin(t + i * 0.6).abs() * 0.25, 12));
        }
        for (final p in _seed.take(30)) {
          canvas.drawCircle(_drift(size, p, t, 0.05, 1), 2 + p[5] * 2, _fill(_party[(p[3] * 6).floor()], 0.7));
        }
      case GameEffect.kites:
        for (var i = 0; i < 8; i++) {
          final p = _seed[i];
          final o = Offset(
            w * (0.08 + p[0] * 0.84) + sin(t * (0.5 + p[2]) + i) * 30,
            h * (0.08 + p[1] * 0.7) + cos(t * (0.7 + p[3]) + i) * 20,
          );
          final r = 16 + p[5] * 12;
          _rotated(canvas, o, sin(t + i) * 0.25, () {
            canvas.drawPath(
              Path()
                ..moveTo(0, -r)
                ..lineTo(r * 0.75, 0)
                ..lineTo(0, r * 1.2)
                ..lineTo(-r * 0.75, 0)
                ..close(),
              _fill(_party[i % _party.length], 0.85),
            );
            final tail = Path()..moveTo(0, r * 1.2);
            for (var j = 1; j <= 5; j++) {
              tail.lineTo(sin(t * 4 + j + i) * 7, r * 1.2 + j * 9);
            }
            canvas.drawPath(tail, _line(_pale, 0.7, 1.5));
          });
        }
    }
  }

  @override
  bool shouldRepaint(covariant _EffectPainter old) =>
      old.effect != effect || old.color != color || old.light != light;
}

/// One-shot particle burst, used when a word is found.
class Burst extends StatelessWidget {
  final Offset center;
  final Color color;
  final GameEffect effect;
  final VoidCallback onDone;

  const Burst({
    super.key,
    required this.center,
    required this.color,
    required this.effect,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        onEnd: onDone,
        builder: (context, k, _) {
          final spread = Curves.easeOutCubic.transform(k) * 110;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < 18; i++)
                Positioned(
                  left: center.dx + cos(i * pi / 9) * spread * (i.isEven ? 1 : 0.6) - 11,
                  top: center.dy + sin(i * pi / 9) * spread * (i.isEven ? 1 : 0.6) + k * k * 40 - 11,
                  child: Opacity(
                    opacity: 1 - k,
                    child: Transform.rotate(
                      angle: k * 4 + i,
                      child: Icon(
                        effect == GameEffect.none ? Icons.star_rounded : effect.icon,
                        size: 22,
                        color: i % 3 == 0 ? Colors.amber : color,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
