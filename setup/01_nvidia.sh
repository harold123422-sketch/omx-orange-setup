#!/bin/bash
# GPU 드라이버 모듈 (커널 업데이트 후 nvidia-smi 가 안 될 때도 다시 실행)
set -e
sudo apt install -y nvidia-driver-595-open linux-modules-nvidia-595-open-$(uname -r)
sudo modprobe nvidia || echo "재부팅 필요"
nvidia-smi
