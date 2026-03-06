import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

/// 장수풍뎅이의 진화 단계
enum BeetleEvolution {
  baby, // 애벌레
  young, // 어린 풍뎅이
  adult, // 성체 풍뎅이
  golden, // 황금 풍뎅이
  legendary, // 전설의 풍뎅이
}

/// 퍼즐 조각 정보
class PuzzlePiece {
  final String photoId;
  final int pieceIndex; // 0-23 (4x6 grid)

  const PuzzlePiece({required this.photoId, required this.pieceIndex});

  int get row => pieceIndex ~/ 4; // 0-5
  int get col => pieceIndex % 4; // 0-3

  static const int columns = 4;
  static const int rows = 6;
  static const int totalPerPhoto = columns * rows; // 24
}

/// 여행 사진 데이터
class TravelPhoto {
  final String id;
  final String location;
  final String description;
  final String emoji;

  const TravelPhoto({
    required this.id,
    required this.location,
    required this.description,
    required this.emoji,
  });
}

/// 전세계 여행 사진 목록
const List<TravelPhoto> allTravelPhotos = [
  TravelPhoto(
    id: 'paris',
    location: '파리, 프랑스',
    description: '에펠탑 앞에서',
    emoji: '🗼',
  ),
  TravelPhoto(
    id: 'tokyo',
    location: '도쿄, 일본',
    description: '벚꽃 아래에서',
    emoji: '🌸',
  ),
  TravelPhoto(
    id: 'newyork',
    location: '뉴욕, 미국',
    description: '자유의 여신상과 함께',
    emoji: '🗽',
  ),
  TravelPhoto(
    id: 'sydney',
    location: '시드니, 호주',
    description: '오페라 하우스에서',
    emoji: '🎭',
  ),
  TravelPhoto(
    id: 'rome',
    location: '로마, 이탈리아',
    description: '콜로세움 앞에서',
    emoji: '🏛️',
  ),
  TravelPhoto(
    id: 'cairo',
    location: '카이로, 이집트',
    description: '피라미드와 함께',
    emoji: '🏜️',
  ),
  TravelPhoto(
    id: 'rio',
    location: '리우, 브라질',
    description: '예수상 앞에서',
    emoji: '⛰️',
  ),
  TravelPhoto(
    id: 'london',
    location: '런던, 영국',
    description: '빅벤과 함께',
    emoji: '🏰',
  ),
];

/// 산수 문제 타입
enum MathOperationType { addition, subtraction, multiplication }

/// 산수 문제 모델
class MathProblem {
  final int num1;
  final int num2;
  final MathOperationType operation;
  final int answer;
  final List<int> choices;

  MathProblem({
    required this.num1,
    required this.num2,
    required this.operation,
    required this.answer,
    required this.choices,
  });

  String get operationSymbol {
    switch (operation) {
      case MathOperationType.addition:
        return '+';
      case MathOperationType.subtraction:
        return '-';
      case MathOperationType.multiplication:
        return '×';
    }
  }

  String get questionText => '$num1 $operationSymbol $num2 = ?';
}

/// 게임 상태 관리
class GameState extends ChangeNotifier {
  static const bool testMode = false;

  static const Map<BeetleEvolution, int> defaultThresholds = {
    BeetleEvolution.baby: 0,
    BeetleEvolution.young: 5,
    BeetleEvolution.adult: 10,
    BeetleEvolution.golden: 15,
    BeetleEvolution.legendary: 20,
  };

  static const Map<BeetleEvolution, int> _testThresholds = {
    BeetleEvolution.baby: 0,
    BeetleEvolution.young: 3,
    BeetleEvolution.adult: 6,
    BeetleEvolution.golden: 10,
    BeetleEvolution.legendary: 15,
  };

  static const int defaultCoinsForEnding = 5;
  static const int _testCoinsForEnding = 3;

  Map<BeetleEvolution, int> _customThresholds = {};
  int _customCoinsForEnding = 0;

  Map<BeetleEvolution, int> get evolutionThresholds {
    if (_customThresholds.isNotEmpty) return _customThresholds;
    return testMode ? _testThresholds : defaultThresholds;
  }

  int get coinsForEnding {
    if (_customCoinsForEnding > 0) return _customCoinsForEnding;
    return testMode ? _testCoinsForEnding : defaultCoinsForEnding;
  }

  Map<BeetleEvolution, int> get perStageCounts {
    final t = evolutionThresholds;
    return {
      BeetleEvolution.baby:
          t[BeetleEvolution.young]! - t[BeetleEvolution.baby]!,
      BeetleEvolution.young:
          t[BeetleEvolution.adult]! - t[BeetleEvolution.young]!,
      BeetleEvolution.adult:
          t[BeetleEvolution.golden]! - t[BeetleEvolution.adult]!,
      BeetleEvolution.golden:
          t[BeetleEvolution.legendary]! - t[BeetleEvolution.golden]!,
      BeetleEvolution.legendary: coinsForEnding,
    };
  }

