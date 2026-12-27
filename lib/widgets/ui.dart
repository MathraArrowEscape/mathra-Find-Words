import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/app_theme.dart';
import '../providers/settings_provider.dart';
import '../services/haptics.dart';
import 'effects_layer.dart';
import 'live_scene.dart';

const githubUrl = 'https://github.com/denuvan-akash';
const tiktokUrl = 'https://www.tiktok.com/@mathra_quotes_1';

Future<void> openLink(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// Theme gradient, optional user photo, animated effect, then the page.
class AppPage extends ConsumerWidget {
  final String? title;
  final Widget child;
  final List<Widget> actions;

  const AppPage({super.key, this.title, required this.child, this.actions = const []});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final t = s.theme;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ThemeBackground(theme: t),
          if (s.background != null)
            Image.file(
              File(s.background!),
              fit: BoxFit.cover,
              cacheWidth: 1440,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          if (s.background != null)
            ColoredBox(color: (t.isDark ? Colors.black : Colors.white).withValues(alpha: s.dim)),
          if (t.live != null && s.background == null) LiveScene(id: t.id),
          if (t.live != null) EffectLayer(effect: t.live!, color: t.primary),
          if (s.effect != t.live) EffectLayer(effect: s.effect, color: t.primary, lightBackground: !t.isDark),
          SafeArea(
            child: Column(
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Row(
                      children: [
                        RoundButton(Icons.arrow_back_rounded, () => Navigator.of(context).pop()),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              title!,
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: t.text),
                            ),
                          ),
                        ),
                        if (actions.isEmpty) const SizedBox(width: 44) else ...actions,
                      ],
                    ),
                  ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Glossy 3D button that sinks when pressed.
class GameButton extends StatefulWidget {
  final String label;
  final String? subtitle;
  final IconData? icon;
  final Color color;
  final VoidCallback? onTap;
  final double height;
  final bool vertical;

  const GameButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.height = 56,
    this.vertical = false,
  });

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final base = widget.color;
    final dark = Color.lerp(base, Colors.black, 0.4)!;
    final fg = base.computeLuminance() > 0.55 ? const Color(0xFF1E1B2E) : Colors.white;
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.vertical || widget.icon == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: TextStyle(color: fg, fontSize: widget.height > 70 && !widget.vertical ? 24 : 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
        if (widget.subtitle != null)
          Text(widget.subtitle!, style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                Haptics.select();
                widget.onTap!();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          height: widget.height,
          margin: EdgeInsets.only(top: _down ? 5 : 0, bottom: _down ? 0 : 5),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(base, Colors.white, 0.45)!, Color.lerp(base, Colors.white, 0.12)!, base, Color.lerp(base, Colors.black, 0.12)!],
              stops: const [0, 0.45, 0.55, 1],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 2),
            boxShadow: [
              BoxShadow(color: dark, offset: Offset(0, _down ? 0 : 5)),
              BoxShadow(color: base.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 8)),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: widget.vertical
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    if (widget.icon != null) Icon(widget.icon, color: fg, size: 30),
                    text,
                  ])
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: fg, size: widget.height > 70 ? 36 : 24),
                      const SizedBox(width: 10),
                    ],
                    text,
                  ]),
          ),
        ),
      ),
    );
  }
}

class RoundButton extends ConsumerWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const RoundButton(this.icon, this.onTap, {super.key, this.tooltip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(themeProvider);
    return IconButton(
      tooltip: tooltip,
      onPressed: () {
        Haptics.select();
        onTap();
      },
      style: IconButton.styleFrom(
        backgroundColor: t.card.withValues(alpha: 0.85),
        foregroundColor: t.text,
        side: BorderSide(color: t.border),
      ),
      icon: Icon(icon, size: 22),
    );
  }
}

