import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Glowing yellow bulb with a soft halo and light rays.
/// Use it anywhere you had: Icon(Icons.lightbulb, color: Colors.amber, size: X)
/// -> GlowingBulb(size: X)
class GlowingBulb extends StatelessWidget {
  final double size;

  const GlowingBulb({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final box = size * 1.7;

    return SizedBox(
      width: box,
      height: box,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Soft halo
          Container(
            width: box,
            height: box,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFFD54F).withValues(alpha: 0.85),
                  const Color(0xFFFFC107).withValues(alpha: 0.35),
                  const Color(0xFFFFC107).withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFC107).withValues(alpha: 0.55),
                  blurRadius: size * 0.65,
                  spreadRadius: size * 0.1,
                ),
              ],
            ),
          ),
          // Light rays
          CustomPaint(size: Size(box, box), painter: _BulbRaysPainter(size)),
          // Bulb
          Icon(
            Icons.lightbulb,
            color: const Color(0xFFFFE082),
            size: size,
            shadows: [
              Shadow(color: const Color(0xFFFFEB3B), blurRadius: size * 0.43),
              Shadow(color: const Color(0xFFFFC107), blurRadius: size * 0.76),
            ],
          ),
        ],
      ),
    );
  }
}

class _BulbRaysPainter extends CustomPainter {
  final double iconSize;

  _BulbRaysPainter(this.iconSize);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = const Color(0xFFFFEB3B)
      ..strokeWidth = math.max(2, iconSize * 0.083)
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 1.5);

    // 9 rays across the left, top and right (not the bottom).
    for (var i = 0; i < 9; i++) {
      final angle = math.pi + (math.pi * i / 8);
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * (iconSize * 0.64),
        center + dir * (iconSize * 0.86),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BulbRaysPainter oldDelegate) =>
      oldDelegate.iconSize != iconSize;
}

/// Glossy lavender shield with a white check mark and a soft glow.
/// Use it anywhere you had: Icon(Icons.verified_user, ...) / Icons.gpp_good etc.
/// -> SecureShield(size: X)
class SecureShield extends StatelessWidget {
  final double size;

  const SecureShield({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.3,
      height: size * 1.3,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Glow behind the shield
          Container(
            width: size * 0.9,
            height: size * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB79CFF).withValues(alpha: 0.55),
                  blurRadius: size * 0.55,
                  spreadRadius: size * 0.05,
                ),
              ],
            ),
          ),
          // Gradient shield
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => const LinearGradient(
              colors: [Color(0xFFE6DCFF), Color(0xFF8E6BFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(rect),
            child: Icon(Icons.shield_rounded, size: size, color: Colors.white),
          ),
          // Check mark
          Icon(
            Icons.check_rounded,
            size: size * 0.55,
            color: Colors.white,
            shadows: const [Shadow(color: Color(0x663B1A9E), blurRadius: 4)],
          ),
        ],
      ),
    );
  }
}