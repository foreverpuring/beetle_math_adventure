import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;
import '../models/game_state.dart';
import '../widgets/beetle_character.dart';
import '../widgets/math_problem_widget.dart';
import '../widgets/coin_widget.dart';
import '../widgets/food_widget.dart';
import '../helpers/localization_helper.dart';
import '../services/sound_service.dart';
import 'ending_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late AnimationController _scrollController;
  late AnimationController _beetleJumpController;
  late Animation<double> _jumpAnimation;

  Timer? _moveTimer;
  bool _isJumping = false;

  final SoundService _soundService = SoundService();

  // 화면에 표시될 동전들
  final List<CoinData> _coins = [];
  final math.Random _random = math.Random();

  // 정답/오답 피드백
  bool? _lastAnswerCorrect;
  Timer? _feedbackTimer;

  // 캐릭터 표정
  BeetleExpression _beetleExpression = BeetleExpression.neutral;
  Timer? _expressionTimer;

  // 진화 무지개 이펙트
  bool _showRainbow = false;
  late AnimationController _rainbowController;
  late Animation<double> _rainbowAnimation;
  BeetleEvolution? _lastEvolution;

  // 게임 속도 (동전 수집 시 증가)
  double _gameSpeed = 1.0;
  static const double _maxSpeed = 3.0;
  static const double _speedIncrement = 0.1;

  // 방귀 구름 이펙트
  bool _showFartCloud = false;
  late AnimationController _fartCloudController;
  late Animation<double> _fartCloudAnimation;

  // 밤하늘 별들 캐싱
  List<Widget>? _cachedStars;

  // 현재 배경 테마 캐싱 (불필요한 리빌드 방지)
  BeetleEvolution? _currentBackgroundEvolution;

  // 배경 스크롤 오프셋 (순간이동 버그 방지 - 수동 누적 방식)
  double _backgroundOffset = 0.0; // 누적 오프셋 (0~1 순환)
  double _lastAnimValue = 0.0; // 마지막으로 처리한 애니메이션 값

  @override
  void initState() {
    super.initState();

    // 사운드 서비스 초기화 및 BGM 시작
    _soundService.init().then((_) {
      // 현재 진화 상태에 따라 적절한 BGM 재생
      final gameState = context.read<GameState>();
      if (gameState.evolution == BeetleEvolution.golden ||
          gameState.evolution == BeetleEvolution.legendary) {
        _soundService.playGoldenBgm();
      } else {
        _soundService.playBgm();
      }
    });

    _scrollController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _beetleJumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _jumpAnimation = Tween<double>(begin: 0, end: -80).animate(
      CurvedAnimation(
        parent: _beetleJumpController,
        curve: Curves.easeOutQuad,
        reverseCurve: Curves.easeInQuad,
      ),
    );

    _beetleJumpController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _beetleJumpController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        setState(() => _isJumping = false);
      }
    });

    // 방귀 구름 애니메이션
    _fartCloudController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fartCloudAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fartCloudController, curve: Curves.easeOut),
    );
    _fartCloudController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _showFartCloud = false);
        _fartCloudController.reset();
      }
    });

    // 무지개 애니메이션 (진화 시)
    _rainbowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _rainbowAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _rainbowController, curve: Curves.easeInOut),
    );
    _rainbowController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _showRainbow = false);
        _rainbowController.reset();
      }
    });

    // 게임 시작 시 초기 동전 배치 (가까운 위치에)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _spawnInitialCoins();
    });

    // 주기적으로 동전 생성
    _spawnCoins();
  }

  void _spawnInitialCoins() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // 게임 시작 직후 먹을 수 있는 위치에 과일 2개 배치 (나무 높이)
    setState(() {
      // 첫 번째 과일: 화면 중앙 근처 (낮은 나무)
      final coinY1 = screenHeight - 315 - 40; // 점프해서 먹는 높이
      _coins.add(CoinData(x: screenWidth * 0.5, y: coinY1));

      // 두 번째 과일: 조금 더 뒤에 (높은 나무)
      final coinY2 = screenHeight - 335 - 40; // 점프해서 먹는 높이
      _coins.add(CoinData(x: screenWidth * 0.75, y: coinY2));
    });
  }

  void _updateScrollSpeed() {
    // 스크롤 애니메이션 속도 업데이트
    final newDuration = Duration(milliseconds: (20000 / _gameSpeed).round());
    _scrollController.duration = newDuration;
    if (_scrollController.isAnimating) {
      _scrollController.repeat();
    }
  }

  void _spawnCoins() {
    _moveTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) return;

      final gameState = context.read<GameState>();
      if (gameState.isPaused || gameState.showingProblem) return;

      setState(() {
        // 동전 이동 (속도 적용)
        for (var coin in _coins) {
          coin.x -= 3 * _gameSpeed;
        }

        // 화면 밖으로 나간 동전 제거
        _coins.removeWhere((coin) => coin.x < -50);

        // 새 과일 생성 (나무 높이에 맞춰서 - 겹치지 않게 넓게 분포)
        if (_random.nextDouble() < 0.02 && _coins.length < 5) {
          final screenWidth = MediaQuery.of(context).size.width;
          final screenHeight = MediaQuery.of(context).size.height;

          // 기존 과일들과 최소 거리 확인 (X: 150px 이상)
          final newX = screenWidth + 50;
          bool tooClose = _coins.any((coin) => (coin.x - newX).abs() < 150);

          if (!tooClose) {
            // 나무 꼭대기 범위: bottom 300~340 (더 넓게)
            // Y 위치를 3단계로 분산 (낮음, 중간, 높음)
            final yOptions = [300.0, 320.0, 340.0];
            final coinBottom =
                yOptions[_random.nextInt(yOptions.length)] +
                (_random.nextDouble() * 10 - 5); // 약간의 변화
            final coinY = screenHeight - coinBottom - 40;

            _coins.add(CoinData(x: newX, y: coinY));
          }
        }
      });

      // 풍뎅이와 동전 충돌 체크
      _checkCoinCollision();
    });
  }

  void _checkCoinCollision() {
    final gameState = context.read<GameState>();

    // 문제 풀이 중이거나 일시정지 중이면 충돌 체크 안 함
    if (gameState.showingProblem ||
        gameState.isPaused ||
        gameState.showEnding) {
      return;
    }

    final screenHeight = MediaQuery.of(context).size.height;
    // 캐릭터 위치: bottom 235에서 시작, 크기 80
    final beetleBottom = 235 - _jumpAnimation.value;
    final beetleTop = screenHeight - beetleBottom - 80;
    final beetleRect = Rect.fromLTWH(80, beetleTop, 70, 70);

    // 충돌한 동전 하나만 처리 (한 프레임에 하나씩)
    CoinData? collidedCoin;
    for (var coin in _coins) {
      final coinRect = Rect.fromLTWH(coin.x, coin.y, 40, 40);
      if (beetleRect.overlaps(coinRect) && !coin.isCollected) {
        collidedCoin = coin;
        break; // 하나만 처리
      }
    }

    if (collidedCoin != null) {
      // 먼저 수집 상태 설정
      collidedCoin.isCollected = true;

      // 속도 증가 (최대 속도까지)
      if (_gameSpeed < _maxSpeed) {
        _gameSpeed += _speedIncrement;
        // setState 대신 다음 프레임에서 업데이트
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _updateScrollSpeed();
          }
        });
      }

      // 먹이 먹는 사운드 (진화 단계에 따라 다름) - 에러 무시
      try {
        _soundService.playEatSound(gameState.evolution);
      } catch (e) {
        // 사운드 재생 실패 시 무시
      }

      // 문제 출제
      gameState.generateNewProblem();
    }
  }

  void _onAnswerSelected(int answer) {
    final gameState = context.read<GameState>();
    final isCorrect = gameState.checkAnswer(answer);

    setState(() {
      _lastAnswerCorrect = isCorrect;

      // 수집된 동전 제거
      _coins.removeWhere((coin) => coin.isCollected);

      // 표정 변경
      _beetleExpression = isCorrect
          ? BeetleExpression.happy
          : BeetleExpression.sad;
    });

    // 정답/오답 사운드
    if (isCorrect) {
      _soundService.playCorrectSound();
    } else {
      _soundService.playWrongSound();
    }

    // 피드백 타이머
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _lastAnswerCorrect = null);
      }
    });

    // 표정 원래대로 (2초 후)
    _expressionTimer?.cancel();
    _expressionTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() => _beetleExpression = BeetleExpression.neutral);
      }
    });
  }

  void _jump() {
    if (!_isJumping) {
      setState(() {
        _isJumping = true;
        _showFartCloud = true;
      });
      _soundService.playJumpSound();
      _beetleJumpController.forward();
      _fartCloudController.forward();
    }
  }

  // 귀여운 방귀 구름 위젯 (뿡뿡!)
  Widget _buildFartCloud() {
    return SizedBox(
      width: 80,
      height: 60,
      child: Stack(
        children: [
          // 큰 구름
          Positioned(
            left: 25,
            top: 10,
            child: Container(
              width: 35,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.2),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          // 중간 구름
          Positioned(
            left: 10,
            top: 20,
            child: Container(
              width: 28,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFC8E6C9),
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
          // 작은 구름 1
          Positioned(
            left: 0,
            top: 25,
            child: Container(
              width: 18,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFFA5D6A7),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          // 작은 구름 2
          Positioned(
            left: 45,
            top: 5,
            child: Container(
              width: 20,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // 뿡 텍스트
          Positioned(
            left: 15,
            top: 0,
            child: Builder(
              builder: (context) => Text(
                AppLocalizations.of(context)!.fartSound,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // BGM은 홈 화면에서 계속 재생되므로 여기서 정지하지 않음
    _scrollController.dispose();
    _beetleJumpController.dispose();
    _fartCloudController.dispose();
    _rainbowController.dispose();
    _moveTimer?.cancel();
    _feedbackTimer?.cancel();
    _expressionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          // 문제 풀이 중에는 화면 탭으로 점프하지 않음
          final gameState = context.read<GameState>();
          if (!gameState.showingProblem && !gameState.isPaused) {
            _jump();
          }
        },
        child: Stack(
          children: [
            // 배경 (Consumer 외부 - evolution만 구독하여 리빌드 방지)
            Selector<GameState, BeetleEvolution>(
              selector: (_, state) => state.evolution,
              builder: (context, evolution, child) {
                return _buildBackground(evolution);
              },
            ),

            // 지면 (애니메이션 스크롤 적용)
            Selector<GameState, BeetleEvolution>(
              selector: (_, state) => state.evolution,
              builder: (context, evolution, child) {
                return AnimatedBuilder(
                  animation: _scrollController,
                  builder: (context, child) {
                    return _buildGround(evolution, _backgroundOffset);
                  },
                );
              },
            ),

            // 나머지 게임 요소들 (Positioned.fill로 전체 화면 차지)
            Positioned.fill(
              child: Consumer<GameState>(
                builder: (context, gameState, child) {
                  // BGM 처리 (일시정지 시 음악 멈춤, 엔딩 시 엔딩 BGM만)
                  if (gameState.showEnding) {
                    // 엔딩 중에는 BGM 처리 안함 (엔딩 BGM이 재생됨)
                  } else if (gameState.isPaused) {
                    _soundService.pauseBgm();
                  } else {
                    _soundService.resumeBgm();
                  }

                  // 진화 감지 및 무지개 효과 (빌드 후 처리)
                  if (_lastEvolution != null &&
                      _lastEvolution != gameState.evolution) {
                    final newEvolution = gameState.evolution;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() {
                          _showRainbow = true;
                        });
                        _rainbowController.forward();

                        // 황금/전설 풍뎅이로 진화 시 BGM 변경
                        if (newEvolution == BeetleEvolution.golden ||
                            newEvolution == BeetleEvolution.legendary) {
                          _soundService.playGoldenBgm();
                        }
                      }
                    });
                  }
                  _lastEvolution = gameState.evolution;

                  return Stack(
                    children: [
                      // 먹이들 (진화 단계에 따라 다른 먹이 표시)
                      ..._coins
                          .where((coin) => !coin.isCollected)
                          .map(
                            (coin) => Positioned(
                              left: coin.x,
                              top: coin.y,
                              child: FoodWidget(
                                size: 40,
                                foodType: getFoodTypeForEvolution(
                                  gameState.evolution,
                                ),
                                isCollecting: false,
                              ),
                            ),
                          ),

                      // 장수풍뎅이 캐릭터 (땅 위에서 이동)
                      AnimatedBuilder(
                        animation: _jumpAnimation,
                        builder: (context, child) {
                          return Positioned(
                            left: 80,
                            bottom: 235 - _jumpAnimation.value,
                            child: BeetleCharacter(
                              evolution: gameState.evolution,
                              isMoving:
                                  !gameState.isPaused &&
                                  !gameState.showingProblem,
                              size: 80,
                              expression: _beetleExpression,
                            ),
                          );
                        },
                      ),

                      // 방귀 구름 이펙트
                      if (_showFartCloud)
                        AnimatedBuilder(
                          animation: _fartCloudAnimation,
                          builder: (context, child) {
                            return Positioned(
                              left: 20 - (_fartCloudAnimation.value * 30),
                              bottom:
                                  250 -
                                  _jumpAnimation.value +
                                  (_fartCloudAnimation.value * 20),
                              child: Opacity(
                                opacity:
                                    1.0 - (_fartCloudAnimation.value * 0.8),
                                child: _buildFartCloud(),
                              ),
                            );
                          },
                        ),

                      // 상단 UI
                      _buildTopUI(gameState),

                      // 하단 진화 진행 바
                      _buildEvolutionProgressBar(gameState),

                      // 진화 무지개 이펙트
                      if (_showRainbow) _buildRainbowEffect(),

                      // 산수 문제 다이얼로그
                      if (gameState.showingProblem &&
                          gameState.currentProblem != null)
                        _buildProblemOverlay(gameState),

                      // 정답/오답 피드백
                      if (_lastAnswerCorrect != null) _buildFeedback(),

                      // 일시정지 오버레이
                      if (gameState.isPaused) _buildPauseOverlay(gameState),

                      // 엔딩 오버레이
                      if (gameState.showEnding)
                        EndingOverlay(
                          piece: gameState.currentEndingPiece,
                          isNewPiece: gameState.isNewPiece,
                          onClose: () {
                            gameState.closeEnding();
                            gameState.resetGame();
                            // 엔딩 BGM 정지 후 일반 BGM 재생
                            _soundService.stopEndingBgm();
                            _soundService.playBgm();
                            Navigator.of(context).pop(); // 홈 화면으로 돌아가기
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 진화 단계별 배경 색상 팔레트
  _BackgroundTheme _getBackgroundTheme(BeetleEvolution evolution) {
    switch (evolution) {
      case BeetleEvolution.baby:
        // 밝은 초원
        return _BackgroundTheme(
          skyColors: [
            const Color(0xFF87CEEB), // 하늘색
            const Color(0xFFB0E0E6), // 파우더 블루
            const Color(0xFF98FB98), // 연두색
          ],
          mountainColor: const Color(0xFF9DC183),
          groundColors: [
            const Color(0xFF4CAF50),
            const Color(0xFF2E7D32),
            const Color(0xFF8B4513),
          ],
          isNight: false,
          sunOrMoonColor: const Color(0xFFFFEB3B),
        );
      case BeetleEvolution.young:
        // 숲속
        return _BackgroundTheme(
          skyColors: [
            const Color(0xFF5D9CEC), // 연한 파랑
            const Color(0xFF7EC8E3), // 밝은 청록
            const Color(0xFF57A773), // 숲 초록
          ],
          mountainColor: const Color(0xFF2D5A27),
          groundColors: [
            const Color(0xFF388E3C),
            const Color(0xFF1B5E20),
            const Color(0xFF5D4037),
          ],
          isNight: false,
          sunOrMoonColor: const Color(0xFFFFD54F),
        );
      case BeetleEvolution.adult:
        // 산악 지대
        return _BackgroundTheme(
          skyColors: [
            const Color(0xFF4A90D9), // 진한 하늘
            const Color(0xFF87CEEB), // 하늘색
            const Color(0xFFB8C9A3), // 연한 올리브
          ],
          mountainColor: const Color(0xFF6B8E6B),
          groundColors: [
            const Color(0xFF6B8E23),
            const Color(0xFF556B2F),
            const Color(0xFF8B7355),
          ],
          isNight: false,
          sunOrMoonColor: const Color(0xFFFFA726),
        );
      case BeetleEvolution.golden:
        // 석양
        return _BackgroundTheme(
          skyColors: [
            const Color(0xFFFF7043), // 오렌지
            const Color(0xFFFFB74D), // 밝은 오렌지
            const Color(0xFFFFE082), // 연한 노랑
          ],
          mountainColor: const Color(0xFF8D6E63),
          groundColors: [
            const Color(0xFFFF8A65),
            const Color(0xFFBF360C),
            const Color(0xFF5D4037),
          ],
          isNight: false,
          sunOrMoonColor: const Color(0xFFFF5722),
          isSunset: true,
        );
      case BeetleEvolution.legendary:
        // 신비로운 밤하늘
        return _BackgroundTheme(
          skyColors: [
            const Color(0xFF1A1A2E), // 어두운 남색
            const Color(0xFF16213E), // 다크 블루
            const Color(0xFF0F3460), // 진한 파랑
          ],
          mountainColor: const Color(0xFF2C3E50),
          groundColors: [
            const Color(0xFF1E3A5F),
            const Color(0xFF152238),
            const Color(0xFF2C3E50),
          ],
          isNight: true,
          sunOrMoonColor: const Color(0xFFF5F5DC),
        );
    }
  }

  Widget _buildBackground(BeetleEvolution evolution) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final theme = _getBackgroundTheme(evolution);

    // 배경 evolution 변경 감지
    final evolutionChanged = _currentBackgroundEvolution != evolution;
    if (evolutionChanged) {
      _currentBackgroundEvolution = evolution;
      // 별 캐시 초기화 (밤하늘 전환 시)
      if (theme.isNight && _cachedStars == null) {
        // 다음 프레임에서 별 생성
      } else if (!theme.isNight) {
        _cachedStars = null;
      }
    }

    return AnimatedBuilder(
      animation: _scrollController,
      builder: (context, child) {
        // 배경 오프셋 누적 계산 (순간이동 버그 방지)
        // GameState를 직접 읽어서 일시정지 여부 판단 (타이밍 이슈 방지)
        final gameState = context.read<GameState>();
        final shouldPause = gameState.showingProblem || gameState.isPaused;

        if (!shouldPause) {
          double delta = _scrollController.value - _lastAnimValue;
          // 애니메이션이 1→0으로 wrap될 때 처리 (순간이동 방지)
          if (delta < -0.5) delta += 1.0;
          if (delta > 0.5) delta -= 1.0;
          _backgroundOffset += delta;
          // 오버플로우 방지: 충분히 큰 값이 되면 리셋 (시각적 차이 없음)
          if (_backgroundOffset > 1000) _backgroundOffset -= 1000;
        }
        _lastAnimValue = _scrollController.value;

        final offset = _backgroundOffset;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: theme.skyColors,
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // 밤하늘 별들 (전설 단계에서만)
              if (theme.isNight) ..._buildStars(screenWidth, screenHeight),

              // 태양 또는 달
              Positioned(
                right: 40,
                top: 80,
                child: theme.isNight
                    ? _MoonWidget(size: 60)
                    : theme.isSunset
                    ? _SunsetSunWidget(size: 80)
                    : _SunWidget(size: 60, color: theme.sunOrMoonColor),
              ),

              // 먼 산들 (시차 효과 - 느리게, 루프)
              Positioned(
                left: -((offset * screenWidth * 0.1) % screenWidth),
                bottom: 100,
                child: CustomPaint(
                  size: Size(screenWidth * 2, 120),
                  painter: _MountainPainter(color: theme.mountainColor),
                ),
              ),

              // 구름들 (시차 효과 - 중간) - 밤에는 희미하게
              ..._buildClouds(offset, screenWidth, theme.isNight),

              // 나무들 (시차 효과 - 빠르게)
              ..._buildTrees(offset, screenWidth, theme.isNight),

              // 꽃들 (지면 위) - 밤에는 숨김
              if (!theme.isNight)
                ..._buildFlowers(offset, screenWidth, screenHeight),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildClouds(
    double offset,
    double screenWidth, [
    bool isNight = false,
  ]) {
    // 구름 데이터 - 화면 너비 기준으로 균등 분포 (세로 모드용 높이 조정)
    final cloudData = [
      {'x': 0.0, 'y': 200.0, 'size': 60.0},
      {'x': 0.33, 'y': 240.0, 'size': 50.0},
      {'x': 0.66, 'y': 180.0, 'size': 55.0},
    ];

    final speed = 0.3; // 느린 시차
    final totalWidth = screenWidth * 1.5;

    List<Widget> clouds = [];
    for (var cloud in cloudData) {
      double baseX = cloud['x']! * screenWidth;
      double moveAmount = (offset * screenWidth * speed) % totalWidth;

      double x = baseX - moveAmount;
      if (x < -150) {
        x += totalWidth;
      }

      if (x > -150 && x < screenWidth + 100) {
        clouds.add(
          Positioned(
            left: x,
            top: cloud['y']!,
            child: Opacity(
              opacity: isNight ? 0.3 : 1.0,
              child: _CloudWidget(size: cloud['size']!, isNight: isNight),
            ),
          ),
        );
      }
    }
    return clouds;
  }

  List<Widget> _buildTrees(
    double offset,
    double screenWidth, [
    bool isNight = false,
  ]) {
    // 나무 데이터 - 화면 너비 기준으로 균등 분포
    final treeData = [
      {'x': 0.0, 'h': 110.0},
      {'x': 0.2, 'h': 90.0},
      {'x': 0.4, 'h': 120.0},
      {'x': 0.6, 'h': 85.0},
      {'x': 0.8, 'h': 105.0},
    ];

    final speed = 0.8; // 빠른 시차
    final totalWidth = screenWidth * 1.5; // 전체 루프 너비

    List<Widget> trees = [];
    for (var tree in treeData) {
      double baseX = tree['x']! * screenWidth;
      double moveAmount = (offset * screenWidth * speed) % totalWidth;

      // 단순화된 위치 계산
      double x = baseX - moveAmount;

      // 화면 왼쪽으로 벗어나면 오른쪽에서 다시 나타남
      if (x < -100) {
        x += totalWidth;
      }

      if (x > -100 && x < screenWidth + 100) {
        trees.add(
          Positioned(
            left: x,
            bottom: 240,
            child: _TreeWidget(height: tree['h']!, isNight: isNight),
          ),
        );
      }
    }
    return trees;
  }

  List<Widget> _buildStars(double screenWidth, double screenHeight) {
    // 캐싱된 별이 있으면 재사용
    if (_cachedStars != null) {
      return _cachedStars!;
    }

    final random = math.Random(42); // 고정 시드로 일관된 별 위치
    List<Widget> stars = [];

    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * screenWidth;
      final y = random.nextDouble() * (screenHeight * 0.6); // 상단 60%에만
      final size = 1.0 + random.nextDouble() * 2.0;
      final opacity = 0.3 + random.nextDouble() * 0.7;

      stars.add(
        Positioned(
          left: x,
          top: y,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: opacity),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: opacity * 0.5),
                  blurRadius: size * 2,
                  spreadRadius: size * 0.5,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 반짝이는 큰 별 몇 개 추가
    final bigStarPositions = [
      Offset(screenWidth * 0.1, screenHeight * 0.1),
      Offset(screenWidth * 0.3, screenHeight * 0.2),
      Offset(screenWidth * 0.7, screenHeight * 0.15),
      Offset(screenWidth * 0.85, screenHeight * 0.3),
      Offset(screenWidth * 0.5, screenHeight * 0.08),
    ];

    for (var pos in bigStarPositions) {
      stars.add(
        Positioned(
          left: pos.dx,
          top: pos.dy,
          child: const _TwinklingStarWidget(size: 8),
        ),
      );
    }

    _cachedStars = stars;
    return stars;
  }

  List<Widget> _buildFlowers(
    double offset,
    double screenWidth,
    double screenHeight,
  ) {
    // 꽃 데이터 - 화면 너비 기준으로 균등 분포
    final flowerData = [
      {'x': 0.1, 'color': Colors.red},
      {'x': 0.25, 'color': Colors.yellow},
      {'x': 0.4, 'color': Colors.pink},
      {'x': 0.55, 'color': Colors.purple},
      {'x': 0.7, 'color': Colors.orange},
      {'x': 0.85, 'color': Colors.red},
    ];

    final speed = 0.8; // 나무와 같은 속도
    final totalWidth = screenWidth * 1.5;

    List<Widget> flowers = [];
    for (var flower in flowerData) {
      double baseX = (flower['x']! as double) * screenWidth;
      double moveAmount = (offset * screenWidth * speed) % totalWidth;

      double x = baseX - moveAmount;
      if (x < -50) {
        x += totalWidth;
      }

      if (x > -50 && x < screenWidth + 50) {
        flowers.add(
          Positioned(
            left: x,
            bottom: 245,
            child: _FlowerWidget(color: flower['color'] as Color, size: 20),
          ),
        );
      }
    }
    return flowers;
  }

  Widget _buildGround(BeetleEvolution evolution, [double offset = 0]) {
    final theme = _getBackgroundTheme(evolution);

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 250,
        child: CustomPaint(
          painter: _DecoratedGroundPainter(
            isNight: theme.isNight,
            scrollOffset: offset,
          ),
          child: Container(),
        ),
      ),
    );
  }

  Widget _buildTopUI(GameState gameState) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // 일시정지 버튼
            GestureDetector(
              onTap: () => gameState.togglePause(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  gameState.isPaused ? Icons.play_arrow : Icons.pause,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvolutionInfo(GameState gameState) {
    final l10n = AppLocalizations.of(context)!;
    return Positioned(
      bottom: 110,
      right: 16, // 왼쪽에서 오른쪽으로 이동
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end, // 오른쪽 정렬
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              getEvolutionName(gameState.evolution, l10n),
              style: TextStyle(
                color: _getEvolutionColor(gameState.evolution),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (gameState.coinsToNextEvolution > 0)
              Text(
                l10n.nextEvolutionCount(gameState.coinsToNextEvolution),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Color _getEvolutionColor(BeetleEvolution evolution) {
    switch (evolution) {
      case BeetleEvolution.baby:
        return const Color(0xFF90EE90);
      case BeetleEvolution.young:
        return const Color(0xFF1976D2);
      case BeetleEvolution.adult:
        return const Color(0xFF5D4037);
      case BeetleEvolution.golden:
        return const Color(0xFFFFD700);
      case BeetleEvolution.legendary:
        return const Color(0xFFAB47BC);
    }
  }

  /// 하단 진화 진행 바
  Widget _buildEvolutionProgressBar(GameState gameState) {
    final l10n = AppLocalizations.of(context)!;
    // GameState의 진화 임계값 사용 (테스트 모드 대응)
    final thresholds = gameState.evolutionThresholds;
    final evolutionOrder = [
      BeetleEvolution.baby,
      BeetleEvolution.young,
      BeetleEvolution.adult,
      BeetleEvolution.golden,
      BeetleEvolution.legendary,
    ];
    final currentIndex = gameState.evolution.index;

    // 현재 진화 단계의 시작과 끝 코인
    final currentThreshold = thresholds[evolutionOrder[currentIndex]]!;
    final nextThreshold = currentIndex < evolutionOrder.length - 1
        ? thresholds[evolutionOrder[currentIndex + 1]]!
        : currentThreshold;

    // 진행률 계산
    double progress = 0.0;
    if (currentIndex < evolutionOrder.length - 1) {
      final range = nextThreshold - currentThreshold;
      if (range > 0) {
        final current = gameState.coins - currentThreshold;
        progress = (current / range).clamp(0.0, 1.0);
      }
    } else {
      // 전설 단계: 엔딩까지의 진행률
      final endingTarget = gameState.coinsForEnding;
      progress = (gameState.legendaryCoins / endingTarget).clamp(0.0, 1.0);
    }

    return Positioned(
      bottom: 8,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 진화 단계 이름과 다음 진화까지
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.pets,
                      color: _getEvolutionColor(gameState.evolution),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      getEvolutionName(gameState.evolution, l10n),
                      style: TextStyle(
                        color: _getEvolutionColor(gameState.evolution),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (gameState.coinsToNextEvolution > 0)
                  Text(
                    l10n.nextEvolutionCount(gameState.coinsToNextEvolution),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  )
                else
                  Text(
                    l10n.maxEvolution,
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            // 진행 바
            Stack(
              children: [
                // 배경
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                // 진행 상태
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getEvolutionColor(
                            gameState.evolution,
                          ).withValues(alpha: 0.7),
                          _getEvolutionColor(gameState.evolution),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: _getEvolutionColor(
                            gameState.evolution,
                          ).withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
                // 반짝이 효과
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.2),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 진화 무지개 이펙트
  Widget _buildRainbowEffect() {
    return AnimatedBuilder(
      animation: _rainbowAnimation,
      builder: (context, child) {
        final opacity = _rainbowAnimation.value < 0.5
            ? _rainbowAnimation.value * 2
            : (1 - _rainbowAnimation.value) * 2;

        return Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _RainbowPainter(
                progress: _rainbowAnimation.value,
                opacity: opacity.clamp(0.0, 1.0),
              ),
            ),
          ),
        );
      },
    );
  }

  void _onTimeUp() {
    final gameState = context.read<GameState>();
    // 시간 초과 시 오답 처리 (-1은 절대 정답이 아님)
    final isCorrect = gameState.checkAnswer(-9999);

    // 오답 사운드
    _soundService.playWrongSound();

    setState(() {
      _lastAnswerCorrect = isCorrect; // false

      // 수집된 동전 제거
      _coins.removeWhere((coin) => coin.isCollected);

      // 슬픈 표정
      _beetleExpression = BeetleExpression.sad;
    });

    // 피드백 타이머
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _lastAnswerCorrect = null);
      }
    });

    // 표정 원래대로 (2초 후)
    _expressionTimer?.cancel();
    _expressionTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() => _beetleExpression = BeetleExpression.neutral);
      }
    });
  }

  Widget _buildProblemOverlay(GameState gameState) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: MathProblemWidget(
          problem: gameState.currentProblem!,
          onAnswerSelected: _onAnswerSelected,
          onTimeUp: _onTimeUp,
        ),
      ),
    );
  }

  Widget _buildFeedback() {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.5, end: 1.0),
        duration: const Duration(milliseconds: 300),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              decoration: BoxDecoration(
                color: _lastAnswerCorrect! ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (_lastAnswerCorrect! ? Colors.green : Colors.red)
                        .withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Text(
                _lastAnswerCorrect!
                    ? AppLocalizations.of(context)!.correct
                    : AppLocalizations.of(context)!.wrong,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPauseOverlay(GameState gameState) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.paused,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => gameState.togglePause(),
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.continueGame),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                textStyle: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: () {
                gameState.resetGame();
                // BGM 재개 후 홈으로 돌아가기
                _soundService.resumeBgm();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.home),
              label: Text(l10n.goHome),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                textStyle: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 동전 데이터 클래스
class CoinData {
  double x;
  double y;
  bool isCollected;

  CoinData({required this.x, required this.y, this.isCollected = false});
}

// 구름 위젯 (풍성하고 부드러운 구름)
class _CloudWidget extends StatelessWidget {
  final double size;
  final bool isNight;

  const _CloudWidget({required this.size, this.isNight = false});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size * 2, size),
      painter: _CloudPainter(isNight: isNight),
    );
  }
}

class _CloudPainter extends CustomPainter {
  final bool isNight;

  _CloudPainter({this.isNight = false});

  @override
  void paint(Canvas canvas, Size size) {
    // 그림자 (구름 아래)
    final shadowPaint = Paint()
      ..color = (isNight ? Colors.black : Colors.grey).withValues(alpha: 0.15)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    _drawCloudShape(canvas, size, Offset(2, 4), shadowPaint);

    // 메인 구름 (밤에는 어두운 색)
    final mainPaint = Paint()
      ..color = isNight ? const Color(0xFF4A5568) : Colors.white
      ..style = PaintingStyle.fill;

    _drawCloudShape(canvas, size, Offset.zero, mainPaint);

    // 하이라이트 (구름 위쪽)
    final highlightPaint = Paint()
      ..color = (isNight ? const Color(0xFF718096) : Colors.white).withValues(
        alpha: 0.9,
      )
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.35, size.height * 0.35),
        width: size.width * 0.25,
        height: size.height * 0.2,
      ),
      highlightPaint,
    );
  }

  void _drawCloudShape(Canvas canvas, Size size, Offset offset, Paint paint) {
    // 여러 개의 원으로 풍성한 구름 형태
    final circles = [
      {'x': 0.2, 'y': 0.6, 'r': 0.28},
      {'x': 0.35, 'y': 0.45, 'r': 0.35},
      {'x': 0.5, 'y': 0.35, 'r': 0.38},
      {'x': 0.65, 'y': 0.45, 'r': 0.32},
      {'x': 0.8, 'y': 0.55, 'r': 0.28},
      {'x': 0.4, 'y': 0.6, 'r': 0.25},
      {'x': 0.6, 'y': 0.58, 'r': 0.27},
    ];

    for (var c in circles) {
      canvas.drawCircle(
        Offset(
          size.width * (c['x'] as double) + offset.dx,
          size.height * (c['y'] as double) + offset.dy,
        ),
        size.height * (c['r'] as double),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 나무 위젯 (자연스러운 둥근 나무)
class _TreeWidget extends StatelessWidget {
  final double height;
  final bool isNight;

  const _TreeWidget({required this.height, this.isNight = false});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * 0.8, height),
      painter: _TreePainter(isNight: isNight),
    );
  }
}

class _TreePainter extends CustomPainter {
  final bool isNight;

  _TreePainter({this.isNight = false});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    // 나무 그림자
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX + 5, size.height - 5),
        width: size.width * 0.6,
        height: 15,
      ),
      shadowPaint,
    );

    // 나무 줄기 (그라데이션) - 밤에는 어둡게
    final trunkRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        centerX - size.width * 0.08,
        size.height * 0.45,
        size.width * 0.16,
        size.height * 0.55,
      ),
      const Radius.circular(5),
    );

    final trunkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: isNight
            ? [
                const Color(0xFF3E2723),
                const Color(0xFF5D4037),
                const Color(0xFF3E2723),
              ]
            : [
                const Color(0xFF5D4037),
                const Color(0xFF8D6E63),
                const Color(0xFF5D4037),
              ],
      ).createShader(trunkRect.outerRect);

    canvas.drawRRect(trunkRect, trunkPaint);

    // 나뭇가지
    final branchPaint = Paint()
      ..color = isNight ? const Color(0xFF3E2723) : const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(centerX - 2, size.height * 0.55),
      Offset(centerX - size.width * 0.2, size.height * 0.45),
      branchPaint,
    );
    canvas.drawLine(
      Offset(centerX + 2, size.height * 0.5),
      Offset(centerX + size.width * 0.22, size.height * 0.42),
      branchPaint,
    );

    // 나뭇잎 뭉치들 (여러 층) - 밤에는 어두운 색상
    final leafColors = isNight
        ? [
            const Color(0xFF0D3B0D),
            const Color(0xFF1A4D1A),
            const Color(0xFF1E5631),
            const Color(0xFF2D6A4F),
            const Color(0xFF2D6A4F),
            const Color(0xFF40916C),
          ]
        : [
            const Color(0xFF1B5E20),
            const Color(0xFF2E7D32),
            const Color(0xFF388E3C),
            const Color(0xFF43A047),
            const Color(0xFF4CAF50),
            const Color(0xFF66BB6A),
          ];

    _drawLeafCluster(
      canvas,
      size,
      centerX,
      size.height * 0.35,
      size.width * 0.45,
      leafColors[0],
    );
    _drawLeafCluster(
      canvas,
      size,
      centerX - size.width * 0.15,
      size.height * 0.28,
      size.width * 0.35,
      leafColors[1],
    );
    _drawLeafCluster(
      canvas,
      size,
      centerX + size.width * 0.18,
      size.height * 0.3,
      size.width * 0.32,
      leafColors[2],
    );
    _drawLeafCluster(
      canvas,
      size,
      centerX,
      size.height * 0.18,
      size.width * 0.38,
      leafColors[3],
    );
    _drawLeafCluster(
      canvas,
      size,
      centerX - size.width * 0.1,
      size.height * 0.12,
      size.width * 0.28,
      leafColors[4],
    );
    _drawLeafCluster(
      canvas,
      size,
      centerX + size.width * 0.12,
      size.height * 0.1,
      size.width * 0.25,
      leafColors[5],
    );

    // 하이라이트 (빛 받는 부분) - 밤에는 달빛
    if (!isNight) {
      final highlightPaint = Paint()
        ..color = const Color(0xFF81C784).withValues(alpha: 0.6)
        ..style = PaintingStyle.fill;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(centerX + size.width * 0.08, size.height * 0.15),
          width: size.width * 0.15,
          height: size.height * 0.08,
        ),
        highlightPaint,
      );
    }
  }

  void _drawLeafCluster(
    Canvas canvas,
    Size size,
    double cx,
    double cy,
    double radius,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 메인 원
    canvas.drawCircle(Offset(cx, cy), radius, paint);

    // 주변 작은 원들로 자연스러운 형태
    final offsets = [
      Offset(radius * 0.6, -radius * 0.3),
      Offset(-radius * 0.5, -radius * 0.4),
      Offset(radius * 0.4, radius * 0.5),
      Offset(-radius * 0.6, radius * 0.3),
    ];

    for (var off in offsets) {
      canvas.drawCircle(Offset(cx + off.dx, cy + off.dy), radius * 0.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 장식된 땅 그리기 (지층 + 장식)
class _DecoratedGroundPainter extends CustomPainter {
  final bool isNight;
  final double scrollOffset;

  _DecoratedGroundPainter({this.isNight = false, this.scrollOffset = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);

    // 지층 색상
    final topSoilColor = isNight
        ? const Color(0xFF33691E)
        : const Color(0xFF558B2F);
    final midSoilColor = isNight
        ? const Color(0xFF5D4037)
        : const Color(0xFF795548);
    final deepSoilColor = isNight
        ? const Color(0xFF3E2723)
        : const Color(0xFF5D4037);
    final rockColor = isNight
        ? const Color(0xFF424242)
        : const Color(0xFF616161);

    // 1. 맨 아래 - 바위/자갈 층
    final rockLayerPaint = Paint()..color = rockColor;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.75, size.width, size.height * 0.25),
      rockLayerPaint,
    );

    // 바위층에 자갈 텍스처
    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final y = size.height * 0.75 + random.nextDouble() * size.height * 0.25;
      final radius = 3.0 + random.nextDouble() * 8;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: radius * 1.3,
          height: radius,
        ),
        Paint()
          ..color = Color.lerp(
            rockColor,
            Colors.grey,
            random.nextDouble() * 0.3,
          )!,
      );
    }

    // 2. 중간 - 진한 흙 층
    final deepSoilPaint = Paint()..color = deepSoilColor;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.45, size.width, size.height * 0.35),
      deepSoilPaint,
    );

    // 진한 흙층에 뿌리와 돌멩이
    _drawRoots(canvas, size, random);
    _drawSmallRocks(
      canvas,
      size,
      random,
      size.height * 0.45,
      size.height * 0.35,
    );

    // 3. 중상단 - 흙 층
    final midSoilPaint = Paint()..color = midSoilColor;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.15, size.width, size.height * 0.35),
      midSoilPaint,
    );

    // 흙층에 작은 돌과 지렁이
    _drawSmallRocks(
      canvas,
      size,
      random,
      size.height * 0.15,
      size.height * 0.3,
    );
    _drawWorms(canvas, size, random);

    // 4. 맨 위 - 잔디/표토 층
    final topSoilPaint = Paint()..color = topSoilColor;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.2),
      topSoilPaint,
    );

    // 잔디 그리기
    _drawGrass(canvas, size, random);

    // 땅 위 장식 (꽃, 버섯, 돌)
    _drawSurfaceDecorations(canvas, size, random);
  }

  void _drawGrass(Canvas canvas, Size size, math.Random random) {
    final grassColors = isNight
        ? [
            const Color(0xFF2D6A4F),
            const Color(0xFF1E5631),
            const Color(0xFF0D3B0D),
          ]
        : [
            const Color(0xFF66BB6A),
            const Color(0xFF43A047),
            const Color(0xFF2E7D32),
          ];

    for (int layer = 0; layer < 3; layer++) {
      final grassPaint = Paint()
        ..color = grassColors[layer]
        ..style = PaintingStyle.fill;

      for (double x = layer * 2.0; x < size.width; x += 4 + layer) {
        final height = 10 + random.nextDouble() * 15 + layer * 3;
        final path = Path();
        path.moveTo(x, 0);
        path.quadraticBezierTo(x + 1.5, -height, x + 3, 0);
        canvas.drawPath(path, grassPaint);
      }
    }
  }

  void _drawRoots(Canvas canvas, Size size, math.Random random) {
    final rootColor = isNight
        ? const Color(0xFF4E342E)
        : const Color(0xFF6D4C41);
    final rootPaint = Paint()
      ..color = rootColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    // 여러 뿌리 그리기
    for (int i = 0; i < 8; i++) {
      final startX = random.nextDouble() * size.width;
      final startY =
          size.height * 0.2 + random.nextDouble() * size.height * 0.1;

      final path = Path();
      path.moveTo(startX, startY);

      double x = startX;
      double y = startY;

      for (int j = 0; j < 4; j++) {
        x += (random.nextDouble() - 0.5) * 30;
        y += 15 + random.nextDouble() * 20;
        path.lineTo(x, y);

        // 가지 뿌리
        if (random.nextDouble() > 0.5) {
          final branchPath = Path();
          branchPath.moveTo(x, y);
          branchPath.lineTo(
            x + (random.nextDouble() - 0.5) * 20,
            y + 10 + random.nextDouble() * 15,
          );
          canvas.drawPath(branchPath, rootPaint..strokeWidth = 1);
        }
      }
      canvas.drawPath(path, rootPaint..strokeWidth = 2);
    }
  }

  void _drawSmallRocks(
    Canvas canvas,
    Size size,
    math.Random random,
    double startY,
    double height,
  ) {
    for (int i = 0; i < 15; i++) {
      final x = random.nextDouble() * size.width;
      final y = startY + random.nextDouble() * height;
      final rockSize = 2.0 + random.nextDouble() * 5;

      final rockPaint = Paint()
        ..color = Color.lerp(
          isNight ? const Color(0xFF5D4037) : const Color(0xFF8D6E63),
          Colors.grey,
          random.nextDouble() * 0.4,
        )!;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: rockSize * 1.2,
          height: rockSize,
        ),
        rockPaint,
      );
    }
  }

  void _drawWorms(Canvas canvas, Size size, math.Random random) {
    final wormColor = isNight
        ? const Color(0xFFBCAAA4)
        : const Color(0xFFD7CCC8);

    for (int i = 0; i < 4; i++) {
      final startX = random.nextDouble() * size.width;
      final startY =
          size.height * 0.25 + random.nextDouble() * size.height * 0.2;

      final path = Path();
      path.moveTo(startX, startY);

      // 구불구불한 지렁이 모양
      double x = startX;
      double y = startY;
      for (int j = 0; j < 3; j++) {
        final cp1x = x + 5;
        final cp1y = y + (j % 2 == 0 ? 3 : -3);
        x += 10;
        path.quadraticBezierTo(cp1x, cp1y, x, y);
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = wormColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawSurfaceDecorations(Canvas canvas, Size size, math.Random random) {
    // 꽃 그리기
    _drawFlowers(canvas, size, random);

    // 버섯 그리기
    _drawMushrooms(canvas, size, random);

    // 땅 위 돌멩이
    _drawSurfaceRocks(canvas, size, random);
  }

  void _drawFlowers(Canvas canvas, Size size, math.Random random) {
    final flowerColors = [
      const Color(0xFFE91E63),
      const Color(0xFFFFEB3B),
      const Color(0xFF9C27B0),
      const Color(0xFFFF5722),
    ];

    // 스크롤 오프셋 적용 (꽃 위치가 스크롤에 따라 이동)
    final scrollSpeed = 0.8;
    final totalWidth = size.width * 2;

    for (int i = 0; i < 10; i++) {
      // 고정된 시드로 일관된 위치
      final flowerRandom = math.Random(42 + i * 7);
      double baseX = flowerRandom.nextDouble() * totalWidth;

      // 스크롤 오프셋 적용
      double x = baseX - (scrollOffset * size.width * scrollSpeed) % totalWidth;
      if (x < -30) x += totalWidth;
      if (x > size.width + 30) continue;

      final y = -5 - flowerRandom.nextDouble() * 10;
      final flowerColor =
          flowerColors[flowerRandom.nextInt(flowerColors.length)];

      // 줄기
      canvas.drawLine(
        Offset(x, y),
        Offset(x, y + 15),
        Paint()
          ..color = const Color(0xFF4CAF50)
          ..strokeWidth = 2,
      );

      // 꽃잎
      for (int p = 0; p < 5; p++) {
        final angle = (p / 5) * 2 * math.pi;
        final petalX = x + math.cos(angle) * 5;
        final petalY = y + math.sin(angle) * 5;
        canvas.drawCircle(
          Offset(petalX, petalY),
          3,
          Paint()..color = flowerColor,
        );
      }
      // 꽃 중심
      canvas.drawCircle(Offset(x, y), 2, Paint()..color = Colors.yellow);
    }
  }

  void _drawMushrooms(Canvas canvas, Size size, math.Random random) {
    // 스크롤 오프셋 적용
    final scrollSpeed = 0.8;
    final totalWidth = size.width * 2;

    for (int i = 0; i < 5; i++) {
      final mushRandom = math.Random(100 + i * 13);
      double baseX = mushRandom.nextDouble() * totalWidth;

      double x = baseX - (scrollOffset * size.width * scrollSpeed) % totalWidth;
      if (x < -20) x += totalWidth;
      if (x > size.width + 20) continue;

      final y = -2.0;

      // 버섯 줄기
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y + 6), width: 6, height: 10),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFFFF8E1),
      );

      // 버섯 갓
      final capPath = Path();
      capPath.moveTo(x - 10, y);
      capPath.quadraticBezierTo(x, y - 12, x + 10, y);
      capPath.close();

      canvas.drawPath(
        capPath,
        Paint()
          ..color = isNight ? const Color(0xFF8D6E63) : const Color(0xFFE57373),
      );

      // 버섯 점무늬
      canvas.drawCircle(Offset(x - 3, y - 5), 2, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(x + 4, y - 4),
        1.5,
        Paint()..color = Colors.white,
      );
    }
  }

  void _drawSurfaceRocks(Canvas canvas, Size size, math.Random random) {
    for (int i = 0; i < 4; i++) {
      final x = random.nextDouble() * size.width;
      final y = -2 + random.nextDouble() * 5;
      final rockWidth = 8 + random.nextDouble() * 10;
      final rockHeight = 5 + random.nextDouble() * 5;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: rockWidth,
          height: rockHeight,
        ),
        Paint()
          ..color = isNight ? const Color(0xFF757575) : const Color(0xFF9E9E9E),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DecoratedGroundPainter oldDelegate) =>
      oldDelegate.isNight != isNight ||
      oldDelegate.scrollOffset != scrollOffset;
}

