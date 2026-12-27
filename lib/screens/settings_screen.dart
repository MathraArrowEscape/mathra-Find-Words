import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(6, 18, 6, 8),
          child: Text(text, style: TextStyle(color: t.textMuted, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        );

    Widget toggle(String title, String sub, IconData icon, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile(
          secondary: Icon(icon, color: t.primary),
          title: Text(title, style: TextStyle(color: t.text, fontWeight: FontWeight.w800)),
          subtitle: Text(sub, style: TextStyle(color: t.textMuted, fontSize: 12)),
          value: value,
          onChanged: onChanged,
        );

    Widget stored(String key, String title, String sub, IconData icon) => toggle(
          title, sub, icon, StorageService.getBool(key, true),
          (v) async {
            await StorageService.setBool(key, v);
            if (mounted) setState(() {});
          },
        );

    return AppPage(
      title: 'SETTINGS',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          header('GAME'),
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                stored('haptic_enabled', 'Vibration', 'අකුරු තේරීමේදී vibrate වෙනවා', Icons.vibration_rounded),
                toggle('Hard Mode', 'හොයන්න ඕන වචන හංගනවා', Icons.visibility_off_rounded, hard, (v) {
                  StorageService.setBool('hard_mode', v);
                  ref.read(hardModeProvider.notifier).state = v;
                }),
              ],
            ),
          ),
          header('BACKGROUND PHOTO'),
          GlassCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: GameButton(label: 'CHOOSE', icon: Icons.add_photo_alternate_rounded, color: t.primary, height: 50, onTap: _pick)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GameButton(
                        label: 'REMOVE',
                        icon: Icons.delete_rounded,
                        color: s.background == null ? Colors.grey : const Color(0xFFEF4444),
                        height: 50,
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
          header('LOOK'),
          GameButton(label: 'THEMES (15)', subtitle: t.name, icon: Icons.palette_rounded, color: const Color(0xFF8B5CF6), onTap: () => _go(const ThemesScreen())),
          const SizedBox(height: 10),
          GameButton(label: 'EFFECTS (25)', subtitle: s.effect.label, icon: Icons.auto_awesome_rounded, color: const Color(0xFFEC4899), onTap: () => _go(const EffectsScreen())),
          header('UPDATES'),
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: stored('auto_update', 'Auto update check', 'App එක open වෙද්දී GitHub බලනවා', Icons.autorenew_rounded),
          ),
          const SizedBox(height: 10),
          GameButton(label: 'CHECK FOR UPDATE', icon: Icons.system_update_rounded, color: const Color(0xFF22C55E), onTap: () => checkForUpdate(context)),
          header('MORE'),
          GameButton(label: 'ABOUT', icon: Icons.info_rounded, color: const Color(0xFF3B82F6), onTap: () => _go(const AboutScreen())),
          const SizedBox(height: 10),
          GameButton(label: 'RESET PROGRESS', icon: Icons.restart_alt_rounded, color: const Color(0xFFEF4444), onTap: _reset),
        ],
      ),
    );
  }
}
