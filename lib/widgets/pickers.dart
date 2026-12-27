import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_theme.dart';
import '../models/effects.dart';
import '../providers/settings_provider.dart';
import 'ui.dart';

/// Theme buttons.
class ThemeGrid extends ConsumerWidget {
  final ScrollController? controller;

  const ThemeGrid({super.key, this.controller});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeProvider);
    return GridView.count(
      controller: controller,
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      padding: const EdgeInsets.all(16),
      children: [
        for (final t in AppThemes.all)
          _Tile(
            selected: t.id == current.id,
            label: t.live != null ? '● ${t.name}' : t.name,
            textColor: t.text,
            gradient: t.background,
            onTap: () => ref.read(settingsProvider.notifier).setTheme(t.id),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(radius: 11, backgroundColor: t.primary),
                const SizedBox(width: 6),
                CircleAvatar(radius: 11, backgroundColor: t.secondary),
              ],
            ),
          ),
      ],
    );
  }
}

/// Effect buttons plus "off".
class EffectGrid extends ConsumerWidget {
  final ScrollController? controller;

  const EffectGrid({super.key, this.controller});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final t = s.theme;
    return GridView.count(
      controller: controller,
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      padding: const EdgeInsets.all(16),
      children: [
        for (final e in GameEffect.values)
          _Tile(
            selected: e == s.effect,
            label: e.label,
            textColor: t.text,
            gradient: [t.card.withValues(alpha: 0.9), t.card.withValues(alpha: 0.7)],
            onTap: () => ref.read(settingsProvider.notifier).setEffect(e),
            child: Icon(e.icon, size: 32, color: e == s.effect ? t.primary : t.text),
          ),
      ],
    );
  }
}

class _Tile extends ConsumerWidget {
  final bool selected;
  final String label;
  final Color textColor;
  final List<Color> gradient;
  final Widget child;
  final VoidCallback onTap;

  const _Tile({
    required this.selected,
    required this.label,
    required this.textColor,
    required this.gradient,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = ref.watch(themeProvider).primary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? accent : textColor.withValues(alpha: 0.2), width: selected ? 3 : 1.5),
            boxShadow: [if (selected) BoxShadow(color: accent.withValues(alpha: 0.6), blurRadius: 14)],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                child,
                const SizedBox(height: 8),
                Text(label, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet used from inside the game, so changes are visible live.
void showPickerSheet(BuildContext context, {required bool effects}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black26,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      maxChildSize: 0.85,
      builder: (context, controller) => GlassCard(
        padding: const EdgeInsets.only(top: 8),
        child: effects ? EffectGrid(controller: controller) : ThemeGrid(controller: controller),
      ),
    ),
  );
}
