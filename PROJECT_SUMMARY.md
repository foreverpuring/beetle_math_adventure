# 장수풍뎅이 산수 모험 (Beetle Math Adventure) - 프로젝트 요약

## 프로젝트 개요
유치원생을 위한 Flutter 교육용 수학 게임. 장수풍뎅이 캐릭터가 산수 문제를 풀면서 진화하고, 최종 엔딩으로 세계 여행 갤러리 사진을 수집하는 게임.

## 실행 방법
```bash
# iPhone 실행
flutter run -d 00008120-000A74E92198C01E

# macOS 실행
flutter run -d macos
```

## 현재 상태 (2026-02-02)

### 게임 설정
- **테스트 모드**: `lib/models/game_state.dart`에서 `testMode = true` (빠른 진화)
- **진화 임계값** (테스트 모드):
  - 애벌레 → 어린 풍뎅이: 3개
  - 어린 풍뎅이 → 장수풍뎅이: 6개
  - 장수풍뎅이 → 황금 풍뎅이: 10개
  - 황금 풍뎅이 → 전설의 풍뎅이: 15개
  - 엔딩 트리거: 전설 단계에서 과일 3개 추가

### 완료된 작업들

#### 1. UI 조정
- 구름 Y 위치: 120, 160, 100 → 200, 240, 180
- 태양/달 위치: top 40 → 80
- 퀴즈 선택지: 4개 → 3개
- 캐릭터/지면 중앙 배치 (ground height: 250px)
- 상단 UI: Lv 아이콘 제거, 포켓몬 아이콘 → 나뭇잎(eco) 아이콘으로 변경

#### 2. 플레이어 이름 표시
- "야" 접미사 제거: `$_playerName야` → `$_playerName`

#### 3. BGM 시스템
- **일반 BGM**: `assets/sounds/bgm.mp3`
- **황금/전설 BGM**: `assets/sounds/bgm_golden.mp3`
- **갤러리 BGM**: `assets/sounds/gallery_bgm.mp3`
- **엔딩 BGM**: `assets/sounds/ending_bgm.mp3`
- BGM 일시정지/재개 로직 구현

#### 4. 산수 문제 시스템 (덧셈만, 유치원생 난이도)
```
진화 단계별 난이도:
- 애벌레: 1~3 + 1~2 (합 최대 5)
- 어린 풍뎅이: 1~5 + 1~4 (합 최대 9)
- 장수풍뎅이: 1~5 + 1~5 (합 최대 10)
- 황금 풍뎅이: 1~9 + 1~5 (합 최대 14)
- 전설의 풍뎅이: 1~9 + 1~9 (합 최대 18)
```

#### 5. 프리미엄 시스템 롤백
- 프리미엄 관련 코드 전체 제거
- 삭제된 파일:
  - `lib/services/premium_service.dart`
  - `lib/screens/premium_screen.dart`
- 수정된 파일:
  - `lib/main.dart`
  - `lib/screens/game_screen.dart`
  - `lib/screens/gallery_screen.dart`
  - `lib/models/game_state.dart`

#### 6. 성능 최적화
- 진화 시 크래시 수정: `WidgetsBinding.instance.addPostFrameCallback` 사용
- 이름 입력 화면 최적화:
  - `_NameInputWidget` 별도 StatefulWidget으로 분리
  - 입력 중 애니메이션 정지 (`isMoving: false`)
  - `BeetleCharacter` 글로우 애니메이션 최적화 (황금/전설만 실행)

#### 7. 지면 디자인
- `_DecoratedGroundPainter` 구현
- 다층 토양 (잔디, 표토, 중간 토양, 깊은 토양, 암석)
- 스크롤 효과가 적용된 꽃, 버섯, 뿌리, 지렁이, 작은 돌 장식

### 주요 파일 구조
```
lib/
├── main.dart                 # 앱 진입점
├── models/
│   └── game_state.dart       # 게임 상태 관리 (Provider)
├── screens/
│   ├── home_screen.dart      # 홈 화면
│   ├── opening_screen.dart   # 이름 입력 & 환영 화면
│   ├── game_screen.dart      # 메인 게임 화면
│   ├── gallery_screen.dart   # 세계 여행 갤러리
│   └── ending_screen.dart    # 엔딩 오버레이
├── widgets/
│   ├── beetle_character.dart # 풍뎅이 캐릭터 (CustomPaint)
│   ├── math_problem_widget.dart # 산수 문제 UI
│   ├── food_widget.dart      # 과일 위젯
│   └── coin_widget.dart      # (사용 안함)
└── services/
    └── sound_service.dart    # 사운드 관리 싱글톤
```

### 사운드 파일
```
assets/sounds/
├── bgm.mp3           # 일반 배경음악
├── bgm_golden.mp3    # 황금/전설 배경음악
├── gallery_bgm.mp3   # 갤러리 배경음악
├── ending_bgm.mp3    # 엔딩 배경음악
├── correct.mp3       # 정답 효과음
├── wrong.mp3         # 오답 효과음
├── jump.mp3          # 점프 효과음
├── eat_fruit.mp3     # 과일 먹기 효과음
├── coin.mp3          # 코인 효과음
└── tick.mp3          # 타이머 틱 효과음
```

### 세계 여행 갤러리 사진 목록
1. 파리, 프랑스 - 에펠탑 🗼
2. 도쿄, 일본 - 벚꽃 🌸
3. 뉴욕, 미국 - 자유의 여신상 🗽
4. 시드니, 호주 - 오페라 하우스 🎭
5. 로마, 이탈리아 - 콜로세움 🏛️
6. 카이로, 이집트 - 피라미드 🏜️
7. 리우, 브라질 - 예수상 ⛰️
8. 런던, 영국 - 빅벤 🏰

### 알려진 이슈
- iOS 키보드 constraint 경고 (기능에 영향 없음)
- 일부 unused_element 경고 (beetle_character.dart 내 미사용 메서드)

### 기술 스택
- **프레임워크**: Flutter
- **상태 관리**: Provider + ChangeNotifier
- **사운드**: audioplayers 패키지
- **저장소**: shared_preferences (갤러리 데이터, 플레이어 이름)

### 다음 작업 시 참고사항
- 테스트 모드 해제 시: `game_state.dart`에서 `testMode = false`로 변경
- 난이도 조정: `game_state.dart`의 `generateNewProblem()` 메서드 수정
- 새 여행 사진 추가: `game_state.dart`의 `allTravelPhotos` 리스트에 추가
