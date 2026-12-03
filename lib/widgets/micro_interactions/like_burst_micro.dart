import 'dart:math' as math;
import 'package:flutter/material.dart';

class LikeBurstMicro extends StatefulWidget {
  const LikeBurstMicro({super.key});

  @override
  State<LikeBurstMicro> createState() => _LikeBurstMicroState();
}

class _LikeBurstMicroState extends State<LikeBurstMicro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _burstAnim;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.38), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.38, end: 0.92), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    _burstAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _ctrl.forward(from: 0);
    } else {
      _ctrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleLike,
      child: SizedBox(
        width: 84,
        height: 84,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            return CustomPaint(
              painter: _BurstParticlesPainter(
                progress: _liked ? _burstAnim.value : 0.0,
              ),
              child: Center(
                child: Transform.scale(
                  scale: _liked ? _scaleAnim.value : 1.0,
                  child: Icon(
                    _liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 40,
                    color: _liked
                        ? const Color(0xFFF43F5E)
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BurstParticlesPainter extends CustomPainter {
  final double progress;
  _BurstParticlesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1.0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * (1 - progress)
      ..color = const Color(0xFFF43F5E).withValues(alpha: (1 - progress) * 0.7);
    canvas.drawCircle(center, 18 + progress * 22, ringPaint);

    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFFB7185).withValues(alpha: 1 - progress);
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4);
      final dist = 20 + progress * 20;
      canvas.drawCircle(
        Offset(center.dx + math.cos(angle) * dist,
            center.dy + math.sin(angle) * dist),
        3.0 * (1 - progress * 0.6),
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
