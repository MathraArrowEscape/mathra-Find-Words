import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/effects.dart';
import '../models/app_theme.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../services/storage_service.dart';
import '../widgets/ui.dart';
import '../widgets/update_dialog.dart';
import 'about_screen.dart';
import 'picker_screens.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  double? _dim;

  void _go(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Future<void> _pick() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(settingsProvider.notifier).pickBackground();
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Photo එක ගන්න බැරි වුණා.')));
    }
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text('ඔක්කොම levels සහ stats මැකෙනවා.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('RESET')),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.resetProgress();
    ref.invalidate(highestLevelProvider);
    ref.invalidate(gameProvider);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final t = s.theme;
    final hard = ref.watch(hardModeProvider);

    Widget header(String text, IconData icon, Color color) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 12),
          child: Row(
            children: [
              IconBadge(icon, color, size: 34),
              const SizedBox(width: 12),
              Text(text, style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)),
            ],
          ),
        );

    Widget toggle(String title, String sub, IconData icon, Color color, bool value, ValueChanged<bool> onChanged) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              secondary: IconBadge(icon, color),
              title: Text(title, style: TextStyle(color: t.text, fontWeight: FontWeight.w900)),
              subtitle: Text(sub, style: TextStyle(color: t.textMuted, fontSize: 12)),
              value: value,
              onChanged: onChanged,
            ),
          ),
        );

    Widget stored(String key, String title, String sub, IconData icon, Color color) => toggle(
          title, sub, icon, color, StorageService.getBool(key, true),
          (v) async {
            await StorageService.setBool(key, v);
            if (mounted) setState(() {});
          },
        );

    return AppPage(
      title: 'SETTINGS',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          const MathraLogo(size: 130),
          const SizedBox(height: 14),
          header('GAME', Icons.sports_esports_rounded, const Color(0xFF3B82F6)),
          stored('haptic_enabled', 'Vibration', 'අකුරු තේරීමේදී vibrate වෙනවා', Icons.vibration_rounded, const Color(0xFFF59E0B)),
          toggle('Hard Mode', 'හොයන්න ඕන වචන හංගනවා', Icons.visibility_off_rounded, const Color(0xFFEF4444), hard, (v) {
            StorageService.setBool('hard_mode', v);
            ref.read(hardModeProvider.notifier).state = v;
          }),
          header('BACKGROUND PHOTO', Icons.wallpaper_rounded, const Color(0xFF14B8A6)),
          GlassCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: GameButton(label: 'CHOOSE', icon: Icons.add_photo_alternate_rounded, color: t.primary, height: 52, onTap: _pick)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GameButton(
                        label: 'REMOVE',
                        icon: Icons.delete_rounded,
                        color: s.background == null ? Colors.grey : const Color(0xFFEF4444),
                        height: 52,
                        onTap: s.background == null ? null : () => ref.read(settingsProvider.notifier).clearBackground(),
                      ),
                    ),
                  ],
                ),
                if (s.background != null) ...[
                  const SizedBox(height: 8),
                  Text('Photo dim', style: TextStyle(color: t.text, fontWeight: FontWeight.w700)),
                  Slider(
                    value: _dim ?? s.dim,
                    max: 0.85,
                    onChanged: (v) => setState(() => _dim = v),
                    onChangeEnd: (v) {
                      _dim = null;
                      ref.read(settingsProvider.notifier).setDim(v);
                    },
                  ),
                ],
              ],
            ),
          ),
          header('LOOK', Icons.brush_rounded, const Color(0xFF8B5CF6)),
          GameButton(label: 'THEMES (${AppThemes.all.length})', subtitle: t.name, icon: Icons.palette_rounded, color: const Color(0xFF8B5CF6), height: 66, onTap: () => _go(const ThemesScreen())),
          const SizedBox(height: 10),
          GameButton(label: 'EFFECTS (${GameEffect.values.length - 1})', subtitle: s.effect.label, icon: Icons.auto_awesome_rounded, color: const Color(0xFFEC4899), height: 66, onTap: () => _go(const EffectsScreen())),
          header('UPDATES', Icons.system_update_rounded, const Color(0xFF22C55E)),
          stored('auto_update', 'Auto update check', 'App එක open වෙද්දී අලුත් version බලනවා', Icons.autorenew_rounded, const Color(0xFF22C55E)),
          const SizedBox(height: 4),
          GameButton(label: 'CHECK FOR UPDATE', icon: Icons.system_update_rounded, color: const Color(0xFF22C55E), onTap: () => checkForUpdate(context)),
          header('MORE', Icons.more_horiz_rounded, const Color(0xFF64748B)),
          GameButton(label: 'ABOUT', icon: Icons.info_rounded, color: const Color(0xFF3B82F6), onTap: () => _go(const AboutScreen())),
          const SizedBox(height: 10),
          GameButton(label: 'RESET PROGRESS', icon: Icons.restart_alt_rounded, color: const Color(0xFFEF4444), onTap: _reset),
        ],
      ),
    );
  }
}
