import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/tube.dart';

const gameColors = <Color>[
  Color(0xFFFF6B6B),
  Color(0xFFFFB84D),
  Color(0xFFFFE66D),
  Color(0xFF67D5B5),
  Color(0xFF58A6FF),
  Color(0xFF8C7BFF),
  Color(0xFFFF7FC4),
  Color(0xFF9DCE56),
  Color(0xFF42D4E8),
  Color(0xFFC789FF),
  Color(0xFFE9966B),
];

Color _withAlpha(Color color, double alpha) => Color.fromARGB(
      (255 * alpha).round().clamp(0, 255).toInt(),
      color.red,
      color.green,
      color.blue,
    );

class TubeView extends StatefulWidget {
  const TubeView({
    required this.tube,
    required this.selected,
    required this.completed,
    required this.patternsEnabled,
    required this.invalidToken,
    required this.onTap,
    super.key,
  });

  final Tube tube;
  final bool selected;
  final bool completed;
  final bool patternsEnabled;
  final int invalidToken;
  final VoidCallback onTap;

  @override
  State<TubeView> createState() => _TubeViewState();
}

class _TubeViewState extends State<TubeView> with SingleTickerProviderStateMixin {
  late final AnimationController _liquidAnimation;
  late final AnimationController _shakeAnimation;
  late List<int> _previousColors;

  @override
  void initState() {
    super.initState();
    _previousColors = widget.tube.unitColors;
    _liquidAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _shakeAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void didUpdateWidget(covariant TubeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tube != widget.tube) {
      _previousColors = oldWidget.tube.unitColors;
      _liquidAnimation.forward(from: 0);
    }
    if (oldWidget.invalidToken != widget.invalidToken) {
      _shakeAnimation.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _liquidAnimation.dispose();
    _shakeAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final shake = math.sin(_shakeAnimation.value * math.pi * 6) *
            (1 - _shakeAnimation.value) *
            6;
        return Transform.translate(
          offset: Offset(shake, 0),
          child: child,
        );
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, widget.selected ? -9 : 0, 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(5, 10, 5, 12),
                child: AnimatedBuilder(
                  animation: _liquidAnimation,
                  builder: (context, _) => CustomPaint(
                    painter: TubePainter(
                      currentColors: widget.tube.unitColors,
                      previousColors: _previousColors,
                      progress: _liquidAnimation.value,
                      capacity: widget.tube.capacity,
                      patternsEnabled: widget.patternsEnabled,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),
              if (widget.completed)
                Positioned(
                  top: 3,
                  right: 3,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFF9BE5C6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 14, color: Color(0xFF173B35)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TubePainter extends CustomPainter {
  const TubePainter({
    required this.currentColors,
    required this.previousColors,
    required this.progress,
    required this.capacity,
    required this.patternsEnabled,
  });

  final List<int> currentColors;
  final List<int> previousColors;
  final double progress;
  final int capacity;
  final bool patternsEnabled;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    if (width <= 0 || height <= 0) return;

    final left = width * .17;
    final right = width * .83;
    final top = height * .15;
    final bottom = height * .94;
    final neckLeft = width * .31;
    final neckRight = width * .69;
    final path = Path()
      ..moveTo(neckLeft, top)
      ..lineTo(neckLeft, height * .34)
      ..cubicTo(neckLeft, height * .39, left, height * .39, left, height * .46)
      ..lineTo(left, bottom - width * .12)
      ..quadraticBezierTo(left, bottom, width / 2, bottom)
      ..quadraticBezierTo(right, bottom, right, bottom - width * .12)
      ..lineTo(right, height * .46)
      ..cubicTo(right, height * .39, neckRight, height * .39, neckRight, height * .34)
      ..lineTo(neckRight, top)
      ..close();

    canvas.save();
    canvas.clipPath(path);
    final liquidTop = height * .38;
    final liquidBottom = bottom - 2;
    final unitHeight = (liquidBottom - liquidTop) / capacity;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var unit = 0; unit < capacity; unit++) {
      final oldPresent = unit < previousColors.length;
      final newPresent = unit < currentColors.length;
      if (!oldPresent && !newPresent) continue;

      final oldColor = oldPresent ? gameColors[previousColors[unit] % gameColors.length] : null;
      final newColor = newPresent ? gameColors[currentColors[unit] % gameColors.length] : null;
      final opacity = oldPresent && newPresent
          ? 1.0
          : newPresent
              ? progress
              : 1 - progress;
      paint.color = _withAlpha(Color.lerp(oldColor, newColor, progress)!, opacity);
      final y = liquidBottom - (unit + 1) * unitHeight;
      final rect = Rect.fromLTRB(left + 2, y + .5, right - 2, y + unitHeight);
      canvas.drawRect(rect, paint);

      if (patternsEnabled && (unit % 2 == 0)) {
        final stripe = Paint()
          ..color = _withAlpha(Colors.white, .23 * opacity)
          ..strokeWidth = 1;
        for (var x = left + 8; x < right - 2; x += 8) {
          canvas.drawLine(Offset(x, rect.bottom - 2), Offset(x + 5, rect.top + 2), stripe);
        }
      }
    }
    canvas.restore();

    final glassFill = Paint()..color = const Color(0x1FFFFFFF);
    canvas.drawPath(path, glassFill);
    final outline = Paint()
      ..color = _withAlpha(Colors.white, .74)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.7, width * .035).toDouble();
    canvas.drawPath(path, outline);
    final highlight = Paint()
      ..color = _withAlpha(Colors.white, .68)
      ..strokeWidth = math.max(1.5, width * .035).toDouble()
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(left + width * .09, height * .52),
      Offset(left + width * .09, bottom - width * .22),
      highlight,
    );
    canvas.drawLine(
      Offset(neckLeft - 1, top),
      Offset(neckRight + 1, top),
      Paint()
        ..color = _withAlpha(Colors.white, .9)
        ..strokeWidth = math.max(2, width * .05).toDouble()
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant TubePainter oldDelegate) =>
      oldDelegate.currentColors != currentColors ||
      oldDelegate.previousColors != previousColors ||
      oldDelegate.progress != progress ||
      oldDelegate.patternsEnabled != patternsEnabled;
}

class PourStreamPainter extends CustomPainter {
  const PourStreamPainter({
    required this.start,
    required this.end,
    required this.progress,
    required this.color,
  });

  final Offset start;
  final Offset end;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final control = Offset((start.dx + end.dx) / 2, math.min(start.dy, end.dy) - 42);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final segment = metric.extractPath(0, metric.length * progress);
    canvas.drawPath(
      segment,
      Paint()
        ..color = _withAlpha(color, .9 * (1 - progress * .45))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant PourStreamPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.start != start ||
      oldDelegate.end != end ||
      oldDelegate.color != color;
}
