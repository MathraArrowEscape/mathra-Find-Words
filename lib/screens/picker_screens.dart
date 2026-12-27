import 'package:flutter/material.dart';

import '../widgets/pickers.dart';
import '../widgets/ui.dart';

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) => const AppPage(title: 'THEMES', child: ThemeGrid());
}

class EffectsScreen extends StatelessWidget {
  const EffectsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AppPage(title: 'EFFECTS', child: EffectGrid());
}
