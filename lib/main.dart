import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import 'models/game_state.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 세로 모드 고정
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // 전체 화면 모드
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const BeetleMathAdventure());
}

class BeetleMathAdventure extends StatelessWidget {
  const BeetleMathAdventure({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final gameState = GameState();
        // 갤러리 데이터 로드
        gameState.loadGalleryData();
        return gameState;
      },
      child: MaterialApp(
        title: 'Beetle Math Adventure',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4CAF50),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF0D0D2B),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
