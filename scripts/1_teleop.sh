#!/bin/bash
# 터미널1: 리더-팔로워 텔레오퍼레이션 (Docker 컨테이너는 토픽이 겹치니 먼저 멈춤)
docker stop open_manipulator cyclo_intelligence lerobot_server >/dev/null 2>&1
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash
F=$(ls /dev/serial/by-id/*B89C3B42* 2>/dev/null); L=$(ls /dev/serial/by-id/*4283A52B* 2>/dev/null)
[ -z "$F" ] || [ -z "$L" ] && { echo "보드 연결 안 됨:"; ls /dev/serial/by-id/; exit 1; }
ros2 launch open_manipulator_bringup omx_ai.launch.py follower_port:=$F leader_port:=$L
