import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../providers/story_provider.dart';

class AiBuddy extends StatelessWidget {
  final BuddyMood mood;
  final double size;

  const AiBuddy({super.key, required this.mood, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BuddyPainter(mood: mood),
      ),
    );
  }
}

class _BuddyPainter extends CustomPainter {
  final BuddyMood mood;

  _BuddyPainter({required this.mood});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 8;

    final glowPaint = Paint()
      ..color = const Color(0x40FFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, r + 6, glowPaint);

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        radius: 1.0,
        colors: const [Color(0xFFFFB347), Color(0xFFFF8C42)],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, bodyPaint);

    final eyeX = r * 0.3;
    final eyeY = r * 0.25;
    final eyeR = r * 0.12;

    if (mood == BuddyMood.celebrating) {
      final happyPaint = Paint()
        ..color = const Color(0xFF333333)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(center.dx - eyeX, center.dy - eyeY - 2),
          width: eyeR * 1.8,
          height: eyeR * 1.4,
        ),
        0.1, math.pi - 0.2, false, happyPaint,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(center.dx + eyeX, center.dy - eyeY - 2),
          width: eyeR * 1.8,
          height: eyeR * 1.4,
        ),
        0.1, math.pi - 0.2, false, happyPaint,
      );
    } else {
      canvas.drawCircle(
        Offset(center.dx - eyeX, center.dy - eyeY),
        eyeR, Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(center.dx - eyeX, center.dy - eyeY),
        eyeR * 0.55, Paint()..color = const Color(0xFF333333),
      );
      canvas.drawCircle(
        Offset(center.dx + eyeX, center.dy - eyeY),
        eyeR, Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(center.dx + eyeX, center.dy - eyeY),
        eyeR * 0.55, Paint()..color = const Color(0xFF333333),
      );
    }

    canvas.drawCircle(
      Offset(center.dx - eyeX - eyeR * 0.9, center.dy - eyeY + eyeR * 0.4),
      r * 0.08, Paint()..color = const Color(0x50FF6B6B),
    );
    canvas.drawCircle(
      Offset(center.dx + eyeX + eyeR * 0.9, center.dy - eyeY + eyeR * 0.4),
      r * 0.08, Paint()..color = const Color(0x50FF6B6B),
    );

    final mouthPaint = Paint()
      ..color = const Color(0xFF5A3E1B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final mouthY = center.dy + r * 0.3;
    final mouthW = r * 0.5;
    final mouthH = r * 0.2;

    switch (mood) {
      case BuddyMood.happy:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(center.dx, mouthY), width: mouthW, height: mouthH),
          0.1, math.pi - 0.2, false, mouthPaint,
        );
      case BuddyMood.listening:
        canvas.drawCircle(
          Offset(center.dx, mouthY), r * 0.1,
          Paint()..color = const Color(0xFF5A3E1B),
        );
      case BuddyMood.celebrating:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(center.dx, mouthY + 2), width: mouthW * 1.1, height: mouthH * 1.3),
          0.1, math.pi - 0.2, false, mouthPaint..strokeWidth = 3,
        );
    }

    final antennaPaint = Paint()
      ..color = const Color(0xFFFFB347)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final antennaTop = center.dy - r - 14;
    canvas.drawLine(Offset(center.dx, center.dy - r + 5), Offset(center.dx, antennaTop), antennaPaint);

    final glowBallPaint = Paint()
      ..color = const Color(0x60FF6B6B)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(center.dx, antennaTop), 7, glowBallPaint);

    canvas.drawCircle(Offset(center.dx, antennaTop), 5, Paint()..color = const Color(0xFFFF6B6B));
  }

  @override
  bool shouldRepaint(covariant _BuddyPainter oldDelegate) => oldDelegate.mood != mood;
}
