import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Animated scenery drawn behind each live theme.
class LiveScene extends StatefulWidget {
  final String id;

  const LiveScene({super.key, required this.id});

  @override
  State<LiveScene> createState() => _LiveSceneState();
}

class _LiveSceneState extends State<LiveScene> with SingleTickerProviderStateMixin {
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
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(size: Size.infinite, painter: _ScenePainter(_time, widget.id)),
        ),
      );
}

class _ScenePainter extends CustomPainter {
  final ValueNotifier<double> time;
  final String id;

  _ScenePainter(this.time, this.id) : super(repaint: time);

  Paint _p(int argb) => Paint()..color = Color(argb);

  Paint _glow(int argb, double blur) => _p(argb)..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

  void _oval(Canvas c, double x, double y, double w, double h, Paint p) =>
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), p);

  /// A filled ridge whose top edge is y(x).
  void _land(Canvas c, Size s, double Function(double) y, int argb) {
    final path = Path()..moveTo(0, s.height);
    for (var x = 0.0; x <= s.width + 8; x += 8) {
      path.lineTo(x, y(x));
    }
    path
      ..lineTo(s.width + 8, s.height)
      ..close();
    c.drawPath(path, _p(argb));
  }

  void _mountains(Canvas c, Size s, double base, double height, double step, int argb) {
    final path = Path()..moveTo(0, s.height);
    var i = 0;
    for (var x = 0.0; x <= s.width + step; x += step / 2, i++) {
      path.lineTo(x, s.height * base - (i.isOdd ? height * (0.6 + 0.4 * sin(i * 2.3 + step).abs()) : 0));
    }
    path
      ..lineTo(s.width + step, s.height)
      ..close();
    c.drawPath(path, _p(argb));
  }

  void _pines(Canvas c, Size s, double base, double tall, int argb, double t) {
    var i = 0;
    for (var x = 0.0; x <= s.width + 30; x += tall * 0.34, i++) {
      final h = tall * (0.65 + 0.35 * sin(i * 7.1).abs());
      final y = s.height * base;
      final sway = sin(t * 0.9 + i) * 2.5;
      final path = Path();
      for (var j = 0; j < 3; j++) {
        final top = y - h + j * h * 0.22;
        final half = h * (0.14 + j * 0.06);
        path
          ..moveTo(x + sway * (1 - j / 3), top)
          ..lineTo(x + half, top + h * 0.42)
          ..lineTo(x - half, top + h * 0.42)
          ..close();
      }
      c.drawPath(path, _p(argb));
    }
    c.drawRect(Rect.fromLTRB(0, s.height * base - 2, s.width, s.height), _p(argb));
  }

  void _shimmer(Canvas c, Size s, double top, double centre, int argb, double t) {
    for (var i = 0; i < 26; i++) {
      final y = s.height * top + 6 + i * (s.height * (1 - top)) / 26;
      final w = 12 + i * 3.0 * sin(t * 2 + i * 1.7).abs();
      final x = centre + sin(t * 1.3 + i) * (6 + i);
      c.drawLine(Offset(x - w / 2, y), Offset(x + w / 2, y), _p(argb)..strokeWidth = 2);
    }
  }

  void _palm(Canvas c, Offset root, double h, double lean, double t) {
    final top = root + Offset(lean * h * 0.35 + sin(t) * 4, -h);
    final trunk = Path()
      ..moveTo(root.dx, root.dy)
      ..quadraticBezierTo(root.dx, root.dy - h * 0.6, top.dx, top.dy);
    c.drawPath(
        trunk,
        _p(0xFF12061F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.06);
    for (var i = 0; i < 7; i++) {
      final a = -pi + i * pi / 6 + sin(t * 1.5 + i) * 0.08;
      final end = top + Offset(cos(a) * h * 0.45, sin(a) * h * 0.22 + h * 0.14);
      c.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo((top.dx + end.dx) / 2, top.dy - h * 0.22, end.dx, end.dy)
          ..quadraticBezierTo((top.dx + end.dx) / 2, top.dy - h * 0.08, top.dx, top.dy),
        _p(0xFF12061F),
      );
    }
  }

  void _rays(Canvas c, Size s, Offset from, int argb, double t) {
    for (var i = 0; i < 6; i++) {
      final x = s.width * (i / 5) + sin(t * 0.4 + i * 1.9) * 40;
      c.drawPath(
        Path()
          ..moveTo(from.dx - 6, from.dy)
          ..lineTo(from.dx + 6, from.dy)
          ..lineTo(x + 34, s.height)
          ..lineTo(x - 34, s.height)
          ..close(),
        _glow(argb, 14),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width;
    final h = size.height;

    switch (id) {
      case 'live_ocean':
      case 'live_deep':
        final deep = id == 'live_deep';
        _rays(canvas, size, Offset(w / 2, -40), deep ? 0x14C77DFF : 0x2290E0EF, t);
        _land(canvas, size, (x) => h * 0.9 + sin(x / 50) * 12, deep ? 0xFF0B0A20 : 0xFF8A7650);
        for (var i = 0; i < 14; i++) {
          final x = w * (i + 0.5) / 14;
          final tall = h * (0.08 + 0.12 * sin(i * 3.7).abs());
          final weed = Path()..moveTo(x, h);
          for (var j = 1; j <= 8; j++) {
            weed.lineTo(x + sin(t * 1.6 + j * 0.7 + i) * j * 2.2, h * 0.96 - tall * j / 8);
          }
          canvas.drawPath(
              weed,
              _p(deep ? 0xCC5A2A8A : 0xDD1B7F5B)
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round
                ..strokeWidth = 6);
        }
      case 'live_night':
        _mountains(canvas, size, 0.76, h * 0.2, 170, 0xFF1E2250);
        _mountains(canvas, size, 0.79, h * 0.13, 120, 0xFF12143A);
        _pines(canvas, size, 0.8, h * 0.08, 0xFF070820, t);
        canvas.drawRect(Rect.fromLTRB(0, h * 0.8, w, h), _p(0xFF0A1030));
        _shimmer(canvas, size, 0.8, w * 0.8, 0x99FFF3B0, t);
      case 'live_beach':
        final sun = Offset(w * 0.5, h * 0.68);
        canvas.drawCircle(sun, 90, _glow(0x66FFB347, 30));
        canvas.drawCircle(sun, 54, _p(0xFFFFC857));
        canvas.drawRect(Rect.fromLTRB(0, h * 0.7, w, h), _p(0xFF1B2A5E));
        _shimmer(canvas, size, 0.7, w * 0.5, 0xCCFFB347, t);
        _land(canvas, size, (x) => h * 0.93 - x / w * h * 0.05 + sin(x / 40 + t) * 2, 0xFF1A0B25);
        _palm(canvas, Offset(w * 0.1, h * 0.95), h * 0.3, 0.5, t);
        _palm(canvas, Offset(w * 0.93, h * 0.91), h * 0.23, -0.6, t + 2);
      case 'live_sky':
        final sun = Offset(w * 0.18, h * 0.12);
        for (var i = 0; i < 12; i++) {
          final a = i * pi / 6 + t * 0.15;
          canvas.drawLine(
              sun + Offset(cos(a), sin(a)) * 40,
              sun + Offset(cos(a), sin(a)) * 60,
              _p(0xBBFFE066)
                ..strokeWidth = 5
                ..strokeCap = StrokeCap.round);
        }
        canvas.drawCircle(sun, 32, _p(0xFFFFD93D));
        _land(canvas, size, (x) => h * 0.78 + sin(x / 90) * 30, 0xFF4CAF50);
        _land(canvas, size, (x) => h * 0.84 + sin(x / 70 + 2) * 26, 0xFF2E7D32);
        _land(canvas, size, (x) => h * 0.91 + sin(x / 55 + 4) * 18, 0xFF1B5E20);
        for (var i = 0; i < 40; i++) {
          final x = w * ((i * 0.618) % 1);
          final y = h * (0.93 + (i % 5) * 0.014);
          canvas.drawCircle(Offset(x + sin(t * 2 + i) * 2, y), 3,
              _p(i.isEven ? 0xFFFF80AB : 0xFFFFF176));
        }
      case 'live_retro':
        _mountains(canvas, size, 0.62, h * 0.14, 110, 0xEE1A0433);
      case 'live_vesak':
        _mountains(canvas, size, 0.82, h * 0.09, 190, 0xFF241040);
        final x = w * 0.5;
        final base = h * 0.86;
        final r = w * 0.2;
        canvas.drawCircle(Offset(x, base - r), r * 1.5, _glow(0x44FFD60A, 40));
        final white = _p(0xFFF5E9D0);
        for (var i = 0; i < 3; i++) {
          canvas.drawRect(Rect.fromCenter(center: Offset(x, base - i * 8), width: r * (2.6 - i * 0.2), height: 8), white);
        }
        canvas.drawArc(Rect.fromCircle(center: Offset(x, base - 18), radius: r), pi, pi, true, white);
        canvas.drawRect(Rect.fromLTWH(x - r * 0.25, base - 18 - r * 1.25, r * 0.5, r * 0.28), white);
        canvas.drawPath(
          Path()
            ..moveTo(x - r * 0.18, base - 18 - r * 1.25)
            ..lineTo(x, base - 18 - r * 1.95)
            ..lineTo(x + r * 0.18, base - 18 - r * 1.25)
            ..close(),
          _p(0xFFFFC300),
        );
        _land(canvas, size, (_) => h * 0.87, 0xFF0D0720);
        for (var i = 0; i < 18; i++) {
          final lx = w * (i + 0.5) / 18;
          final a = 0.6 + 0.4 * sin(t * 7 + i * 2);
          canvas.drawCircle(Offset(lx, h * 0.9), 9 * a, _glow(0x88FF9E00, 6));
          _oval(canvas, lx, h * 0.9, 4, 9 * a, _p(0xFFFFE08A));
          _oval(canvas, lx, h * 0.9 + 7, 14, 6, _p(0xFF9C4A1A));
        }
      case 'live_space':
        _oval(canvas, w * 0.25 + sin(t * 0.2) * 30, h * 0.3, w * 0.9, h * 0.2, _glow(0x33B5179E, 60));
        _oval(canvas, w * 0.8 - sin(t * 0.25) * 30, h * 0.55, w * 0.8, h * 0.22, _glow(0x334CC9F0, 60));
        final planet = Offset(w * 0.5, h + w * 0.62);
        canvas.drawCircle(planet, w * 0.95, _glow(0x884CC9F0, 25));
        canvas.drawCircle(planet, w * 0.92, _p(0xFF14345C));
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: planet, radius: w * 0.92)));
        for (var i = 0; i < 7; i++) {
          final x = ((i / 7 + t * 0.012) % 1) * w * 1.6 - w * 0.3;
          _oval(canvas, x, h * 0.9 + (i % 3) * 26, 90, 30, _glow(0xCC2D8F6F, 4));
        }
        canvas.restore();
      case 'live_forest':
        canvas.drawCircle(Offset(w * 0.7, h * 0.2), 60, _glow(0x55D8FFB0, 30));
        _rays(canvas, size, Offset(w * 0.7, h * 0.2), 0x0FD8FFB0, t);
        _pines(canvas, size, 0.78, h * 0.24, 0xFF0E4A34, t);
        _oval(canvas, w * 0.5 + sin(t * 0.3) * 50, h * 0.78, w * 1.4, 70, _glow(0x44CFFFE5, 24));
        _pines(canvas, size, 0.87, h * 0.2, 0xFF07291D, t + 1);
        _pines(canvas, size, 0.97, h * 0.16, 0xFF02110B, t + 2);
      case 'live_storm':
        for (var i = 0; i < 6; i++) {
          final x = ((i / 6 + t * 0.015) % 1) * (w + 260) - 130;
          _oval(canvas, x, h * 0.04 + (i % 3) * 22, 220, 80, _glow(0xDD20292F, 18));
        }
        final bw = w / 9;
        for (var i = 0; i < 9; i++) {
          final top = h * (0.68 + 0.14 * sin(i * 4.3).abs());
          canvas.drawRect(Rect.fromLTRB(i * bw, top, (i + 1) * bw - 3, h), _p(0xFF0A1014));
          var n = 0;
          for (var y = top + 10; y < h - 10; y += 16) {
            for (var x = i * bw + 7; x < (i + 1) * bw - 10; x += 12, n++) {
              if (sin(i * 12.9 + n * 7.7 + (t / 3).floor() * (n % 5 == 0 ? 1 : 0)) > 0.3) {
                canvas.drawRect(Rect.fromLTWH(x, y, 5, 7), _p(0xCCFFD166));
              }
            }
          }
        }
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.id != id;
}
