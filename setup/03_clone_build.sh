#!/bin/bash
# ~/omx_ws 소스 받기(고정 커밋) + 패치 + lerobot venv + colcon 빌드
set -e
REPO=$(cd "$(dirname "$0")/.." && pwd); WS=~/omx_ws
mkdir -p $WS/src $WS/tools; cd $WS/src
while read name url commit; do
  [ -d $name ] || git clone $url $name
  git -C $name checkout -q $commit
done <<'LIST'
dynamixel_hardware_interface https://github.com/ROBOTIS-GIT/dynamixel_hardware_interface.git 561376033c018b4248917cb65aaacf511193980f
dynamixel_interfaces https://github.com/ROBOTIS-GIT/dynamixel_interfaces.git 3392e1214c62c7ee9e05ccc811e3e829c063bae8
DynamixelSDK https://github.com/ROBOTIS-GIT/DynamixelSDK.git 516ae8632c593d7c84afd2bdee2a2fac965305cc
image_common https://github.com/ros-perception/image_common.git fee5380647407f3a6ca0b87c549539c0ead738c1
open_manipulator https://github.com/ROBOTIS-GIT/open_manipulator.git 17efe42bd1df178fa44d49c43250fc4304343dbb
physical_ai_tools https://github.com/ROBOTIS-GIT/physical_ai_tools.git 96f9b1d7ceb967594b8e7f09f020fb02bf1b2b80
robotis_interfaces https://github.com/ROBOTIS-GIT/robotis_interfaces.git 7a5670cb3fb3f42b479a1fbf17c1e767b43db067
usb_cam https://github.com/ros-drivers/usb_cam.git 772b25f4e2e8f94f54501a32d36c3bffca56141d
LIST
git -C physical_ai_tools submodule update --init lerobot
ap() { git -C $1 apply --check $2 2>/dev/null && git -C $1 apply $2 && echo "패치 적용: $2" || echo "이미 적용됨/건너뜀: $2"; }
ap open_manipulator $REPO/patches/open_manipulator.patch
ap physical_ai_tools $REPO/patches/physical_ai_server_wait_for_enter.patch
ap physical_ai_tools/lerobot $REPO/patches/lerobot_pyproject.patch
cp $REPO/tools/phase_beep.py $WS/tools/
cd $WS
if [ ! -d venv_lerobot ]; then
  python3 -m venv --system-site-packages venv_lerobot
  source venv_lerobot/bin/activate
  pip install --upgrade pip
  pip install torch==2.7.0 torchvision==0.22.0 --index-url https://download.pytorch.org/whl/cu128
  pip install -e src/physical_ai_tools/lerobot
  pip install -r $REPO/train/requirements-train.txt
  deactivate
fi
touch venv_lerobot/COLCON_IGNORE
source /opt/ros/jazzy/setup.bash
# 16GB RAM: 병렬 2개로 제한 (메모리 부족으로 cc1plus 죽는 것 방지), uv python 대신 시스템 python 지정
MAKEFLAGS=-j2 colcon build --symlink-install --parallel-workers 2 --cmake-args -DPython3_EXECUTABLE=/usr/bin/python3
echo "===== 빌드 끝 ====="
