import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/game_state.dart';

/// 게임 사운드 서비스
class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _galleryBgmPlayer = AudioPlayer(); // 갤러리 전용 BGM
  final AudioPlayer _endingBgmPlayer = AudioPlayer(); // 엔딩 전용 BGM
  final AudioPlayer _coinPlayer = AudioPlayer();
  final AudioPlayer _correctPlayer = AudioPlayer();
  final AudioPlayer _wrongPlayer = AudioPlayer();
  final AudioPlayer _jumpPlayer = AudioPlayer();
  final AudioPlayer _timeTickPlayer = AudioPlayer();
  final AudioPlayer _eatLeafPlayer = AudioPlayer(); // 낙엽 먹는 소리
  final AudioPlayer _eatFruitPlayer = AudioPlayer(); // 과일 먹는 소리

  bool _initialized = false;
  bool _soundEnabled = true;
  bool _bgmPlaying = false;
  bool _bgmPaused = false; // BGM 일시정지 상태
  bool _galleryBgmPlaying = false;
  bool _isGoldenBgm = false; // 현재 황금 BGM 재생 중인지

  bool get soundEnabled => _soundEnabled;
  bool get bgmPlaying => _bgmPlaying;

  Future<void> init() async {
    if (_initialized) return;

    try {
      // iOS 오디오 세션 설정
      await _bgmPlayer.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {AVAudioSessionOptions.mixWithOthers},
          ),
          android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            audioMode: AndroidAudioMode.normal,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );

      // BGM 설정
      await _bgmPlayer.setVolume(0.3);
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);

      // 갤러리 BGM 설정
      await _galleryBgmPlayer.setVolume(0.4);
      await _galleryBgmPlayer.setReleaseMode(ReleaseMode.loop);

      // 엔딩 BGM 설정
      await _endingBgmPlayer.setVolume(0.5);
      await _endingBgmPlayer.setReleaseMode(ReleaseMode.loop);

      // 효과음 볼륨 설정
      await _coinPlayer.setVolume(0.7);
      await _correctPlayer.setVolume(0.8);
      await _wrongPlayer.setVolume(0.6);
      await _jumpPlayer.setVolume(0.5);
      await _timeTickPlayer.setVolume(0.4);
      await _eatLeafPlayer.setVolume(0.7);
      await _eatFruitPlayer.setVolume(0.7);

      // 릴리즈 모드 설정
      await _coinPlayer.setReleaseMode(ReleaseMode.stop);
      await _correctPlayer.setReleaseMode(ReleaseMode.stop);
      await _wrongPlayer.setReleaseMode(ReleaseMode.stop);
      await _jumpPlayer.setReleaseMode(ReleaseMode.stop);
      await _timeTickPlayer.setReleaseMode(ReleaseMode.stop);
      await _eatLeafPlayer.setReleaseMode(ReleaseMode.stop);
      await _eatFruitPlayer.setReleaseMode(ReleaseMode.stop);

      _initialized = true;
    } catch (e) {
      debugPrint('Sound init error: $e');
      _initialized = true; // 에러가 나도 계속 진행
    }
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    if (!_soundEnabled) {
      stopBgm();
    }
  }

  /// 배경음악 시작 (일반)
  Future<void> playBgm() async {
    if (!_soundEnabled || !_initialized) return;

    // 일시정지 상태면 재개
    if (_bgmPaused && !_isGoldenBgm) {
      await resumeBgm();
      return;
    }

    // 이미 재생 중이면 스킵
    if (_bgmPlaying && !_isGoldenBgm) return;

    try {
      await _bgmPlayer.stop(); // 기존 재생 중지
      await _bgmPlayer.play(AssetSource('sounds/bgm.mp3'));
      _bgmPlaying = true;
      _bgmPaused = false;
      _isGoldenBgm = false;
      debugPrint('BGM started successfully');
    } catch (e) {
      debugPrint('BGM play error: $e');
      _bgmPlaying = false;
    }
  }

  /// 황금/전설 풍뎅이용 배경음악 시작
  Future<void> playGoldenBgm() async {
    if (!_soundEnabled || !_initialized) return;
    if (_bgmPlaying && _isGoldenBgm) return; // 이미 황금 BGM 재생 중

    try {
      await _bgmPlayer.stop(); // 기존 재생 중지
      await _bgmPlayer.play(AssetSource('sounds/bgm_golden.mp3'));
      _bgmPlaying = true;
      _isGoldenBgm = true;
      debugPrint('Golden BGM started successfully');
    } catch (e) {
      debugPrint('Golden BGM play error: $e');
      _bgmPlaying = false;
    }
  }

  /// 배경음악 정지
  Future<void> stopBgm() async {
    try {
      await _bgmPlayer.stop();
      _bgmPlaying = false;
      _bgmPaused = false;
    } catch (e) {
      // 정지 실패 시 무시
    }
  }

  /// 배경음악 일시정지
  Future<void> pauseBgm() async {
    try {
      await _bgmPlayer.pause();
      _bgmPaused = true;
    } catch (e) {
      // 일시정지 실패 시 무시
    }
  }

  /// 배경음악 재개
  Future<void> resumeBgm() async {
    if (!_soundEnabled) return;
    try {
      await _bgmPlayer.resume();
      _bgmPaused = false;
    } catch (e) {
      // 재개 실패 시 무시
    }
  }

  /// 갤러리 배경음악 시작
  Future<void> playGalleryBgm() async {
    if (!_soundEnabled || !_initialized) return;
    if (_galleryBgmPlaying) return;

    try {
      await _galleryBgmPlayer.stop();
      await _galleryBgmPlayer.play(AssetSource('sounds/gallery_bgm.mp3'));
      _galleryBgmPlaying = true;
      debugPrint('Gallery BGM started successfully');
    } catch (e) {
      debugPrint('Gallery BGM play error: $e');
      _galleryBgmPlaying = false;
    }
  }

  /// 갤러리 배경음악 정지
  Future<void> stopGalleryBgm() async {
    try {
      await _galleryBgmPlayer.stop();
      _galleryBgmPlaying = false;
    } catch (e) {
      // 정지 실패 시 무시
    }
  }

  /// 엔딩 배경음악 시작
  Future<void> playEndingBgm() async {
    if (!_soundEnabled || !_initialized) return;

    try {
      // 모든 기존 BGM 정지
      await _bgmPlayer.stop();
      await _galleryBgmPlayer.stop();
      await _endingBgmPlayer.stop();
      _bgmPlaying = false;
      _galleryBgmPlaying = false;
      _isGoldenBgm = false;

      await _endingBgmPlayer.play(AssetSource('sounds/ending_bgm.mp3'));
      debugPrint('Ending BGM started successfully');
    } catch (e) {
      debugPrint('Ending BGM play error: $e');
    }
  }

  /// 엔딩 배경음악 정지
  Future<void> stopEndingBgm() async {
    try {
      await _endingBgmPlayer.stop();
    } catch (e) {
      // 정지 실패 시 무시
    }
  }

  /// 동전 수집 사운드
  Future<void> playCoinSound() async {
    if (!_soundEnabled) return;
    try {
      await _coinPlayer.stop();
      await _coinPlayer.play(AssetSource('sounds/coin.mp3'));
    } catch (e) {
      // 사운드 재생 실패 시 무시
    }
  }

  /// 정답 사운드
  Future<void> playCorrectSound() async {
    if (!_soundEnabled) return;
    try {
      await _correctPlayer.stop();
      await _correctPlayer.play(AssetSource('sounds/correct.mp3'));
    } catch (e) {
      // 사운드 재생 실패 시 무시
    }
  }

  /// 오답 사운드
  Future<void> playWrongSound() async {
    if (!_soundEnabled) return;
    try {
      await _wrongPlayer.stop();
      await _wrongPlayer.play(AssetSource('sounds/wrong.mp3'));
    } catch (e) {
      // 사운드 재생 실패 시 무시
    }
  }

  /// 점프 사운드
  Future<void> playJumpSound() async {
    if (!_soundEnabled) return;
    try {
      await _jumpPlayer.stop();
      await _jumpPlayer.play(AssetSource('sounds/jump.mp3'));
    } catch (e) {
      // 사운드 재생 실패 시 무시
    }
  }

  /// 타임 틱 사운드 (3초 이하일 때)
  Future<void> playTimeTickSound() async {
    if (!_soundEnabled) return;
    try {
      await _timeTickPlayer.stop();
      await _timeTickPlayer.play(AssetSource('sounds/tick.mp3'));
    } catch (e) {
      // 사운드 재생 실패 시 무시
    }
  }

  /// 먹이 먹는 사운드 (과일 냠냠 소리)
  Future<void> playEatSound(BeetleEvolution evolution) async {
    if (!_soundEnabled || !_initialized) return;
    try {
      await _eatFruitPlayer.stop();
      await _eatFruitPlayer.play(AssetSource('sounds/eat_fruit.mp3'));
    } catch (e) {
      // 사운드 재생 실패 시 무시 (iOS에서 발생할 수 있음)
      debugPrint('Sound play error: $e');
    }
  }

  Future<void> dispose() async {
    await _bgmPlayer.dispose();
    await _galleryBgmPlayer.dispose();
    await _endingBgmPlayer.dispose();
    await _coinPlayer.dispose();
    await _correctPlayer.dispose();
    await _wrongPlayer.dispose();
    await _jumpPlayer.dispose();
    await _timeTickPlayer.dispose();
    await _eatLeafPlayer.dispose();
    await _eatFruitPlayer.dispose();
  }
}
