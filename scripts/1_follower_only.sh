#!/bin/bash
# 추론용 터미널1: 팔로워만 켬 (리더는 USB 빼거나 전원 끄기)
docker stop open_manipulator cyclo_intelligence lerobot_server >/dev/null 2>&1
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash
F=$(ls /dev/serial/by-id/*B89C3B42* 2>/dev/null)
[ -z "$F" ] && { echo "팔로워 보드 연결 안 됨:"; ls /dev/serial/by-id/; exit 1; }
ros2 launch open_manipulator_bringup omx_f_follower_ai.launch.py port_name:=$F