  Future<void> saveSettingsFromCounts(Map<BeetleEvolution, int> counts) async {
    int cumulative = 0;
    final thresholds = <BeetleEvolution, int>{BeetleEvolution.baby: 0};
    final ordered = [
      BeetleEvolution.baby,
      BeetleEvolution.young,
      BeetleEvolution.adult,
      BeetleEvolution.golden,
      BeetleEvolution.legendary,
    ];
    for (int i = 0; i < ordered.length - 1; i++) {
      cumulative += counts[ordered[i]] ?? 5;
      thresholds[ordered[i + 1]] = cumulative;
    }
    final endingCoins = counts[BeetleEvolution.legendary] ?? 5;
    await saveSettings(thresholds, endingCoins);
  }

  int _coins = 0;
  int _score = 0;
  int _level = 1;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  double _beetlePosition = 0.0;
  MathProblem? _currentProblem;
  bool _isGameOver = false;
  bool _isPaused = false;
  bool _showingProblem = false;
  bool _showEnding = false;
  int _legendaryCoins = 0; // 전설 단계에서 모은 추가 코인

  // 수집한 퍼즐 조각: photoId -> Set<pieceIndex>
  Map<String, Set<int>> _collectedPieces = {};

  // 현재 엔딩에서 획득한 퍼즐 조각
  PuzzlePiece? _currentEndingPiece;

  // 현재 엔딩 퍼즐 조각이 새로운 것인지
  bool _isNewPiece = false;

  // 플레이어 이름
  String _playerName = '';

  // Getters
  int get coins => _coins;
  int get score => _score;
  int get level => _level;
  int get correctAnswers => _correctAnswers;
  int get wrongAnswers => _wrongAnswers;
  double get beetlePosition => _beetlePosition;
  MathProblem? get currentProblem => _currentProblem;
  bool get isGameOver => _isGameOver;
  bool get isPaused => _isPaused;
  bool get showingProblem => _showingProblem;
  bool get showEnding => _showEnding;
  int get legendaryCoins => _legendaryCoins;
  Map<String, Set<int>> get collectedPieces => _collectedPieces;
  PuzzlePiece? get currentEndingPiece => _currentEndingPiece;
  bool get isNewPiece => _isNewPiece;
  String get playerName => _playerName;

  /// 특정 사진의 수집된 조각 수
  int collectedPiecesForPhoto(String photoId) =>
      _collectedPieces[photoId]?.length ?? 0;

  /// 특정 사진의 퍼즐이 완성되었는지
  bool isPhotoComplete(String photoId) =>
      collectedPiecesForPhoto(photoId) >= PuzzlePiece.totalPerPhoto;

  /// 특정 조각이 수집되었는지
  bool isPieceCollected(String photoId, int pieceIndex) =>
      _collectedPieces[photoId]?.contains(pieceIndex) ?? false;

  /// 전체 수집된 조각 수
  int get totalCollectedPieces =>
      _collectedPieces.values.fold(0, (sum, set) => sum + set.length);

  /// 전체 퍼즐 조각 수
  int get totalPieces => allTravelPhotos.length * PuzzlePiece.totalPerPhoto;

  /// 완성된 사진 수
  int get completedPhotoCount =>
      allTravelPhotos.where((p) => isPhotoComplete(p.id)).length;

  // 갤러리 완성 여부 (모든 퍼즐 조각 수집)
  bool get isGalleryComplete => totalCollectedPieces >= totalPieces;

  // 갤러리 진행률
  double get galleryProgress =>
      totalPieces > 0 ? totalCollectedPieces / totalPieces : 0.0;

  // 코인 기반 진화 단계
  BeetleEvolution get evolution {
    final thresholds = evolutionThresholds;
    if (_coins >= thresholds[BeetleEvolution.legendary]!)
      return BeetleEvolution.legendary;
    if (_coins >= thresholds[BeetleEvolution.golden]!)
      return BeetleEvolution.golden;
    if (_coins >= thresholds[BeetleEvolution.adult]!)
      return BeetleEvolution.adult;
    if (_coins >= thresholds[BeetleEvolution.young]!)
      return BeetleEvolution.young;
    return BeetleEvolution.baby;
  }

  String get evolutionName {
    switch (evolution) {
      case BeetleEvolution.baby:
        return '애벌레';
      case BeetleEvolution.young:
        return '어린 풍뎅이';
      case BeetleEvolution.adult:
        return '장수풍뎅이';
      case BeetleEvolution.golden:
        return '황금 풍뎅이';
      case BeetleEvolution.legendary:
        return '전설의 풍뎅이';
    }
  }

