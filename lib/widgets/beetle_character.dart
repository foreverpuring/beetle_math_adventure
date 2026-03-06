import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_state.dart';

/// 풍뎅이 표정
enum BeetleExpression {
  neutral, // 기본
  happy, // 정답 맞춤 (웃는 표정)
  sad, // 틀림 (우는 표정)
}

/// 장수풍뎅이 캐릭터 위젯
class BeetleCharacter extends StatefulWidget {
  final BeetleEvolution evolution;
  final bool isMoving;
  final double size;
  final BeetleExpression expression;

  const BeetleCharacter({
    super.key,
    required this.evolution,
    this.isMoving = false,
    this.size = 80,
    this.expression = BeetleExpression.neutral,
  });

  @override
  State<BeetleCharacter> createState() => _BeetleCharacterState();
}

class _BeetleCharacterState extends State<BeetleCharacter>
    with TickerProviderStateMixin {
  late AnimationController _walkController;
  late AnimationController _glowController;
  late Animation<double> _walkAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _walkController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _walkAnimation = Tween<double>(begin: -0.1, end: 0.1).animate(
      CurvedAnimation(parent: _walkController, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    if (widget.isMoving) {
      _walkController.repeat(reverse: true);
    }

    // 황금/전설 풍뎅이만 글로우 애니메이션 실행
    if (widget.evolution == BeetleEvolution.golden ||
        widget.evolution == BeetleEvolution.legendary) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(BeetleCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 걷기 애니메이션 제어
    if (widget.isMoving && !_walkController.isAnimating) {
      _walkController.repeat(reverse: true);
    } else if (!widget.isMoving && _walkController.isAnimating) {
      _walkController.stop();
      _walkController.reset();
    }

    // 글로우 애니메이션 제어 (황금/전설만)
    final needsGlow =
        widget.evolution == BeetleEvolution.golden ||
        widget.evolution == BeetleEvolution.legendary;
    if (needsGlow && !_glowController.isAnimating) {
      _glowController.repeat(reverse: true);
    } else if (!needsGlow && _glowController.isAnimating) {
      _glowController.stop();
      _glowController.reset();
    }
  }

  @override
  void dispose() {
    _walkController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final needsGlow =
        widget.evolution == BeetleEvolution.golden ||
        widget.evolution == BeetleEvolution.legendary;

    // 애니메이션이 필요 없으면 정적 위젯 반환
    if (!widget.isMoving && !needsGlow) {
      return CustomPaint(
        size: Size(widget.size, widget.size),
        painter: BeetlePainter(
          evolution: widget.evolution,
          expression: widget.expression,
          glowIntensity: 0,
        ),
      );
    }

    // 필요한 애니메이션만 리스닝
    final List<Listenable> animations = [];
    if (widget.isMoving) animations.add(_walkAnimation);
    if (needsGlow) animations.add(_glowAnimation);

    return AnimatedBuilder(
      animation: animations.length == 1
          ? animations.first
          : Listenable.merge(animations),
      builder: (context, child) {
        return Transform.rotate(
          angle: widget.isMoving ? _walkAnimation.value : 0,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: BeetlePainter(
              evolution: widget.evolution,
              expression: widget.expression,
              glowIntensity: needsGlow ? _glowAnimation.value : 0,
            ),
          ),
        );
      },
    );
  }
}

/// 장수풍뎅이 그리기
class BeetlePainter extends CustomPainter {
  final BeetleEvolution evolution;
  final BeetleExpression expression;
  final double glowIntensity;

  BeetlePainter({
    required this.evolution,
    this.expression = BeetleExpression.neutral,
    this.glowIntensity = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (evolution) {
      case BeetleEvolution.baby:
        _drawLarva(canvas, size);
        break;
      case BeetleEvolution.young:
        _drawYoungBeetle(canvas, size);
        break;
      case BeetleEvolution.adult:
        _drawAdultBeetle(canvas, size);
        break;
      case BeetleEvolution.golden:
        _drawGoldenBeetle(canvas, size);
        break;
      case BeetleEvolution.legendary:
        _drawLegendaryBeetle(canvas, size);
        break;
    }
  }

  /// 애벌레 그리기 (캐터피 스타일)
  void _drawLarva(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 몸통 색상 (밝은 연두색 그라데이션)
    final bodyPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF90EE90), // 밝은 연두
              const Color(0xFF32CD32), // 라임 그린
            ],
          ).createShader(
            Rect.fromCenter(
              center: center,
              width: size.width,
              height: size.height,
            ),
          );

    final darkGreenPaint = Paint()
      ..color = const Color(0xFF228B22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // 꼬리 부분 (작은 원)
    final tailCenter = Offset(center.dx - size.width * 0.28, center.dy + 2);
    canvas.drawCircle(tailCenter, size.width * 0.08, bodyPaint);
    canvas.drawCircle(tailCenter, size.width * 0.08, darkGreenPaint);

    // 몸통 마디들 (뒤에서 앞으로, 점점 커짐)
    final segments = [
      {'x': -0.18, 'y': 0.01, 'r': 0.10},
      {'x': -0.06, 'y': 0.0, 'r': 0.12},
      {'x': 0.08, 'y': -0.01, 'r': 0.13},
    ];

    for (var seg in segments) {
      final segCenter = Offset(
        center.dx + size.width * (seg['x'] as double),
        center.dy + size.height * (seg['y'] as double),
      );
      final radius = size.width * (seg['r'] as double);

      // 몸통 원
      canvas.drawCircle(segCenter, radius, bodyPaint);
      canvas.drawCircle(segCenter, radius, darkGreenPaint);

      // 배 부분 (연한 노란색 무늬)
      final bellyPaint = Paint()
        ..color = const Color(0xFFFFEB3B).withValues(alpha: 0.5);
      canvas.drawArc(
        Rect.fromCircle(center: segCenter, radius: radius * 0.7),
        0.2,
        2.7,
        true,
        bellyPaint,
      );
    }

    // 머리 (가장 큼)
    final headCenter = Offset(center.dx + size.width * 0.24, center.dy - 2);
    final headRadius = size.width * 0.16;

    // 머리 그리기
    canvas.drawCircle(headCenter, headRadius, bodyPaint);
    canvas.drawCircle(headCenter, headRadius, darkGreenPaint);

    // 빨간 더듬이 (안테나) - Y자 모양
    final antennaPaint = Paint()
      ..color = const Color(0xFFFF6B6B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // 왼쪽 더듬이
    canvas.drawLine(
      Offset(headCenter.dx - 3, headCenter.dy - headRadius * 0.6),
      Offset(headCenter.dx - 8, headCenter.dy - headRadius * 1.3),
      antennaPaint,
    );
    // 더듬이 끝 동그라미
    canvas.drawCircle(
      Offset(headCenter.dx - 8, headCenter.dy - headRadius * 1.3),
      3,
      Paint()..color = const Color(0xFFFF6B6B),
    );

    // 오른쪽 더듬이
    canvas.drawLine(
      Offset(headCenter.dx + 3, headCenter.dy - headRadius * 0.6),
      Offset(headCenter.dx + 8, headCenter.dy - headRadius * 1.3),
      antennaPaint,
    );
    // 더듬이 끝 동그라미
    canvas.drawCircle(
      Offset(headCenter.dx + 8, headCenter.dy - headRadius * 1.3),
      3,
      Paint()..color = const Color(0xFFFF6B6B),
    );

    // 표정이 있는 눈
    _drawExpressiveEyes(canvas, headCenter, 8, isSmall: true);

    // 표정에 따른 입
    _drawMouth(canvas, headCenter, 5);

    // 작은 발들 (각 마디 아래)
    final footPaint = Paint()
      ..color = const Color(0xFF228B22)
      ..style = PaintingStyle.fill;

    final footPositions = [-0.18, -0.06, 0.08];
    for (var xPos in footPositions) {
      // 왼쪽 발
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * xPos - 5,
            center.dy + size.height * 0.18,
          ),
          width: 4,
          height: 6,
        ),
        footPaint,
      );
      // 오른쪽 발
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * xPos + 5,
            center.dy + size.height * 0.18,
          ),
          width: 4,
          height: 6,
        ),
        footPaint,
      );
    }
  }

  /// 어린 풍뎅이 그리기 (포켓몬 스타일 귀여운 풍뎅이)
  void _drawYoungBeetle(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 그림자
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.32),
        width: size.width * 0.5,
        height: size.height * 0.1,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.2),
    );

    // 짧고 귀여운 다리 (4개만 - 앞다리 2개, 뒷다리 2개)
    final legPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.fill;

    // 뒷다리 (뒤에 먼저 그림)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx - size.width * 0.18,
            center.dy + size.height * 0.22,
          ),
          width: size.width * 0.12,
          height: size.height * 0.18,
        ),
        const Radius.circular(6),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.05,
            center.dy + size.height * 0.22,
          ),
          width: size.width * 0.12,
          height: size.height * 0.18,
        ),
        const Radius.circular(6),
      ),
      legPaint,
    );

    // 둥글고 귀여운 몸통 (등껍질)
    final bodyCenter = Offset(center.dx - size.width * 0.08, center.dy);
    final bodyPaint = Paint()
      ..shader =
          RadialGradient(
            center: const Alignment(-0.3, -0.4),
            colors: [
              const Color(0xFF1565C0), // 파란색 (헤라크로스 스타일)
              const Color(0xFF0D47A1),
              const Color(0xFF002171),
            ],
          ).createShader(
            Rect.fromCircle(center: bodyCenter, radius: size.width * 0.32),
          );

    // 몸통 (둥근 타원)
    canvas.drawOval(
      Rect.fromCenter(
        center: bodyCenter,
        width: size.width * 0.55,
        height: size.height * 0.52,
      ),
      bodyPaint,
    );

    // 등껍질 광택
    final sheenPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.center,
            colors: [Colors.white.withValues(alpha: 0.35), Colors.transparent],
          ).createShader(
            Rect.fromCenter(
              center: bodyCenter,
              width: size.width * 0.5,
              height: size.height * 0.45,
            ),
          );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          bodyCenter.dx - size.width * 0.05,
          bodyCenter.dy - size.height * 0.05,
        ),
        width: size.width * 0.35,
        height: size.height * 0.25,
      ),
      sheenPaint,
    );

    // 등껍질 중앙선
    canvas.drawLine(
      Offset(bodyCenter.dx, bodyCenter.dy - size.height * 0.2),
      Offset(bodyCenter.dx, bodyCenter.dy + size.height * 0.2),
      Paint()
        ..color = const Color(0xFF002171)
        ..strokeWidth = 1.5,
    );

    // 앞다리 (몸통 앞에)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.18,
            center.dy + size.height * 0.18,
          ),
          width: size.width * 0.1,
          height: size.height * 0.15,
        ),
        const Radius.circular(5),
      ),
      legPaint,
    );

    // 큰 머리 (포켓몬 스타일 - 몸통보다 큼)
    final headCenter = Offset(
      center.dx + size.width * 0.28,
      center.dy - size.height * 0.02,
    );
    final headPaint = Paint()
      ..shader =
          RadialGradient(
            center: const Alignment(-0.2, -0.4),
            colors: [
              const Color(0xFF1976D2),
              const Color(0xFF1565C0),
              const Color(0xFF0D47A1),
            ],
          ).createShader(
            Rect.fromCircle(center: headCenter, radius: size.width * 0.22),
          );

    canvas.drawCircle(headCenter, size.width * 0.2, headPaint);

    // 머리 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          headCenter.dx - size.width * 0.05,
          headCenter.dy - size.height * 0.08,
        ),
        width: size.width * 0.12,
        height: size.height * 0.08,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );

    // 귀여운 작은 뿔 (하나만, 위로 살짝)
    final hornPath = Path();
    hornPath.moveTo(headCenter.dx - 4, headCenter.dy - size.width * 0.16);
    hornPath.quadraticBezierTo(
      headCenter.dx,
      headCenter.dy - size.width * 0.35,
      headCenter.dx + 4,
      headCenter.dy - size.width * 0.16,
    );
    hornPath.close();

    canvas.drawPath(
      hornPath,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0xFF5D4037), const Color(0xFF3E2723)],
            ).createShader(
              Rect.fromLTWH(
                headCenter.dx - 5,
                headCenter.dy - size.width * 0.35,
                10,
                size.width * 0.2,
              ),
            ),
    );

    // 뿔 하이라이트
    canvas.drawLine(
      Offset(headCenter.dx - 1, headCenter.dy - size.width * 0.18),
      Offset(headCenter.dx, headCenter.dy - size.width * 0.28),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // 볼터치 (항상 표시)
    canvas.drawCircle(
      Offset(
        headCenter.dx - size.width * 0.12,
        headCenter.dy + size.height * 0.04,
      ),
      4,
      Paint()..color = const Color(0xFFFFAB91).withValues(alpha: 0.6),
    );
    canvas.drawCircle(
      Offset(
        headCenter.dx + size.width * 0.12,
        headCenter.dy + size.height * 0.04,
      ),
      4,
      Paint()..color = const Color(0xFFFFAB91).withValues(alpha: 0.6),
    );

    // 표정이 있는 눈 (크게)
    _drawExpressiveEyes(canvas, headCenter, size.width * 0.1, isSmall: false);

    // 표정에 따른 입
    _drawMouth(canvas, headCenter, 6);
  }

  /// 성체 장수풍뎅이 그리기 (포켓몬 헤라크로스 스타일)
  void _drawAdultBeetle(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 그림자
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.34),
        width: size.width * 0.55,
        height: size.height * 0.1,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    // 짧고 튼튼한 다리 (4개)
    final legPaint = Paint()..color = const Color(0xFF3E2723);

    // 뒷다리
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx - size.width * 0.18,
            center.dy + size.height * 0.24,
          ),
          width: size.width * 0.13,
          height: size.height * 0.2,
        ),
        const Radius.circular(8),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.02,
            center.dy + size.height * 0.24,
          ),
          width: size.width * 0.13,
          height: size.height * 0.2,
        ),
        const Radius.circular(8),
      ),
      legPaint,
    );

    // 둥근 몸통 (진한 갈색)
    final bodyCenter = Offset(center.dx - size.width * 0.08, center.dy);
    final bodyPaint = Paint()
      ..shader =
          RadialGradient(
            center: const Alignment(-0.3, -0.4),
            colors: [
              const Color(0xFF6D4C41),
              const Color(0xFF4E342E),
              const Color(0xFF3E2723),
            ],
          ).createShader(
            Rect.fromCircle(center: bodyCenter, radius: size.width * 0.35),
          );

    canvas.drawOval(
      Rect.fromCenter(
        center: bodyCenter,
        width: size.width * 0.58,
        height: size.height * 0.55,
      ),
      bodyPaint,
    );

    // 등껍질 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          bodyCenter.dx - size.width * 0.08,
          bodyCenter.dy - size.height * 0.08,
        ),
        width: size.width * 0.25,
        height: size.height * 0.18,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.2),
    );

    // 등껍질 중앙선
    canvas.drawLine(
      Offset(bodyCenter.dx, bodyCenter.dy - size.height * 0.22),
      Offset(bodyCenter.dx, bodyCenter.dy + size.height * 0.22),
      Paint()
        ..color = const Color(0xFF2E1A0D)
        ..strokeWidth = 2,
    );

    // 앞다리
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.2,
            center.dy + size.height * 0.2,
          ),
          width: size.width * 0.11,
          height: size.height * 0.16,
        ),
        const Radius.circular(6),
      ),
      legPaint,
    );

    // 큰 머리
    final headCenter = Offset(
      center.dx + size.width * 0.28,
      center.dy - size.height * 0.02,
    );
    final headPaint = Paint()
      ..shader =
          RadialGradient(
            center: const Alignment(-0.2, -0.4),
            colors: [
              const Color(0xFF5D4037),
              const Color(0xFF4E342E),
              const Color(0xFF3E2723),
            ],
          ).createShader(
            Rect.fromCircle(center: headCenter, radius: size.width * 0.22),
          );

    canvas.drawCircle(headCenter, size.width * 0.2, headPaint);

    // 머리 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          headCenter.dx - size.width * 0.05,
          headCenter.dy - size.height * 0.08,
        ),
        width: size.width * 0.1,
        height: size.height * 0.06,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.2),
    );

    // 멋진 Y자 뿔 (장수풍뎅이 특징)
    _drawBeetleHorn(
      canvas,
      headCenter,
      size,
      const Color(0xFF5D4037),
      const Color(0xFF3E2723),
    );

    // 볼터치
    canvas.drawCircle(
      Offset(
        headCenter.dx - size.width * 0.1,
        headCenter.dy + size.height * 0.04,
      ),
      4,
      Paint()..color = const Color(0xFFFFAB91).withValues(alpha: 0.5),
    );
    canvas.drawCircle(
      Offset(
        headCenter.dx + size.width * 0.1,
        headCenter.dy + size.height * 0.04,
      ),
      4,
      Paint()..color = const Color(0xFFFFAB91).withValues(alpha: 0.5),
    );

    // 표정이 있는 눈
    _drawExpressiveEyes(canvas, headCenter, size.width * 0.09, isSmall: false);

    // 표정에 따른 입
    _drawMouth(canvas, headCenter, 5);
  }

  /// 장수풍뎅이 Y자 뿔 그리기
  void _drawBeetleHorn(
    Canvas canvas,
    Offset headCenter,
    Size size,
    Color lightColor,
    Color darkColor,
  ) {
    // 메인 뿔 (위로 뻗은 Y자)
    final hornPath = Path();
    final startY = headCenter.dy - size.height * 0.14;

    // 뿔 베이스
    hornPath.moveTo(headCenter.dx - 6, startY);
    hornPath.lineTo(headCenter.dx - 4, startY - size.height * 0.12);
    // 왼쪽 갈래
    hornPath.lineTo(headCenter.dx - 10, startY - size.height * 0.28);
    hornPath.lineTo(headCenter.dx - 6, startY - size.height * 0.22);
    // 중앙
    hornPath.lineTo(headCenter.dx, startY - size.height * 0.32);
    // 오른쪽 갈래
    hornPath.lineTo(headCenter.dx + 6, startY - size.height * 0.22);
    hornPath.lineTo(headCenter.dx + 10, startY - size.height * 0.28);
    hornPath.lineTo(headCenter.dx + 4, startY - size.height * 0.12);
    hornPath.lineTo(headCenter.dx + 6, startY);
    hornPath.close();

    canvas.drawPath(
      hornPath,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [lightColor, darkColor],
            ).createShader(
              Rect.fromLTWH(
                headCenter.dx - 12,
                startY - size.height * 0.32,
                24,
                size.height * 0.32,
              ),
            ),
    );

    // 뿔 하이라이트
    canvas.drawLine(
      Offset(headCenter.dx - 2, startY - size.height * 0.15),
      Offset(headCenter.dx, startY - size.height * 0.28),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  /// 황금 풍뎅이 그리기 (반짝이는 귀여운 스타일)
  void _drawGoldenBeetle(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 황금빛 글로우 효과
    if (glowIntensity > 0) {
      for (int i = 3; i > 0; i--) {
        final glowPaint = Paint()
          ..color = Colors.amber.withValues(alpha: glowIntensity * 0.2 * i)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12.0 + i * 4);
        canvas.drawCircle(center, size.width * (0.38 + i * 0.025), glowPaint);
      }
    }

    // 그림자 (황금빛)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.34),
        width: size.width * 0.55,
        height: size.height * 0.1,
      ),
      Paint()..color = const Color(0xFFB8860B).withValues(alpha: 0.4),
    );

    // 황금 다리 (4개)
    final legPaint = Paint()..color = const Color(0xFFB8860B);

    // 뒷다리
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx - size.width * 0.18,
            center.dy + size.height * 0.24,
          ),
          width: size.width * 0.13,
          height: size.height * 0.2,
        ),
        const Radius.circular(8),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.02,
            center.dy + size.height * 0.24,
          ),
          width: size.width * 0.13,
          height: size.height * 0.2,
        ),
        const Radius.circular(8),
      ),
      legPaint,
    );

    // 둥근 황금 몸통
    final bodyCenter = Offset(center.dx - size.width * 0.08, center.dy);
    final bodyPaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFE082),
              Color(0xFFFFD700),
              Color(0xFFFFC107),
              Color(0xFFFFB300),
            ],
          ).createShader(
            Rect.fromCircle(center: bodyCenter, radius: size.width * 0.35),
          );

    canvas.drawOval(
      Rect.fromCenter(
        center: bodyCenter,
        width: size.width * 0.58,
        height: size.height * 0.55,
      ),
      bodyPaint,
    );

    // 금속 광택 (반짝임)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          bodyCenter.dx - size.width * 0.1,
          bodyCenter.dy - size.height * 0.1,
        ),
        width: size.width * 0.2,
        height: size.height * 0.15,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    // 등껍질 테두리
    canvas.drawOval(
      Rect.fromCenter(
        center: bodyCenter,
        width: size.width * 0.58,
        height: size.height * 0.55,
      ),
      Paint()
        ..color = const Color(0xFFB8860B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 등껍질 중앙선
    canvas.drawLine(
      Offset(bodyCenter.dx, bodyCenter.dy - size.height * 0.22),
      Offset(bodyCenter.dx, bodyCenter.dy + size.height * 0.22),
      Paint()
        ..color = const Color(0xFFB8860B)
        ..strokeWidth = 2,
    );

    // 앞다리
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.2,
            center.dy + size.height * 0.2,
          ),
          width: size.width * 0.11,
          height: size.height * 0.16,
        ),
        const Radius.circular(6),
      ),
      legPaint,
    );

    // 큰 황금 머리
    final headCenter = Offset(
      center.dx + size.width * 0.28,
      center.dy - size.height * 0.02,
    );
    final headPaint = Paint()
      ..shader =
          RadialGradient(
            center: const Alignment(-0.2, -0.4),
            colors: [
              const Color(0xFFFFE082),
              const Color(0xFFFFD700),
              const Color(0xFFB8860B),
            ],
          ).createShader(
            Rect.fromCircle(center: headCenter, radius: size.width * 0.22),
          );

    canvas.drawCircle(headCenter, size.width * 0.2, headPaint);

    // 머리 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          headCenter.dx - size.width * 0.05,
          headCenter.dy - size.height * 0.08,
        ),
        width: size.width * 0.1,
        height: size.height * 0.06,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    // 황금 Y자 뿔
    _drawBeetleHorn(
      canvas,
      headCenter,
      size,
      const Color(0xFFFFD700),
      const Color(0xFFB8860B),
    );

    // 볼터치 (살짝 빨간색)
    canvas.drawCircle(
      Offset(
        headCenter.dx - size.width * 0.1,
        headCenter.dy + size.height * 0.04,
      ),
      4,
      Paint()..color = const Color(0xFFFF8A80).withValues(alpha: 0.6),
    );
    canvas.drawCircle(
      Offset(
        headCenter.dx + size.width * 0.1,
        headCenter.dy + size.height * 0.04,
      ),
      4,
      Paint()..color = const Color(0xFFFF8A80).withValues(alpha: 0.6),
    );

    // 표정이 있는 눈
    _drawExpressiveEyes(canvas, headCenter, size.width * 0.09, isSmall: false);

    // 표정에 따른 입
    _drawMouth(canvas, headCenter, 5);
  }

  /// 전설의 풍뎅이 그리기 (신비로운 귀여운 스타일)
  void _drawLegendaryBeetle(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 화려한 무지개 오라 효과
    if (glowIntensity > 0) {
      final colors = [
        const Color(0xFFFF6B6B),
        const Color(0xFFFFE66D),
        const Color(0xFF4ECDC4),
        const Color(0xFF45B7D1),
        const Color(0xFFDDA0DD),
      ];
      for (int i = 0; i < colors.length; i++) {
        final glowPaint = Paint()
          ..color = colors[i].withValues(alpha: glowIntensity * 0.3)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 15.0 + i * 4);
        canvas.drawCircle(center, size.width * (0.42 - i * 0.02), glowPaint);
      }
    }

    // 신비로운 그림자
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.34),
        width: size.width * 0.55,
        height: size.height * 0.1,
      ),
      Paint()..color = const Color(0xFF7B1FA2).withValues(alpha: 0.4),
    );

    // 보라색 다리 (4개)
    final legPaint = Paint()..color = const Color(0xFF6A1B9A);

    // 뒷다리
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx - size.width * 0.18,
            center.dy + size.height * 0.24,
          ),
          width: size.width * 0.13,
          height: size.height * 0.2,
        ),
        const Radius.circular(8),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.02,
            center.dy + size.height * 0.24,
          ),
          width: size.width * 0.13,
          height: size.height * 0.2,
        ),
        const Radius.circular(8),
      ),
      legPaint,
    );

    // 무지개빛 몸통
    final bodyCenter = Offset(center.dx - size.width * 0.08, center.dy);
    final bodyPaint = Paint()
      ..shader =
          const SweepGradient(
            center: Alignment.center,
            startAngle: 0.0,
            colors: [
              Color(0xFFE040FB),
              Color(0xFF7C4DFF),
              Color(0xFF448AFF),
              Color(0xFF18FFFF),
              Color(0xFF69F0AE),
              Color(0xFFFFEB3B),
              Color(0xFFFF9100),
              Color(0xFFFF5252),
              Color(0xFFE040FB),
            ],
          ).createShader(
            Rect.fromCircle(center: bodyCenter, radius: size.width * 0.35),
          );

    canvas.drawOval(
      Rect.fromCenter(
        center: bodyCenter,
        width: size.width * 0.6,
        height: size.height * 0.56,
      ),
      bodyPaint,
    );

    // 반짝이 효과 (작은 별들)
    final sparkles = [
      Offset(
        bodyCenter.dx - size.width * 0.12,
        bodyCenter.dy - size.height * 0.1,
      ),
      Offset(
        bodyCenter.dx + size.width * 0.05,
        bodyCenter.dy - size.height * 0.15,
      ),
      Offset(
        bodyCenter.dx - size.width * 0.18,
        bodyCenter.dy + size.height * 0.08,
      ),
      Offset(
        bodyCenter.dx + size.width * 0.1,
        bodyCenter.dy + size.height * 0.1,
      ),
    ];
    for (var pos in sparkles) {
      canvas.drawCircle(pos, 2.5, Paint()..color = Colors.white);
    }

    // 등껍질 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          bodyCenter.dx - size.width * 0.1,
          bodyCenter.dy - size.height * 0.1,
        ),
        width: size.width * 0.22,
        height: size.height * 0.15,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );

    // 등껍질 테두리 (금색)
    canvas.drawOval(
      Rect.fromCenter(
        center: bodyCenter,
        width: size.width * 0.6,
        height: size.height * 0.56,
      ),
      Paint()
        ..color = const Color(0xFFFFD700)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // 앞다리
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + size.width * 0.2,
            center.dy + size.height * 0.2,
          ),
          width: size.width * 0.11,
          height: size.height * 0.16,
        ),
        const Radius.circular(6),
      ),
      legPaint,
    );

    // 큰 보라색 머리
    final headCenter = Offset(
      center.dx + size.width * 0.28,
      center.dy - size.height * 0.02,
    );
    final headPaint = Paint()
      ..shader =
          RadialGradient(
            center: const Alignment(-0.2, -0.4),
            colors: [
              const Color(0xFFAB47BC),
              const Color(0xFF8E24AA),
              const Color(0xFF6A1B9A),
            ],
          ).createShader(
            Rect.fromCircle(center: headCenter, radius: size.width * 0.24),
          );

    canvas.drawCircle(headCenter, size.width * 0.21, headPaint);

    // 머리 광택
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          headCenter.dx - size.width * 0.06,
          headCenter.dy - size.height * 0.08,
        ),
        width: size.width * 0.1,
        height: size.height * 0.06,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );

    // 귀여운 왕관
    _drawCuteCrown(canvas, headCenter, size);

    // 무지개 Y자 뿔
    _drawBeetleHorn(
      canvas,
      headCenter,
      size,
      const Color(0xFFFFD700),
      const Color(0xFFFF6F00),
    );

    // 볼터치 (반짝이)
    canvas.drawCircle(
      Offset(
        headCenter.dx - size.width * 0.11,
        headCenter.dy + size.height * 0.04,
      ),
      5,
      Paint()..color = const Color(0xFFFF80AB).withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      Offset(
        headCenter.dx + size.width * 0.11,
        headCenter.dy + size.height * 0.04,
      ),
      5,
      Paint()..color = const Color(0xFFFF80AB).withValues(alpha: 0.7),
    );

    // 표정이 있는 눈
    _drawExpressiveEyes(canvas, headCenter, size.width * 0.1, isSmall: false);

    // 표정에 따른 입
    _drawMouth(canvas, headCenter, 5);
  }

  /// 귀여운 작은 왕관
  void _drawCuteCrown(Canvas canvas, Offset headCenter, Size size) {
    final crownX = headCenter.dx;
    final crownY = headCenter.dy - size.height * 0.18;

    // 왕관 베이스 (간단한 3개 뾰족이)
    final crownPath = Path();
    crownPath.moveTo(crownX - 12, crownY + 5);
    crownPath.lineTo(crownX - 8, crownY - 5);
    crownPath.lineTo(crownX - 4, crownY + 2);
    crownPath.lineTo(crownX, crownY - 10);
    crownPath.lineTo(crownX + 4, crownY + 2);
    crownPath.lineTo(crownX + 8, crownY - 5);
    crownPath.lineTo(crownX + 12, crownY + 5);
    crownPath.close();

    // 왕관 그라데이션
    canvas.drawPath(
      crownPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
        ).createShader(Rect.fromLTWH(crownX - 12, crownY - 10, 24, 15)),
    );

    // 왕관 보석 (중앙 빨간 보석)
    canvas.drawCircle(
      Offset(crownX, crownY - 6),
      3,
      Paint()..color = const Color(0xFFE91E63),
    );
    canvas.drawCircle(
      Offset(crownX - 0.5, crownY - 7),
      1,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  // 귀여운 다리 그리기
  void _drawCuteLegs(
    Canvas canvas,
    Offset center,
    Size size,
    Color color,
    double thickness,
  ) {
    final legPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;

    // 아래쪽 다리 3개
    for (int i = 0; i < 3; i++) {
      final startX = center.dx - size.width * 0.18 + (i * size.width * 0.14);
      final legPath = Path();
      legPath.moveTo(startX, center.dy + size.height * 0.18);
      legPath.quadraticBezierTo(
        startX - size.width * 0.08,
        center.dy + size.height * 0.28,
        startX - size.width * 0.05,
        center.dy + size.height * 0.35,
      );
      canvas.drawPath(legPath, legPaint);
    }

    // 위쪽 다리 3개
    for (int i = 0; i < 3; i++) {
      final startX = center.dx - size.width * 0.18 + (i * size.width * 0.14);
      final legPath = Path();
      legPath.moveTo(startX, center.dy - size.height * 0.18);
      legPath.quadraticBezierTo(
        startX - size.width * 0.08,
        center.dy - size.height * 0.28,
        startX - size.width * 0.05,
        center.dy - size.height * 0.35,
      );
      canvas.drawPath(legPath, legPaint);
    }
  }

  // 귀여운 눈 그리기
  void _drawCuteEyes(
    Canvas canvas,
    Offset headCenter,
    double eyeSize, {
    bool isSmall = false,
  }) {
    final eyeOffsetX = isSmall ? 5.0 : 6.0;

    // 왼쪽 눈
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(headCenter.dx - eyeOffsetX, headCenter.dy - 2),
        width: eyeSize * 1.3,
        height: eyeSize * 1.5,
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(headCenter.dx - eyeOffsetX + 2, headCenter.dy - 1),
      eyeSize * 0.5,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      Offset(headCenter.dx - eyeOffsetX, headCenter.dy - 3),
      eyeSize * 0.2,
      Paint()..color = Colors.white,
    );

    // 오른쪽 눈
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(headCenter.dx + eyeOffsetX, headCenter.dy - 2),
        width: eyeSize * 1.3,
        height: eyeSize * 1.5,
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(headCenter.dx + eyeOffsetX + 2, headCenter.dy - 1),
      eyeSize * 0.5,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      Offset(headCenter.dx + eyeOffsetX, headCenter.dy - 3),
      eyeSize * 0.2,
      Paint()..color = Colors.white,
    );
  }

  // 멋진 뿔 그리기
  void _drawFancyHorn(
    Canvas canvas,
    Offset headCenter,
    Size size,
    Color lightColor,
    Color darkColor,
  ) {
    final hornPath = Path();
    final startY = headCenter.dy - size.height * 0.12;

    // 뿔 형태
    hornPath.moveTo(headCenter.dx - 3, startY);
    hornPath.quadraticBezierTo(
      headCenter.dx - 5,
      startY - size.height * 0.15,
      headCenter.dx,
      startY - size.height * 0.35,
    );
    hornPath.quadraticBezierTo(
      headCenter.dx + 15,
      startY - size.height * 0.25,
      headCenter.dx + 12,
      startY - size.height * 0.15,
    );
    hornPath.quadraticBezierTo(
      headCenter.dx + 8,
      startY - size.height * 0.05,
      headCenter.dx + 3,
      startY,
    );
    hornPath.close();

    // 뿔 그라데이션
    final hornPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [lightColor, darkColor],
          ).createShader(
            Rect.fromLTWH(
              headCenter.dx - 5,
              startY - size.height * 0.35,
              20,
              size.height * 0.35,
            ),
          );

    canvas.drawPath(hornPath, hornPaint);

    // 뿔 광택
    canvas.drawLine(
      Offset(headCenter.dx - 1, startY - size.height * 0.08),
      Offset(headCenter.dx + 2, startY - size.height * 0.28),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  // 전설의 쌍뿔
  void _drawLegendaryHorns(Canvas canvas, Offset headCenter, Size size) {
    final colors = [const Color(0xFFE040FB), const Color(0xFF7C4DFF)];

    // 왼쪽 뿔
    _drawSingleLegendaryHorn(canvas, headCenter, size, -1, colors);
    // 오른쪽 뿔
    _drawSingleLegendaryHorn(canvas, headCenter, size, 1, colors);
  }

  void _drawSingleLegendaryHorn(
    Canvas canvas,
    Offset headCenter,
    Size size,
    int direction,
    List<Color> colors,
  ) {
    final hornPath = Path();
    final startX = headCenter.dx + direction * 5;
    final startY = headCenter.dy - size.height * 0.12;

    hornPath.moveTo(startX, startY);
    hornPath.quadraticBezierTo(
      startX + direction * 12,
      startY - size.height * 0.25,
      startX + direction * 8,
      startY - size.height * 0.4,
    );
    hornPath.lineTo(startX + direction * 3, startY - size.height * 0.35);
    hornPath.quadraticBezierTo(
      startX + direction * 5,
      startY - size.height * 0.15,
      startX,
      startY,
    );
    hornPath.close();

    final hornPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(
            Rect.fromLTWH(
              startX - 10,
              startY - size.height * 0.4,
              25,
              size.height * 0.4,
            ),
          );

    canvas.drawPath(hornPath, hornPaint);

    // 광택
    canvas.drawCircle(
      Offset(startX + direction * 5, startY - size.height * 0.25),
      2,
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
  }

  // 다이아몬드 눈
  void _drawDiamondEye(Canvas canvas, Offset center, double size) {
    // 외부 광채
    canvas.drawCircle(
      center,
      size + 2,
      Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // 다이아몬드 형태
    final diamondPath = Path();
    diamondPath.moveTo(center.dx, center.dy - size);
    diamondPath.lineTo(center.dx + size, center.dy);
    diamondPath.lineTo(center.dx, center.dy + size);
    diamondPath.lineTo(center.dx - size, center.dy);
    diamondPath.close();

    // 그라데이션
    canvas.drawPath(
      diamondPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.cyanAccent, Colors.blueAccent],
        ).createShader(Rect.fromCircle(center: center, radius: size)),
    );

    // 하이라이트
    canvas.drawCircle(
      Offset(center.dx - size * 0.3, center.dy - size * 0.3),
      size * 0.25,
      Paint()..color = Colors.white,
    );
  }

  // 화려한 왕관
  void _drawFancyCrown(Canvas canvas, Offset headCenter, Size size) {
    final crownX = headCenter.dx;
    final crownY = headCenter.dy - size.height * 0.22;

    // 왕관 베이스
    final basePath = Path();
    basePath.moveTo(crownX - 14, crownY + 8);
    basePath.lineTo(crownX - 12, crownY - 2);
    basePath.lineTo(crownX - 7, crownY + 3);
    basePath.lineTo(crownX - 4, crownY - 8);
    basePath.lineTo(crownX, crownY - 14);
    basePath.lineTo(crownX + 4, crownY - 8);
    basePath.lineTo(crownX + 7, crownY + 3);
    basePath.lineTo(crownX + 12, crownY - 2);
    basePath.lineTo(crownX + 14, crownY + 8);
    basePath.close();

    // 왕관 그라데이션
    canvas.drawPath(
      basePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
        ).createShader(Rect.fromLTWH(crownX - 14, crownY - 14, 28, 22)),
    );

    // 왕관 테두리
    canvas.drawPath(
      basePath,
      Paint()
        ..color = const Color(0xFFB8860B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // 보석들
    // 중앙 루비
    canvas.drawCircle(
      Offset(crownX, crownY - 10),
      4,
      Paint()..color = const Color(0xFFE91E63),
    );
    canvas.drawCircle(
      Offset(crownX - 1, crownY - 11),
      1.5,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );

    // 사파이어
    canvas.drawCircle(
      Offset(crownX - 8, crownY - 1),
      2.5,
      Paint()..color = const Color(0xFF2196F3),
    );
    canvas.drawCircle(
      Offset(crownX + 8, crownY - 1),
      2.5,
      Paint()..color = const Color(0xFF2196F3),
    );

    // 에메랄드
    canvas.drawCircle(
      Offset(crownX - 4, crownY - 5),
      2,
      Paint()..color = const Color(0xFF4CAF50),
    );
    canvas.drawCircle(
      Offset(crownX + 4, crownY - 5),
      2,
      Paint()..color = const Color(0xFF4CAF50),
    );
  }

  @override
  bool shouldRepaint(covariant BeetlePainter oldDelegate) {
    return oldDelegate.evolution != evolution ||
        oldDelegate.expression != expression ||
        oldDelegate.glowIntensity != glowIntensity;
  }

  /// 표정에 따른 입 그리기
  void _drawMouth(Canvas canvas, Offset headCenter, double mouthWidth) {
    final mouthPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final mouthPath = Path();

    switch (expression) {
      case BeetleExpression.happy:
        // 정답! 기본 미소 유지
        mouthPath.moveTo(headCenter.dx - mouthWidth * 0.6, headCenter.dy + 6);
        mouthPath.quadraticBezierTo(
          headCenter.dx,
          headCenter.dy + 9,
          headCenter.dx + mouthWidth * 0.6,
          headCenter.dy + 6,
        );
        canvas.drawPath(mouthPath, mouthPaint);
        break;

      case BeetleExpression.sad:
        // 우는 입 (ㅠㅠ)
        mouthPath.moveTo(headCenter.dx - mouthWidth * 0.7, headCenter.dy + 9);
        mouthPath.quadraticBezierTo(
          headCenter.dx,
          headCenter.dy + 5,
          headCenter.dx + mouthWidth * 0.7,
          headCenter.dy + 9,
        );
        canvas.drawPath(mouthPath, mouthPaint);

        // 눈물
        final tearPaint = Paint()
          ..color = const Color(0xFF64B5F6).withValues(alpha: 0.8);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(headCenter.dx - mouthWidth - 2, headCenter.dy + 8),
            width: 3,
            height: 6,
          ),
          tearPaint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(headCenter.dx + mouthWidth + 2, headCenter.dy + 8),
            width: 3,
            height: 6,
          ),
          tearPaint,
        );
        break;

      case BeetleExpression.neutral:
      default:
        // 기본 미소
        mouthPath.moveTo(headCenter.dx - mouthWidth * 0.6, headCenter.dy + 6);
        mouthPath.quadraticBezierTo(
          headCenter.dx,
          headCenter.dy + 9,
          headCenter.dx + mouthWidth * 0.6,
          headCenter.dy + 6,
        );
        canvas.drawPath(mouthPath, mouthPaint);
        break;
    }
  }

  /// 표정에 따른 눈 그리기
  void _drawExpressiveEyes(
    Canvas canvas,
    Offset headCenter,
    double eyeSize, {
    bool isSmall = false,
  }) {
    final eyeOffsetX = isSmall ? 5.0 : 6.0;

    if (expression == BeetleExpression.happy) {
      // 어린 풍뎅이는 별 눈 ★‿★
      if (evolution == BeetleEvolution.young) {
        _drawStarEye(
          canvas,
          Offset(headCenter.dx - eyeOffsetX, headCenter.dy - 1),
          eyeSize * 1.6,
        );
        _drawStarEye(
          canvas,
          Offset(headCenter.dx + eyeOffsetX, headCenter.dy - 1),
          eyeSize * 1.6,
        );
        return;
      }
      // 나머지는 하트 눈 ♥‿♥ (2배 크기)
      _drawHeartEye(
        canvas,
        Offset(headCenter.dx - eyeOffsetX, headCenter.dy - 1),
        eyeSize * 1.8,
      );
      _drawHeartEye(
        canvas,
        Offset(headCenter.dx + eyeOffsetX, headCenter.dy - 1),
        eyeSize * 1.8,
      );
      return;
    }

    // 기본 눈 (neutral, sad)
    final eyeWhitePaint = Paint()..color = Colors.white;

    // 왼쪽 눈
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(headCenter.dx - eyeOffsetX, headCenter.dy - 2),
        width: eyeSize * 1.3,
        height: eyeSize * 1.5,
      ),
      eyeWhitePaint,
    );

    // 오른쪽 눈
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(headCenter.dx + eyeOffsetX, headCenter.dy - 2),
        width: eyeSize * 1.3,
        height: eyeSize * 1.5,
      ),
      eyeWhitePaint,
    );

    // 눈동자 위치 (표정에 따라)
    double pupilOffsetY = 0;
    double pupilOffsetX = 2;

    if (expression == BeetleExpression.sad) {
      // 슬픈 눈 (눈동자가 아래로)
      pupilOffsetY = 2;
    }

    // 왼쪽 눈동자
    canvas.drawCircle(
      Offset(
        headCenter.dx - eyeOffsetX + pupilOffsetX,
        headCenter.dy - 1 + pupilOffsetY,
      ),
      eyeSize * 0.5,
      Paint()..color = Colors.black,
    );
    // 왼쪽 눈 하이라이트
    canvas.drawCircle(
      Offset(
        headCenter.dx - eyeOffsetX + pupilOffsetX - 1,
        headCenter.dy - 3 + pupilOffsetY,
      ),
      eyeSize * 0.2,
      Paint()..color = Colors.white,
    );

    // 오른쪽 눈동자
    canvas.drawCircle(
      Offset(
        headCenter.dx + eyeOffsetX + pupilOffsetX,
        headCenter.dy - 1 + pupilOffsetY,
      ),
      eyeSize * 0.5,
      Paint()..color = Colors.black,
    );
    // 오른쪽 눈 하이라이트
    canvas.drawCircle(
      Offset(
        headCenter.dx + eyeOffsetX + pupilOffsetX - 1,
        headCenter.dy - 3 + pupilOffsetY,
      ),
      eyeSize * 0.2,
      Paint()..color = Colors.white,
    );

    // 슬플 때 눈썹 추가
    if (expression == BeetleExpression.sad) {
      final browPaint = Paint()
        ..color = const Color(0xFF5D4037)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      // 왼쪽 눈썹 (／)
      canvas.drawLine(
        Offset(headCenter.dx - eyeOffsetX - 4, headCenter.dy - 6),
        Offset(headCenter.dx - eyeOffsetX + 2, headCenter.dy - 8),
        browPaint,
      );
      // 오른쪽 눈썹 (＼)
      canvas.drawLine(
        Offset(headCenter.dx + eyeOffsetX - 2, headCenter.dy - 8),
        Offset(headCenter.dx + eyeOffsetX + 4, headCenter.dy - 6),
        browPaint,
      );
    }
  }

  /// 하트 모양 눈 그리기
  void _drawHeartEye(Canvas canvas, Offset center, double size) {
    final heartPaint = Paint()
      ..color =
          const Color(0xFFE91E63) // 핑크색 하트
      ..style = PaintingStyle.fill;

    final path = Path();

    // 하트 모양 그리기
    path.moveTo(center.dx, center.dy + size * 0.3);
    // 왼쪽 곡선
    path.cubicTo(
      center.dx - size * 0.5,
      center.dy - size * 0.2,
      center.dx - size * 0.5,
      center.dy - size * 0.6,
      center.dx,
      center.dy - size * 0.3,
    );
    // 오른쪽 곡선
    path.cubicTo(
      center.dx + size * 0.5,
      center.dy - size * 0.6,
      center.dx + size * 0.5,
      center.dy - size * 0.2,
      center.dx,
      center.dy + size * 0.3,
    );

    canvas.drawPath(path, heartPaint);

    // 하이라이트
    canvas.drawCircle(
      Offset(center.dx - size * 0.15, center.dy - size * 0.25),
      size * 0.12,
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
  }

  /// 별 모양 눈 그리기 (어린 풍뎅이용)
  void _drawStarEye(Canvas canvas, Offset center, double size) {
    final starPaint = Paint()
      ..color =
          const Color(0xFFFFD700) // 금색 별
      ..style = PaintingStyle.fill;

    final path = Path();
    const int points = 5;
    final double outerRadius = size * 0.5;
    final double innerRadius = size * 0.2;

    // 별 모양 그리기
    for (int i = 0; i < points * 2; i++) {
      final double radius = i.isEven ? outerRadius : innerRadius;
      final double angle = (i * math.pi / points) - (math.pi / 2); // 위쪽부터 시작
      final double x = center.dx + radius * math.cos(angle);
      final double y = center.dy + radius * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, starPaint);

    // 테두리
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFF8F00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 하이라이트
    canvas.drawCircle(
      Offset(center.dx - size * 0.1, center.dy - size * 0.15),
      size * 0.1,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }
}
