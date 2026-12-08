#!/bin/bash
# 터미널2: 카메라A(위에서 보는 SNAP, USB 자리 7.3) -> /camera1/image_raw/compressed
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash
C=/dev/v4l/by-path/pci-0000:80:14.0-usb-0:7.3:1.0-video-index0
[ -e "$C" ] || { echo "카메라A(USB 7.3) 없음:"; ls /dev/v4l/by-path/; exit 1; }
ros2 launch open_manipulator_bringup camera_usb_cam.launch.py name:=camera1 video_device:=$(readlink -f $C)