  int get coinsToNextEvolution {
    final thresholds = evolutionThresholds;
    switch (evolution) {
      case BeetleEvolution.baby:
        return thresholds[BeetleEvolution.young]! - _coins;
      case BeetleEvolution.young:
        return thresholds[BeetleEvolution.adult]! - _coins;
      case BeetleEvolution.adult:
        return thresholds[BeetleEvolution.golden]! - _coins;
      case BeetleEvolution.golden:
        return thresholds[BeetleEvolution.legendary]! - _coins;
      case BeetleEvolution.legendary:
        return coinsForEnding - _legendaryCoins; // 엔딩까지 남은 코인
    }
  }

  Future<void> loadGalleryData() async {
    final prefs = await SharedPreferences.getInstance();
    _playerName = prefs.getString('playerName') ?? '';

    // 퍼즐 조각 데이터 로드
    _collectedPieces = {};
    for (final photo in allTravelPhotos) {
      final pieceList = prefs.getStringList('puzzle_${photo.id}');
      if (pieceList != null && pieceList.isNotEmpty) {
        _collectedPieces[photo.id] = pieceList.map((s) => int.parse(s)).toSet();
      }
    }

    await _loadSettings(prefs);
    notifyListeners();
  }

  Future<void> _loadSettings(SharedPreferences prefs) async {
    final young = prefs.getInt('threshold_young');
    final adult = prefs.getInt('threshold_adult');
    final golden = prefs.getInt('threshold_golden');
    final legendary = prefs.getInt('threshold_legendary');
    final ending = prefs.getInt('coins_for_ending');

    if (young != null && adult != null && golden != null && legendary != null) {
      _customThresholds = {
        BeetleEvolution.baby: 0,
        BeetleEvolution.young: young,
        BeetleEvolution.adult: adult,
        BeetleEvolution.golden: golden,
        BeetleEvolution.legendary: legendary,
      };
    }
    if (ending != null && ending > 0) _customCoinsForEnding = ending;
  }

  Future<void> saveSettings(
    Map<BeetleEvolution, int> thresholds,
    int endingCoins,
  ) async {
    _customThresholds = Map.from(thresholds);
    _customCoinsForEnding = endingCoins;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('threshold_young', thresholds[BeetleEvolution.young]!);
    await prefs.setInt('threshold_adult', thresholds[BeetleEvolution.adult]!);
    await prefs.setInt('threshold_golden', thresholds[BeetleEvolution.golden]!);
    await prefs.setInt(
      'threshold_legendary',
      thresholds[BeetleEvolution.legendary]!,
    );
    await prefs.setInt('coins_for_ending', endingCoins);
    notifyListeners();
  }

  Future<void> resetSettings() async {
    _customThresholds = {};
    _customCoinsForEnding = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('threshold_young');
    await prefs.remove('threshold_adult');
    await prefs.remove('threshold_golden');
    await prefs.remove('threshold_legendary');
    await prefs.remove('coins_for_ending');
    notifyListeners();
  }

  /// 갤러리 데이터 저장
  Future<void> _saveGalleryData() async {
    final prefs = await SharedPreferences.getInstance();
    for (final entry in _collectedPieces.entries) {
      await prefs.setStringList(
        'puzzle_${entry.key}',
        entry.value.map((i) => i.toString()).toList(),
      );
    }
  }

  /// 플레이어 이름 설정 및 저장
  Future<void> setPlayerName(String name) async {
    _playerName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('playerName', name);
    notifyListeners();
  }

  /// 새로운 퍼즐 조각 획득
  PuzzlePiece? _getNewPuzzlePiece() {
    final random = Random();

    // 아직 완성되지 않은 사진들의 미수집 조각 모으기
    final List<PuzzlePiece> uncollectedPieces = [];
    for (final photo in allTravelPhotos) {
      final collected = _collectedPieces[photo.id] ?? <int>{};
      for (int i = 0; i < PuzzlePiece.totalPerPhoto; i++) {
        if (!collected.contains(i)) {
          uncollectedPieces.add(PuzzlePiece(photoId: photo.id, pieceIndex: i));
        }
      }
    }

    if (uncollectedPieces.isEmpty) {
      return null; // 모든 퍼즐 완성
    }

    // 랜덤으로 미수집 조각 선택
    return uncollectedPieces[random.nextInt(uncollectedPieces.length)];
  }

  /// 엔딩 트리거
  void _triggerEnding() {
    final piece = _getNewPuzzlePiece();
    _currentEndingPiece = piece;

    if (piece != null) {
      _isNewPiece = true;
      // 조각 수집
      _collectedPieces.putIfAbsent(piece.photoId, () => <int>{});
      _collectedPieces[piece.photoId]!.add(piece.pieceIndex);
      _saveGalleryData();
    } else {
      _isNewPiece = false;
    }

    _showEnding = true;
    notifyListeners();
  }