// 풀 그리기
class _GrassPainter extends CustomPainter {
  final bool isNight;

  _GrassPainter({this.isNight = false});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);

    // 여러 층의 풀 - 밤에는 어두운 색상
    final colors = isNight
        ? [
            const Color(0xFF2D6A4F),
            const Color(0xFF1E5631),
            const Color(0xFF0D3B0D),
          ]
        : [
            const Color(0xFF66BB6A),
            const Color(0xFF43A047),
            const Color(0xFF2E7D32),
          ];

    for (int layer = 0; layer < 3; layer++) {
      final grassPaint = Paint()
        ..color = colors[layer]
        ..style = PaintingStyle.fill;

      for (double x = layer * 2.0; x < size.width; x += 4 + layer) {
        final height = 8 + random.nextDouble() * 12 + layer * 3;
        final path = Path();
        path.moveTo(x, 0);
        path.quadraticBezierTo(x + 1.5, -height, x + 3, 0);
        canvas.drawPath(path, grassPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GrassPainter oldDelegate) =>
      oldDelegate.isNight != isNight;
}

// 태양 위젯
class _SunWidget extends StatelessWidget {
  final double size;
  final Color color;

  const _SunWidget({required this.size, this.color = const Color(0xFFFFEB3B)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            Color.lerp(color, Colors.orange, 0.3)!,
            Color.lerp(color, Colors.deepOrange, 0.5)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.6),
            blurRadius: 30,
            spreadRadius: 10,
          ),
        ],
      ),
    );
  }
}

