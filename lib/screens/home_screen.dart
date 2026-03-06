import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import 'dart:math' as math;
import '../models/game_state.dart';
import '../widgets/beetle_character.dart';
import '../helpers/localization_helper.dart';
import 'game_screen.dart';
import 'gallery_screen.dart';
import 'opening_screen.dart';
import 'settings_screen.dart';
import '../services/sound_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _sparkleController;
  late AnimationController _titleController;
  late Animation<double> _sparkleAnimation;
  late Animation<double> _titleScaleAnimation;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();

    // BGM 시작
    _soundService.init().then((_) {
      _soundService.playBgm();
    });

    // 반짝이 애니메이션
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _sparkleAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_sparkleController);

    // 타이틀 애니메이션
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _titleScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeInOut),
    );
  }

  void _showParentVerification(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const ParentVerificationDialog(),
    );
    if (result == true && mounted) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const SettingsScreen()));
    }
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a237e), Color(0xFF4a148c), Color(0xFF880e4f)],
          ),
        ),
        child: Stack(
          children: [
            // 반짝이는 별 배경
            ..._buildStars(),

            // 메인 콘텐츠
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: isSmallScreen ? 10 : 20,
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: GestureDetector(
                        onTap: () => _showParentVerification(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.settings,
                            color: Colors.amber.shade300,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    _buildTitle(isSmallScreen),
                    SizedBox(height: isSmallScreen ? 15 : 25),

                    // 장수풍뎅이 캐릭터 (전설의 풍뎅이)
                    BeetleCharacter(
                      evolution: BeetleEvolution.legendary,
                      size: isSmallScreen ? 100 : 120,
                    ),
                    SizedBox(height: isSmallScreen ? 20 : 30),

                    // 게임 시작 버튼
                    _buildStartButton(context, isSmallScreen),

                    SizedBox(height: isSmallScreen ? 10 : 15),

                    // 갤러리 버튼
                    _buildGalleryButton(context, isSmallScreen),

                    SizedBox(height: isSmallScreen ? 10 : 15),

                    // 게임 설명 (간결하게)
                    _buildCompactInfo(isSmallScreen),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStars() {
    final random = math.Random(42);
    return List.generate(25, (index) {
      return AnimatedBuilder(
        animation: _sparkleAnimation,
        builder: (context, child) {
          final delay = random.nextDouble();
          final opacity =
              ((math.sin((_sparkleAnimation.value + delay) * 2 * math.pi) + 1) /
                  2 *
                  0.7) +
              0.3;
          return Positioned(
            left: random.nextDouble() * MediaQuery.of(context).size.width,
            top: random.nextDouble() * MediaQuery.of(context).size.height,
            child: Opacity(
              opacity: opacity,
              child: Icon(
                Icons.star,
                color: Colors.white,
                size: 6 + random.nextDouble() * 10,
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildTitle(bool isSmallScreen) {
    return AnimatedBuilder(
      animation: _titleScaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _titleScaleAnimation.value,
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color(0xFFFFD700),
                    Color(0xFFFFA500),
                    Color(0xFFFFD700),
                  ],
                ).createShader(bounds),
                child: Text(
                  AppLocalizations.of(context)!.titleBeetle,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 36 : 44,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.withValues(alpha: 0.3),
                      Colors.orange.withValues(alpha: 0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.amber.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.titleMathAdventure,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 24 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 3,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStartButton(BuildContext context, bool isSmallScreen) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const OpeningScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOut,
                        ),
                      ),
                      child: child,
                    ),
                  );
                },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 40 : 50,
          vertical: isSmallScreen ? 14 : 18,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00E676), Color(0xFF00C853)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E676).withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: isSmallScreen ? 28 : 32,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              AppLocalizations.of(context)!.startGame,
              style: TextStyle(
                fontSize: isSmallScreen ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGalleryButton(BuildContext context, bool isSmallScreen) {
    return Consumer<GameState>(
      builder: (context, gameState, child) {
        final collected = gameState.totalCollectedPieces;
        final total = gameState.totalPieces;

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const GalleryScreen()),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 24 : 30,
              vertical: isSmallScreen ? 10 : 12,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gameState.isGalleryComplete
                    ? [const Color(0xFFFFD700), const Color(0xFFFFA500)]
                    : [const Color(0xFF7C4DFF), const Color(0xFF536DFE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color:
                      (gameState.isGalleryComplete
                              ? const Color(0xFFFFD700)
                              : const Color(0xFF7C4DFF))
                          .withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  gameState.isGalleryComplete
                      ? Icons.emoji_events
                      : Icons.photo_library,
                  color: Colors.white,
                  size: isSmallScreen ? 20 : 24,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.worldTravelGallery,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$collected/$total',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 11 : 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompactInfo(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 게임 방법
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.gamepad_outlined,
                  color: Colors.amber.shade300,
                  size: isSmallScreen ? 16 : 20,
                ),
                const SizedBox(width: 6),
                Text(
                  AppLocalizations.of(context)!.howToPlay,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade300,
                  ),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 4 : 10),
            Text(
              isSmallScreen
                  ? AppLocalizations.of(context)!.howToPlayShort
                  : AppLocalizations.of(context)!.howToPlayLong,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isSmallScreen ? 11 : 14,
                color: Colors.white70,
                height: 1.3,
              ),
            ),
            SizedBox(height: isSmallScreen ? 8 : 15),
            // 진화 단계
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.stars,
                  color: Colors.amber.shade300,
                  size: isSmallScreen ? 14 : 18,
                ),
                const SizedBox(width: 6),
                Text(
                  AppLocalizations.of(context)!.evolutionStages,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade300,
                  ),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 4 : 8),
            Consumer<GameState>(
              builder: (context, gameState, child) {
                final thresholds = gameState.evolutionThresholds;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: BeetleEvolution.values.map((evolution) {
                    return _buildMiniEvolutionWithCharacter(
                      getEvolutionShortName(
                        evolution,
                        AppLocalizations.of(context)!,
                      ),
                      '${thresholds[evolution] ?? 0}',
                      evolution,
                      isSmallScreen,
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniEvolutionWithCharacter(
    String name,
    String coins,
    BeetleEvolution evolution,
    bool isSmallScreen,
  ) {
    final size = isSmallScreen ? 32.0 : 45.0;
    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: BeetleCharacter(evolution: evolution, size: size),
        ),
        SizedBox(height: isSmallScreen ? 2 : 4),
        Text(
          name,
          style: TextStyle(
            fontSize: isSmallScreen ? 8 : 10,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          coins,
          style: TextStyle(
            fontSize: isSmallScreen ? 7 : 9,
            color: Colors.amber.shade200,
          ),
        ),
      ],
    );
  }
}