  /// 엔딩 닫기
  void closeEnding() {
    _showEnding = false;
    _currentEndingPiece = null;
    _isNewPiece = false;
    _legendaryCoins = 0;
    notifyListeners();
  }

  /// 새로운 산수 문제 생성 (덧셈만, 진화 단계에 따라 난이도 상승)
  /// 초등학교 입학 전 아이 난이도 (한자리수 중심)
  void generateNewProblem() {
    final random = Random();

    int num1, num2;

    // 진화 단계에 따라 덧셈 난이도 조절 (유치원생 수준)
    switch (evolution) {
      case BeetleEvolution.baby:
        // 애벌레: 1~3 + 1~2 (합 최대 5)
        num1 = random.nextInt(3) + 1; // 1~3
        num2 = random.nextInt(2) + 1; // 1~2
        break;
      case BeetleEvolution.young:
        // 어린 풍뎅이: 1~5 + 1~4 (합 최대 9)
        num1 = random.nextInt(5) + 1; // 1~5
        num2 = random.nextInt(4) + 1; // 1~4
        break;
      case BeetleEvolution.adult:
        // 성체: 1~5 + 1~5 (합 최대 10)
        num1 = random.nextInt(5) + 1; // 1~5
        num2 = random.nextInt(5) + 1; // 1~5
        break;
      case BeetleEvolution.golden:
        // 황금: 1~9 + 1~5 (합 최대 14)
        num1 = random.nextInt(9) + 1; // 1~9
        num2 = random.nextInt(5) + 1; // 1~5
        break;
      case BeetleEvolution.legendary:
        // 전설: 1~9 + 1~9 (합 최대 18)
        num1 = random.nextInt(9) + 1; // 1~9
        num2 = random.nextInt(9) + 1; // 1~9
        break;
    }

    final answer = num1 + num2;

    // 보기 생성 (정답 포함 3개)
    // 오답 범위: 정답에서 ±3 범위 내
    Set<int> choicesSet = {answer};
    while (choicesSet.length < 3) {
      int wrongAnswer = answer + random.nextInt(7) - 3; // -3 ~ +3
      if (wrongAnswer >= 0 && wrongAnswer != answer) {
        choicesSet.add(wrongAnswer);
      }
    }

    List<int> choices = choicesSet.toList()..shuffle();

    _currentProblem = MathProblem(
      num1: num1,
      num2: num2,
      operation: MathOperationType.addition,
      answer: answer,
      choices: choices,
    );
    _showingProblem = true;
    notifyListeners();
  }

  /// 정답 확인
  bool checkAnswer(int selectedAnswer) {
    if (_currentProblem == null) return false;

    bool isCorrect = selectedAnswer == _currentProblem!.answer;

    if (isCorrect) {
      _correctAnswers++;
      _coins += 1; // 정답 1개당 과일 1개 (스테이지별 5개 통일)
      _score += 10 * _level;

      // 10문제마다 레벨업
      if (_correctAnswers % 10 == 0) {
        _level++;
      }

      // 전설 단계에서 추가 코인 카운트 (과일 1개당 1코인)
      if (evolution == BeetleEvolution.legendary) {
        _legendaryCoins += 1;

        // 엔딩 조건 체크
        if (_legendaryCoins >= coinsForEnding) {
          _showingProblem = false;
          _currentProblem = null;
          _triggerEnding();
          return isCorrect;
        }
      }
    } else {
      _wrongAnswers++;
      // 오답 시 동전 1개 감소 (0 미만은 되지 않음)
      if (_coins > 0) {
        _coins--;
      }
    }

    _showingProblem = false;
    _currentProblem = null;
    notifyListeners();

    return isCorrect;
  }

  /// 풍뎅이 이동
  void moveBeetle(double delta) {
    _beetlePosition += delta;
    notifyListeners();
  }

  /// 게임 일시정지
  void togglePause() {
    _isPaused = !_isPaused;
    notifyListeners();
  }

  /// 게임 리셋
  void resetGame() {
    _coins = 0;
    _score = 0;
    _level = 1;
    _correctAnswers = 0;
    _wrongAnswers = 0;
    _beetlePosition = 0.0;
    _currentProblem = null;
    _isGameOver = false;
    _isPaused = false;
    _showingProblem = false;
    _showEnding = false;
    _legendaryCoins = 0;
    _currentEndingPiece = null;
    _isNewPiece = false;
    notifyListeners();
  }

  /// 문제 표시 상태 설정
  void setShowingProblem(bool value) {
    _showingProblem = value;
    notifyListeners();
  }
}