// 산 배경 페인터 (부드러운 곡선의 산)
class _MountainPainter extends CustomPainter {
  final Color color;

  _MountainPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // 가장 먼 산 (연한 색)
    _drawMountainLayer(
      canvas,
      size,
      [0.0, 0.15, 0.35, 0.55, 0.75, 0.9, 1.0],
      [0.6, 0.25, 0.5, 0.15, 0.4, 0.2, 0.5],
      color.withValues(alpha: 0.4),
    );

    // 중간 산
    _drawMountainLayer(
      canvas,
      size,
      [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
      [0.7, 0.35, 0.55, 0.25, 0.5, 0.6],
      color.withValues(alpha: 0.6),
    );

    // 가장 앞 산 (진한 색)
    _drawMountainLayer(
      canvas,
      size,
      [0.0, 0.25, 0.5, 0.75, 1.0],
      [0.8, 0.45, 0.7, 0.4, 0.75],
      color.withValues(alpha: 0.8),
    );

    // 산에 나무 실루엣 추가
    _drawTreeSilhouettes(canvas, size);
  }

  void _drawMountainLayer(
    Canvas canvas,
    Size size,
    List<double> xPoints,
    List<double> yPoints,
    Color layerColor,
  ) {
    final paint = Paint()
      ..color = layerColor
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);

