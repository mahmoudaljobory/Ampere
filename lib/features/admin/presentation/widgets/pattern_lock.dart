import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// قفل نمط 3×3 — «رمز البرق» للدخول السري.
class PatternLock extends StatefulWidget {
  const PatternLock({
    super.key,
    required this.onComplete,
    this.minLength = 4,
  });

  final void Function(List<int> pattern) onComplete;
  final int minLength;

  @override
  State<PatternLock> createState() => _PatternLockState();
}

class _PatternLockState extends State<PatternLock> {
  final _pattern = <int>[];
  int? _hovered;

  static const _size = 3;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = constraints.maxWidth / _size;
          return Stack(
            children: [
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: _PatternPainter(
                  pattern: [..._pattern, if (_hovered != null) _hovered!],
                  cellSize: cell,
                  color: AmpereColors.volt,
                ),
              ),
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _size,
                ),
                itemCount: _size * _size,
                itemBuilder: (context, i) => GestureDetector(
                  onPanStart: (_) => _add(i),
                  onPanUpdate: (d) {
                    final box = context.findRenderObject() as RenderBox?;
                    if (box == null) return;
                    final local = box.globalToLocal(d.globalPosition);
                    final col = (local.dx / cell).floor().clamp(0, _size - 1);
                    final row = (local.dy / cell).floor().clamp(0, _size - 1);
                    _add(row * _size + col);
                  },
                  onPanEnd: (_) => _finish(),
                  onTap: () {
                    _add(i);
                    _finish();
                  },
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: _pattern.contains(i) ? 22 : 14,
                      height: _pattern.contains(i) ? 22 : 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _pattern.contains(i)
                            ? AmpereColors.volt
                            : AmpereColors.volt.withOpacity(.25),
                        border: Border.all(
                          color: AmpereColors.volt.withOpacity(.6),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _add(int i) {
    if (_pattern.isEmpty || _pattern.last != i) {
      setState(() {
        _pattern.add(i);
        _hovered = i;
      });
    }
  }

  void _finish() {
    if (_pattern.length >= widget.minLength) {
      widget.onComplete(List<int>.from(_pattern));
    }
    setState(() {
      _pattern.clear();
      _hovered = null;
    });
  }
}

class _PatternPainter extends CustomPainter {
  _PatternPainter({
    required this.pattern,
    required this.cellSize,
    required this.color,
  });

  final List<int> pattern;
  final double cellSize;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (pattern.length < 2) return;
    final paint = Paint()
      ..color = color.withOpacity(.7)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    Offset center(int i) {
      final row = i ~/ 3;
      final col = i % 3;
      return Offset(
        col * cellSize + cellSize / 2,
        row * cellSize + cellSize / 2,
      );
    }

    final path = Path()..moveTo(center(pattern.first).dx, center(pattern.first).dy);
    for (var i = 1; i < pattern.length; i++) {
      final c = center(pattern[i]);
      path.lineTo(c.dx, c.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) =>
      old.pattern != pattern;
}
