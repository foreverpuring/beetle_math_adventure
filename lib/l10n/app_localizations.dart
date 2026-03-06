import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ko, this message translates to:
  /// **'장수풍뎅이 산수 모험'**
  String get appTitle;

  /// No description provided for @titleBeetle.
  ///
  /// In ko, this message translates to:
  /// **'장수풍뎅이'**
  String get titleBeetle;

  /// No description provided for @titleMathAdventure.
  ///
  /// In ko, this message translates to:
  /// **'산수 모험'**
  String get titleMathAdventure;

  /// No description provided for @startGame.
  ///
  /// In ko, this message translates to:
  /// **'게임 시작'**
  String get startGame;

  /// No description provided for @worldTravelGallery.
  ///
  /// In ko, this message translates to:
  /// **'세계 여행 갤러리'**
  String get worldTravelGallery;

  /// No description provided for @howToPlay.
  ///
  /// In ko, this message translates to:
  /// **'게임 방법'**
  String get howToPlay;

  /// No description provided for @howToPlayShort.
  ///
  /// In ko, this message translates to:
  /// **'터치로 점프 · 과일→문제 · 모아서 진화!'**
  String get howToPlayShort;

  /// No description provided for @howToPlayLong.
  ///
  /// In ko, this message translates to:
  /// **'터치로 점프 · 과일을 먹으면 산수 문제\n정답 +과일 · 오답 -과일 · 모아서 진화!'**
  String get howToPlayLong;

  /// No description provided for @evolutionStages.
  ///
  /// In ko, this message translates to:
  /// **'진화 단계'**
  String get evolutionStages;

  /// No description provided for @evolutionBaby.
  ///
  /// In ko, this message translates to:
  /// **'애벌레'**
  String get evolutionBaby;

  /// No description provided for @evolutionYoung.
  ///
  /// In ko, this message translates to:
  /// **'어린 풍뎅이'**
  String get evolutionYoung;

  /// No description provided for @evolutionAdult.
  ///
  /// In ko, this message translates to:
  /// **'장수풍뎅이'**
  String get evolutionAdult;

  /// No description provided for @evolutionGolden.
  ///
  /// In ko, this message translates to:
  /// **'황금 풍뎅이'**
  String get evolutionGolden;

  /// No description provided for @evolutionLegendary.
  ///
  /// In ko, this message translates to:
  /// **'전설의 풍뎅이'**
  String get evolutionLegendary;

  /// No description provided for @evolutionBabyShort.
  ///
  /// In ko, this message translates to:
  /// **'애벌레'**
  String get evolutionBabyShort;

  /// No description provided for @evolutionYoungShort.
  ///
  /// In ko, this message translates to:
  /// **'어린이'**
  String get evolutionYoungShort;

  /// No description provided for @evolutionAdultShort.
  ///
  /// In ko, this message translates to:
  /// **'성체'**
  String get evolutionAdultShort;

  /// No description provided for @evolutionGoldenShort.
  ///
  /// In ko, this message translates to:
  /// **'황금'**
  String get evolutionGoldenShort;

  /// No description provided for @evolutionLegendaryShort.
  ///
  /// In ko, this message translates to:
  /// **'전설'**
  String get evolutionLegendaryShort;

  /// No description provided for @helloIAmBabyLarva.
  ///
  /// In ko, this message translates to:
  /// **'안녕! 나는 아기 애벌레야!'**
  String get helloIAmBabyLarva;

  /// No description provided for @whatIsYourName.
  ///
  /// In ko, this message translates to:
  /// **'너의 이름이 뭐야?'**
  String get whatIsYourName;

  /// No description provided for @enterYourName.
  ///
  /// In ko, this message translates to:
  /// **'이름을 입력해줘!'**
  String get enterYourName;

  /// No description provided for @niceToMeetYou.
  ///
  /// In ko, this message translates to:
  /// **'만나서 반가워!'**
  String get niceToMeetYou;

  /// No description provided for @welcomePlayer.
  ///
  /// In ko, this message translates to:
  /// **'{name}, 만나서 반가워!'**
  String welcomePlayer(String name);

  /// No description provided for @letsGoOnAdventure.
  ///
  /// In ko, this message translates to:
  /// **'우리 함께 여행을 떠나자!'**
  String get letsGoOnAdventure;

  /// No description provided for @solveMathToGrow.
  ///
  /// In ko, this message translates to:
  /// **'산수 문제를 풀면 내가 자랄 수 있어!'**
  String get solveMathToGrow;

  /// No description provided for @startAdventure.
  ///
  /// In ko, this message translates to:
  /// **'모험 시작!'**
  String get startAdventure;

  /// No description provided for @fartSound.
  ///
  /// In ko, this message translates to:
  /// **'뿡!'**
  String get fartSound;

  /// No description provided for @nextEvolutionCount.
  ///
  /// In ko, this message translates to:
  /// **'다음 진화까지 {count}개'**
  String nextEvolutionCount(int count);

  /// No description provided for @maxEvolution.
  ///
  /// In ko, this message translates to:
  /// **'최고 진화!'**
  String get maxEvolution;

  /// No description provided for @correct.
  ///
  /// In ko, this message translates to:
  /// **'정답! 🎉'**
  String get correct;

  /// No description provided for @wrong.
  ///
  /// In ko, this message translates to:
  /// **'틀렸어요 😢'**
  String get wrong;

  /// No description provided for @paused.
  ///
  /// In ko, this message translates to:
  /// **'일시정지'**
  String get paused;

  /// No description provided for @continueGame.
  ///
  /// In ko, this message translates to:
  /// **'계속하기'**
  String get continueGame;

  /// No description provided for @goHome.
  ///
  /// In ko, this message translates to:
  /// **'홈으로'**
  String get goHome;

  /// No description provided for @galleryTitle.
  ///
  /// In ko, this message translates to:
  /// **'🌍 세계 여행 갤러리'**
  String get galleryTitle;

  /// No description provided for @collectedPhotos.
  ///
  /// In ko, this message translates to:
  /// **'수집한 사진: {collected} / {total}'**
  String collectedPhotos(int collected, int total);

  /// No description provided for @collectedPieces.
  ///
  /// In ko, this message translates to:
  /// **'퍼즐 조각: {collected} / {total}'**
  String collectedPieces(int collected, int total);

  /// No description provided for @complete.
  ///
  /// In ko, this message translates to:
  /// **'완성!'**
  String get complete;

  /// No description provided for @lockedPhotoHint.
  ///
  /// In ko, this message translates to:
  /// **'전설의 풍뎅이가 되어\n여행을 떠나보세요!'**
  String get lockedPhotoHint;

  /// No description provided for @thankYouPlayer.
  ///
  /// In ko, this message translates to:
  /// **'{name}, 나랑 함께 해줘서 고마워!'**
  String thankYouPlayer(String name);

  /// No description provided for @thankYou.
  ///
  /// In ko, this message translates to:
  /// **'나랑 함께 해줘서 고마워!'**
  String get thankYou;

  /// No description provided for @newPhotoAcquired.
  ///
  /// In ko, this message translates to:
  /// **'🎉 새로운 사진을 획득했어요! 🎉'**
  String get newPhotoAcquired;

  /// No description provided for @bonusPhoto.
  ///
  /// In ko, this message translates to:
  /// **'🎁 보너스 사진! 🎁'**
  String get bonusPhoto;

  /// No description provided for @newPuzzlePieceAcquired.
  ///
  /// In ko, this message translates to:
  /// **'🧩 새로운 퍼즐 조각! 🧩'**
  String get newPuzzlePieceAcquired;

  /// No description provided for @allPuzzlesComplete.
  ///
  /// In ko, this message translates to:
  /// **'🎉 모든 퍼즐 완성! 🎉'**
  String get allPuzzlesComplete;

  /// No description provided for @puzzlePieceProgress.
  ///
  /// In ko, this message translates to:
  /// **'{collected} / {total} 조각'**
  String puzzlePieceProgress(int collected, int total);

  /// No description provided for @puzzleComplete.
  ///
  /// In ko, this message translates to:
  /// **'🎊 퍼즐 완성! 🎊'**
  String get puzzleComplete;

  /// No description provided for @goBackHome.
  ///
  /// In ko, this message translates to:
  /// **'홈으로 돌아가기'**
  String get goBackHome;

  /// No description provided for @remainingTime.
  ///
  /// In ko, this message translates to:
  /// **'남은 시간'**
  String get remainingTime;

  /// No description provided for @photoParisLocation.
  ///
  /// In ko, this message translates to:
  /// **'파리, 프랑스'**
  String get photoParisLocation;

  /// No description provided for @photoParisDescription.
  ///
  /// In ko, this message translates to:
  /// **'에펠탑 앞에서'**
  String get photoParisDescription;

  /// No description provided for @photoTokyoLocation.
  ///
  /// In ko, this message translates to:
  /// **'도쿄, 일본'**
  String get photoTokyoLocation;

  /// No description provided for @photoTokyoDescription.
  ///
  /// In ko, this message translates to:
  /// **'벚꽃 아래에서'**
  String get photoTokyoDescription;

  /// No description provided for @photoNewyorkLocation.
  ///
  /// In ko, this message translates to:
  /// **'뉴욕, 미국'**
  String get photoNewyorkLocation;

  /// No description provided for @photoNewyorkDescription.
  ///
  /// In ko, this message translates to:
  /// **'자유의 여신상과 함께'**
  String get photoNewyorkDescription;

  /// No description provided for @photoSydneyLocation.
  ///
  /// In ko, this message translates to:
  /// **'시드니, 호주'**
  String get photoSydneyLocation;

  /// No description provided for @photoSydneyDescription.
  ///
  /// In ko, this message translates to:
  /// **'오페라 하우스에서'**
  String get photoSydneyDescription;

  /// No description provided for @photoRomeLocation.
  ///
  /// In ko, this message translates to:
  /// **'로마, 이탈리아'**
  String get photoRomeLocation;

  /// No description provided for @photoRomeDescription.
  ///
  /// In ko, this message translates to:
  /// **'콜로세움 앞에서'**
  String get photoRomeDescription;

  /// No description provided for @photoCairoLocation.
  ///
  /// In ko, this message translates to:
  /// **'카이로, 이집트'**
  String get photoCairoLocation;

  /// No description provided for @photoCairoDescription.
  ///
  /// In ko, this message translates to:
  /// **'피라미드와 함께'**
  String get photoCairoDescription;

  /// No description provided for @photoRioLocation.
  ///
  /// In ko, this message translates to:
  /// **'리우, 브라질'**
  String get photoRioLocation;

  /// No description provided for @photoRioDescription.
  ///
  /// In ko, this message translates to:
  /// **'예수상 앞에서'**
  String get photoRioDescription;

  /// No description provided for @photoLondonLocation.
  ///
  /// In ko, this message translates to:
  /// **'런던, 영국'**
  String get photoLondonLocation;

  /// No description provided for @photoLondonDescription.
  ///
  /// In ko, this message translates to:
  /// **'빅벤과 함께'**
  String get photoLondonDescription;

  /// No description provided for @settings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settings;

  /// No description provided for @parentVerification.
  ///
  /// In ko, this message translates to:
  /// **'학부모 인증'**
  String get parentVerification;

  /// No description provided for @parentVerificationHint.
  ///
  /// In ko, this message translates to:
  /// **'아래 문제를 풀어주세요'**
  String get parentVerificationHint;

  /// No description provided for @solveToAccess.
  ///
  /// In ko, this message translates to:
  /// **'설정에 접근하려면 문제를 풀어주세요'**
  String get solveToAccess;

  /// No description provided for @verificationFailed.
  ///
  /// In ko, this message translates to:
  /// **'정답이 아닙니다'**
  String get verificationFailed;

  /// No description provided for @requiredFruits.
  ///
  /// In ko, this message translates to:
  /// **'먹는 과일 수'**
  String get requiredFruits;

  /// No description provided for @fruitsForEnding.
  ///
  /// In ko, this message translates to:
  /// **'엔딩 과일 수'**
  String get fruitsForEnding;

  /// No description provided for @save.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get save;

  /// No description provided for @resetToDefaults.
  ///
  /// In ko, this message translates to:
  /// **'기본값으로 초기화'**
  String get resetToDefaults;

  /// No description provided for @settingsSaved.
  ///
  /// In ko, this message translates to:
  /// **'설정이 저장되었습니다'**
  String get settingsSaved;

  /// No description provided for @settingsReset.
  ///
  /// In ko, this message translates to:
  /// **'설정이 초기화되었습니다'**
  String get settingsReset;

  /// No description provided for @stage.
  ///
  /// In ko, this message translates to:
  /// **'단계'**
  String get stage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'it',
    'ja',
    'ko',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
