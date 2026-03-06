// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Käfer Mathe-Abenteuer';

  @override
  String get titleBeetle => 'Käfer';

  @override
  String get titleMathAdventure => 'Mathe-Abenteuer';

  @override
  String get startGame => 'Spiel starten';

  @override
  String get worldTravelGallery => 'Weltreise-Galerie';

  @override
  String get howToPlay => 'Spielanleitung';

  @override
  String get howToPlayShort =>
      'Tippen zum Springen · Frucht→Aufgabe · Sammeln & entwickeln!';

  @override
  String get howToPlayLong =>
      'Tippen zum Springen · Frucht essen für Matheaufgabe\nRichtig +Frucht · Falsch -Frucht · Sammeln & entwickeln!';

  @override
  String get evolutionStages => 'Entwicklungsstufen';

  @override
  String get evolutionBaby => 'Larve';

  @override
  String get evolutionYoung => 'Junger Käfer';

  @override
  String get evolutionAdult => 'Käfer';

  @override
  String get evolutionGolden => 'Goldener Käfer';

  @override
  String get evolutionLegendary => 'Legendärer Käfer';

  @override
  String get evolutionBabyShort => 'Larve';

  @override
  String get evolutionYoungShort => 'Jung';

  @override
  String get evolutionAdultShort => 'Erwachsen';

  @override
  String get evolutionGoldenShort => 'Gold';

  @override
  String get evolutionLegendaryShort => 'Legende';

  @override
  String get helloIAmBabyLarva => 'Hallo! Ich bin eine kleine Larve!';

  @override
  String get whatIsYourName => 'Wie heißt du?';

  @override
  String get enterYourName => 'Gib deinen Namen ein!';

  @override
  String get niceToMeetYou => 'Freut mich!';

  @override
  String welcomePlayer(String name) {
    return '$name, freut mich dich kennenzulernen!';
  }

  @override
  String get letsGoOnAdventure => 'Lass uns zusammen auf Abenteuer gehen!';

  @override
  String get solveMathToGrow => 'Löse Matheaufgaben, damit ich wachsen kann!';

  @override
  String get startAdventure => 'Abenteuer starten!';

  @override
  String get fartSound => 'Puff!';

  @override
  String nextEvolutionCount(int count) {
    return 'Noch $count bis zur nächsten Entwicklung';
  }

  @override
  String get maxEvolution => 'Maximale Entwicklung!';

  @override
  String get correct => 'Richtig! 🎉';

  @override
  String get wrong => 'Falsch! 😢';

  @override
  String get paused => 'Pause';

  @override
  String get continueGame => 'Weiter';

  @override
  String get goHome => 'Startseite';

  @override
  String get galleryTitle => '🌍 Weltreise-Galerie';

  @override
  String collectedPhotos(int collected, int total) {
    return 'Gesammelt: $collected / $total';
  }

  @override
  String collectedPieces(int collected, int total) {
    return 'Puzzleteile: $collected / $total';
  }

  @override
  String get complete => 'Komplett!';

  @override
  String get lockedPhotoHint =>
      'Werde ein Legendärer Käfer\num die Welt zu bereisen!';

  @override
  String thankYouPlayer(String name) {
    return '$name, danke fürs Mitspielen!';
  }

  @override
  String get thankYou => 'Danke fürs Mitspielen!';

  @override
  String get newPhotoAcquired => '🎉 Neues Foto erhalten! 🎉';

  @override
  String get bonusPhoto => '🎁 Bonusfoto! 🎁';

  @override
  String get newPuzzlePieceAcquired => '🧩 Neues Puzzleteil! 🧩';

  @override
  String get allPuzzlesComplete => '🎉 Alle Puzzles komplett! 🎉';

  @override
  String puzzlePieceProgress(int collected, int total) {
    return '$collected / $total Teile';
  }

  @override
  String get puzzleComplete => '🎊 Puzzle komplett! 🎊';

  @override
  String get goBackHome => 'Zurück zur Startseite';

  @override
  String get remainingTime => 'Restzeit';

  @override
  String get photoParisLocation => 'Paris, Frankreich';

  @override
  String get photoParisDescription => 'Vor dem Eiffelturm';

  @override
  String get photoTokyoLocation => 'Tokio, Japan';

  @override
  String get photoTokyoDescription => 'Unter den Kirschblüten';

  @override
  String get photoNewyorkLocation => 'New York, USA';

  @override
  String get photoNewyorkDescription => 'Mit der Freiheitsstatue';

  @override
  String get photoSydneyLocation => 'Sydney, Australien';

  @override
  String get photoSydneyDescription => 'Am Opernhaus';

  @override
  String get photoRomeLocation => 'Rom, Italien';

  @override
  String get photoRomeDescription => 'Vor dem Kolosseum';

  @override
  String get photoCairoLocation => 'Kairo, Ägypten';

  @override
  String get photoCairoDescription => 'Bei den Pyramiden';

  @override
  String get photoRioLocation => 'Rio, Brasilien';

  @override
  String get photoRioDescription => 'Vor der Christusstatue';

  @override
  String get photoLondonLocation => 'London, Großbritannien';

  @override
  String get photoLondonDescription => 'Am Big Ben';

  @override
  String get settings => 'Einstellungen';

  @override
  String get parentVerification => 'Elternprüfung';

  @override
  String get parentVerificationHint => 'Löse die Aufgabe';

  @override
  String get solveToAccess => 'Löse die Aufgabe für Zugang';

  @override
  String get verificationFailed => 'Falsche Antwort';

  @override
  String get requiredFruits => 'Früchte zum Essen';

  @override
  String get fruitsForEnding => 'Früchte für das Ende';

  @override
  String get save => 'Speichern';

  @override
  String get resetToDefaults => 'Zurücksetzen';

  @override
  String get settingsSaved => 'Einstellungen gespeichert';

  @override
  String get settingsReset => 'Einstellungen zurückgesetzt';

  @override
  String get stage => 'Stufe';
}
