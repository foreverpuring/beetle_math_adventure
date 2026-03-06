import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import '../models/game_state.dart';
import '../helpers/localization_helper.dart';
import '../services/sound_service.dart';
import '../widgets/beetle_character.dart';
import '../widgets/jigsaw_painter.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _soundService.pauseBgm();
    _soundService.playGalleryBgm();
  }

  @override
  void dispose() {
    _soundService.stopGalleryBgm();
    _soundService.resumeBgm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildProgressBar(context),
              Expanded(child: _buildPhotoGrid(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.galleryTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, gameState, child) {
        final collected = gameState.totalCollectedPieces;
        final total = gameState.totalPieces;
        final progress = gameState.galleryProgress;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(
                      context,
                    )!.collectedPieces(collected, total),
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  if (gameState.isGalleryComplete)
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          AppLocalizations.of(context)!.complete,
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    gameState.isGalleryComplete
                        ? Colors.amber
                        : Colors.greenAccent,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhotoGrid(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, gameState, child) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.6,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: allTravelPhotos.length,
          itemBuilder: (context, index) {
            final photo = allTravelPhotos[index];
            return _PuzzleCard(photo: photo);
          },
        );
      },
    );
  }
}

/// 각 사진의 퍼즐 카드
class _PuzzleCard extends StatelessWidget {
  final TravelPhoto photo;

