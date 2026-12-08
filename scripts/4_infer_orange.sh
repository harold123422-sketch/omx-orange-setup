#!/bin/bash
# 추론용 터미널4: 학습한 주황 모델로 로봇 실행. Enter = 정지(FINISH)
# 사용: bash 4_infer_orange.sh [모델폴더]  (기본 10fps=3배 느림, 30=녹화속도. 예: SPEED_FPS=15)
M=${1:-$(ls -d ~/Downloads/omx-ornament-imitation-main/outputs/act_orange_*/checkpoints/last/pretrained_model | tail -1)}
FPS=${SPEED_FPS:-10}
echo "모델: $M   속도: ${FPS}fps (녹화 30fps 대비 느리게)"
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash
until ros2 service type /set_robot_type >/dev/null 2>&1; do echo "서버(3번) 기다리는 중..."; sleep 2; done
ros2 service call /set_robot_type physical_ai_interfaces/srv/SetRobotType "{robot_type: omx_f}" | grep -o "success=[A-Za-z]*"
read -p ">>> 주황 2개 고정 위치에 놓고, 로봇 주변 비우고 Enter = 로봇 시작 " _
ros2 service call /task/command physical_ai_interfaces/srv/SendCommand "{command: 2, task_info: {task_name: heart_infer, user_id: local, task_instruction: ['on the right side, grasp the green wire of the nearer heart and hang it on the nearer blue peg of the tree on the left, then grasp the green wire of the farther heart and hang it on the farther blue peg'], policy_path: '$M', fps: $FPS, episode_time_s: 120, record_inference_mode: false, record_rosbag2: false}}" | grep -oE "success=[A-Za-z]*|message='[^']*'"
read -p ">>> 로봇 동작 중. Enter 누르면 정지 " _
ros2 service call /task/command physical_ai_interfaces/srv/SendCommand "{command: 6}" | grep -oE "success=[A-Za-z]*|message='[^']*'"
