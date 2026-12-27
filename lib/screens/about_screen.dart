import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/effects.dart';
import '../models/app_theme.dart';
import '../providers/settings_provider.dart';
import '../services/native.dart';
import '../widgets/ui.dart';
import '../widgets/update_dialog.dart';

class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});

  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  late final Future<String> _version = Native.versionName();

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(themeProvider);
    TextStyle body([double size = 14]) =>
        TextStyle(color: t.textMuted, fontSize: size, fontWeight: FontWeight.w600, height: 1.6);

    Widget fact(IconData icon, Color color, String value, String label) => Expanded(
          child: GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                IconBadge(icon, color),
                const SizedBox(height: 8),
                Text(value, style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w900)),
                Text(label, style: body(11)),
              ],
            ),
          ),
        );

    return AppPage(
      title: 'ABOUT',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const MathraLogo(size: 230),
          const SizedBox(height: 20),
          Center(
            child: FutureBuilder<String>(
              future: _version,
              builder: (_, snap) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: t.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Color.lerp(t.primary, Colors.black, 0.45)!, offset: const Offset(0, 3))],
                ),
                child: Text(
                  'Version ${snap.data ?? '...'}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Column(
              children: [
                Text('DEVELOPED BY', style: body(11).copyWith(letterSpacing: 4)),
                const FancyText('දෙනුවන් ආකාශ්', size: 42),
                const SizedBox(height: 4),
                Text('Software Engineer · Colombo, Sri Lanka\nmathra Quotes', textAlign: TextAlign.center, style: body(13)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              fact(Icons.grid_view_rounded, const Color(0xFF3B82F6), '100', 'LEVELS'),
              const SizedBox(width: 10),
              fact(Icons.palette_rounded, const Color(0xFF8B5CF6), '${AppThemes.all.length}', 'THEMES'),
              const SizedBox(width: 10),
              fact(Icons.auto_awesome_rounded, const Color(0xFFEC4899), '${GameEffect.values.length - 1}', 'EFFECTS'),
            ],
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Text(
              'හැංගිලා තියෙන වචන හොයලා මොළේට වැඩක් දෙන්න. Internet නැතුවත් සෙල්ලම් කරන්න පුළුවන්.',
              textAlign: TextAlign.center,
              style: body(),
            ),
          ),
          const SizedBox(height: 14),
          GameButton(label: 'GitHub', subtitle: '@denuvan-akash', icon: Icons.code_rounded, color: const Color(0xFF24292F), height: 62, onTap: () => openLink(githubUrl)),
          const SizedBox(height: 10),
          GameButton(label: 'TikTok', subtitle: '@mathra_quotes_1', icon: Icons.music_note_rounded, color: const Color(0xFFFE2C55), height: 62, onTap: () => openLink(tiktokUrl)),
          const SizedBox(height: 10),
          GameButton(label: 'CHECK FOR UPDATE', icon: Icons.system_update_rounded, color: const Color(0xFF22C55E), height: 62, onTap: () => checkForUpdate(context)),
          const SizedBox(height: 20),
          Text(
            '© 2026 දෙනුවන් ආකාශ් · mathra Quotes',
            textAlign: TextAlign.center,
            style: TextStyle(color: t.text, fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text('Original game: sidhant947 · GPLv3, no warranty', textAlign: TextAlign.center, style: body(10)),
          TextButton(
            onPressed: () => openLink('https://www.gnu.org/licenses/gpl-3.0.html'),
            child: const Text('View license'),
          ),
        ],
      ),
    );
  }
}