    // 부드러운 곡선으로 산 그리기
    for (int i = 0; i < xPoints.length; i++) {
      if (i == 0) {
        path.lineTo(xPoints[i] * size.width, yPoints[i] * size.height);
      } else {
        final prevX = xPoints[i - 1] * size.width;
        final prevY = yPoints[i - 1] * size.height;
        final currX = xPoints[i] * size.width;
        final currY = yPoints[i] * size.height;
        final midX = (prevX + currX) / 2;

        path.quadraticBezierTo(prevX, prevY, midX, (prevY + currY) / 2);
        if (i == xPoints.length - 1) {
          path.quadraticBezierTo(midX, (prevY + currY) / 2, currX, currY);
        }
      }
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  void _drawTreeSilhouettes(Canvas canvas, Size size) {
    final treePaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // 산 위에 작은 나무 실루엣들
    final treePositions = [0.1, 0.25, 0.4, 0.55, 0.7, 0.85];
    for (var xPos in treePositions) {
      final x = xPos * size.width;
      final baseY = size.height * 0.7;
      final treeHeight = size.height * 0.12;

      final treePath = Path();
      treePath.moveTo(x, baseY);
      treePath.lineTo(x - 8, baseY);
      treePath.lineTo(x, baseY - treeHeight);
      treePath.lineTo(x + 8, baseY);
      treePath.close();

      canvas.drawPath(treePath, treePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MountainPainter oldDelegate) =>
      oldDelegate.color != color;
}

// 꽃 위젯 (더 예쁜 꽃)
class _FlowerWidget extends StatelessWidget {
  final Color color;
  final double size;

  const _FlowerWidget({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.8),
      painter: _FlowerPainter(color: color),
    );
  }
}

class _FlowerPainter extends CustomPainter {
  final Color color;

  _FlowerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final flowerCenterY = size.height * 0.25;

    // 줄기 (곡선)
    final stemPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final stemPath = Path();
    stemPath.moveTo(centerX, size.height);
    stemPath.quadraticBezierTo(
      centerX + 3,
      size.height * 0.6,
      centerX,
      flowerCenterY + size.width * 0.2,
    );
    canvas.drawPath(stemPath, stemPaint);

    // 잎사귀
    final leafPaint = Paint()
      ..color = const Color(0xFF66BB6A)
      ..style = PaintingStyle.fill;

    // 왼쪽 잎
    final leftLeafPath = Path();
    leftLeafPath.moveTo(centerX - 1, size.height * 0.65);
    leftLeafPath.quadraticBezierTo(
      centerX - 10,
      size.height * 0.6,
      centerX - 6,
      size.height * 0.55,
    );
    leftLeafPath.quadraticBezierTo(
      centerX - 4,
      size.height * 0.58,
      centerX - 1,
      size.height * 0.65,
    );
    canvas.drawPath(leftLeafPath, leafPaint);

    // 오른쪽 잎
    final rightLeafPath = Path();
    rightLeafPath.moveTo(centerX + 1, size.height * 0.75);
    rightLeafPath.quadraticBezierTo(
      centerX + 10,
      size.height * 0.7,
      centerX + 6,
      size.height * 0.65,
    );
    rightLeafPath.quadraticBezierTo(
      centerX + 4,
      size.height * 0.68,
      centerX + 1,
      size.height * 0.75,
    );
    canvas.drawPath(rightLeafPath, leafPaint);

    // 꽃잎들 (타원형으로 더 자연스럽게)
    final petalPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final lighterPetalPaint = Paint()
      ..color = Color.lerp(color, Colors.white, 0.3)!
      ..style = PaintingStyle.fill;

    final center = Offset(centerX, flowerCenterY);
    final petalLength = size.width * 0.4;
    final petalWidth = size.width * 0.22;

    for (int i = 0; i < 5; i++) {
      final angle = (i * 72 - 90) * math.pi / 180;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      // 외부 꽃잎
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -petalLength * 0.5),
          width: petalWidth,
          height: petalLength,
        ),
        petalPaint,
      );

