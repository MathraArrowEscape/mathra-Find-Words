import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_theme.dart';
import '../models/effects.dart';
import '../services/native.dart';
import '../services/storage_service.dart';

class AppSettings {
  final AppThemeData theme;
  final GameEffect effect;
  final String? background;
  final double dim;

  const AppSettings(this.theme, this.effect, this.background, this.dim);
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(_load());

  static AppSettings _load() {
    final bg = StorageService.getString('background', '');
    return AppSettings(
      AppThemes.byId(StorageService.getString('theme_id', 'mathra')),
      GameEffect.byName(StorageService.getString('effect', 'stars')),
      bg.isEmpty ? null : bg,
      StorageService.getDouble('dim', 0.4),
    );
  }

  Future<void> setTheme(String id) async {
    await StorageService.setString('theme_id', id);
    state = _load();
  }

  Future<void> setEffect(GameEffect effect) async {
    await StorageService.setString('effect', effect.name);
    state = _load();
  }

  Future<void> setDim(double value) async {
    await StorageService.setDouble('dim', value);
    state = _load();
  }

  Future<void> pickBackground() async {
    final path = await Native.pickImage();
    if (path == null) return;
    await StorageService.setString('background', path);
    state = _load();
  }

  Future<void> clearBackground() async {
    await StorageService.remove('background');
    state = _load();
    await Native.deleteImages();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) => SettingsNotifier());

final themeProvider =
    Provider<AppThemeData>((ref) => ref.watch(settingsProvider).theme);
