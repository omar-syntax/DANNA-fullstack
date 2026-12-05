import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Soft, editorial vector illustration of a sleeping newborn. It is drawn in
/// code so the app remains self-contained and the artwork scales cleanly on
/// every screen density.
class NewbornArtwork extends StatelessWidget {
  const NewbornArtwork({super.key, this.size = 300, this.opacity = 1});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _NewbornPainter()),
      ),
    );
  }
}

class _NewbornPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset p(double x, double y) => Offset(w * x, h * y);
    double s(double value) => value * math.min(w, h);

    // Halo.
    canvas.drawCircle(
      p(0.52, 0.52),
      s(0.46),
      Paint()..color = Colors.white.withValues(alpha: 0.34),
    );
    canvas.drawCircle(
      p(0.52, 0.52),
      s(0.39),
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0xF2FFFFFF), Color(0x66FFFFFF)],
        ).createShader(Rect.fromCircle(center: p(0.52, 0.52), radius: s(0.39))),
    );

    canvas.save();
    canvas.translate(w * 0.02, h * 0.03);

    // Teddy peeking from behind the swaddle.
    final teddy = Paint()..color = const Color(0xFFD9B48B);
    canvas.drawCircle(p(0.79, 0.55), s(0.095), teddy);
    canvas.drawCircle(p(0.71, 0.47), s(0.045), teddy);
    canvas.drawCircle(p(0.86, 0.49), s(0.042), teddy);
    canvas.drawCircle(
      p(0.79, 0.58),
      s(0.048),
      Paint()..color = const Color(0xFFF2DDC4),
    );
    final teddyFace = Paint()
      ..color = const Color(0xFF5D4633)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s(0.012);
    canvas.drawCircle(p(0.755, 0.535), s(0.008), teddyFace);
    canvas.drawCircle(p(0.825, 0.535), s(0.008), teddyFace);
    canvas.drawArc(
      Rect.fromCenter(center: p(0.79, 0.565), width: s(0.05), height: s(0.03)),
      0.2,
      2.7,
      false,
      teddyFace,
    );

    // Swaddle blanket.
    final blanket = Path()
      ..moveTo(w * 0.16, h * 0.88)
      ..cubicTo(w * 0.08, h * 0.66, w * 0.22, h * 0.53, w * 0.43, h * 0.58)
      ..cubicTo(w * 0.62, h * 0.62, w * 0.78, h * 0.58, w * 0.87, h * 0.71)
      ..cubicTo(w * 0.95, h * 0.83, w * 0.86, h * 0.93, w * 0.71, h * 0.94)
      ..cubicTo(w * 0.51, h * 0.96, w * 0.31, h * 0.96, w * 0.16, h * 0.88)
      ..close();
    canvas.drawPath(
      blanket,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFFDF9), Color(0xFFF3F9F9)],
        ).createShader(Rect.fromLTWH(0, h * 0.5, w, h * 0.5)),
    );

    // Fold detail.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.27, h * 0.79)
        ..cubicTo(w * 0.4, h * 0.72, w * 0.53, h * 0.84, w * 0.72, h * 0.77),
      Paint()
        ..color = const Color(0xFFDDEBEC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s(0.012)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h * 0.89)
        ..cubicTo(w * 0.5, h * 0.84, w * 0.62, h * 0.91, w * 0.78, h * 0.86),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s(0.016)
        ..strokeCap = StrokeCap.round,
    );

    // Head shadow.
    canvas.drawOval(
      Rect.fromCenter(center: p(0.46, 0.43), width: s(0.38), height: s(0.34)),
      Paint()
        ..color = const Color(0x33204A5A)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s(0.04)),
    );

    // Head.
    final headCenter = p(0.45, 0.4);
    final headRadius = s(0.175);
    canvas.drawCircle(
      headCenter,
      headRadius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          radius: 1.2,
          colors: <Color>[Color(0xFFFFE9DA), Color(0xFFF4CDB6)],
        ).createShader(Rect.fromCircle(center: headCenter, radius: headRadius)),
    );

    // Knitted hat.
    final hat = Path()
      ..moveTo(w * 0.28, h * 0.37)
      ..cubicTo(w * 0.28, h * 0.17, w * 0.62, h * 0.13, w * 0.64, h * 0.37)
      ..cubicTo(w * 0.56, h * 0.32, w * 0.36, h * 0.32, w * 0.28, h * 0.37)
      ..close();
    canvas.drawPath(hat, Paint()..color = const Color(0xFFF7F2E9));
    canvas.drawCircle(
      p(0.31, 0.22),
      s(0.045),
      Paint()..color = const Color(0xFFF7F2E9),
    );
    canvas.drawCircle(
      p(0.61, 0.22),
      s(0.045),
      Paint()..color = const Color(0xFFF7F2E9),
    );
    canvas.drawCircle(
      p(0.31, 0.225),
      s(0.027),
      Paint()..color = const Color(0xFFF1C6B0),
    );
    canvas.drawCircle(
      p(0.61, 0.225),
      s(0.027),
      Paint()..color = const Color(0xFFF1C6B0),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.3, h * 0.36)
        ..cubicTo(w * 0.4, h * 0.33, w * 0.53, h * 0.33, w * 0.62, h * 0.36),
      Paint()
        ..color = const Color(0xFFE4DCCD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s(0.009)
        ..strokeCap = StrokeCap.round,
    );

    // Closed eyes, nose, mouth.
    final face = Paint()
      ..color = const Color(0xFF7A5648)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s(0.012)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: p(0.39, 0.43), width: s(0.065), height: s(0.035)),
      0.15,
      2.85,
      false,
      face,
    );
    canvas.drawArc(
      Rect.fromCenter(center: p(0.52, 0.43), width: s(0.065), height: s(0.035)),
      0.15,
      2.85,
      false,
      face,
    );
    canvas.drawArc(
      Rect.fromCenter(center: p(0.455, 0.475), width: s(0.03), height: s(0.02)),
      0.4,
      2.4,
      false,
      face..strokeWidth = s(0.008),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: p(0.455, 0.515),
        width: s(0.055),
        height: s(0.03),
      ),
      0.35,
      2.45,
      false,
      face..strokeWidth = s(0.009),
    );

    // Blush.
    canvas.drawOval(
      Rect.fromCenter(center: p(0.35, 0.49), width: s(0.07), height: s(0.035)),
      Paint()..color = const Color(0x33E88F7E),
    );
    canvas.drawOval(
      Rect.fromCenter(center: p(0.56, 0.49), width: s(0.07), height: s(0.035)),
      Paint()..color = const Color(0x33E88F7E),
    );

    canvas.restore();

    // Floating heart.
    final heartPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s(0.012);
    final heart = Path()
      ..moveTo(w * 0.15, h * 0.2)
      ..cubicTo(w * 0.11, h * 0.16, w * 0.04, h * 0.21, w * 0.08, h * 0.27)
      ..cubicTo(w * 0.1, h * 0.3, w * 0.13, h * 0.31, w * 0.15, h * 0.33)
      ..cubicTo(w * 0.17, h * 0.31, w * 0.2, h * 0.3, w * 0.22, h * 0.27)
      ..cubicTo(w * 0.26, h * 0.21, w * 0.19, h * 0.16, w * 0.15, h * 0.2);
    canvas.drawPath(heart, heartPaint);
  }

  @override
  bool shouldRepaint(covariant _NewbornPainter oldDelegate) => false;
}
