import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/game_state.dart';

/// 먹이 타입
enum FoodType {
  leaf, // 낙엽 (애벌레용)
  banana, // 바나나 (어린 풍뎅이용)
  apple, // 사과 (성체용)
  goldenApple, // 황금사과 (황금/전설용)
}

/// 진화 단계에 따른 먹이 타입 반환
FoodType getFoodTypeForEvolution(BeetleEvolution evolution) {
  switch (evolution) {
    case BeetleEvolution.baby:
      return FoodType.apple;
    case BeetleEvolution.young:
      return FoodType.banana;
    case BeetleEvolution.adult:
      return FoodType.apple;
    case BeetleEvolution.golden:
    case BeetleEvolution.legendary:
      return FoodType.goldenApple;
  }
}

/// 먹이 위젯
class FoodWidget extends StatefulWidget {
  final double size;
  final FoodType foodType;
  final bool isCollecting;
  final VoidCallback? onCollected;

  const FoodWidget({
    super.key,
    this.size = 40,
    required this.foodType,
    this.isCollecting = false,
    this.onCollected,
  });

  @override
  State<FoodWidget> createState() => _FoodWidgetState();
}

class _FoodWidgetState extends State<FoodWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _collectController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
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
  void didUpdateWidget(FoodWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCollecting && !oldWidget.isCollecting) {
      _collectController.forward(from: 0).then((_) {
        widget.onCollected?.call();
      });
    }
  }

  @override
  void dispose() {
    _collectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _collectController,
      builder: (context, child) {
        final scale = widget.isCollecting ? _scaleAnimation.value : 1.0;
        final opacity = widget.isCollecting ? _opacityAnimation.value : 1.0;

        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: CustomPaint(
              size: Size(widget.size, widget.size),
              painter: _FoodPainter(foodType: widget.foodType),
            ),
          ),
        );
      },
    );
  }
}

class _FoodPainter extends CustomPainter {
  final FoodType foodType;

  _FoodPainter({required this.foodType});

  @override
  void paint(Canvas canvas, Size size) {
    switch (foodType) {
      case FoodType.leaf:
        _drawLeaf(canvas, size);
        break;
      case FoodType.banana:
        _drawBanana(canvas, size);
        break;
      case FoodType.apple:
        _drawApple(canvas, size);
        break;
      case FoodType.goldenApple:
        _drawGoldenApple(canvas, size);
        break;
    }
  }

  /// 🌿 허브 잎사귀 그리기
  void _drawLeaf(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // 줄기 (곡선)
    final stemPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final stemPath = Path();
    stemPath.moveTo(centerX, centerY + size.height * 0.4);
    stemPath.quadraticBezierTo(
      centerX + size.width * 0.05,
      centerY,
      centerX,
      centerY - size.height * 0.35,
    );
    canvas.drawPath(stemPath, stemPaint);

    // 잎사귀 페인트 (초록 그라데이션)
    final leafPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF81C784), // 밝은 초록
          Color(0xFF4CAF50), // 초록
          Color(0xFF388E3C), // 진한 초록
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // 잎사귀들 (양쪽으로 3쌍)
    final leafPositions = [
      {'y': -0.25, 'size': 0.35, 'angle': -0.4},
      {'y': -0.05, 'size': 0.32, 'angle': -0.5},
      {'y': 0.15, 'size': 0.28, 'angle': -0.6},
    ];

    for (var pos in leafPositions) {
      final ly = centerY + size.height * (pos['y'] as double);
      final lsize = size.width * (pos['size'] as double);

      // 왼쪽 잎
      _drawSingleLeaf(
        canvas,
        Offset(centerX - lsize * 0.3, ly),
        lsize,
        lsize * 0.5,
        -(pos['angle'] as double),
        leafPaint,
      );

      // 오른쪽 잎
      _drawSingleLeaf(
        canvas,
        Offset(centerX + lsize * 0.3, ly),
        lsize,
        lsize * 0.5,
        pos['angle'] as double,
        leafPaint,
      );
    }

