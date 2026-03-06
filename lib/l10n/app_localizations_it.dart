// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Scarabeo: Avventura Matematica';

  @override
  String get titleBeetle => 'Scarabeo';

  @override
  String get titleMathAdventure => 'Avventura Matematica';

  @override
  String get startGame => 'Inizia';

  @override
  String get worldTravelGallery => 'Galleria di Viaggi';

  @override
  String get howToPlay => 'Come Giocare';

  @override
  String get howToPlayShort =>
      'Tocca per saltare · Frutto→Problema · Raccogli e evolvi!';

  @override
  String get howToPlayLong =>
      'Tocca per saltare · Mangia frutta per un problema di matematica\nGiusto +frutto · Sbagliato -frutto · Raccogli e evolvi!';

  @override
  String get evolutionStages => 'Fasi dell\'Evoluzione';

  @override
  String get evolutionBaby => 'Larva';

  @override
  String get evolutionYoung => 'Giovane Scarabeo';

  @override
  String get evolutionAdult => 'Scarabeo';

  @override
  String get evolutionGolden => 'Scarabeo d\'Oro';

  @override
  String get evolutionLegendary => 'Scarabeo Leggendario';

  @override
  String get evolutionBabyShort => 'Larva';

  @override
  String get evolutionYoungShort => 'Giovane';

  @override
  String get evolutionAdultShort => 'Adulto';

  @override
  String get evolutionGoldenShort => 'Oro';

  @override
  String get evolutionLegendaryShort => 'Leggenda';

  @override
  String get helloIAmBabyLarva => 'Ciao! Sono una piccola larva!';

  @override
  String get whatIsYourName => 'Come ti chiami?';

  @override
  String get enterYourName => 'Scrivi il tuo nome!';

  @override
  String get niceToMeetYou => 'Piacere di conoscerti!';

  @override
  String welcomePlayer(String name) {
    return '$name, piacere di conoscerti!';
  }

  @override
  String get letsGoOnAdventure => 'Partiamo per un\'avventura insieme!';

  @override
  String get solveMathToGrow =>
      'Risolvi problemi di matematica per farmi crescere!';

  @override
  String get startAdventure => 'Inizia l\'Avventura!';

  @override
  String get fartSound => 'Puf!';

  @override
  String nextEvolutionCount(int count) {
    return '$count per la prossima evoluzione';
  }

  @override
  String get maxEvolution => 'Evoluzione Massima!';

  @override
  String get correct => 'Esatto! 🎉';

  @override
  String get wrong => 'Sbagliato! 😢';

  @override
  String get paused => 'Pausa';

  @override
  String get continueGame => 'Continua';

  @override
  String get goHome => 'Home';

  @override
  String get galleryTitle => '🌍 Galleria di Viaggi';

  @override
  String collectedPhotos(int collected, int total) {
    return 'Foto: $collected / $total';
  }

  @override
  String collectedPieces(int collected, int total) {
    return 'Pezzi: $collected / $total';
  }

  @override
  String get complete => 'Completo!';

  @override
  String get lockedPhotoHint =>
      'Diventa uno Scarabeo Leggendario\nper viaggiare per il mondo!';

  @override
  String thankYouPlayer(String name) {
    return '$name, grazie per aver giocato con me!';
  }

  @override
  String get thankYou => 'Grazie per aver giocato con me!';

  @override
  String get newPhotoAcquired => '🎉 Nuova foto ottenuta! 🎉';

  @override
  String get bonusPhoto => '🎁 Foto bonus! 🎁';

  @override
  String get newPuzzlePieceAcquired => '🧩 Nuovo pezzo di puzzle! 🧩';

  @override
  String get allPuzzlesComplete => '🎉 Tutti i puzzle completi! 🎉';

  @override
  String puzzlePieceProgress(int collected, int total) {
    return '$collected / $total pezzi';
  }

  @override
  String get puzzleComplete => '🎊 Puzzle Completo! 🎊';

  @override
  String get goBackHome => 'Torna alla Home';

  @override
  String get remainingTime => 'Tempo';

  @override
  String get photoParisLocation => 'Parigi, Francia';

  @override
  String get photoParisDescription => 'Davanti alla Torre Eiffel';

  @override
  String get photoTokyoLocation => 'Tokyo, Giappone';

  @override
  String get photoTokyoDescription => 'Sotto i ciliegi in fiore';

  @override
  String get photoNewyorkLocation => 'New York, USA';

  @override
  String get photoNewyorkDescription => 'Con la Statua della Libertà';

  @override
  String get photoSydneyLocation => 'Sydney, Australia';

  @override
  String get photoSydneyDescription => 'All\'Opera House';

  @override
  String get photoRomeLocation => 'Roma, Italia';

  @override
  String get photoRomeDescription => 'Davanti al Colosseo';

  @override
  String get photoCairoLocation => 'Il Cairo, Egitto';

  @override
  String get photoCairoDescription => 'Con le Piramidi';

  @override
  String get photoRioLocation => 'Rio, Brasile';

  @override
  String get photoRioDescription => 'Davanti al Cristo Redentore';

  @override
  String get photoLondonLocation => 'Londra, Regno Unito';

  @override
  String get photoLondonDescription => 'Con il Big Ben';

  @override
  String get settings => 'Impostazioni';

  @override
  String get parentVerification => 'Verifica genitore';

  @override
  String get parentVerificationHint => 'Risolvi il problema';

  @override
  String get solveToAccess => 'Risolvi per accedere';

  @override
  String get verificationFailed => 'Risposta sbagliata';

  @override
  String get requiredFruits => 'Frutti da mangiare';

  @override
  String get fruitsForEnding => 'Frutti per il finale';

  @override
  String get save => 'Salva';

  @override
  String get resetToDefaults => 'Ripristina';

  @override
  String get settingsSaved => 'Impostazioni salvate';

  @override
  String get settingsReset => 'Impostazioni ripristinate';

  @override
  String get stage => 'Fase';
}
