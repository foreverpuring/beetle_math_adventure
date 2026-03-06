import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 직소 퍼즐 격자선을 그리는 CustomPainter
/// 각 셀 경계에 탭(돌출)/블랭크(함몰) 형태의 커브를 그려
/// 직소 퍼즐 느낌을 만든다.
class JigsawGridPainter extends CustomPainter {
  final int rows;
  final int cols;
  final Color lineColor;
  final double strokeWidth;

  JigsawGridPainter({
    required this.rows,
    required this.cols,
    this.lineColor = Colors.white,
    this.strokeWidth = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final tabSize = math.min(cellW, cellH) * 0.15;

    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 수평 직소 경계선 (행 사이)
    for (int r = 1; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final y = r * cellH;
        final x1 = c * cellW;
        final x2 = (c + 1) * cellW;
        final type = (r + c) % 2 == 0 ? 1 : -1;

        final path = Path();
        path.moveTo(x1, y);
        _drawTabEdge(path, x1, y, x2, y, type, tabSize);
        canvas.drawPath(path, paint);
      }
    }

    // 수직 직소 경계선 (열 사이)
    for (int r = 0; r < rows; r++) {
      for (int c = 1; c < cols; c++) {
        final x = c * cellW;
        final y1 = r * cellH;
        final y2 = (r + 1) * cellH;
        final type = (r + c) % 2 == 0 ? 1 : -1;

        final path = Path();
        path.moveTo(x, y1);
        _drawTabEdge(path, x, y1, x, y2, type, tabSize);
        canvas.drawPath(path, paint);
      }
    }

    // 외곽 테두리
    final borderPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.8;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), borderPaint);
  }

  /// (x1,y1)에서 (x2,y2)로 가는 직소 탭/블랭크 엣지를 그린다.
  /// type > 0: 진행 방향 오른쪽(시계방향 바깥)으로 돌출
  /// type < 0: 진행 방향 왼쪽(시계방향 안쪽)으로 함몰
  void _drawTabEdge(
    Path path,
    double x1,
    double y1,
    double x2,
    double y2,
    int type,
    double tabSize,
  ) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final len = math.sqrt(dx * dx + dy * dy);

    if (len == 0) {
      path.lineTo(x2, y2);
      return;
    }

    // 진행 방향의 오른쪽 수직 벡터 (시계방향 외부)
    final px = dy / len;
    final py = -dx / len;
    final d = type.toDouble() * tabSize;

    // 35% 지점까지 직선
    path.lineTo(x1 + dx * 0.34, y1 + dy * 0.34);

    // 넥(목) 부분 - 살짝 안으로 들어감
    path.cubicTo(
      x1 + dx * 0.34 - px * d * 0.08,
      y1 + dy * 0.34 - py * d * 0.08,
      x1 + dx * 0.36 - px * d * 0.08,
      y1 + dy * 0.36 - py * d * 0.08,
      x1 + dx * 0.36 + px * d * 0.3,
      y1 + dy * 0.36 + py * d * 0.3,
    );

    // 탭 윗부분 - 둥글게 올라감
    path.cubicTo(
      x1 + dx * 0.36 + px * d * 0.9,
      y1 + dy * 0.36 + py * d * 0.9,
      x1 + dx * 0.44 + px * d * 1.15,
      y1 + dy * 0.44 + py * d * 1.15,
      x1 + dx * 0.50 + px * d * 1.15,
      y1 + dy * 0.50 + py * d * 1.15,
    );

    // 탭 내려오기
    path.cubicTo(
      x1 + dx * 0.56 + px * d * 1.15,
      y1 + dy * 0.56 + py * d * 1.15,
      x1 + dx * 0.64 + px * d * 0.9,
      y1 + dy * 0.64 + py * d * 0.9,
      x1 + dx * 0.64 + px * d * 0.3,
      y1 + dy * 0.64 + py * d * 0.3,
    );

    // 넥 복귀
    path.cubicTo(
      x1 + dx * 0.64 - px * d * 0.08,
      y1 + dy * 0.64 - py * d * 0.08,
      x1 + dx * 0.66 - px * d * 0.08,
      y1 + dy * 0.66 - py * d * 0.08,
      x1 + dx * 0.66,
      y1 + dy * 0.66,
    );

    // 65% → 끝까지 직선
    path.lineTo(x2, y2);
  }

  @override
  bool shouldRepaint(covariant JigsawGridPainter oldDelegate) {
    return oldDelegate.rows != rows ||
        oldDelegate.cols != cols ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// 개별 직소 퍼즐 조각의 클리핑 경로를 생성하는 CustomClipper.
///
/// [row], [col]: 이 조각의 그리드 내 위치 (0-indexed)
/// [rows], [cols]: 전체 그리드 크기
///
/// 각 변의 탭/블랭크 방향은 [JigsawGridPainter]의 규칙과 동일:
///   type = ((인접행or열) + (인접열or행)) % 2 == 0 ? 1 : -1
/// 외곽 변은 직선(탭/블랭크 없음).
class JigsawPieceClipper extends CustomClipper<Path> {
  final int row;
  final int col;
  final int rows;
  final int cols;

  JigsawPieceClipper({
    required this.row,
    required this.col,
    required this.rows,
    required this.cols,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    // JigsawGridPainter와 동일하게 min(cellW, cellH) * 0.15 사용
    final tabSize = math.min(w, h) * 0.15;

    // ── 상단 변 (top edge): y=0, x: 0→w ──
    path.moveTo(0, 0);
    if (row == 0) {
      // 외곽: 직선
      path.lineTo(w, 0);
    } else {
      // 내부 경계: 수평선 row경계에서의 탭 방향
      // JigsawGridPainter: r=row, c=col → type = (row+col)%2==0 ? 1 : -1
      // 수평선의 "오른쪽 수직"은 아래쪽(+y), 상단 변은 이 조각 입장에서 위 경계
      // 상단 변의 탭이 아래로 돌출(type=1) → 이 조각은 해당 탭을 포함해야 함
      final type = (row + col) % 2 == 0 ? 1 : -1;
      _addHorizontalTabEdge(path, 0, 0, w, 0, type, tabSize);
    }

    // ── 우측 변 (right edge): x=w, y: 0→h ──
    if (col == cols - 1) {
      path.lineTo(w, h);
    } else {
      // 수직선 col+1 경계: r=row, c=col+1 → type = (row + col+1)%2==0 ? 1:-1
      // 수직선의 "오른쪽 수직"은 왼쪽(-x 방향), 우측 변은 이 조각의 오른쪽
      final type = (row + col + 1) % 2 == 0 ? 1 : -1;
      _addVerticalTabEdge(path, w, 0, w, h, type, tabSize);
    }

    // ── 하단 변 (bottom edge): y=h, x: w→0 (역방향) ──
    if (row == rows - 1) {
      path.lineTo(0, h);
    } else {
      // 수평선 row+1 경계: r=row+1, c=col → type = (row+1+col)%2==0 ? 1:-1
      final type = (row + 1 + col) % 2 == 0 ? 1 : -1;
      _addHorizontalTabEdge(path, w, h, 0, h, type, tabSize);
    }

    // ── 좌측 변 (left edge): x=0, y: h→0 (역방향) ──
    if (col == 0) {
      path.lineTo(0, 0);
    } else {
      // 수직선 col 경계: r=row, c=col → type = (row+col)%2==0 ? 1:-1
      final type = (row + col) % 2 == 0 ? 1 : -1;
      _addVerticalTabEdge(path, 0, h, 0, 0, type, tabSize);
    }

    path.close();
    return path;
  }

  /// 수평 탭 엣지: (x1,y1) → (x2,y2), 수직 돌출/함몰 크기 = tabSize
  /// type>0: 아래쪽(+y)으로 돌출, type<0: 위쪽(-y)으로 돌출
  /// 진행 방향에 대한 "오른쪽 수직" 벡터 기준.
  void _addHorizontalTabEdge(
    Path path,
    double x1,
    double y1,
    double x2,
    double y2,
    int type,
    double tabSize,
  ) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) {
      path.lineTo(x2, y2);
      return;
    }
    // 수직 벡터 (진행 방향의 오른쪽)
    final px = dy / len;
    final py = -dx / len;
    final d = type.toDouble() * tabSize;

    // 35% 지점까지 직선
    path.lineTo(x1 + dx * 0.34, y1 + dy * 0.34);
    // 넥(목) 살짝 안으로
    path.cubicTo(
      x1 + dx * 0.34 - px * d * 0.08,
      y1 + dy * 0.34 - py * d * 0.08,
      x1 + dx * 0.36 - px * d * 0.08,
      y1 + dy * 0.36 - py * d * 0.08,
      x1 + dx * 0.36 + px * d * 0.3,
      y1 + dy * 0.36 + py * d * 0.3,
    );
    // 탭 윗부분 둥글게
    path.cubicTo(
      x1 + dx * 0.36 + px * d * 0.9,
      y1 + dy * 0.36 + py * d * 0.9,
      x1 + dx * 0.44 + px * d * 1.15,
      y1 + dy * 0.44 + py * d * 1.15,
      x1 + dx * 0.50 + px * d * 1.15,
      y1 + dy * 0.50 + py * d * 1.15,
    );
    // 탭 내려오기
    path.cubicTo(
      x1 + dx * 0.56 + px * d * 1.15,
      y1 + dy * 0.56 + py * d * 1.15,
      x1 + dx * 0.64 + px * d * 0.9,
      y1 + dy * 0.64 + py * d * 0.9,
      x1 + dx * 0.64 + px * d * 0.3,
      y1 + dy * 0.64 + py * d * 0.3,
    );
    // 넥 복귀
    path.cubicTo(
      x1 + dx * 0.64 - px * d * 0.08,
      y1 + dy * 0.64 - py * d * 0.08,
      x1 + dx * 0.66 - px * d * 0.08,
      y1 + dy * 0.66 - py * d * 0.08,
      x1 + dx * 0.66,
      y1 + dy * 0.66,
    );
    // 나머지 직선
    path.lineTo(x2, y2);
  }

  /// 수직 탭 엣지: (x1,y1) → (x2,y2), 수평 돌출/함몰 크기 = tabSize
  void _addVerticalTabEdge(
    Path path,
    double x1,
    double y1,
    double x2,
    double y2,
    int type,
    double tabSize,
  ) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) {
      path.lineTo(x2, y2);
      return;
    }
    final px = dy / len;
    final py = -dx / len;
    final d = type.toDouble() * tabSize;

    path.lineTo(x1 + dx * 0.34, y1 + dy * 0.34);
    path.cubicTo(
      x1 + dx * 0.34 - px * d * 0.08,
      y1 + dy * 0.34 - py * d * 0.08,
      x1 + dx * 0.36 - px * d * 0.08,
      y1 + dy * 0.36 - py * d * 0.08,
      x1 + dx * 0.36 + px * d * 0.3,
      y1 + dy * 0.36 + py * d * 0.3,
    );
    path.cubicTo(
      x1 + dx * 0.36 + px * d * 0.9,
      y1 + dy * 0.36 + py * d * 0.9,
      x1 + dx * 0.44 + px * d * 1.15,
      y1 + dy * 0.44 + py * d * 1.15,
      x1 + dx * 0.50 + px * d * 1.15,
      y1 + dy * 0.50 + py * d * 1.15,
    );
    path.cubicTo(
      x1 + dx * 0.56 + px * d * 1.15,
      y1 + dy * 0.56 + py * d * 1.15,
      x1 + dx * 0.64 + px * d * 0.9,
      y1 + dy * 0.64 + py * d * 0.9,
      x1 + dx * 0.64 + px * d * 0.3,
      y1 + dy * 0.64 + py * d * 0.3,
    );
    path.cubicTo(
      x1 + dx * 0.64 - px * d * 0.08,
      y1 + dy * 0.64 - py * d * 0.08,
      x1 + dx * 0.66 - px * d * 0.08,
      y1 + dy * 0.66 - py * d * 0.08,
      x1 + dx * 0.66,
      y1 + dy * 0.66,
    );
    path.lineTo(x2, y2);
  }

  @override
  bool shouldReclip(covariant JigsawPieceClipper oldClipper) {
    return oldClipper.row != row ||
        oldClipper.col != col ||
        oldClipper.rows != rows ||
        oldClipper.cols != cols;
  }
}
