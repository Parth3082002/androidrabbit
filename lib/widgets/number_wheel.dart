import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class NumberWheel extends StatefulWidget {
  final bool isSpinning;
  final int? result;
  final Function(int) onSpinComplete;

  const NumberWheel({
    super.key,
    required this.isSpinning,
    required this.result,
    required this.onSpinComplete,
  });

  @override
  State<NumberWheel> createState() =>
      _NumberWheelState();
}

class _NumberWheelState
    extends State<NumberWheel>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  double currentAngle = 0;
  double targetAngle = 0;

  bool glowing = false;

  static const totalSegments = 10;
  static const segmentAngle =
      (pi * 2) / totalSegments;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    controller.addListener(() {
      setState(() {
        currentAngle =
            lerpDouble(
              currentAngle,
              targetAngle,
              Curves.easeOutQuart.transform(
                controller.value,
              ),
            ) ??
            currentAngle;
      });
    });

    controller.addStatusListener((status) {
      if (status ==
          AnimationStatus.completed) {
        setState(() {
          glowing = true;
        });

        widget.onSpinComplete(
          widget.result!,
        );
      }
    });
  }

  @override
  void didUpdateWidget(
      covariant NumberWheel oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isSpinning &&
        widget.result != null) {
      startSpin(widget.result!);
    }
  }

  void startSpin(int result) {
    final randomOffset =
        (Random().nextDouble() - 0.5) *
            segmentAngle *
            0.4;

    final baseTarget =
        -(result * segmentAngle +
                segmentAngle / 2) +
            randomOffset;

    targetAngle =
        currentAngle +
        (6 * pi * 2) +
        baseTarget.abs();

    glowing = false;

    controller.reset();
    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedContainer(
          duration:
              const Duration(
                milliseconds: 400,
              ),
          width: 320,
          height: 320,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: glowing
                ? [
                    BoxShadow(
                      color: Colors.amber
                          .withOpacity(0.8),
                      blurRadius: 40,
                    )
                  ]
                : [],
          ),
        ),

        CustomPaint(
          size: const Size(
            300,
            300,
          ),
          painter: WheelPainter(
            angle: currentAngle,
            glowing: glowing,
          ),
        ),

        Positioned(
          top: 0,
          child: Icon(
            Icons.arrow_drop_down,
            size: 40,
            color: glowing
                ? Colors.amber
                : Colors.red,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class WheelPainter
    extends CustomPainter {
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
  void paint(
      Canvas canvas,
      Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius =
        size.width / 2;

    final segmentAngle =
        (2 * pi) / 10;

    for (int i = 0; i < 10; i++) {
      final paint =
          Paint()
            ..color = colors[i];

      final startAngle =
          angle +
          i * segmentAngle -
          pi / 2;

      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
        startAngle,
        segmentAngle,
        true,
        paint,
      );

      final textPainter =
          TextPainter(
            text: TextSpan(
              text: "$i",
              style:
                  const TextStyle(
                    color:
                        Colors.white,
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
            ),
            textDirection:
                TextDirection.ltr,
          );

      textPainter.layout();

      final textAngle =
          startAngle +
          segmentAngle / 2;

      final textOffset =
          Offset(
        center.dx +
            cos(textAngle) *
                (radius * 0.65) -
            10,
        center.dy +
            sin(textAngle) *
                (radius * 0.65) -
            10,
      );

      textPainter.paint(
        canvas,
        textOffset,
      );
    }

    final borderPaint =
        Paint()
          ..style =
              PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = Colors.amber;

    canvas.drawCircle(
      center,
      radius,
      borderPaint,
    );

    for (int i = 0; i < 30; i++) {
      final bulbAngle =
          (i / 30) * pi * 2;

      final bulbOffset =
          Offset(
        center.dx +
            cos(bulbAngle) *
                (radius + 8),
        center.dy +
            sin(bulbAngle) *
                (radius + 8),
      );

      final bulbPaint =
          Paint()
            ..color = i % 2 == 0
                ? Colors.amber
                : Colors.orange;

      canvas.drawCircle(
        bulbOffset,
        glowing ? 5 : 3,
        bulbPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant CustomPainter oldDelegate) {
    return true;
  }
}