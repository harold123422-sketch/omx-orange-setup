#!/bin/bash
# 터미널4 (주황 물체 걸기): 새 데이터셋 local/omx_f_orange_hang 에 저장. 사용: bash 4_record_heart.sh [에피소드수]
N=${1:-25}
TASK=orange_hang
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash
echo "서버(3번) 기다리는 중..."
until ros2 service type /set_robot_type >/dev/null 2>&1; do sleep 1; done
ros2 service call /set_robot_type physical_ai_interfaces/srv/SetRobotType "{robot_type: omx_f}" | grep -o "success=[A-Za-z]*"
read -p ">>> Enter 누르면 수집 세션 시작 (이후 매 에피소드마다 대기 화면에서 Enter로 시작) ($N개) " _
ros2 service call /task/command physical_ai_interfaces/srv/SendCommand "{command: 1, task_info: {task_name: $TASK, user_id: local, task_instruction: ['grasp the orange object with the gripper and hang it on the orange spot at the high position'], fps: 30, warmup_time_s: 3, episode_time_s: 120, reset_time_s: 10, num_episodes: $N, push_to_hub: false, private_mode: true, use_optimized_save_mode: true, record_rosbag2: false}}" | grep -oE "success=[A-Za-z]*|message='[^']*'"
source ~/omx_ws/venv_lerobot/bin/activate
export PB_WAIT_TEXT="주황 물체 시작 위치에 놓기, 높은 주황 위치 비우기, 리더 접힌 자세 -> Enter"
export PB_RUN_TEXT="주황 물체 잡기 -> 높은 주황 위치에 걸기 -> 팔 접고 Enter"
exec python3 ~/omx_ws/tools/phase_beep.py
