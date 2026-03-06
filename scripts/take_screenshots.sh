#!/bin/bash
# 앱스토어 스크린샷 촬영 스크립트
# 사용법: 시뮬레이터에서 화면을 조작한 후 Enter를 누르면 스크린샷이 저장됩니다.

SCREENSHOT_DIR="$(dirname "$0")/../screenshots"
mkdir -p "$SCREENSHOT_DIR/iphone"
mkdir -p "$SCREENSHOT_DIR/ipad"

DEVICE_TYPE="${1:-iphone}"
DIR="$SCREENSHOT_DIR/$DEVICE_TYPE"

echo "============================="
echo " 앱스토어 스크린샷 촬영"
echo " 디바이스: $DEVICE_TYPE"
echo "============================="
echo ""

SCREENS=("01_home" "02_game_play" "03_evolution" "04_gallery" "05_ending")
DESCRIPTIONS=("홈 화면" "게임 플레이 (산수 문제)" "캐릭터 진화 장면" "세계 여행 갤러리" "엔딩 화면")

for i in "${!SCREENS[@]}"; do
    echo "📸 [$(($i+1))/5] ${DESCRIPTIONS[$i]}"
    echo "   시뮬레이터에서 해당 화면으로 이동한 후 Enter를 누르세요..."
    read -r
    
    FILE="$DIR/${SCREENS[$i]}.png"
    xcrun simctl io booted screenshot "$FILE" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo "   ✅ 저장됨: $FILE"
    else
        echo "   ❌ 실패 - 시뮬레이터가 실행 중인지 확인하세요"
    fi
    echo ""
done

echo "============================="
echo " 촬영 완료! 저장 위치: $DIR"
echo "============================="
ls -la "$DIR"
