#!/bin/bash
# ~/omx_ws 빌드에 필요한 ROS 패키지 설치. 사용: bash setup/02_deps.sh
set -e
sudo apt update
sudo apt install -y python3-rosdep python3-colcon-common-extensions ros-jazzy-ros2-control ros-jazzy-ros2-controllers ros-jazzy-image-transport-plugins v4l-utils ffmpeg
[ -f /etc/ros/rosdep/sources.list.d/20-default.list ] || sudo rosdep init
rosdep update --rosdistro jazzy
source /opt/ros/jazzy/setup.bash
rosdep install --from-paths ~/omx_ws/src --ignore-src -r -y --rosdistro jazzy --skip-keys "catkin roscpp message_generation"
echo "===== 설치 끝 ====="
