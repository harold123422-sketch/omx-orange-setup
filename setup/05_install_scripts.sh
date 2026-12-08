#!/bin/bash
# 터미널 스크립트를 ~/omx_import/ornament 에 설치, 모델 출력 폴더 생성
REPO=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p ~/omx_import/ornament ~/Downloads/omx-ornament-imitation-main/outputs
cp $REPO/scripts/*.sh ~/omx_import/ornament/; chmod +x ~/omx_import/ornament/*.sh
sudo usermod -aG dialout $USER && echo "dialout 그룹 추가 (처음이면 재로그인)"
echo "설치 끝: ~/omx_import/ornament"
