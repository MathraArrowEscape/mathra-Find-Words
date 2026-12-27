import 'package:flutter/material.dart';

import 'effects.dart';

class AppThemeData {
  final String id;
  final String name;
  final Color bgTop;
  final Color bgBottom;
  final Color primary;
  final Color secondary;
  final Color card;
  final Color text;
  final bool isDark;

  /// Middle colour of a mix theme.
  final Color? bgMid;

  /// Animated scene of a live theme.
  final GameEffect? live;

  const AppThemeData({
    required this.id,
    required this.name,
    required this.bgTop,
    required this.bgBottom,
    required this.primary,
    required this.secondary,
    required this.card,
    required this.text,
    this.isDark = true,
    this.bgMid,
    this.live,
  });

  List<Color> get background => [bgTop, ?bgMid, bgBottom];

  Color get textMuted => text.withValues(alpha: 0.68);
  Color get border => text.withValues(alpha: 0.16);

  ThemeData toMaterialTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: isDark ? Brightness.dark : Brightness.light,
    ).copyWith(primary: primary, secondary: secondary, surface: card, onSurface: text);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Fredoka',
      colorScheme: scheme,
      scaffoldBackgroundColor: bgBottom,
    );
  }
}

/// The themes of mathra Find Words.
class AppThemes {
  static const all = <AppThemeData>[
    AppThemeData(id: 'mathra', name: 'Mathra Night', bgTop: Color(0xFF2B1055), bgBottom: Color(0xFF0B0620), primary: Color(0xFFFF2E93), secondary: Color(0xFF7B5CFF), card: Color(0xFF23164A), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'ocean', name: 'Ocean', bgTop: Color(0xFF065A82), bgBottom: Color(0xFF031B34), primary: Color(0xFF00B4D8), secondary: Color(0xFF4361EE), card: Color(0xFF0A3352), text: Color(0xFFE6F7FF)),
    AppThemeData(id: 'sunset', name: 'Sunset', bgTop: Color(0xFF8E2DE2), bgBottom: Color(0xFF4A0D2B), primary: Color(0xFFFF6B35), secondary: Color(0xFFFF2D75), card: Color(0xFF4E1548), text: Color(0xFFFFF3E8)),
    AppThemeData(id: 'forest', name: 'Forest', bgTop: Color(0xFF14532D), bgBottom: Color(0xFF04150B), primary: Color(0xFF22C55E), secondary: Color(0xFF84CC16), card: Color(0xFF123820), text: Color(0xFFECFDF3)),
    AppThemeData(id: 'neon', name: 'Neon', bgTop: Color(0xFF10002B), bgBottom: Color(0xFF000000), primary: Color(0xFF00F5D4), secondary: Color(0xFFF15BB5), card: Color(0xFF14142B), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'amoled', name: 'AMOLED', bgTop: Color(0xFF000000), bgBottom: Color(0xFF000000), primary: Color(0xFF10B981), secondary: Color(0xFF3B82F6), card: Color(0xFF121212), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'royal', name: 'Royal Gold', bgTop: Color(0xFF1F1B4D), bgBottom: Color(0xFF090821), primary: Color(0xFFD4A017), secondary: Color(0xFF6D5BD0), card: Color(0xFF221F4A), text: Color(0xFFFFF8E1)),
    AppThemeData(id: 'cherry', name: 'Cherry', bgTop: Color(0xFF7F0A2C), bgBottom: Color(0xFF1F0009), primary: Color(0xFFFF3B5C), secondary: Color(0xFFFF8FA3), card: Color(0xFF4A0A1E), text: Color(0xFFFFF0F3)),
    AppThemeData(id: 'lava', name: 'Lava', bgTop: Color(0xFF5A1500), bgBottom: Color(0xFF120300), primary: Color(0xFFFF4800), secondary: Color(0xFFFFB000), card: Color(0xFF33100A), text: Color(0xFFFFF1E6)),
    AppThemeData(id: 'galaxy', name: 'Galaxy', bgTop: Color(0xFF240046), bgBottom: Color(0xFF03001C), primary: Color(0xFF9D4EDD), secondary: Color(0xFF4CC9F0), card: Color(0xFF1C0F45), text: Color(0xFFF3E8FF)),
    AppThemeData(id: 'midnight', name: 'Midnight Blue', bgTop: Color(0xFF1E293B), bgBottom: Color(0xFF020617), primary: Color(0xFF3B82F6), secondary: Color(0xFF8B5CF6), card: Color(0xFF172033), text: Color(0xFFF1F5F9)),
    AppThemeData(id: 'candy', name: 'Candy', bgTop: Color(0xFFFFD6E8), bgBottom: Color(0xFFD9E8FF), primary: Color(0xFFFF4D9D), secondary: Color(0xFF7C6CFF), card: Color(0xFFFFFFFF), text: Color(0xFF3B1F4A), isDark: false),
    AppThemeData(id: 'mint', name: 'Mint', bgTop: Color(0xFFD8FFF0), bgBottom: Color(0xFFBDEBFF), primary: Color(0xFF059669), secondary: Color(0xFF0284C7), card: Color(0xFFFFFFFF), text: Color(0xFF063B35), isDark: false),
    AppThemeData(id: 'clean', name: 'Clean White', bgTop: Color(0xFFFFFFFF), bgBottom: Color(0xFFEEF2F7), primary: Color(0xFF2563EB), secondary: Color(0xFF7C3AED), card: Color(0xFFFFFFFF), text: Color(0xFF1E293B), isDark: false),
    AppThemeData(id: 'peach', name: 'Peach', bgTop: Color(0xFFFFE5CC), bgBottom: Color(0xFFFFC8C8), primary: Color(0xFFE85D04), secondary: Color(0xFFD6336C), card: Color(0xFFFFF7F0), text: Color(0xFF4A2410), isDark: false),
    AppThemeData(id: 'live_ocean', name: 'Live Ocean', bgTop: Color(0xFF0077B6), bgMid: Color(0xFF023E8A), bgBottom: Color(0xFF03045E), primary: Color(0xFF00E5FF), secondary: Color(0xFF4895EF), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.fish),
    AppThemeData(id: 'live_night', name: 'Live Moon', bgTop: Color(0xFF1B1F4B), bgMid: Color(0xFF121438), bgBottom: Color(0xFF05060F), primary: Color(0xFFFFD166), secondary: Color(0xFF7B8CFF), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.moon),
    AppThemeData(id: 'live_beach', name: 'Live Waves', bgTop: Color(0xFF7B2CBF), bgMid: Color(0xFFC9446E), bgBottom: Color(0xFF03254C), primary: Color(0xFFFF9F1C), secondary: Color(0xFF2EC4B6), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.waves),
    AppThemeData(id: 'live_sky', name: 'Live Sky', bgTop: Color(0xFF1565C0), bgMid: Color(0xFF1E88E5), bgBottom: Color(0xFF0D47A1), primary: Color(0xFFFFCA28), secondary: Color(0xFF26C6DA), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.clouds),
    AppThemeData(id: 'live_retro', name: 'Live Retro', bgTop: Color(0xFF10002B), bgMid: Color(0xFF5A0A78), bgBottom: Color(0xFF0A0014), primary: Color(0xFFFF2BD6), secondary: Color(0xFF00F0FF), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.synthwave),
    AppThemeData(id: 'live_deep', name: 'Live Jellyfish', bgTop: Color(0xFF0B1D51), bgMid: Color(0xFF0A1033), bgBottom: Color(0xFF01020A), primary: Color(0xFFC77DFF), secondary: Color(0xFF48CAE4), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.jellyfish),
    AppThemeData(id: 'live_vesak', name: 'Live Lanterns', bgTop: Color(0xFF2A0E45), bgMid: Color(0xFF1A0B33), bgBottom: Color(0xFF07030F), primary: Color(0xFFFFB703), secondary: Color(0xFFFB5607), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.lanterns),
    AppThemeData(id: 'live_space', name: 'Live Space', bgTop: Color(0xFF1A0B3B), bgMid: Color(0xFF0B0B2E), bgBottom: Color(0xFF000000), primary: Color(0xFF4CC9F0), secondary: Color(0xFFB5179E), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.planets),
    AppThemeData(id: 'live_forest', name: 'Live Fireflies', bgTop: Color(0xFF0B3D2E), bgMid: Color(0xFF06251C), bgBottom: Color(0xFF010A07), primary: Color(0xFFA7F070), secondary: Color(0xFF38B000), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.fireflies),
    AppThemeData(id: 'live_storm', name: 'Live Storm', bgTop: Color(0xFF37474F), bgMid: Color(0xFF1C262B), bgBottom: Color(0xFF070B0E), primary: Color(0xFF64B5F6), secondary: Color(0xFF90A4AE), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF), live: GameEffect.rain),
    AppThemeData(id: 'mix_rainbow', name: 'Rainbow Mix', bgTop: Color(0xFFB5179E), bgMid: Color(0xFF4361EE), bgBottom: Color(0xFF007F5F), primary: Color(0xFFFFD60A), secondary: Color(0xFFF72585), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'mix_fire', name: 'Fire Mix', bgTop: Color(0xFF9D0208), bgMid: Color(0xFFD00000), bgBottom: Color(0xFF370617), primary: Color(0xFFFFBA08), secondary: Color(0xFFF48C06), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'mix_berry', name: 'Berry Mix', bgTop: Color(0xFF5A189A), bgMid: Color(0xFF9D174D), bgBottom: Color(0xFF1E1B4B), primary: Color(0xFFFF70A6), secondary: Color(0xFFB388FF), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'mix_aqua', name: 'Aqua Mix', bgTop: Color(0xFF006D77), bgMid: Color(0xFF1D4E89), bgBottom: Color(0xFF240046), primary: Color(0xFF00F5D4), secondary: Color(0xFF00BBF9), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'mix_dusk', name: 'Dusk Mix', bgTop: Color(0xFF22223B), bgMid: Color(0xFF6D597A), bgBottom: Color(0xFFB56576), primary: Color(0xFFFFB4A2), secondary: Color(0xFFE5989B), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF)),
    AppThemeData(id: 'mix_lime', name: 'Lime Mix', bgTop: Color(0xFF386641), bgMid: Color(0xFF14746F), bgBottom: Color(0xFF0B132B), primary: Color(0xFFC7F464), secondary: Color(0xFF4ECDC4), card: Color(0xFF1A1436), text: Color(0xFFFFFFFF)),
  ];

  static AppThemeData byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => all.first);
}
