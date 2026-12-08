#!/bin/bash
# 터미널4: Enter 누르면 녹화 시작 (기존 에피소드 뒤에 이어서 저장). 사용: bash 4_record.sh [에피소드수]
N=${1:-50}
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash
echo "서버(3번) 기다리는 중..."
until ros2 service type /set_robot_type >/dev/null 2>&1; do sleep 1; done
ros2 service call /set_robot_type physical_ai_interfaces/srv/SetRobotType "{robot_type: omx_f}" | grep -o "success=[A-Za-z]*"
read -p ">>> Enter 누르면 수집 세션 시작 (이후 매 에피소드마다 대기 화면에서 Enter로 시작) ($N개) " _
ros2 service call /task/command physical_ai_interfaces/srv/SendCommand "{command: 1, task_info: {task_name: ornament_hang_blue1, user_id: local, task_instruction: ['pick up the ornament from the mat and hang it on the leftmost blue peg of the tree'], fps: 30, warmup_time_s: 3, episode_time_s: 120, reset_time_s: 15, num_episodes: $N, push_to_hub: false, private_mode: true, use_optimized_save_mode: true, record_rosbag2: false}}" | grep -oE "success=[A-Za-z]*|message='[^']*'"
source ~/omx_ws/venv_lerobot/bin/activate
exec python3 ~/omx_ws/tools/phase_beep.py
