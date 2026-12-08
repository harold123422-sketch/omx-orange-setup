#!/bin/bash
# 터미널4 (하트 2개 과제): 새 데이터셋 local/omx_f_heart_hang_2 에 저장. 사용: bash 4_record_heart.sh [에피소드수]
N=${1:-50}
TASK=heart_hang_2
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash
echo "서버(3번) 기다리는 중..."
until ros2 service type /set_robot_type >/dev/null 2>&1; do sleep 1; done
ros2 service call /set_robot_type physical_ai_interfaces/srv/SetRobotType "{robot_type: omx_f}" | grep -o "success=[A-Za-z]*"
read -p ">>> Enter 누르면 수집 세션 시작 (이후 매 에피소드마다 대기 화면에서 Enter로 시작) ($N개) " _
ros2 service call /task/command physical_ai_interfaces/srv/SendCommand "{command: 1, task_info: {task_name: $TASK, user_id: local, task_instruction: ['on the right side, grasp the green wire of the nearer heart and hang it on the nearer blue peg of the tree on the left, then grasp the green wire of the farther heart and hang it on the farther blue peg'], fps: 30, warmup_time_s: 3, episode_time_s: 120, reset_time_s: 10, num_episodes: $N, push_to_hub: false, private_mode: true, use_optimized_save_mode: true, record_rosbag2: false}}" | grep -oE "success=[A-Za-z]*|message='[^']*'"
source ~/omx_ws/venv_lerobot/bin/activate
export PB_WAIT_TEXT="오른쪽 고정 위치에 하트 2개(가까운 것, 먼 것) 놓기, 트리 비우기, 리더 접힌 자세 -> Enter"
export PB_RUN_TEXT="① 오른쪽의 가까운 하트: 초록 철사 잡아 들기 -> 왼쪽 트리 가까운 파란 고리  ② 먼 하트: 초록 철사 잡아 -> 트리 먼 파란 고리. 팔 접고 Enter"
exec python3 ~/omx_ws/tools/phase_beep.py
