import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/effects.dart';
import '../models/app_theme.dart';
import '../models/game_models.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../services/storage_service.dart';
import '../widgets/ui.dart';
import '../widgets/update_dialog.dart';
import 'about_screen.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'levels_screen.dart';
import 'picker_screens.dart';
import 'settings_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && StorageService.getBool('auto_update', true)) {
        checkForUpdate(context, silent: true);
      }
    });
  }

  Future<void> _go(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) setState(() {}); // refresh stats
  }

  void _randomDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('RANDOM PUZZLE', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ref.read(themeProvider).text)),
              const SizedBox(height: 14),
              for (final d in PuzzleDifficulty.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GameButton(
                    label: d.label.toUpperCase(),
                    subtitle: '${d.gridSize} × ${d.gridSize}',
                    color: d.color,
                    height: 52,
                    onTap: () {
                      ref.read(gameProvider.notifier).startRandomPuzzle(d);
                      Navigator.pop(ctx);
                      _go(const GameScreen());
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(themeProvider);
    final level = ref.watch(highestLevelProvider);

    Widget tile(String label, String sub, IconData icon, Color color, VoidCallback onTap) =>
        GameButton(label: label, subtitle: sub, icon: icon, color: color, height: 92, vertical: true, onTap: onTap);

    Widget pair(Widget a, Widget b) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]),
        );

    Widget stat(IconData icon, String value, String label) => Expanded(
          child: Column(
            children: [
              Icon(icon, color: t.primary, size: 24),
              Text(value, style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w900)),
              Text(label, style: TextStyle(color: t.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        );

    return AppPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const MathraLogo(size: 200),
          const SizedBox(height: 10),
          const FancyText('දෙනුවන් ආකාශ්', size: 30),
          const SizedBox(height: 10),
          GlassCard(
            child: Column(
              children: [
                Row(
                  children: [
                    stat(Icons.flag_rounded, '$level', 'LEVEL'),
                    stat(Icons.spellcheck_rounded, '${StorageService.getInt('words_found')}', 'WORDS'),
                    stat(Icons.emoji_events_rounded, '${StorageService.getInt('puzzles_solved')}', 'SOLVED'),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: level / 100, minHeight: 10, color: t.primary, backgroundColor: t.border),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GameButton(
            label: 'PLAY',
            subtitle: 'Level $level · සෙල්ලම් කරමු',
            icon: Icons.play_arrow_rounded,
            color: t.primary,
            height: 84,
            onTap: () {
              ref.read(gameProvider.notifier).startLevel(level);
              _go(const GameScreen());
            },
          ),
          const SizedBox(height: 14),
          pair(
            tile('RANDOM', 'අහඹු ගේම්', Icons.casino_rounded, const Color(0xFFF59E0B), _randomDialog),
            tile('LEVELS', 'ලෙවල් 100', Icons.grid_view_rounded, const Color(0xFF3B82F6), () => _go(const LevelsScreen())),
          ),
          pair(
            tile('THEMES', 'තීම් ${AppThemes.all.length}', Icons.palette_rounded, const Color(0xFF8B5CF6), () => _go(const ThemesScreen())),
            tile('EFFECTS', 'Effect ${GameEffect.values.length - 1}', Icons.auto_awesome_rounded, const Color(0xFFEC4899), () => _go(const EffectsScreen())),
          ),
          pair(
            tile('PHOTO', 'Background', Icons.wallpaper_rounded, const Color(0xFF14B8A6), () => _go(const SettingsScreen())),
            tile('HOW TO', 'සෙල්ලම් කරන හැටි', Icons.help_rounded, const Color(0xFF22C55E), () => _go(const HowToPlayScreen())),
          ),
          pair(
            tile('SETTINGS', 'සැකසුම්', Icons.settings_rounded, const Color(0xFF64748B), () => _go(const SettingsScreen())),
            tile('ABOUT', 'විස්තර', Icons.info_rounded, const Color(0xFFEF4444), () => _go(const AboutScreen())),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: GameButton(label: 'GitHub', icon: Icons.code_rounded, color: const Color(0xFF24292F), onTap: () => openLink(githubUrl))),
              const SizedBox(width: 12),
              Expanded(child: GameButton(label: 'TikTok', icon: Icons.music_note_rounded, color: const Color(0xFFFE2C55), onTap: () => openLink(tiktokUrl))),
            ],
          ),
        ],
      ),
    );
  }
}