  const _PuzzleCard({required this.photo});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, gameState, child) {
        final collectedCount = gameState.collectedPiecesForPhoto(photo.id);
        final isComplete = gameState.isPhotoComplete(photo.id);
        final hasAnyPiece = collectedCount > 0;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: isComplete
                ? [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.5),
                      blurRadius: 16,
                      spreadRadius: 3,
                    ),
                  ]
                : hasAnyPiece
                ? [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: GestureDetector(
              onTap: () => _showPuzzleDetail(context, photo),
              child: Container(
                color: Colors.grey.shade900,
                child: Column(
                  children: [
                    // 4x6 퍼즐 그리드
                    Expanded(child: _buildPuzzleGrid(context, gameState)),
                    // 하단 정보
                    _buildInfoBar(context, collectedCount, isComplete),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPuzzleGrid(BuildContext context, GameState gameState) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth / PuzzlePiece.columns;
          final cellHeight = constraints.maxHeight / PuzzlePiece.rows;

          return Stack(
            children: [
              // 퍼즐 조각들
              ...List.generate(PuzzlePiece.totalPerPhoto, (index) {
                final row = index ~/ PuzzlePiece.columns;
                final col = index % PuzzlePiece.columns;
                final isCollected = gameState.isPieceCollected(photo.id, index);

                return Positioned(
                  left: col * cellWidth,
                  top: row * cellHeight,
                  width: cellWidth,
                  height: cellHeight,
                  child: _buildPieceWidget(
                    photo.id,
                    row,
                    col,
                    isCollected,
                    constraints.maxWidth,
                    constraints.maxHeight,
                  ),
                );
              }),

              // 직소 퍼즐 격자선 오버레이
              Positioned.fill(
                child: CustomPaint(
                  painter: JigsawGridPainter(
                    rows: PuzzlePiece.rows,
                    cols: PuzzlePiece.columns,
                    strokeWidth: 0.8,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// 개별 퍼즐 조각 위젯 (수집됨: 이미지, 미수집: 실루엣)
  /// 직소 퍼즐 모양으로 클리핑됨.
  static Widget _buildPieceWidget(
    String photoId,
    int row,
    int col,
    bool isCollected,
    double gridWidth,
    double gridHeight,
  ) {
    final imageWidget = ClipPath(
      clipper: JigsawPieceClipper(
        row: row,
        col: col,
        rows: PuzzlePiece.rows,
        cols: PuzzlePiece.columns,
      ),
      child: OverflowBox(
        maxWidth: gridWidth,
        maxHeight: gridHeight,
        alignment: Alignment(
          PuzzlePiece.columns > 1
              ? -1.0 + (2.0 * col / (PuzzlePiece.columns - 1))
              : 0.0,
          PuzzlePiece.rows > 1
              ? -1.0 + (2.0 * row / (PuzzlePiece.rows - 1))
              : 0.0,
        ),
        child: Image.asset(
          'assets/images/$photoId.jpg',
          width: gridWidth,
          height: gridHeight,
          fit: BoxFit.cover,
        ),
      ),
    );

    if (isCollected) {
      return imageWidget;
    }

    // 미수집: 실루엣 (어둡게 + 저채도)
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.1,
        0.1,
        0.1,
        0,
        10,
        0.1,
        0.1,
        0.1,
        0,
        10,
        0.12,
        0.12,
        0.12,
        0,
        15,
        0,
        0,
        0,
        0.5,
        0,
      ]),
      child: imageWidget,
    );
  }

  Widget _buildInfoBar(
    BuildContext context,
    int collectedCount,
    bool isComplete,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.5),
            Colors.black.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            getPhotoLocation(photo.id, l10n),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isComplete)
                const Icon(Icons.check_circle, color: Colors.amber, size: 12)
              else
                Icon(Icons.extension, color: Colors.grey.shade400, size: 12),
              const SizedBox(width: 4),
              Text(
                '$collectedCount/${PuzzlePiece.totalPerPhoto}',
                style: TextStyle(
                  color: isComplete ? Colors.amber : Colors.white70,
                  fontSize: 10,
                  fontWeight: isComplete ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPuzzleDetail(BuildContext context, TravelPhoto photo) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Puzzle Detail',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return _PuzzleDetailOverlay(photo: photo);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// 퍼즐 상세 오버레이
class _PuzzleDetailOverlay extends StatefulWidget {
  final TravelPhoto photo;

  const _PuzzleDetailOverlay({required this.photo});

  @override
  State<_PuzzleDetailOverlay> createState() => _PuzzleDetailOverlayState();
}

class _PuzzleDetailOverlayState extends State<_PuzzleDetailOverlay>
    with TickerProviderStateMixin {
  late AnimationController _flightController;
  late Animation<double> _flightAnimation;
  late BeetleEvolution _randomEvolution;
  AnimationController? _celebrationController;

  @override
  void initState() {
    super.initState();
    _randomEvolution = BeetleEvolution
        .values[math.Random().nextInt(BeetleEvolution.values.length)];
    _flightController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    _flightAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_flightController);

    final gameState = context.read<GameState>();
    if (gameState.isPhotoComplete(widget.photo.id)) {
      _celebrationController = AnimationController(
        duration: const Duration(seconds: 3),
        vsync: this,
      )..repeat();
    }
  }

  @override
  void dispose() {
    _flightController.dispose();
    _celebrationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenSize = MediaQuery.of(context).size;
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height / 2 - 40;

    return Consumer<GameState>(
      builder: (context, gameState, child) {
        final isComplete = gameState.isPhotoComplete(widget.photo.id);
        final collectedCount = gameState.collectedPiecesForPhoto(
          widget.photo.id,
        );

        return Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              color: Colors.black87,
              child: Stack(
                children: [
                  // 메인 콘텐츠
                  Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).padding.top + 60,
                            bottom: 20,
                            left: 20,
                            right: 20,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 위치 이름
                              Text(
                                getPhotoLocation(widget.photo.id, l10n),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                getPhotoDescription(widget.photo.id, l10n),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // 진행률
                              Text(
                                '$collectedCount / ${PuzzlePiece.totalPerPhoto}',
                                style: TextStyle(
                                  color: isComplete
                                      ? Colors.amber
                                      : Colors.white70,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),

                              // 큰 퍼즐 그리드
                              _buildLargePuzzleGrid(gameState),

                              if (isComplete) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFFD700),
                                        Color(0xFFFFA500),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.amber.withValues(
                                          alpha: 0.5,
                                        ),
                                        blurRadius: 12,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    l10n.puzzleComplete,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 닫기 버튼
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 12,
                    right: 16,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ),

                  // 비행 풍뎅이 + 반짝이 (완성된 경우)
                  if (isComplete)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _flightAnimation,
                        builder: (context, _) {
                          final t = _flightAnimation.value;
                          final beetleDx = math.cos(t * 2 * math.pi) * 120;
                          final beetleDy = math.sin(t * 4 * math.pi) * 60;

                          return Stack(
                            children: [
                              ..._buildSparklePositions(centerX, centerY, t),
                              Positioned(
                                left: centerX + beetleDx - 30,
                                top: centerY + beetleDy - 30,
                                child: BeetleCharacter(
                                  evolution: _randomEvolution,
                                  size: 60,
                                  isMoving: true,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                  // 축하 효과 (완성된 경우)
                  if (isComplete && _celebrationController != null)
                    ..._buildCelebrationParticles(screenSize),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLargePuzzleGrid(GameState gameState) {
    final screenWidth = MediaQuery.of(context).size.width;
    final gridWidth = screenWidth * 0.85;
    final gridHeight = gridWidth * 1.5; // 2:3 비율 (4:6 그리드에 맞춤)
    final isComplete = gameState.isPhotoComplete(widget.photo.id);

    return Container(
      width: gridWidth,
      height: gridHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isComplete ? Colors.amber : Colors.grey.shade600,
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellWidth = constraints.maxWidth / PuzzlePiece.columns;
            final cellHeight = constraints.maxHeight / PuzzlePiece.rows;

            return Stack(
              children: [
                // 퍼즐 조각들
                ...List.generate(PuzzlePiece.totalPerPhoto, (index) {
                  final row = index ~/ PuzzlePiece.columns;
                  final col = index % PuzzlePiece.columns;
                  final isCollected = gameState.isPieceCollected(
                    widget.photo.id,
                    index,
                  );

                  return Positioned(
                    left: col * cellWidth,
                    top: row * cellHeight,
                    width: cellWidth,
                    height: cellHeight,
                    child: _PuzzleCard._buildPieceWidget(
                      widget.photo.id,
                      row,
                      col,
                      isCollected,
                      constraints.maxWidth,
                      constraints.maxHeight,
                    ),
                  );
                }),

                // 직소 퍼즐 격자선 오버레이
                Positioned.fill(
                  child: CustomPaint(
                    painter: JigsawGridPainter(
                      rows: PuzzlePiece.rows,
                      cols: PuzzlePiece.columns,
                      strokeWidth: 1.5,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildSparklePositions(
    double centerX,
    double centerY,
    double t,
  ) {
    const sparkleConfigs = [
      (delay: 0.05, size: 6.0, opacity: 0.8),
      (delay: 0.10, size: 5.0, opacity: 0.6),
      (delay: 0.15, size: 4.0, opacity: 0.4),
      (delay: 0.20, size: 3.0, opacity: 0.2),
    ];

    const sparkleColors = [
      Colors.amber,
      Colors.white,
      Colors.amberAccent,
      Colors.white70,
    ];

    return List.generate(sparkleConfigs.length, (i) {
      final config = sparkleConfigs[i];
      final st = (t - config.delay) % 1.0;
      final dx = math.cos(st * 2 * math.pi) * 120;
      final dy = math.sin(st * 4 * math.pi) * 60;

      return Positioned(
        left: centerX + dx - config.size / 2,
        top: centerY + dy - config.size / 2,
        child: Opacity(
          opacity: config.opacity,
          child: Container(
            width: config.size,
            height: config.size,
            decoration: BoxDecoration(
              color: sparkleColors[i],
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: sparkleColors[i].withValues(alpha: 0.6),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  List<Widget> _buildCelebrationParticles(Size screenSize) {
    final random = math.Random(42);
    return List.generate(12, (index) {
      return AnimatedBuilder(
        animation: _celebrationController!,
        builder: (context, _) {
          final t = _celebrationController!.value;
          final angle = (index / 12) * 2 * math.pi + t * 2 * math.pi;
          final radius = 100 + random.nextDouble() * 80;
          final x = screenSize.width / 2 + radius * math.cos(angle);
          final y = screenSize.height / 2 + radius * math.sin(angle);
          final opacity = (math.sin(t * 4 * math.pi + index) + 1) / 2;
          const emojis = ['🎉', '✨', '🌟', '⭐', '🎊', '💫'];

          return Positioned(
            left: x - 10,
            top: y - 10,
            child: Opacity(
              opacity: opacity * 0.7,
              child: Text(
                emojis[index % emojis.length],
                style: const TextStyle(fontSize: 20),
              ),
            ),
          );
        },
      );
    });
  }
}
