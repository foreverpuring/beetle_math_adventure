import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import 'dart:math' as math;
import '../models/game_state.dart';
import '../helpers/localization_helper.dart';
import '../services/sound_service.dart';
import '../widgets/jigsaw_painter.dart';

class EndingOverlay extends StatefulWidget {
  final PuzzlePiece? piece;
  final VoidCallback onClose;
  final bool isNewPiece;

  const EndingOverlay({
    super.key,
    required this.piece,
    required this.onClose,
    required this.isNewPiece,
  });

  @override
  State<EndingOverlay> createState() => _EndingOverlayState();
}

class _EndingOverlayState extends State<EndingOverlay>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _sparkleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();

    // 엔딩 BGM 재생
    _soundService.playEndingBgm();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _sparkleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _scaleController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _sparkleController.dispose();
    // 엔딩 BGM 정지
    _soundService.stopEndingBgm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Container(
          color: Colors.black.withValues(alpha: 0.85 * _fadeAnimation.value),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: _buildContent(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    final gameState = context.read<GameState>();
    final playerName = gameState.playerName;
    final l10n = AppLocalizations.of(context)!;
    final piece = widget.piece;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // THANK YOU 텍스트
        const Text(
          'THANK YOU',
          style: TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
            shadows: [
              Shadow(color: Colors.amber, blurRadius: 20),
              Shadow(color: Colors.orange, blurRadius: 40),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 감사 메시지
        Text(
          playerName.isNotEmpty
              ? l10n.thankYouPlayer(playerName)
              : l10n.thankYou,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),

        if (piece != null) ...[
          Text(
            widget.isNewPiece
                ? l10n.newPuzzlePieceAcquired
                : l10n.allPuzzlesComplete,
            style: TextStyle(
              color: widget.isNewPiece ? Colors.greenAccent : Colors.amber,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          // 퍼즐 진행 상황
          Text(
            l10n.puzzlePieceProgress(
              gameState.collectedPiecesForPhoto(piece.photoId),
              PuzzlePiece.totalPerPhoto,
            ),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ] else
          Text(
            l10n.allPuzzlesComplete,
            style: const TextStyle(color: Colors.amber, fontSize: 16),
          ),
        const SizedBox(height: 24),

        // 퍼즐 조각 카드
        _buildPuzzlePieceCard(),

        const SizedBox(height: 32),

        // 홈으로 돌아가기 버튼
        ElevatedButton.icon(
          onPressed: widget.onClose,
          icon: const Icon(Icons.home),
          label: Text(l10n.goBackHome),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPuzzlePieceCard() {
    final piece = widget.piece;
    if (piece == null) {
      return const SizedBox.shrink();
    }

    final photo = allTravelPhotos.firstWhere((p) => p.id == piece.photoId);
    final l10n = AppLocalizations.of(context)!;
    final gameState = context.read<GameState>();
    final collectedCount = gameState.collectedPiecesForPhoto(piece.photoId);
    final isPhotoComplete = collectedCount >= PuzzlePiece.totalPerPhoto;

    return Container(
      width: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // 퍼즐 조각 미리보기 (해당 조각만 직소 모양으로 보여줌)
          // 전체 그리드를 배치한 뒤, 해당 셀 위치+크기로 클리핑하여 격자선과 정확히 일치시킴
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final boxWidth = constraints.maxWidth;
                  final boxHeight = constraints.maxHeight;
                  // 전체 그리드 크기 계산
                  final fullWidth = boxWidth * PuzzlePiece.columns;
                  final fullHeight = boxHeight * PuzzlePiece.rows;
                  // 셀 좌상단 오프셋
                  final cellLeft = piece.col * boxWidth;
                  final cellTop = piece.row * boxHeight;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // 전체 이미지를 배치하되, 해당 셀 영역만 보이도록 스크롤
                      // ClipPath는 전체 그리드 좌표계에서 동작
                      ClipRect(
                        child: OverflowBox(
                          maxWidth: fullWidth,
                          maxHeight: fullHeight,
                          alignment: Alignment(
                            PuzzlePiece.columns > 1
                                ? -1.0 +
                                      (2.0 *
                                          piece.col /
                                          (PuzzlePiece.columns - 1))
                                : 0.0,
                            PuzzlePiece.rows > 1
                                ? -1.0 +
                                      (2.0 * piece.row / (PuzzlePiece.rows - 1))
                                : 0.0,
                          ),
                          child: Stack(
                            children: [
                              // 전체 이미지 (어둡게)
                              ColorFiltered(
                                colorFilter: const ColorFilter.matrix(<double>[
                                  0.15,
                                  0.15,
                                  0.15,
                                  0,
                                  5,
                                  0.15,
                                  0.15,
                                  0.15,
                                  0,
                                  5,
                                  0.18,
                                  0.18,
                                  0.18,
                                  0,
                                  8,
                                  0,
                                  0,
                                  0,
                                  0.4,
                                  0,
                                ]),
                                child: Image.asset(
                                  'assets/images/${piece.photoId}.jpg',
                                  width: fullWidth,
                                  height: fullHeight,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              // 해당 조각만 직소 모양으로 밝게 클리핑
                              Positioned(
                                left: cellLeft,
                                top: cellTop,
                                width: boxWidth,
                                height: boxHeight,
                                child: ClipPath(
                                  clipper: JigsawPieceClipper(
                                    row: piece.row,
                                    col: piece.col,
                                    rows: PuzzlePiece.rows,
                                    cols: PuzzlePiece.columns,
                                  ),
                                  child: OverflowBox(
                                    maxWidth: fullWidth,
                                    maxHeight: fullHeight,
                                    alignment: Alignment(
                                      PuzzlePiece.columns > 1
                                          ? -1.0 +
                                                (2.0 *
                                                    piece.col /
                                                    (PuzzlePiece.columns - 1))
                                          : 0.0,
                                      PuzzlePiece.rows > 1
                                          ? -1.0 +
                                                (2.0 *
                                                    piece.row /
                                                    (PuzzlePiece.rows - 1))
                                          : 0.0,
                                    ),
                                    child: Image.asset(
                                      'assets/images/${piece.photoId}.jpg',
                                      width: fullWidth,
                                      height: fullHeight,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              // 직소 격자선 오버레이
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: JigsawGridPainter(
                                    rows: PuzzlePiece.rows,
                                    cols: PuzzlePiece.columns,
                                    lineColor: Colors.white,
                                    strokeWidth: 1.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 장수풍뎅이
                      Positioned(
                        bottom: 20,
                        right: 30,
                        child: _buildTravelingBeetle(),
                      ),

                      // 반짝이 효과
                      if (widget.isNewPiece) ..._buildSparkles(),
                    ],
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 4x6 미니 퍼즐 그리드 (현재 수집 상태 표시)
          SizedBox(
            height: 90,
            width: double.infinity,
            child: _buildMiniPuzzleGrid(piece, gameState),
          ),

          const SizedBox(height: 12),

          // 위치 정보
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.red, size: 20),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  getPhotoLocation(photo.id, l10n),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          if (isPhotoComplete)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.puzzleComplete,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniPuzzleGrid(PuzzlePiece currentPiece, GameState gameState) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellW = constraints.maxWidth / PuzzlePiece.columns;
        final cellH = constraints.maxHeight / PuzzlePiece.rows;

        return Stack(
          children: [
            // 퍼즐 조각들
            ...List.generate(PuzzlePiece.totalPerPhoto, (index) {
              final row = index ~/ PuzzlePiece.columns;
              final col = index % PuzzlePiece.columns;
              final isCollected = gameState.isPieceCollected(
                currentPiece.photoId,
                index,
              );
              final isCurrentPiece = index == currentPiece.pieceIndex;

              return Positioned(
                left: col * cellW,
                top: row * cellH,
                width: cellW,
                height: cellH,
                child: Container(
                  decoration: BoxDecoration(
                    color: isCollected
                        ? (isCurrentPiece
                              ? Colors.amber
                              : Colors.green.shade400)
                        : Colors.grey.shade300,
                  ),
                  child: isCurrentPiece
                      ? const Icon(Icons.star, color: Colors.white, size: 10)
                      : isCollected
                      ? const Icon(Icons.check, color: Colors.white, size: 8)
                      : null,
                ),
              );
            }),

            // 직소 격자선 오버레이
            Positioned.fill(
              child: CustomPaint(
                painter: JigsawGridPainter(
                  rows: PuzzlePiece.rows,
                  cols: PuzzlePiece.columns,
                  lineColor: Colors.white,
                  strokeWidth: 0.8,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  LinearGradient _getLocationGradient() {
    switch (widget.piece?.photoId ?? '') {
      case 'paris':
        return const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'tokyo':
        return const LinearGradient(
          colors: [Color(0xFFf5af19), Color(0xFFf12711)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'newyork':
        return const LinearGradient(
          colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'sydney':
        return const LinearGradient(
          colors: [Color(0xFF43e97b), Color(0xFF38f9d7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'rome':
        return const LinearGradient(
          colors: [Color(0xFFfa709a), Color(0xFFfee140)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'cairo':
        return const LinearGradient(
          colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'rio':
        return const LinearGradient(
          colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'london':
        return const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        );
    }
  }

  List<Widget> _buildBackgroundDecorations() {
    return [
      // 구름들
      Positioned(top: 20, left: 20, child: _buildCloud(40)),
      Positioned(top: 40, right: 40, child: _buildCloud(30)),
    ];
  }

  Widget _buildCloud(double size) {
    return Container(
      width: size,
      height: size * 0.6,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(size),
      ),
    );
  }

  Widget _buildTravelingBeetle() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xFF5D4037),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.amber, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 몸통
          Center(
            child: Container(
              width: 40,
              height: 45,
              decoration: BoxDecoration(
                gradient: const RadialGradient(
                  center: Alignment(-0.3, -0.3),
                  colors: [Color(0xFF8D6E63), Color(0xFF5D4037)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          // 눈
          Positioned(
            top: 15,
            left: 12,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 15,
            right: 12,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          // 미소
          Positioned(
            bottom: 12,
            left: 18,
            child: Container(
              width: 24,
              height: 12,
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2),
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
            ),
          ),
          // 카메라
          Positioned(
            top: 5,
            right: -5,
            child: Transform.rotate(
              angle: 0.3,
              child: const Text('📷', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSparkles() {
    return List.generate(8, (index) {
      final random = math.Random(index);
      return AnimatedBuilder(
        animation: _sparkleController,
        builder: (context, child) {
          final angle =
              (index / 8) * 2 * math.pi +
              _sparkleController.value * 2 * math.pi;
          final radius = 80 + random.nextDouble() * 40;
          final x = 160 + radius * math.cos(angle);
          final y = 100 + radius * math.sin(angle);
          final opacity =
              (math.sin(_sparkleController.value * 4 * math.pi + index) + 1) /
              2;

          return Positioned(
            left: x,
            top: y,
            child: Opacity(
              opacity: opacity * 0.8,
              child: const Text('✨', style: TextStyle(fontSize: 16)),
            ),
          );
        },
      );
    });
  }
}
