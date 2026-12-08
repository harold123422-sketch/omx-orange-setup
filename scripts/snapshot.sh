#!/bin/bash
# 카메라(2번 실행 중) 한 장 저장 -> 하트 시작 위치 기준 사진. 사용: bash snapshot.sh [파일이름]
OUT=~/omx_import/ornament/${1:-heart_reference}.jpg
source /opt/ros/jazzy/setup.bash
python3 - "$OUT" <<'PY'
import sys, rclpy
from sensor_msgs.msg import CompressedImage
rclpy.init(); n=rclpy.create_node('snap'); got=[]
n.create_subscription(CompressedImage,'/camera1/image_raw/compressed',lambda m: got.append(bytes(m.data)),1)
while not got: rclpy.spin_once(n,timeout_sec=1.0)
open(sys.argv[1],'wb').write(got[0]); print('saved', sys.argv[1])
PY
xdg-open "$OUT" >/dev/null 2>&1 &
