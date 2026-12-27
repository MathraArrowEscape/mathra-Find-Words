import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/ui.dart';
import 'game_screen.dart';

class LevelsScreen extends ConsumerWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highest = ref.watch(highestLevelProvider);
    final t = ref.watch(themeProvider);

    return AppPage(
      title: 'LEVELS',
      child: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 100,
        itemBuilder: (context, i) {
          final n = i + 1;
          if (n > highest) {
            return GlassCard(padding: EdgeInsets.zero, child: Icon(Icons.lock_rounded, color: t.textMuted));
          }
          return GameButton(
            label: '$n',
            color: n == highest ? t.primary : t.secondary,
            height: double.infinity,
            vertical: true,
            onTap: () {
              ref.read(gameProvider.notifier).startLevel(n);
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GameScreen()));
            },
          );
        },
      ),
    );
  }
}
