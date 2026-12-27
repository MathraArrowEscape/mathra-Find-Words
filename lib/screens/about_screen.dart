import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';
import '../services/native.dart';
import '../services/update_service.dart';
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

    return AppPage(
      title: 'ABOUT',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const MathraLogo(),
          const SizedBox(height: 6),
          FutureBuilder<String>(
            future: _version,
            builder: (_, snap) => Text('Version ${snap.data ?? '...'}', textAlign: TextAlign.center, style: body()),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: t.primary,
                  child: const Text('AD', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 10),
                Text('Akash Denuwan', style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w900)),
                Text('mathra Quotes · Colombo, Sri Lanka', textAlign: TextAlign.center, style: body()),
                const SizedBox(height: 10),
                Text('හැංගිලා තියෙන වචන හොයලා මොළේට වැඩක් දෙන්න. Internet නැතුවත් සෙල්ලම් කරන්න පුළුවන්.', textAlign: TextAlign.center, style: body()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GameButton(label: 'GitHub', subtitle: '@denuvan-akash', icon: Icons.code_rounded, color: const Color(0xFF24292F), onTap: () => openLink(githubUrl)),
          const SizedBox(height: 10),
          GameButton(label: 'TikTok', subtitle: '@mathra_quotes_1', icon: Icons.music_note_rounded, color: const Color(0xFFFE2C55), onTap: () => openLink(tiktokUrl)),
          const SizedBox(height: 10),
          GameButton(label: 'DOWNLOADS', subtitle: 'GitHub Releases', icon: Icons.download_rounded, color: const Color(0xFF3B82F6), onTap: () => openLink('https://github.com/$githubRepo/releases')),
          const SizedBox(height: 10),
          GameButton(label: 'CHECK FOR UPDATE', icon: Icons.system_update_rounded, color: const Color(0xFF22C55E), onTap: () => checkForUpdate(context)),
          const SizedBox(height: 18),
          Text(
            'Based on Find Words by sidhant947. Modified by Akash Denuwan (2026).\nLicensed under GPLv3, with no warranty.',
            textAlign: TextAlign.center,
            style: body(12),
          ),
          TextButton(
            onPressed: () => openLink('https://www.gnu.org/licenses/gpl-3.0.html'),
            child: const Text('View license'),
          ),
        ],
      ),
    );
  }
}
