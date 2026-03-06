# Beetle Math Adventure - App Store 등록 진행 상황

## 프로젝트 정보
- **앱 이름**: Beetle Math Adventure (장수풍뎅이 산수 모험)
- **Bundle ID**: `com.beetlemath.beetleMathAdventure`
- **Version**: 1.0.0+1
- **Deployment Target**: iOS 13.0
- **Device Family**: iPhone 전용 (TARGETED_DEVICE_FAMILY = 1)

## 계정 정보
- **Apple Developer 계정**: SOORA KIM
- **Team ID**: `9LN3D34F32`
- **이전 Team ID (사용 안 함)**: `UM4UULVMJM` (Cheon 천 Personal Team)

## 완료된 작업

### 1. Privacy Manifest 생성
- **파일**: `ios/Runner/PrivacyInfo.xcprivacy`
- **내용**: UserDefaults(CA92.1), FileTimestamp(C617.1), SystemBootTime(35F9.1) API 선언
- **Xcode 등록**: `project.pbxproj`에 PBXFileReference, PBXGroup, PBXResourcesBuildPhase 모두 추가 완료

### 2. ExportOptions.plist 생성
- **파일**: `ios/ExportOptions.plist`
- **내용**: app-store-connect, automatic signing, team 9LN3D34F32

### 3. 하단 흰색 버그 수정
- **파일**: `lib/main.dart`
- **수정**: `Brightness.dark` + `scaffoldBackgroundColor: Color(0xFF0D0D2B)`
- iPhone 17 Pro Max에서 하단 흰색 노출 문제 해결

### 4. iPad 미지원으로 변경
- **파일**: `ios/Runner.xcodeproj/project.pbxproj`
- **수정**: `TARGETED_DEVICE_FAMILY = "1,2"` → `"1"` (3곳 모두)

### 5. Team ID 변경 (SOORA KIM)
- **파일**: `ios/Runner.xcodeproj/project.pbxproj`
- **수정**: `DEVELOPMENT_TEAM = UM4UULVMJM` → `9LN3D34F32` (3곳 모두)
- **파일**: `ios/ExportOptions.plist`
- **수정**: `teamID` → `9LN3D34F32`

### 6. iPhone 스크린샷 준비
- **폴더**: `screenshots/appstore_iphone/` (6장, 1284x2778px)
- **스크립트**: `scripts/take_screenshots.sh`

### 7. 개인정보 처리방침 HTML 생성
- **파일**: `docs/privacy-policy.html`
- **내용**: 한국어 + 영어 병기, 개인정보 미수집 명시
- **연락처**: beetlemath.app@gmail.com (변경 필요 시 수정)
- **호스팅 필요**: GitHub Pages 또는 다른 호스팅 서비스

### 8. Bundle ID 등록
- developer.apple.com에서 `com.beetlemath.beetleMathAdventure` 등록 완료 (SOORA KIM 계정)

## 남은 작업 (이어서 진행할 것)

### 즉시 필요한 작업
1. **iPhone을 USB로 Mac에 연결**
2. **UDID 확인**: `system_profiler SPUSBDataType` 또는 Finder에서 확인
3. **기기 등록**: developer.apple.com → Certificates, Identifiers & Profiles → Devices → + → UDID 입력
4. **Xcode 서명 설정**:
   - `ios/Runner.xcworkspace` 열기
   - Runner 타겟 → Signing & Capabilities
   - Team: SOORA KIM 선택
   - "Automatically manage signing" 체크
5. **아카이브**: Product → Archive (빌드 대상: Any iOS Device arm64)
6. **업로드**: Organizer → Distribute App → App Store Connect

### App Store Connect 설정
7. **개인정보 처리방침 URL 호스팅**:
   - `docs/privacy-policy.html`을 GitHub Pages에 배포
   - GitHub 레포 → Settings → Pages → Source: main / Folder: /docs
   - URL: `https://{username}.github.io/{repo-name}/privacy-policy.html`

8. **App Store Connect 메타데이터 입력** (appstoreconnect.apple.com):
   | 항목 | 입력값 |
   |------|--------|
   | 앱 이름 | Beetle Math Adventure |
   | 부제 | 장수풍뎅이와 함께하는 산수 모험 |
   | 카테고리 | 기본: 교육 / 보조: 게임 |
   | 연령 등급 | 4+ |
   | 가격 | 무료 |
   | 개인정보 처리방침 URL | (GitHub Pages URL) |
   | 지원 URL | (같은 URL 또는 별도) |
   | 스크린샷 | screenshots/appstore_iphone/ 폴더 6장 (6.7인치) |
   | 키워드 | 수학,교육,어린이,게임,풍뎅이,산수,초등,학습,퀴즈,모험 |
   | SKU | BeetleMathAdventure2026 |

9. **앱 설명 (한국어)**:
   > 장수풍뎅이와 함께 산수 모험을 떠나보세요! 덧셈, 뺄셈, 곱셈, 나눗셈 문제를 풀면서 다양한 풍뎅이를 수집하고, 스테이지를 클리어하세요. 어린이의 수학 실력 향상을 위한 재미있는 교육용 게임입니다.

10. **심사 제출**: 빌드 업로드 완료 후 → 빌드 선택 → 심사 제출

## 주요 파일 경로
- `lib/main.dart` — 앱 진입점 (Brightness.dark 수정됨)
- `ios/Runner.xcodeproj/project.pbxproj` — Xcode 프로젝트 설정
- `ios/Runner/PrivacyInfo.xcprivacy` — Privacy Manifest
- `ios/ExportOptions.plist` — 내보내기 옵션
- `docs/privacy-policy.html` — 개인정보 처리방침
- `screenshots/appstore_iphone/` — App Store 스크린샷 (6장)
- `scripts/take_screenshots.sh` — 스크린샷 촬영 스크립트

## 빌드 명령어 (참고)
```bash
# flutter CLI로 빌드 (기기 등록 후 사용 가능)
flutter clean && flutter pub get && flutter build ipa --release --export-options-plist=ios/ExportOptions.plist

# Xcode에서 직접 아카이브 (권장)
open ios/Runner.xcworkspace
# → Product → Archive → Distribute App

# 이전 아카이브 열기
open build/ios/archive/Runner.xcarchive
```

## 참고 사항
- testMode는 이미 false (`lib/models/game_state.dart` line 131)
- Launch image 경고 있음 (기본 placeholder 사용 중) — 선택적 수정
- 시뮬레이터 스크린샷은 1320x2868 (iPhone 17 Pro Max) → sips로 1284x2778로 리사이즈 완료
- 개인정보 처리방침의 이메일(beetlemath.app@gmail.com)은 실제 사용할 이메일로 변경 필요할 수 있음
