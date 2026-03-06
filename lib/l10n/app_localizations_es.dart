// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Escarabajo: Aventura Matemática';

  @override
  String get titleBeetle => 'Escarabajo';

  @override
  String get titleMathAdventure => 'Aventura Matemática';

  @override
  String get startGame => 'Empezar';

  @override
  String get worldTravelGallery => 'Galería de Viajes';

  @override
  String get howToPlay => 'Cómo Jugar';

  @override
  String get howToPlayShort =>
      'Toca para saltar · Fruta→Problema · ¡Recoge y evoluciona!';

  @override
  String get howToPlayLong =>
      'Toca para saltar · Come fruta para resolver mates\nAcierto +fruta · Error -fruta · ¡Recoge y evoluciona!';

  @override
  String get evolutionStages => 'Etapas de Evolución';

  @override
  String get evolutionBaby => 'Larva';

  @override
  String get evolutionYoung => 'Escarabajo Joven';

  @override
  String get evolutionAdult => 'Escarabajo';

  @override
  String get evolutionGolden => 'Escarabajo Dorado';

  @override
  String get evolutionLegendary => 'Escarabajo Legendario';

  @override
  String get evolutionBabyShort => 'Larva';

  @override
  String get evolutionYoungShort => 'Joven';

  @override
  String get evolutionAdultShort => 'Adulto';

  @override
  String get evolutionGoldenShort => 'Dorado';

  @override
  String get evolutionLegendaryShort => 'Leyenda';

  @override
  String get helloIAmBabyLarva => '¡Hola! ¡Soy una pequeña larva!';

  @override
  String get whatIsYourName => '¿Cómo te llamas?';

  @override
  String get enterYourName => '¡Escribe tu nombre!';

  @override
  String get niceToMeetYou => '¡Encantado!';

  @override
  String welcomePlayer(String name) {
    return '¡$name, encantado de conocerte!';
  }

  @override
  String get letsGoOnAdventure => '¡Vamos a una aventura juntos!';

  @override
  String get solveMathToGrow =>
      '¡Resuelve problemas de mates para ayudarme a crecer!';

  @override
  String get startAdventure => '¡Comenzar Aventura!';

  @override
  String get fartSound => '¡Puf!';

  @override
  String nextEvolutionCount(int count) {
    return '$count más para evolucionar';
  }

  @override
  String get maxEvolution => '¡Evolución Máxima!';

  @override
  String get correct => '¡Correcto! 🎉';

  @override
  String get wrong => '¡Incorrecto! 😢';

  @override
  String get paused => 'Pausa';

  @override
  String get continueGame => 'Continuar';

  @override
  String get goHome => 'Inicio';

  @override
  String get galleryTitle => '🌍 Galería de Viajes';

  @override
  String collectedPhotos(int collected, int total) {
    return 'Fotos: $collected / $total';
  }

  @override
  String collectedPieces(int collected, int total) {
    return 'Piezas: $collected / $total';
  }

  @override
  String get complete => '¡Completo!';

  @override
  String get lockedPhotoHint =>
      '¡Conviértete en Escarabajo Legendario\npara viajar por el mundo!';

  @override
  String thankYouPlayer(String name) {
    return '¡$name, gracias por jugar conmigo!';
  }

  @override
  String get thankYou => '¡Gracias por jugar conmigo!';

  @override
  String get newPhotoAcquired => '🎉 ¡Nueva foto obtenida! 🎉';

  @override
  String get bonusPhoto => '🎁 ¡Foto bonus! 🎁';

  @override
  String get newPuzzlePieceAcquired => '🧩 ¡Nueva pieza de puzzle! 🧩';

  @override
  String get allPuzzlesComplete => '🎉 ¡Todos los puzzles completos! 🎉';

  @override
  String puzzlePieceProgress(int collected, int total) {
    return '$collected / $total piezas';
  }

  @override
  String get puzzleComplete => '🎊 ¡Puzzle Completo! 🎊';

  @override
  String get goBackHome => 'Volver al Inicio';

  @override
  String get remainingTime => 'Tiempo';

  @override
  String get photoParisLocation => 'París, Francia';

  @override
  String get photoParisDescription => 'Frente a la Torre Eiffel';

  @override
  String get photoTokyoLocation => 'Tokio, Japón';

  @override
  String get photoTokyoDescription => 'Bajo los cerezos en flor';

  @override
  String get photoNewyorkLocation => 'Nueva York, EE.UU.';

  @override
  String get photoNewyorkDescription => 'Con la Estatua de la Libertad';

  @override
  String get photoSydneyLocation => 'Sídney, Australia';

  @override
  String get photoSydneyDescription => 'En la Ópera de Sídney';

  @override
  String get photoRomeLocation => 'Roma, Italia';

  @override
  String get photoRomeDescription => 'Frente al Coliseo';

  @override
  String get photoCairoLocation => 'El Cairo, Egipto';

  @override
  String get photoCairoDescription => 'Con las Pirámides';

  @override
  String get photoRioLocation => 'Río, Brasil';

  @override
  String get photoRioDescription => 'Frente al Cristo Redentor';

  @override
  String get photoLondonLocation => 'Londres, Reino Unido';

  @override
  String get photoLondonDescription => 'Con el Big Ben';

  @override
  String get settings => 'Ajustes';

  @override
  String get parentVerification => 'Verificación de padres';

  @override
  String get parentVerificationHint => 'Resuelve el problema';

  @override
  String get solveToAccess => 'Resuelve para acceder';

  @override
  String get verificationFailed => 'Respuesta incorrecta';

  @override
  String get requiredFruits => 'Frutas a comer';

  @override
  String get fruitsForEnding => 'Frutas para el final';

  @override
  String get save => 'Guardar';

  @override
  String get resetToDefaults => 'Restablecer';

  @override
  String get settingsSaved => 'Ajustes guardados';

  @override
  String get settingsReset => 'Ajustes restablecidos';

  @override
  String get stage => 'Etapa';
}
