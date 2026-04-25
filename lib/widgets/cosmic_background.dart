import 'dart:math';

import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// Full-screen cosmic gradient + procedural starfield. Used as the
/// backdrop on every screen so the game feels like one continuous space.
class CosmicBackground extends StatelessWidget {
  const CosmicBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, AppColors.backgroundAlt],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: _StarField()),
          child,
        ],
      ),
    );
  }
}

class _StarField extends StatelessWidget {
  const _StarField();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _StarPainter());
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(7);
    for (var i = 0; i < 90; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = rng.nextDouble() * 1.6 + 0.4;
      final a = rng.nextDouble() * 0.7 + 0.2;
      final paint = Paint()..color = AppColors.accent.withOpacity(a);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
    final big = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x40EC38BC), Color(0x00EC38BC)],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.85, size.height * 0.18),
          radius: 130,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.18),
      130,
      big,
    );
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => false;
}
