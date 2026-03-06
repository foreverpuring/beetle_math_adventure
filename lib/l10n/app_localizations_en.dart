// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Beetle Math Adventure';

  @override
  String get titleBeetle => 'Beetle';

  @override
  String get titleMathAdventure => 'Math Adventure';

  @override
  String get startGame => 'Start Game';

  @override
  String get worldTravelGallery => 'World Travel Gallery';

  @override
  String get howToPlay => 'How to Play';

  @override
  String get howToPlayShort => 'Tap to jump · Fruit→Quiz · Collect & evolve!';

  @override
  String get howToPlayLong =>
      'Tap to jump · Eat fruit for math quiz\nCorrect +fruit · Wrong -fruit · Collect & evolve!';

  @override
  String get evolutionStages => 'Evolution Stages';

  @override
  String get evolutionBaby => 'Larva';

  @override
  String get evolutionYoung => 'Young Beetle';

  @override
  String get evolutionAdult => 'Beetle';

  @override
  String get evolutionGolden => 'Golden Beetle';

  @override
  String get evolutionLegendary => 'Legendary Beetle';

  @override
  String get evolutionBabyShort => 'Larva';

  @override
  String get evolutionYoungShort => 'Young';

  @override
  String get evolutionAdultShort => 'Adult';

  @override
  String get evolutionGoldenShort => 'Golden';

  @override
  String get evolutionLegendaryShort => 'Legend';

  @override
  String get helloIAmBabyLarva => 'Hi! I\'m a baby larva!';

  @override
  String get whatIsYourName => 'What\'s your name?';

  @override
  String get enterYourName => 'Enter your name!';

  @override
  String get niceToMeetYou => 'Nice to meet you!';

  @override
  String welcomePlayer(String name) {
    return '$name, nice to meet you!';
  }

  @override
  String get letsGoOnAdventure => 'Let\'s go on an adventure together!';

  @override
  String get solveMathToGrow => 'Solve math problems to help me grow!';

  @override
  String get startAdventure => 'Start Adventure!';

  @override
  String get fartSound => 'Poof!';

  @override
  String nextEvolutionCount(int count) {
    return '$count more to evolve';
  }

  @override
  String get maxEvolution => 'Max Evolution!';

  @override
  String get correct => 'Correct! 🎉';

  @override
  String get wrong => 'Wrong! 😢';

  @override
  String get paused => 'Paused';

  @override
  String get continueGame => 'Continue';

  @override
  String get goHome => 'Home';

  @override
  String get galleryTitle => '🌍 World Travel Gallery';

  @override
  String collectedPhotos(int collected, int total) {
    return 'Collected: $collected / $total';
  }

  @override
  String collectedPieces(int collected, int total) {
    return 'Pieces: $collected / $total';
  }

  @override
  String get complete => 'Complete!';

  @override
  String get lockedPhotoHint =>
      'Become a Legendary Beetle\nto start traveling!';

  @override
  String thankYouPlayer(String name) {
    return '$name, thank you for playing with me!';
  }

  @override
  String get thankYou => 'Thank you for playing with me!';

  @override
  String get newPhotoAcquired => '🎉 New photo acquired! 🎉';

  @override
  String get bonusPhoto => '🎁 Bonus photo! 🎁';

  @override
  String get newPuzzlePieceAcquired => '🧩 New puzzle piece! 🧩';

  @override
  String get allPuzzlesComplete => '🎉 All puzzles complete! 🎉';

  @override
  String puzzlePieceProgress(int collected, int total) {
    return '$collected / $total pieces';
  }

  @override
  String get puzzleComplete => '🎊 Puzzle Complete! 🎊';

  @override
  String get goBackHome => 'Back to Home';

  @override
  String get remainingTime => 'Time Left';

  @override
  String get photoParisLocation => 'Paris, France';

  @override
  String get photoParisDescription => 'In front of the Eiffel Tower';

  @override
  String get photoTokyoLocation => 'Tokyo, Japan';

  @override
  String get photoTokyoDescription => 'Under the cherry blossoms';

  @override
  String get photoNewyorkLocation => 'New York, USA';

  @override
  String get photoNewyorkDescription => 'With the Statue of Liberty';

  @override
  String get photoSydneyLocation => 'Sydney, Australia';

  @override
  String get photoSydneyDescription => 'At the Opera House';

  @override
  String get photoRomeLocation => 'Rome, Italy';

  @override
  String get photoRomeDescription => 'In front of the Colosseum';

  @override
  String get photoCairoLocation => 'Cairo, Egypt';

  @override
  String get photoCairoDescription => 'With the Pyramids';

  @override
  String get photoRioLocation => 'Rio, Brazil';

  @override
  String get photoRioDescription => 'In front of Cristo Redentor';

  @override
  String get photoLondonLocation => 'London, UK';

  @override
  String get photoLondonDescription => 'With Big Ben';

  @override
  String get settings => 'Settings';

  @override
  String get parentVerification => 'Parent Verification';

  @override
  String get parentVerificationHint => 'Solve the problem below';

  @override
  String get solveToAccess => 'Solve to access settings';

  @override
  String get verificationFailed => 'Incorrect answer';

  @override
  String get requiredFruits => 'Fruits to Eat';

  @override
  String get fruitsForEnding => 'Fruits for Ending';

  @override
  String get save => 'Save';

  @override
  String get resetToDefaults => 'Reset to Defaults';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get settingsReset => 'Settings reset';

  @override
  String get stage => 'Stage';
}
