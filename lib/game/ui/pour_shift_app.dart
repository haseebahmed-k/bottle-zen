import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logic/game_controller.dart';
import '../logic/pour_rules.dart';
import 'tube_view.dart';

Color _withAlpha(Color color, double alpha) => Color.fromARGB(
      (255 * alpha).round().clamp(0, 255).toInt(),
      color.red,
      color.green,
      color.blue,
    );

class PourShiftApp extends StatelessWidget {
  const PourShiftApp({required this.controller, super.key});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PourShift',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF76D7C4),
          brightness: Brightness.dark,
          surface: const Color(0xFF171D2C),
        ),
        scaffoldBackgroundColor: const Color(0xFF111827),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: GameShell(controller: controller),
    );
  }
}

class GameShell extends StatefulWidget {
  const GameShell({required this.controller, super.key});

  final GameController controller;

  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> {
  bool _playing = false;
  bool _showLevels = false;

  @override
  void initState() {
    super.initState();
    unawaited(widget.controller.initialize());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (widget.controller.isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return _playing
            ? GameScreen(
                controller: widget.controller,
                onHome: () => setState(() {
                  _playing = false;
                  _showLevels = false;
                }),
                onSettings: _showSettings,
              )
            : HomeScreen(
                controller: widget.controller,
                showLevels: _showLevels,
                onPlay: () {
                  setState(() => _playing = true);
                },
                onLevels: () => setState(() => _showLevels = !_showLevels),
                onSettings: _showSettings,
              );
      },
    );
  }

