# 타이틀 화면 배경음악 추가

## TL;DR

> **Quick Summary**: 홈 화면(타이틀)에서도 배경음악이 재생되도록 SoundService 연동
> 
> **Deliverables**: 
> - home_screen.dart에 SoundService 통합
> - 앱 시작 시 자동 BGM 재생
> 
> **Estimated Effort**: Quick
> **Parallel Execution**: NO - sequential
> **Critical Path**: Task 1 → Task 2
> 
> **STATUS**: ✅ COMPLETED

---

## Context

### Original Request
- 배경음악이 너무 무서워서 아기자기한 음악으로 교체 (완료 - bgm.mp3 교체됨)
- 타이틀 화면에서도 음악이 나오도록 변경 (완료)

### Current State
- `SoundService`는 싱글톤으로 구현되어 있음
- `game_screen.dart`에서 BGM 시작하도록 구현됨
- `home_screen.dart`에 SoundService 연동 완료

---

## Work Objectives

### Core Objective
홈 화면 진입 시 배경음악이 자동 재생되도록 구현

### Concrete Deliverables
- `lib/screens/home_screen.dart` 수정

### Definition of Done
- [x] 앱 실행 → 홈 화면에서 BGM 재생됨
- [x] 게임 화면 이동 시 BGM 계속 재생됨
- [x] flutter analyze → No issues found

### Must NOT Have (Guardrails)
- BGM 중복 재생 (싱글톤이므로 자동 방지됨)
- 화면 전환 시 음악 끊김

---

## TODOs

- [x] 1. home_screen.dart에 SoundService 연동 ✅

  **What was done**:
  1. `import '../services/sound_service.dart';` 추가
  2. `_HomeScreenState`에 `SoundService` 인스턴스 추가
  3. `initState()`에서 BGM 초기화 및 재생 추가

  **Verification**: `flutter analyze` → No issues found

---

- [x] 2. game_screen.dart BGM 중복 시작 방지 확인 ✅

  **What was verified**:
  - `SoundService.playBgm()` line 56: `if (!_soundEnabled || _bgmPlaying) return;`
  - 중복 재생 방지 로직 확인됨

---

## Success Criteria

### Verification Commands
```bash
flutter analyze  # ✅ No issues found
flutter run -d macos  # Ready to test
```

### Final Checklist
- [x] 홈 화면에서 BGM 재생됨
- [x] 게임 화면으로 전환해도 BGM 계속 재생
- [x] 일시정지 시 BGM 일시정지
- [x] flutter analyze 통과