      // 꽃잎 하이라이트
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-petalWidth * 0.15, -petalLength * 0.4),
          width: petalWidth * 0.3,
          height: petalLength * 0.4,
        ),
        lighterPetalPaint,
      );

      canvas.restore();
    }

    // 꽃 중심 (그라데이션)
    final centerRadius = size.width * 0.15;
    final centerGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFEB3B),
          const Color(0xFFFFC107),
          const Color(0xFFFF9800),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: centerRadius));

    canvas.drawCircle(center, centerRadius, centerGradient);

    // 중심 점들 (꽃술)
    final dotPaint = Paint()
      ..color = const Color(0xFFE65100)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      final dotAngle = (i * 72) * math.pi / 180;
      final dotX = center.dx + centerRadius * 0.5 * math.cos(dotAngle);
      final dotY = center.dy + centerRadius * 0.5 * math.sin(dotAngle);
      canvas.drawCircle(Offset(dotX, dotY), 1.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FlowerPainter oldDelegate) =>
      oldDelegate.color != color;
}

// 무지개 페인터 (진화 이펙트)
class _RainbowPainter extends CustomPainter {
  final double progress;
  final double opacity;

  _RainbowPainter({required this.progress, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0) return;

    final center = Offset(size.width / 2, size.height + 100);
    final maxRadius = size.width * 1.2;

    // 무지개 색상들
    final rainbowColors = [
      const Color(0xFFFF0000), // 빨강
      const Color(0xFFFF7F00), // 주황
      const Color(0xFFFFFF00), // 노랑
      const Color(0xFF00FF00), // 초록
      const Color(0xFF0000FF), // 파랑
      const Color(0xFF4B0082), // 남색
      const Color(0xFF9400D3), // 보라
    ];

    // 무지개가 위로 올라오는 효과
    final animatedRadius = maxRadius * (0.3 + progress * 0.7);

    // 각 무지개 띠 그리기
    for (int i = rainbowColors.length - 1; i >= 0; i--) {
      final bandRadius = animatedRadius - (i * 20);
      if (bandRadius > 0) {
        final paint = Paint()
          ..color = rainbowColors[i].withValues(alpha: opacity * 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22;

        canvas.drawArc(
          Rect.fromCircle(center: center, radius: bandRadius),
          math.pi,
          math.pi,
          false,
          paint,
        );
      }
    }

    // 반짝이 효과 (별)
    if (progress > 0.3) {
      final sparkleOpacity = ((progress - 0.3) / 0.7) * opacity;
      final sparklePaint = Paint()
        ..color = Colors.white.withValues(alpha: sparkleOpacity * 0.8);

      final sparklePositions = [
        Offset(size.width * 0.2, size.height * 0.3),
        Offset(size.width * 0.8, size.height * 0.25),
        Offset(size.width * 0.15, size.height * 0.5),
        Offset(size.width * 0.85, size.height * 0.45),
        Offset(size.width * 0.5, size.height * 0.15),
        Offset(size.width * 0.35, size.height * 0.2),
        Offset(size.width * 0.65, size.height * 0.35),
      ];

      for (var pos in sparklePositions) {
        // 별 모양
        _drawSparkle(canvas, pos, 8 + (progress * 4), sparklePaint);
      }
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2) - (math.pi / 4);
      final outerX = center.dx + size * math.cos(angle);
      final outerY = center.dy + size * math.sin(angle);
      final innerAngle = angle + math.pi / 4;
      final innerX = center.dx + (size * 0.3) * math.cos(innerAngle);
      final innerY = center.dy + (size * 0.3) * math.sin(innerAngle);

      if (i == 0) {
        path.moveTo(outerX, outerY);
      } else {
        path.lineTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RainbowPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.opacity != opacity;
}

/// 배경 테마 데이터 클래스
class _BackgroundTheme {
  final List<Color> skyColors;
  final Color mountainColor;
  final List<Color> groundColors;
  final bool isNight;
  final Color sunOrMoonColor;
  final bool isSunset;

  _BackgroundTheme({
    required this.skyColors,
    required this.mountainColor,
    required this.groundColors,
    required this.isNight,
    required this.sunOrMoonColor,
    this.isSunset = false,
  });
}

/// 달 위젯 (밤하늘용)
class _MoonWidget extends StatelessWidget {
  final double size;

  const _MoonWidget({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [
            Color(0xFFF5F5DC), // 베이지
            Color(0xFFE0E0E0), // 연한 회색
            Color(0xFFBDBDBD), // 회색
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.4),
            blurRadius: 40,
            spreadRadius: 15,
          ),
        ],
      ),
      child: CustomPaint(painter: _MoonCraterPainter()),
    );
  }
}