  void _showSettings() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF20283A),
      showDragHandle: true,
      builder: (context) => SettingsSheet(controller: widget.controller),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.controller,
    required this.showLevels,
    required this.onPlay,
    required this.onLevels,
    required this.onSettings,
    super.key,
  });

  final GameController controller;
  final bool showLevels;
  final VoidCallback onPlay;
  final VoidCallback onLevels;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final current = controller.level.number;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF18263A), Color(0xFF111827), Color(0xFF1E1833)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: onSettings,
                  icon: const Icon(Icons.tune_rounded),
                  tooltip: 'Settings',
                ),
              ),
              const Spacer(),
              const Icon(Icons.water_drop_rounded, size: 60, color: Color(0xFF70D8C6)),
              const SizedBox(height: 12),
              const Text(
                'POURSHIFT',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 7,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A little color. A lot of calm.',
                style: TextStyle(color: _withAlpha(Colors.white, .65), fontSize: 15),
              ),
              const SizedBox(height: 38),
              FilledButton.icon(
                onPressed: onPlay,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text('Play level $current'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(230, 56),
                  backgroundColor: const Color(0xFF73D9C6),
                  foregroundColor: const Color(0xFF10232B),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onLevels,
                icon: const Icon(Icons.grid_view_rounded),
                label: Text(showLevels ? 'Hide levels' : 'Level select'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(230, 48),
                  foregroundColor: Colors.white,
                  side: BorderSide(color: _withAlpha(Colors.white, .25)),
                ),
              ),
              if (showLevels)
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
                    child: LevelGrid(controller: controller, onSelected: onPlay),
                  ),
                )
              else
                const Spacer(),
              Text(
                'LEVEL ${controller.level.number}  ·  ${controller.level.colorCount} COLORS',
                style: TextStyle(
                  color: _withAlpha(Colors.white, .42),
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class LevelGrid extends StatelessWidget {
  const LevelGrid({required this.controller, required this.onSelected, super.key});

  final GameController controller;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final itemCount =
        controller.unlockedLevel > 24 ? controller.unlockedLevel : 24;
    return GridView.builder(
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final level = index + 1;
        final unlocked = level <= controller.unlockedLevel;
        return Material(
          color: level == controller.level.number
              ? const Color(0xFF73D9C6)
              : const Color(0xFF242E42),
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: unlocked
                ? () {
                    controller.loadLevel(level);
                    onSelected();
                  }
                : null,
            child: Center(
              child: unlocked
                  ? Text(
                      '$level',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: level == controller.level.number
                            ? const Color(0xFF10232B)
                            : Colors.white,
                      ),
                    )
                  : Icon(Icons.lock_rounded,
                      size: 17, color: _withAlpha(Colors.white, .3)),
            ),
          ),
        );
      },
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({
    required this.controller,
    required this.onHome,
    required this.onSettings,
    super.key,
  });

  final GameController controller;
  final VoidCallback onHome;
  final VoidCallback onSettings;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pourAnimation;
  Offset? _pourStart;
  Offset? _pourEnd;
  Color _pourColor = Colors.white;
  int? _deadlockPromptLevel;

  @override
  void initState() {
    super.initState();
    _pourAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    widget.controller.addListener(_checkDeadlock);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_checkDeadlock);
    _pourAnimation.dispose();
    super.dispose();
  }

  void _checkDeadlock() {
    if (widget.controller.isDeadlocked &&
        _deadlockPromptLevel != widget.controller.level.number) {
      _deadlockPromptLevel = widget.controller.level.number;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showDeadlockPrompt();
      });
    }
  }

  void _showDeadlockPrompt() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF20283A),
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Need a hand?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text('There are no pours left on this board.',
                style: TextStyle(color: Colors.white.withValues(alpha: .65))),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _promptButton('Undo', Icons.undo_rounded, () {
                  widget.controller.undo();
                  Navigator.pop(context);
                }),
                _promptButton('+ Empty tube', Icons.add_rounded, () {
                  widget.controller.addExtraTube();
                  Navigator.pop(context);
                }),
                _promptButton('Restart', Icons.refresh_rounded, () {
                  widget.controller.restart();
                  _deadlockPromptLevel = null;
                  Navigator.pop(context);
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _promptButton(String label, IconData icon, VoidCallback onPressed) =>
      OutlinedButton.icon(onPressed: onPressed, icon: Icon(icon), label: Text(label));

  void _tapTube(int index) {
    final controller = widget.controller;
    final sourceIndex = controller.selectedTube;
    if (sourceIndex != null && sourceIndex != index) {
      final source = controller.tubes[sourceIndex];
      final destination = controller.tubes[index];
      if (const PourRules().unitsToPour(source, destination) > 0) {
        final sourceCenter = _centerFor(sourceIndex);
        final destinationCenter = _centerFor(index);
        _pourStart = sourceCenter == null ? null : Offset(sourceCenter.dx, sourceCenter.dy - 30);
        _pourEnd = destinationCenter == null
            ? null
            : Offset(destinationCenter.dx, destinationCenter.dy - 30);
        _pourColor = gameColors[(source.topColor ?? 0) % gameColors.length];
        _pourAnimation.forward(from: 0);
      }
    }
    controller.tapTube(index);
    if (controller.hapticsEnabled) {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  Offset? _centerFor(int index) {
    final box = _arenaKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final size = box.size;
    final count = widget.controller.tubes.length;
    final columns = (count / 2).ceil();
    final rows = (count / columns).ceil();
    final gap = 8.0;
    final cellWidth =
        math.min(88.0, (size.width - gap * (columns - 1)) / columns).toDouble();
    final cellHeight =
        math.min(152.0, (size.height - gap * (rows - 1)) / rows).toDouble();
    final gridWidth = columns * cellWidth + (columns - 1) * gap;
    final gridHeight = rows * cellHeight + (rows - 1) * gap;
    final xOffset = (size.width - gridWidth) / 2;
    final yOffset = (size.height - gridHeight) / 2;
    final point = Offset(
      xOffset + (index % columns) * (cellWidth + gap) + cellWidth / 2,
      yOffset + (index ~/ columns) * (cellHeight + gap) + cellHeight / 2,
    );
    return box.localToGlobal(point);
  }

  final _arenaKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: widget.onHome,
                        tooltip: 'Home',
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const Spacer(),
                      Column(
                        children: [
                          Text(
                            'LEVEL ${controller.level.number}',
                            style: const TextStyle(
                              fontSize: 12,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF73D9C6),
                            ),
                          ),
                          Text(
                            '${controller.moveCount} MOVES',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.5,
                              color: _withAlpha(Colors.white, .58),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: widget.onSettings,
                        icon: const Icon(Icons.tune_rounded),
                        tooltip: 'Settings',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ActionControl(
                        icon: Icons.undo_rounded,
                        label: 'Undo',
                        enabled: controller.canUndo,
                        onTap: controller.undo,
                      ),
                      _ActionControl(
                        icon: Icons.add_circle_outline_rounded,
                        label: '+ Tube',
                        enabled: controller.canAddExtraTube,
                        onTap: controller.addExtraTube,
                      ),
                      _ActionControl(
                        icon: Icons.refresh_rounded,
                        label: 'Restart',
                        enabled: true,
                        onTap: controller.restart,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final count = controller.tubes.length;
                        final columns = (count / 2).ceil();
                        final rows = (count / columns).ceil();
                        const gap = 8.0;
                        final cellWidth = math.min(
                          88.0,
                          (constraints.maxWidth - gap * (columns - 1)) / columns,
                        ).toDouble();
                        final cellHeight = math.min(
                          152.0,
                          (constraints.maxHeight - gap * (rows - 1)) / rows,
                        ).toDouble();
                        final gridWidth = columns * cellWidth + (columns - 1) * gap;
                        final gridHeight = rows * cellHeight + (rows - 1) * gap;
                        return Stack(
                          key: _arenaKey,
                          children: [
                            Center(
                              child: SizedBox(
                                width: gridWidth,
                                height: gridHeight,
                                child: GridView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: count,
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisSpacing: gap,
                                    crossAxisSpacing: gap,
                                    childAspectRatio: cellWidth / cellHeight,
                                  ),
                                  itemBuilder: (context, index) {
                                    final tube = controller.tubes[index];
                                    final complete = tube.isFull &&
                                        tube.layers.length == 1 &&
                                        tube.layers.single.units == tube.capacity;
                                    return TubeView(
                                      key: ValueKey('tube-$index'),
                                      tube: tube,
                                      selected: controller.selectedTube == index,
                                      completed: complete,
                                      patternsEnabled: controller.patternsEnabled,
                                      invalidToken: controller.invalidTube == index
                                          ? controller.invalidMoveToken
                                          : 0,
                                      onTap: () => _tapTube(index),
                                    );
                                  },
                                ),
                              ),
                            ),
                            IgnorePointer(
                              child: AnimatedBuilder(
                                animation: _pourAnimation,
                                builder: (context, _) {
                                  final source = _pourStart;
                                  final destination = _pourEnd;
                                  if (source == null || destination == null) {
                                    return const SizedBox.expand();
                                  }
                                  final renderBox = _arenaKey.currentContext
                                      ?.findRenderObject() as RenderBox?;
                                  if (renderBox == null) return const SizedBox.expand();
                                  final localStart = renderBox.globalToLocal(source);
                                  final localEnd = renderBox.globalToLocal(destination);
                                  return CustomPaint(
                                    size: Size.infinite,
                                    painter: PourStreamPainter(
                                      start: localStart,
                                      end: localEnd,
                                      progress: _pourAnimation.value,
                                      color: _pourColor,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                if (!controller.hasWon)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'MATCH THE TOP COLORS TO SORT THE BOTTLES',
                      style: TextStyle(
                        color: _withAlpha(Colors.white, .38),
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
              ],
            ),
            if (controller.hasWon) _WinOverlay(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _ActionControl extends StatelessWidget {
  const _ActionControl({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? Colors.white : _withAlpha(Colors.white, .3);
    return TextButton(
      onPressed: enabled ? onTap : null,
      style: TextButton.styleFrom(foregroundColor: color),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 21),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class _WinOverlay extends StatelessWidget {
  const _WinOverlay({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xB5111826),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(28),
            padding: const EdgeInsets.fromLTRB(28, 30, 28, 24),
            decoration: BoxDecoration(
              color: const Color(0xFF202B3D),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0x5573D9C6)),
              boxShadow: const [
                BoxShadow(color: Color(0x3373D9C6), blurRadius: 40, spreadRadius: 2),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome_rounded, color: Color(0xFF73D9C6), size: 46),
                const SizedBox(height: 12),
                const Text('Beautifully sorted!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'Level ${controller.level.number} · ${controller.moveCount} moves',
                  style: TextStyle(color: _withAlpha(Colors.white, .66)),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: controller.nextLevel,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(210, 50),
                    backgroundColor: const Color(0xFF73D9C6),
                    foregroundColor: const Color(0xFF10232B),
                  ),
                  child: const Text('Next level', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({required this.controller, super.key});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Settings', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sound effects'),
                value: controller.soundEnabled,
                onChanged: controller.setSoundEnabled,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Haptics'),
                value: controller.hapticsEnabled,
                onChanged: controller.setHapticsEnabled,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Color patterns'),
                subtitle: const Text('Add a subtle stripe to each color'),
                value: controller.patternsEnabled,
                onChanged: controller.setPatternsEnabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
