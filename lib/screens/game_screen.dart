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
      if (before != null) _onFound(before, after);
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
    return Container(
      width: outer,
      height: outer,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: t.card.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.primary.withValues(alpha: 0.7), width: 1.5),
        boxShadow: [BoxShadow(color: t.primary.withValues(alpha: 0.3), blurRadius: 22)],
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
              child: CustomPaint(
                painter: WordPillPainter(
                  gridSize: n,
                  foundWords: state.words.where((w) => w.isFound).toList(),
                  currentSelection: state.currentSelection,
                  selectionColor: t.primary,
                  hint: _hint,
                ),
              ),
            ),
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
                              child: Center(
                                child: AnimatedScale(
                                  scale: state.currentSelection.contains(GridCoordinate(r, c)) ? 1.35 : 1,
                                  duration: const Duration(milliseconds: 120),
                                  child: FittedBox(
                                    child: SizedBox(
                                      width: 30,
                                      height: 34,
                                      child: Center(
                                        child: Text(
                                          state.grid[r][c],
                                          textScaler: TextScaler.noScaling,
                                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: t.text),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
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

class WordPillPainter extends CustomPainter {
  final int gridSize;
  final List<WordPlacement> foundWords;
  final List<GridCoordinate> currentSelection;
  final Color selectionColor;
  final GridCoordinate? hint;

  WordPillPainter({
    required this.gridSize,
    required this.foundWords,
    required this.currentSelection,
    required this.selectionColor,
    this.hint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (gridSize <= 0) return;
    final cell = size.width / gridSize;

    Offset center(GridCoordinate c) => Offset((c.col + 0.5) * cell, (c.row + 0.5) * cell);

    void capsule(GridCoordinate a, GridCoordinate b, Color color) {
      canvas.drawLine(
        center(a),
        center(b),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = cell * 0.78,
      );
    }

    for (final w in foundWords) {
      capsule(w.coordinates.first, w.coordinates.last, w.color.withValues(alpha: 0.55));
    }
    if (currentSelection.isNotEmpty) {
      capsule(currentSelection.first, currentSelection.last, selectionColor.withValues(alpha: 0.6));
    }
    final h = hint;
    if (h != null && h.row < gridSize && h.col < gridSize) {
      canvas.drawCircle(
        center(h),
        cell * 0.45,
        Paint()
          ..color = Colors.amber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WordPillPainter old) => true;
}