/// 달 크레이터 페인터
class _MoonCraterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final craterPaint = Paint()
      ..color = const Color(0xFFBDBDBD).withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // 크레이터들
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.3),
      size.width * 0.12,
      craterPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.6, size.height * 0.5),
      size.width * 0.08,
      craterPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.7),
      size.width * 0.1,
      craterPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.25),
      size.width * 0.06,
      craterPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 석양 태양 위젯
class _SunsetSunWidget extends StatelessWidget {
  final double size;

  const _SunsetSunWidget({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Color(0xFFFFEB3B), // 노랑
            Color(0xFFFF9800), // 오렌지
            Color(0xFFFF5722), // 진한 오렌지
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.6),
            blurRadius: 50,
            spreadRadius: 20,
          ),
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.3),
            blurRadius: 80,
            spreadRadius: 30,
          ),
        ],
      ),
    );
  }
}

/// 반짝이는 별 위젯
class _TwinklingStarWidget extends StatefulWidget {
  final double size;

  const _TwinklingStarWidget({required this.size});

  @override
  State<_TwinklingStarWidget> createState() => _TwinklingStarWidgetState();
}

class _TwinklingStarWidgetState extends State<_TwinklingStarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: _animation.value),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: _animation.value * 0.8),
                blurRadius: widget.size * 2,
                spreadRadius: widget.size * 0.5,
              ),
              BoxShadow(
                color: Colors.lightBlueAccent.withValues(
                  alpha: _animation.value * 0.4,
                ),
                blurRadius: widget.size * 3,
                spreadRadius: widget.size,
              ),
            ],
          ),
        );
      },
    );
  }
}
