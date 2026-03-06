import 'package:flutter/material.dart';
import 'dart:math' as math;

/// 동전 위젯
class CoinWidget extends StatefulWidget {
  final double size;
  final bool isCollecting;
  final VoidCallback? onCollected;

  const CoinWidget({
    super.key,
    this.size = 40,
    this.isCollecting = false,
    this.onCollected,
  });

  @override
  State<CoinWidget> createState() => _CoinWidgetState();
}

class _CoinWidgetState extends State<CoinWidget> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _collectController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    // 회전 애니메이션 (일반 상태)
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();

    _rotationAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.linear),
    );

    // 수집 애니메이션
    _collectController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _collectController, curve: Curves.easeIn),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _collectController, curve: Curves.easeIn),
    );
  }

  @override
  void didUpdateWidget(CoinWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCollecting && !oldWidget.isCollecting) {
      _collectController.forward(from: 0).then((_) {
        widget.onCollected?.call();
      });
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _collectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _collectController]),
      builder: (context, child) {
        final scale = widget.isCollecting ? _scaleAnimation.value : 1.0;
        final opacity = widget.isCollecting ? _opacityAnimation.value : 1.0;

        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(_rotationAnimation.value),
              child: CustomPaint(
                size: Size(widget.size, widget.size),
                painter: CoinPainter(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // 외곽 (금색)
    final outerPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD700),
          const Color(0xFFDAA520),
          const Color(0xFFB8860B),
        ],
        stops: const [0.0, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, outerPaint);

    // 내부 원
    final innerPaint = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFFE135), const Color(0xFFFFD700)],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.8));

    canvas.drawCircle(center, radius * 0.8, innerPaint);

    // 별 마크
    _drawStar(canvas, center, radius * 0.4);

    // 하이라이트
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.2, center.dy - radius * 0.2),
        width: radius * 0.5,
        height: radius * 0.3,
      ),
      highlightPaint,
    );
  }

  void _drawStar(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = const Color(0xFFB8860B)
      ..style = PaintingStyle.fill;

    final path = Path();
    const points = 5;
    const innerRadiusFactor = 0.5;

    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : radius * innerRadiusFactor;
      final angle = (i * math.pi / points) - math.pi / 2;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 동전 수집 이펙트
class CoinCollectEffect extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;

  const CoinCollectEffect({
    super.key,
    required this.position,
    required this.onComplete,
  });

  @override
  State<CoinCollectEffect> createState() => _CoinCollectEffectState();
}

class _CoinCollectEffectState extends State<CoinCollectEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: widget.position.dx - 20,
          top: widget.position.dy - 20 - (_controller.value * 50),
          child: Opacity(
            opacity: 1 - _controller.value,
            child: const Text(
              '+1',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 4,
                    offset: Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