    // 맨 위 잎 (하나)
    _drawSingleLeaf(
      canvas,
      Offset(centerX, centerY - size.height * 0.38),
      size.width * 0.3,
      size.width * 0.18,
      0,
      leafPaint,
    );
  }

  /// 단일 잎사귀 그리기
  void _drawSingleLeaf(
    Canvas canvas,
    Offset position,
    double width,
    double height,
    double angle,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);

    final leafPath = Path();
    leafPath.moveTo(0, 0);
    leafPath.quadraticBezierTo(width * 0.5, -height * 0.3, width, 0);
    leafPath.quadraticBezierTo(width * 0.5, height * 0.3, 0, 0);

    canvas.drawPath(leafPath, paint);

    // 잎맥
    canvas.drawLine(
      const Offset(0, 0),
      Offset(width * 0.8, 0),
      Paint()
        ..color = const Color(0xFF1B5E20).withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    canvas.restore();
  }

  /// 바나나 그리기
  void _drawBanana(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 바나나 모양 (곡선)
    final bananaPath = Path();
    bananaPath.moveTo(
      center.dx - size.width * 0.3,
      center.dy + size.height * 0.2,
    );
    bananaPath.quadraticBezierTo(
      center.dx - size.width * 0.4,
      center.dy - size.height * 0.3,
      center.dx + size.width * 0.2,
      center.dy - size.height * 0.35,
    );
    bananaPath.quadraticBezierTo(
      center.dx + size.width * 0.4,
      center.dy - size.height * 0.25,
      center.dx + size.width * 0.35,
      center.dy + size.height * 0.1,
    );
    bananaPath.quadraticBezierTo(
      center.dx + size.width * 0.2,
      center.dy + size.height * 0.25,
      center.dx - size.width * 0.1,
      center.dy + size.height * 0.3,
    );
    bananaPath.quadraticBezierTo(
      center.dx - size.width * 0.25,
      center.dy + size.height * 0.35,
      center.dx - size.width * 0.3,
      center.dy + size.height * 0.2,
    );

    // 바나나 색상
    final bananaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFFFE135), // 밝은 노랑
          const Color(0xFFFFD700), // 골드
          const Color(0xFFDAA520), // 골든로드
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(bananaPath, bananaPaint);

    // 테두리
    canvas.drawPath(
      bananaPath,
      Paint()
        ..color = const Color(0xFFB8860B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // 끝부분 (갈색)
    canvas.drawCircle(
      Offset(center.dx - size.width * 0.28, center.dy + size.height * 0.22),
      size.width * 0.06,
      Paint()..color = const Color(0xFF5D4037),
    );
    canvas.drawCircle(
      Offset(center.dx + size.width * 0.32, center.dy - size.height * 0.32),
      size.width * 0.05,
      Paint()..color = const Color(0xFF8B4513),
    );

    // 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size.height * 0.1),
        width: size.width * 0.15,
        height: size.height * 0.08,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );
  }

  /// 사과 그리기
  void _drawApple(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + size.height * 0.05);

    // 사과 본체
    final applePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          const Color(0xFFFF6B6B), // 밝은 빨강
          const Color(0xFFE53935), // 빨강
          const Color(0xFFB71C1C), // 다크 레드
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.4));

    // 사과 형태 (살짝 움푹 들어간 상단)
    final applePath = Path();
    applePath.addOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.75,
        height: size.height * 0.7,
      ),
    );

    canvas.drawPath(applePath, applePaint);

    // 상단 움푹 들어간 부분
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size.height * 0.3),
        width: size.width * 0.25,
        height: size.height * 0.15,
      ),
      0,
      math.pi,
      false,
      Paint()..color = const Color(0xFFB71C1C),
    );

    // 줄기
    final stemPath = Path();
    stemPath.moveTo(center.dx, center.dy - size.height * 0.35);
    stemPath.quadraticBezierTo(
      center.dx + size.width * 0.05,
      center.dy - size.height * 0.45,
      center.dx + size.width * 0.03,
      center.dy - size.height * 0.5,
    );
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = const Color(0xFF5D4037)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // 잎사귀
    final leafPath = Path();
    leafPath.moveTo(
      center.dx + size.width * 0.05,
      center.dy - size.height * 0.42,
    );
    leafPath.quadraticBezierTo(
      center.dx + size.width * 0.25,
      center.dy - size.height * 0.5,
      center.dx + size.width * 0.2,
      center.dy - size.height * 0.35,
    );
    leafPath.quadraticBezierTo(
      center.dx + size.width * 0.15,
      center.dy - size.height * 0.4,
      center.dx + size.width * 0.05,
      center.dy - size.height * 0.42,
    );
    canvas.drawPath(leafPath, Paint()..color = const Color(0xFF4CAF50));

    // 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          center.dx - size.width * 0.15,
          center.dy - size.height * 0.1,
        ),
        width: size.width * 0.15,
        height: size.height * 0.2,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  /// 황금사과 그리기
  void _drawGoldenApple(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + size.height * 0.05);

    // 글로우 효과
    canvas.drawCircle(
      center,
      size.width * 0.45,
      Paint()
        ..color = Colors.amber.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // 황금 사과 본체
    final applePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          const Color(0xFFFFE082), // 밝은 금색
          const Color(0xFFFFD700), // 골드
          const Color(0xFFB8860B), // 다크 골드
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.4));

    final applePath = Path();
    applePath.addOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.75,
        height: size.height * 0.7,
      ),
    );

    canvas.drawPath(applePath, applePaint);

    // 테두리 (반짝이는 효과)
    canvas.drawPath(
      applePath,
      Paint()
        ..color = const Color(0xFFFFD700)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 상단 움푹
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size.height * 0.3),
        width: size.width * 0.25,
        height: size.height * 0.15,
      ),
      0,
      math.pi,
      false,
      Paint()..color = const Color(0xFFB8860B),
    );

    // 줄기 (황금)
    final stemPath = Path();
    stemPath.moveTo(center.dx, center.dy - size.height * 0.35);
    stemPath.quadraticBezierTo(
      center.dx + size.width * 0.05,
      center.dy - size.height * 0.45,
      center.dx + size.width * 0.03,
      center.dy - size.height * 0.5,
    );
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = const Color(0xFFB8860B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // 잎사귀 (황금빛 초록)
    final leafPath = Path();
    leafPath.moveTo(
      center.dx + size.width * 0.05,
      center.dy - size.height * 0.42,
    );
    leafPath.quadraticBezierTo(
      center.dx + size.width * 0.25,
      center.dy - size.height * 0.5,
      center.dx + size.width * 0.2,
      center.dy - size.height * 0.35,
    );
    leafPath.quadraticBezierTo(
      center.dx + size.width * 0.15,
      center.dy - size.height * 0.4,
      center.dx + size.width * 0.05,
      center.dy - size.height * 0.42,
    );
    canvas.drawPath(leafPath, Paint()..color = const Color(0xFF7CB342));

    // 강한 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          center.dx - size.width * 0.12,
          center.dy - size.height * 0.08,
        ),
        width: size.width * 0.2,
        height: size.height * 0.25,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    // 반짝이 점
    final sparklePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(center.dx - size.width * 0.2, center.dy - size.height * 0.15),
      2,
      sparklePaint,
    );
    canvas.drawCircle(
      Offset(center.dx + size.width * 0.15, center.dy + size.height * 0.1),
      1.5,
      sparklePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _FoodPainter oldDelegate) =>
      oldDelegate.foodType != foodType;
}
