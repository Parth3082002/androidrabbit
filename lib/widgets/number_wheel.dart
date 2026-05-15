import 'dart:math';

import 'package:flutter/material.dart';

class NumberWheel extends StatefulWidget {
  final bool isSpinning;
  final int? result;
  final ValueChanged<int>? onSpinComplete;

  const NumberWheel({
    super.key,
    required this.isSpinning,
    required this.result,
    this.onSpinComplete,
  });

  @override
  State<NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<NumberWheel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Animation<double>? _spin;

  double _angle = 0;
  bool _glowing = false;

  static const double segmentAngle = (pi * 2) / 10;
  static const double twoPi = pi * 2;

  /// Angle so segment [result] is centered under the top pointer.
  static double landingAngle(int result) =>
      -(result + 0.5) * segmentAngle;

  static double _norm2Pi(double x) => x - twoPi * ((x / twoPi).floor());

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final r = widget.result;
    if (r == null) return;
    setState(() {
      _angle = landingAngle(r);
      _glowing = true;
    });
    widget.onSpinComplete?.call(r);
  }

  @override
  void didUpdateWidget(covariant NumberWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldStart = widget.isSpinning &&
        widget.result != null &&
        (!oldWidget.isSpinning || oldWidget.result != widget.result);
    if (shouldStart) {
      _startSpin(widget.result!);
    }
  }

  void _startSpin(int result) {
    _glowing = false;

    final begin = _angle;
    final landing = landingAngle(result);
    final beginN = _norm2Pi(begin);
    final landingN = _norm2Pi(landing);
    var delta = landingN - beginN;
    if (delta < 0) delta += twoPi;

    const fullTurns = 4;
    final end = begin + fullTurns * twoPi + delta;

    _spin?.removeListener(_tick);
    _controller.reset();

    _spin = Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    )..addListener(_tick);

    _controller.forward();
  }

  void _tick() {
    if (_spin == null) return;
    setState(() => _angle = _spin!.value);
  }

  @override
  void dispose() {
    _spin?.removeListener(_tick);
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: _glowing
                ? [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.8),
                      blurRadius: 40,
                    ),
                  ]
                : [],
          ),
        ),
        CustomPaint(
          size: const Size(230, 230),
          painter: WheelPainter(
            angle: _angle,
            glowing: _glowing,
          ),
        ),
        Positioned(
          top: 0,
          child: Icon(
            Icons.arrow_drop_down,
            size: 40,
            color: _glowing ? Colors.amber : Colors.red,
          ),
        ),
      ],
    );
  }
}

class WheelPainter extends CustomPainter {
  final double angle;
  final bool glowing;

  WheelPainter({
    required this.angle,
    required this.glowing,
  });

  final colors = [
    Colors.purple,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.deepPurple,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.lime,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const segmentAngle = (2 * pi) / 10;

    for (int i = 0; i < 10; i++) {
      final paint = Paint()..color = colors[i];
      final startAngle = angle + i * segmentAngle - pi / 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        paint,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: "$i",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      final textAngle = startAngle + segmentAngle / 2;
      final textOffset = Offset(
        center.dx + cos(textAngle) * (radius * 0.65) - 10,
        center.dy + sin(textAngle) * (radius * 0.65) - 10,
      );

      textPainter.paint(canvas, textOffset);
    }

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = Colors.amber;

    canvas.drawCircle(center, radius, borderPaint);

    for (int i = 0; i < 30; i++) {
      final bulbAngle = (i / 30) * pi * 2;
      final bulbOffset = Offset(
        center.dx + cos(bulbAngle) * (radius + 8),
        center.dy + sin(bulbAngle) * (radius + 8),
      );

      final bulbPaint = Paint()
        ..color = i % 2 == 0 ? Colors.amber : Colors.orange;

      canvas.drawCircle(bulbOffset, glowing ? 5 : 3, bulbPaint);
    }
  }

  @override
  bool shouldRepaint(covariant WheelPainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.glowing != glowing;
  }
}
