// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'カブトムシ算数アドベンチャー';

  @override
  String get titleBeetle => 'カブトムシ';

  @override
  String get titleMathAdventure => '算数アドベンチャー';

  @override
  String get startGame => 'ゲームスタート';

  @override
  String get worldTravelGallery => '世界旅行ギャラリー';

  @override
  String get howToPlay => 'あそびかた';

  @override
  String get howToPlayShort => 'タッチでジャンプ · フルーツ→もんだい · あつめて進化！';

  @override
  String get howToPlayLong =>
      'タッチでジャンプ · フルーツを食べると算数もんだい\nせいかい +フルーツ · まちがい -フルーツ · あつめて進化！';

  @override
  String get evolutionStages => '進化のだんかい';

  @override
  String get evolutionBaby => 'ようちゅう';

  @override
  String get evolutionYoung => '子カブトムシ';

  @override
  String get evolutionAdult => 'カブトムシ';

  @override
  String get evolutionGolden => '黄金カブトムシ';

  @override
  String get evolutionLegendary => 'でんせつのカブトムシ';

  @override
  String get evolutionBabyShort => 'ようちゅう';

  @override
  String get evolutionYoungShort => 'こども';

  @override
  String get evolutionAdultShort => 'せいたい';

  @override
  String get evolutionGoldenShort => 'おうごん';

  @override
  String get evolutionLegendaryShort => 'でんせつ';

  @override
  String get helloIAmBabyLarva => 'こんにちは！ぼくはあかちゃんようちゅうだよ！';

  @override
  String get whatIsYourName => 'きみのなまえは？';

  @override
  String get enterYourName => 'なまえをいれてね！';

  @override
  String get niceToMeetYou => 'はじめまして！';

  @override
  String welcomePlayer(String name) {
    return '$name、はじめまして！';
  }

  @override
  String get letsGoOnAdventure => 'いっしょにぼうけんにでかけよう！';

  @override
  String get solveMathToGrow => '算数のもんだいをとくと、ぼくがおおきくなれるよ！';

  @override
  String get startAdventure => 'ぼうけんスタート！';

  @override
  String get fartSound => 'ぷっ！';

  @override
  String nextEvolutionCount(int count) {
    return 'つぎの進化まであと$countこ';
  }

  @override
  String get maxEvolution => 'さいきょう進化！';

  @override
  String get correct => 'せいかい！🎉';

  @override
  String get wrong => 'ざんねん！😢';

  @override
  String get paused => 'いちじていし';

  @override
  String get continueGame => 'つづける';

  @override
  String get goHome => 'ホームへ';

  @override
  String get galleryTitle => '🌍 世界旅行ギャラリー';

  @override
  String collectedPhotos(int collected, int total) {
    return 'あつめたしゃしん：$collected / $total';
  }

  @override
  String collectedPieces(int collected, int total) {
    return 'パズルのピース：$collected / $total';
  }

  @override
  String get complete => 'コンプリート！';

  @override
  String get lockedPhotoHint => 'でんせつのカブトムシになって\nたびにでよう！';

  @override
  String thankYouPlayer(String name) {
    return '$name、いっしょにあそんでくれてありがとう！';
  }

  @override
  String get thankYou => 'いっしょにあそんでくれてありがとう！';

  @override
  String get newPhotoAcquired => '🎉 あたらしいしゃしんをゲット！🎉';

  @override
  String get bonusPhoto => '🎁 ボーナスしゃしん！🎁';

  @override
  String get newPuzzlePieceAcquired => '🧩 あたらしいパズルのピース！🧩';

  @override
  String get allPuzzlesComplete => '🎉 ぜんぶのパズルかんせい！🎉';

  @override
  String puzzlePieceProgress(int collected, int total) {
    return '$collected / $total ピース';
  }

  @override
  String get puzzleComplete => '🎊 パズルかんせい！🎊';

  @override
  String get goBackHome => 'ホームにもどる';

  @override
  String get remainingTime => 'のこりじかん';

  @override
  String get photoParisLocation => 'パリ、フランス';

  @override
  String get photoParisDescription => 'エッフェルとうのまえで';

  @override
  String get photoTokyoLocation => 'とうきょう、にほん';

  @override
  String get photoTokyoDescription => 'さくらのしたで';

  @override
  String get photoNewyorkLocation => 'ニューヨーク、アメリカ';

  @override
  String get photoNewyorkDescription => 'じゆうのめがみといっしょに';

  @override
  String get photoSydneyLocation => 'シドニー、オーストラリア';

  @override
  String get photoSydneyDescription => 'オペラハウスで';

  @override
  String get photoRomeLocation => 'ローマ、イタリア';

  @override
  String get photoRomeDescription => 'コロッセオのまえで';

  @override
  String get photoCairoLocation => 'カイロ、エジプト';

  @override
  String get photoCairoDescription => 'ピラミッドといっしょに';

  @override
  String get photoRioLocation => 'リオ、ブラジル';

  @override
  String get photoRioDescription => 'キリストぞうのまえで';

  @override
  String get photoLondonLocation => 'ロンドン、イギリス';

  @override
  String get photoLondonDescription => 'ビッグベンといっしょに';

  @override
  String get settings => '設定';

  @override
  String get parentVerification => '保護者認証';

  @override
  String get parentVerificationHint => '下の問題を解いてください';

  @override
  String get solveToAccess => '設定にアクセスするには問題を解いてください';

  @override
  String get verificationFailed => '不正解です';

  @override
  String get requiredFruits => '食べるフルーツ数';

  @override
  String get fruitsForEnding => 'エンディングフルーツ数';

  @override
  String get save => '保存';

  @override
  String get resetToDefaults => 'デフォルトに戻す';

  @override
  String get settingsSaved => '設定が保存されました';

  @override
  String get settingsReset => '設定がリセットされました';

  @override
  String get stage => 'ステージ';
}
