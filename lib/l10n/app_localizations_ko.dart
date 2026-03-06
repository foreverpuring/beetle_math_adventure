// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '장수풍뎅이 산수 모험';

  @override
  String get titleBeetle => '장수풍뎅이';

  @override
  String get titleMathAdventure => '산수 모험';

  @override
  String get startGame => '게임 시작';

  @override
  String get worldTravelGallery => '세계 여행 갤러리';

  @override
  String get howToPlay => '게임 방법';

  @override
  String get howToPlayShort => '터치로 점프 · 과일→문제 · 모아서 진화!';

  @override
  String get howToPlayLong =>
      '터치로 점프 · 과일을 먹으면 산수 문제\n정답 +과일 · 오답 -과일 · 모아서 진화!';

  @override
  String get evolutionStages => '진화 단계';

  @override
  String get evolutionBaby => '애벌레';

  @override
  String get evolutionYoung => '어린 풍뎅이';

  @override
  String get evolutionAdult => '장수풍뎅이';

  @override
  String get evolutionGolden => '황금 풍뎅이';

  @override
  String get evolutionLegendary => '전설의 풍뎅이';

  @override
  String get evolutionBabyShort => '애벌레';

  @override
  String get evolutionYoungShort => '어린이';

  @override
  String get evolutionAdultShort => '성체';

  @override
  String get evolutionGoldenShort => '황금';

  @override
  String get evolutionLegendaryShort => '전설';

  @override
  String get helloIAmBabyLarva => '안녕! 나는 아기 애벌레야!';

  @override
  String get whatIsYourName => '너의 이름이 뭐야?';

  @override
  String get enterYourName => '이름을 입력해줘!';

  @override
  String get niceToMeetYou => '만나서 반가워!';

  @override
  String welcomePlayer(String name) {
    return '$name, 만나서 반가워!';
  }

  @override
  String get letsGoOnAdventure => '우리 함께 여행을 떠나자!';

  @override
  String get solveMathToGrow => '산수 문제를 풀면 내가 자랄 수 있어!';

  @override
  String get startAdventure => '모험 시작!';

  @override
  String get fartSound => '뿡!';

  @override
  String nextEvolutionCount(int count) {
    return '다음 진화까지 $count개';
  }

  @override
  String get maxEvolution => '최고 진화!';

  @override
  String get correct => '정답! 🎉';

  @override
  String get wrong => '틀렸어요 😢';

  @override
  String get paused => '일시정지';

  @override
  String get continueGame => '계속하기';

  @override
  String get goHome => '홈으로';

  @override
  String get galleryTitle => '🌍 세계 여행 갤러리';

  @override
  String collectedPhotos(int collected, int total) {
    return '수집한 사진: $collected / $total';
  }

  @override
  String collectedPieces(int collected, int total) {
    return '퍼즐 조각: $collected / $total';
  }

  @override
  String get complete => '완성!';

  @override
  String get lockedPhotoHint => '전설의 풍뎅이가 되어\n여행을 떠나보세요!';

  @override
  String thankYouPlayer(String name) {
    return '$name, 나랑 함께 해줘서 고마워!';
  }

  @override
  String get thankYou => '나랑 함께 해줘서 고마워!';

  @override
  String get newPhotoAcquired => '🎉 새로운 사진을 획득했어요! 🎉';

  @override
  String get bonusPhoto => '🎁 보너스 사진! 🎁';

  @override
  String get newPuzzlePieceAcquired => '🧩 새로운 퍼즐 조각! 🧩';

  @override
  String get allPuzzlesComplete => '🎉 모든 퍼즐 완성! 🎉';

  @override
  String puzzlePieceProgress(int collected, int total) {
    return '$collected / $total 조각';
  }

  @override
  String get puzzleComplete => '🎊 퍼즐 완성! 🎊';

  @override
  String get goBackHome => '홈으로 돌아가기';

  @override
  String get remainingTime => '남은 시간';

  @override
  String get photoParisLocation => '파리, 프랑스';

  @override
  String get photoParisDescription => '에펠탑 앞에서';

  @override
  String get photoTokyoLocation => '도쿄, 일본';

  @override
  String get photoTokyoDescription => '벚꽃 아래에서';

  @override
  String get photoNewyorkLocation => '뉴욕, 미국';

  @override
  String get photoNewyorkDescription => '자유의 여신상과 함께';

  @override
  String get photoSydneyLocation => '시드니, 호주';

  @override
  String get photoSydneyDescription => '오페라 하우스에서';

  @override
  String get photoRomeLocation => '로마, 이탈리아';

  @override
  String get photoRomeDescription => '콜로세움 앞에서';

  @override
  String get photoCairoLocation => '카이로, 이집트';

  @override
  String get photoCairoDescription => '피라미드와 함께';

  @override
  String get photoRioLocation => '리우, 브라질';

  @override
  String get photoRioDescription => '예수상 앞에서';

  @override
  String get photoLondonLocation => '런던, 영국';

  @override
  String get photoLondonDescription => '빅벤과 함께';

  @override
  String get settings => '설정';

  @override
  String get parentVerification => '학부모 인증';

  @override
  String get parentVerificationHint => '아래 문제를 풀어주세요';

  @override
  String get solveToAccess => '설정에 접근하려면 문제를 풀어주세요';

  @override
  String get verificationFailed => '정답이 아닙니다';

  @override
  String get requiredFruits => '먹는 과일 수';

  @override
  String get fruitsForEnding => '엔딩 과일 수';

  @override
  String get save => '저장';

  @override
  String get resetToDefaults => '기본값으로 초기화';

  @override
  String get settingsSaved => '설정이 저장되었습니다';

  @override
  String get settingsReset => '설정이 초기화되었습니다';

  @override
  String get stage => '단계';
}
