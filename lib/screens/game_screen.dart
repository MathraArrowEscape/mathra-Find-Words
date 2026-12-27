import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_theme.dart';
import '../models/effects.dart';
import '../models/game_models.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../services/haptics.dart';
import '../widgets/effects_layer.dart';
import '../widgets/pickers.dart';
import '../widgets/ui.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  double _gridSide = 0;
  GridCoordinate? _hint;
  final Map<int, (Offset, Color)> _bursts = {};
  int _burstId = 0;
  final Stopwatch _watch = Stopwatch()..start();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _watch.isRunning) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String get _time {
    final s = _watch.elapsed.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  GridCoordinate? _cellAt(Offset p, int n) {
    if (_gridSide <= 0) return null;
    final col = (p.dx / (_gridSide / n)).floor();
    final row = (p.dy / (_gridSide / n)).floor();
    if (row < 0 || row >= n || col < 0 || col >= n) return null;
    return GridCoordinate(row, col);
  }

  Offset _center(GridCoordinate c, int n) =>
      Offset((c.col + 0.5) * _gridSide / n, (c.row + 0.5) * _gridSide / n);

  void _showHint(GameState state) {
    for (final w in state.words) {
      if (!w.isFound) {
        Haptics.light();
        setState(() => _hint = w.coordinates.first);
        return;
      }
    }
  }

  void _onFound(GameState before, GameState after) {
    if (before.words.length != after.words.length) return;
    for (var i = 0; i < after.words.length; i++) {
      final w = after.words[i];
      if (w.isFound && !before.words[i].isFound && before.words[i].word == w.word) {
        final mid = _center(w.coordinates[w.coordinates.length ~/ 2], after.gridSize);
        setState(() {
          _hint = null;
          _bursts[_burstId++] = (mid, w.color);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final t = settings.theme;
    final hardMode = ref.watch(hardModeProvider);
    ref.listen(gameProvider, (before, after) {
      if (before == null) return;
      if (!identical(before.grid, after.grid)) {
        _watch
          ..reset()
          ..start();
        _hint = null;
        _bursts.clear();
      }
      _onFound(before, after);
      if (after.status == GameStatus.won) _watch.stop();
    });
    final won = state.status == GameStatus.won;
    final found = state.words.where((w) => w.isFound).length;

    return Stack(
      children: [
        AppPage(
          title: state.isRandom ? (state.difficulty?.label.toUpperCase() ?? 'RANDOM') : 'LEVEL ${state.level}',
          actions: [
            RoundButton(Icons.replay_rounded, () {
              setState(() => _hint = null);
              notifier.restartCurrentLevel();
            }, tooltip: 'Restart'),
          ],
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: state.words.isEmpty ? 0 : found / state.words.length,
                          minHeight: 8,
                          color: t.primary,
                          backgroundColor: t.border,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('$found/${state.words.length}', style: TextStyle(color: t.text, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 12),
                    Icon(Icons.timer_rounded, color: t.primary, size: 18),
                    const SizedBox(width: 4),
                    Text(_time, style: TextStyle(color: t.text, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final outer = min(box.maxWidth, box.maxHeight);
                      // 8px padding + 1.5px border on each side.
                      _gridSide = max(0, outer - 19);
                      return Center(child: _grid(state, notifier, t, settings.effect, outer));
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (won)
                _winPanel(state, notifier, t)
              else if (!hardMode)
                _chips(state, t),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: [
                    Expanded(child: GameButton(label: 'HINT', icon: Icons.lightbulb_rounded, color: const Color(0xFFF59E0B), height: 46, onTap: won ? null : () => _showHint(state))),
                    const SizedBox(width: 8),
                    Expanded(child: GameButton(label: 'EFFECT', icon: Icons.auto_awesome_rounded, color: const Color(0xFFEC4899), height: 46, onTap: () => showPickerSheet(context, effects: true))),
                    const SizedBox(width: 8),
                    Expanded(child: GameButton(label: 'THEME', icon: Icons.palette_rounded, color: const Color(0xFF8B5CF6), height: 46, onTap: () => showPickerSheet(context, effects: false))),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (won) const Positioned.fill(child: EffectLayer(effect: GameEffect.fireworks, color: Colors.amber)),
      ],
    );
  }

  Widget _grid(GameState state, GameNotifier notifier, AppThemeData t, GameEffect effect, double outer) {
    final n = state.gridSize;
    final cell = _gridSide / n;
    final colors = <GridCoordinate, Color>{
      for (final w in state.words)
        if (w.isFound)
          for (final c in w.coordinates) c: w.color,
    };
    final selected = state.currentSelection.toSet();
    return Container(
      width: outer,
      height: outer,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(t.card, Colors.white, 0.12)!, t.card],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.primary, width: 1.5),
        boxShadow: [
          BoxShadow(color: Color.lerp(t.primary, Colors.black, 0.5)!, offset: const Offset(0, 7)),
          BoxShadow(color: t.primary.withValues(alpha: 0.35), blurRadius: 26),
        ],
      ),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) {
          final c = _cellAt(e.localPosition, n);
          if (c != null) notifier.startSelection(c);
        },
        onPointerMove: (e) {
          final c = _cellAt(e.localPosition, n);
          if (c != null) notifier.updateSelection(c);
        },
        onPointerUp: (_) => notifier.commitSelection(),
        onPointerCancel: (_) => notifier.commitSelection(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  for (var r = 0; r < n; r++)
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var c = 0; c < n; c++)
                            Expanded(
                              child: _LetterTile(
                                letter: state.grid[r][c],
                                cell: cell,
                                color: selected.contains(GridCoordinate(r, c)) ? t.primary : colors[GridCoordinate(r, c)],
                                lifted: selected.contains(GridCoordinate(r, c)),
                                hinted: _hint == GridCoordinate(r, c),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            for (final b in _bursts.entries)
              Positioned.fill(
                key: ValueKey(b.key),
                child: Burst(
                  center: b.value.$1,
                  color: b.value.$2,
                  effect: effect,
                  onDone: () => setState(() => _bursts.remove(b.key)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chips(GameState state, AppThemeData t) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final w in state.words)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: w.isFound ? w.color : t.card.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: w.isFound ? w.color : t.border, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Color.lerp(w.isFound ? w.color : t.card, Colors.black, 0.45)!,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                w.word,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: w.isFound ? Colors.white : t.text,
                  decoration: w.isFound ? TextDecoration.lineThrough : null,
                  decorationColor: Colors.white,
                  decorationThickness: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _winPanel(GameState state, GameNotifier notifier, AppThemeData t) {
    final perWord = _watch.elapsed.inSeconds / max(1, state.words.length);
    final stars = perWord <= 20 ? 3 : (perWord <= 40 ? 2 : 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.elasticOut,
              builder: (_, k, _) => Transform.scale(
                scale: k,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        Icons.star_rounded,
                        size: i == 1 ? 52 : 40,
                        color: i < stars ? Colors.amber : t.border,
                        shadows: const [Shadow(color: Color(0x88000000), offset: Offset(0, 4))],
                      ),
                  ],
                ),
              ),
            ),
            Text('🎉 නියමයි! CONGRATULATIONS!', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: t.text)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: GameButton(label: 'HOME', icon: Icons.home_rounded, color: const Color(0xFF3B82F6), height: 46, onTap: () => Navigator.pop(context))),
                const SizedBox(width: 10),
                Expanded(
                  child: GameButton(
                    label: state.isRandom ? 'NEW' : 'NEXT',
                    icon: Icons.skip_next_rounded,
                    color: const Color(0xFF22C55E),
                    height: 46,
                    onTap: () {
                      setState(() => _hint = null);
                      notifier.nextLevel();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A raised 3D letter block.
class _LetterTile extends StatelessWidget {
  final String letter;
  final double cell;
  final Color? color;
  final bool lifted;
  final bool hinted;

  const _LetterTile({
    required this.letter,
    required this.cell,
    required this.color,
    required this.lifted,
    required this.hinted,
  });

  @override
  Widget build(BuildContext context) {
    final face = color ?? (hinted ? const Color(0xFFFFD54F) : const Color(0xFFFFF4DC));
    final depth = max(1.0, cell * 0.09);
    final gap = cell * 0.05;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      margin: EdgeInsets.fromLTRB(gap, lifted ? 0 : gap, gap, gap + (lifted ? gap + depth : depth)),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(face, Colors.white, 0.4)!, face],
        ),
        borderRadius: BorderRadius.circular(cell * 0.22),
        boxShadow: [
          BoxShadow(color: Color.lerp(face, const Color(0xFF5A3000), 0.45)!, offset: Offset(0, depth)),
        ],
      ),
      child: Text(
        letter,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: cell * 0.52,
          height: 1,
          fontWeight: FontWeight.w900,
          color: color == null ? const Color(0xFF4A2A0A) : Colors.white,
        ),
      ),
    );
  }
}