/// Raised 3D panel with a thick bottom edge.
class GlassCard extends ConsumerWidget {
  final Widget child;
  final EdgeInsets padding;

  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(themeProvider);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(t.card, Colors.white, t.isDark ? 0.13 : 0.6)!, t.card],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: t.isDark ? 0.18 : 0.9), width: 1.5),
        boxShadow: [
          BoxShadow(color: Color.lerp(t.card, Colors.black, t.isDark ? 0.55 : 0.2)!, offset: const Offset(0, 6)),
          BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 12)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Floats gently in 3D and tilts when dragged.
class Tilt3D extends StatefulWidget {
  final Widget child;

  const Tilt3D({super.key, required this.child});

  @override
  State<Tilt3D> createState() => _Tilt3DState();
}

class _Tilt3DState extends State<Tilt3D> with SingleTickerProviderStateMixin {
  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  Offset _drag = Offset.zero;

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (d) => setState(() {
        final next = _drag + d.delta / 120;
        _drag = Offset(next.dx.clamp(-0.5, 0.5), next.dy.clamp(-0.5, 0.5));
      }),
      onPanEnd: (_) => setState(() => _drag = Offset.zero),
      onPanCancel: () => setState(() => _drag = Offset.zero),
      child: AnimatedBuilder(
        animation: _float,
        child: widget.child,
        builder: (context, child) {
          final a = _float.value * 2 * pi;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateX(sin(a) * 0.09 - _drag.dy)
              ..rotateY(cos(a) * 0.16 + _drag.dx),
            child: child,
          );
        },
      ),
    );
  }
}

/// Script lettering with a 3D extruded edge.
class FancyText extends ConsumerWidget {
  final String text;
  final double size;

  const FancyText(this.text, {super.key, this.size = 36});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(themeProvider);
    final edge = Color.lerp(t.secondary, Colors.black, 0.55)!;
    Widget layer(Color color) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(text, style: TextStyle(fontFamily: 'Pacifico', fontSize: size, height: 1.5, color: color)),
        );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Stack(
        children: [
          for (var i = 5; i >= 1; i--) Transform.translate(offset: Offset(i * 0.6, i.toDouble()), child: layer(edge)),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0xFFFFF3A0), const Color(0xFFFFC400), t.primary],
            ).createShader(r),
            child: layer(Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Small 3D icon tile.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const IconBadge(this.icon, this.color, {super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.4)!, color],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [BoxShadow(color: Color.lerp(color, Colors.black, 0.45)!, offset: const Offset(0, 4))],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.55),
    );
  }
}

/// mathra Find Words logo artwork.
class MathraLogo extends ConsumerWidget {
  final double size;

  const MathraLogo({super.key, this.size = 210});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(themeProvider);
    return Center(
      child: Tilt3D(
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.025),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF3A0), Color(0xFFE8A200)],
            ),
            borderRadius: BorderRadius.circular(size * 0.17),
            boxShadow: [
              const BoxShadow(color: Color(0xFF8A5A00), offset: Offset(0, 7)),
              BoxShadow(color: t.primary.withValues(alpha: 0.6), blurRadius: 30, offset: const Offset(0, 10)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.145),
            child: Image.asset('assets/images/logo.jpg', fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

/// Theme gradient. On live themes the colours slowly move.
class ThemeBackground extends StatefulWidget {
  final AppThemeData theme;

  const ThemeBackground({super.key, required this.theme});

  @override
  State<ThemeBackground> createState() => _ThemeBackgroundState();
}

class _ThemeBackgroundState extends State<ThemeBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _move =
      AnimationController(vsync: this, duration: const Duration(seconds: 8));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ThemeBackground old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.theme.live == null) {
      _move
        ..stop()
        ..value = 0.5;
    } else if (!_move.isAnimating) {
      _move.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _move,
      builder: (_, _) {
        final x = _move.value * 2 - 1;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(x * 0.8, -1),
              end: Alignment(-x * 0.8, 1),
              colors: widget.theme.background,
            ),
          ),
        );
      },
    );
  }
}
