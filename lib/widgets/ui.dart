import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/settings_provider.dart';
import '../services/haptics.dart';
import 'effects_layer.dart';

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
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [t.bgTop, t.bgBottom],
              ),
            ),
          ),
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
          EffectLayer(effect: s.effect, color: t.primary, lightBackground: !t.isDark),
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
              colors: [Color.lerp(base, Colors.white, 0.25)!, base],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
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

class GlassCard extends ConsumerWidget {
  final Widget child;
  final EdgeInsets padding;

  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(themeProvider);
    return Material(
      color: t.card.withValues(alpha: 0.82),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: t.border),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// "mathra" logo in the Pacifico script font.
class MathraLogo extends ConsumerWidget {
  final double size;

  const MathraLogo({super.key, this.size = 58});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(themeProvider);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (r) => LinearGradient(colors: [t.primary, t.secondary]).createShader(r),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('mathra', style: TextStyle(fontFamily: 'Pacifico', fontSize: size, height: 1.45)),
            ),
          ),
          Text(
            'FIND WORDS',
            style: TextStyle(fontSize: size * 0.45, fontWeight: FontWeight.w900, letterSpacing: 6, color: t.text),
          ),
        ],
      ),
    );
  }
}
