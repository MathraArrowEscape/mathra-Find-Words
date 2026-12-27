import 'package:flutter/material.dart';

/// Background effects. `none` turns effects off.
enum GameEffect {
  none('No Effect', Icons.block_rounded),
  snow('Snow', Icons.ac_unit_rounded),
  rain('Rain', Icons.water_drop_rounded),
  confetti('Confetti', Icons.celebration_rounded),
  stars('Stars', Icons.star_rounded),
  fireflies('Fireflies', Icons.flare_rounded),
  bubbles('Bubbles', Icons.bubble_chart_rounded),
  hearts('Hearts', Icons.favorite_rounded),
  sakura('Sakura', Icons.local_florist_rounded),
  leaves('Leaves', Icons.eco_rounded),
  fireworks('Fireworks', Icons.auto_awesome_rounded),
  matrix('Matrix', Icons.terminal_rounded),
  meteors('Meteors', Icons.rocket_launch_rounded),
  sparkles('Sparkles', Icons.auto_fix_high_rounded),
  aurora('Aurora', Icons.waves_rounded),
  fog('Fog', Icons.cloud_rounded),
  embers('Embers', Icons.local_fire_department_rounded),
  lightning('Lightning', Icons.bolt_rounded),
  galaxy('Galaxy', Icons.public_rounded),
  ripples('Ripples', Icons.radio_button_checked_rounded),
  balloons('Balloons', Icons.cake_rounded),
  butterflies('Butterflies', Icons.flutter_dash_rounded),
  music('Music', Icons.music_note_rounded),
  diamonds('Diamonds', Icons.diamond_rounded),
  neonWaves('Neon Waves', Icons.graphic_eq_rounded),
  letterRain('Letter Rain', Icons.abc_rounded),
  fish('Fish', Icons.set_meal_rounded),
  waves('Sea Waves', Icons.tsunami_rounded),
  moon('Moon Night', Icons.nightlight_round),
  clouds('Clouds', Icons.wb_cloudy_rounded),
  synthwave('Retro Grid', Icons.grid_4x4_rounded),
  jellyfish('Jellyfish', Icons.pool_rounded),
  lanterns('Lanterns', Icons.light_rounded),
  planets('Planets', Icons.language_rounded),
  rainbow('Rainbow', Icons.looks_rounded),
  kites('Kites', Icons.paragliding_rounded);

  final String label;
  final IconData icon;

  const GameEffect(this.label, this.icon);

  static GameEffect byName(String name) =>
      values.firstWhere((e) => e.name == name, orElse: () => stars);
}
