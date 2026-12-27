import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';
import '../widgets/ui.dart';

class HowToPlayScreen extends ConsumerWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(themeProvider);
    const steps = [
      (Icons.track_changes_rounded, 'ඉලක්කය', 'යට තියෙන ඔක්කොම වචන අකුරු කොටුවෙන් හොයන්න.'),
      (Icons.touch_app_rounded, 'තෝරන හැටි', 'පළවෙනි අකුරේ ඉඳන් අන්තිම අකුරට කෙළින් ඇඟිල්ල අදින්න.'),
      (Icons.swap_horiz_rounded, 'ආපස්සටත් තියෙනවා', 'STAR කියන වචනය R A T S විදියටත් තියෙන්න පුළුවන්.'),
      (Icons.explore_rounded, 'දිශා 8ක්', 'හරහට, පහළට, විකර්ණව → ← ↓ ↑ ↘ ↖ ↙ ↗'),
      (Icons.lightbulb_rounded, 'HINT', 'හිර වුණොත් HINT ඔබන්න. වචනයක පළවෙනි අකුර පෙන්වනවා.'),
      (Icons.auto_awesome_rounded, 'EFFECT / THEME', 'සෙල්ලම් කරන ගමන්ම effect සහ theme මාරු කරන්න.'),
    ];
    return AppPage(
      title: 'HOW TO PLAY',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final (icon, title, text) in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: Row(
                  children: [
                    CircleAvatar(backgroundColor: t.primary, child: Icon(icon, color: Colors.white)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w900)),
                          Text(text, style: TextStyle(color: t.textMuted, height: 1.5, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
