#!/bin/bash
# 터미널3: physical_ai_server (로봇 설정 yaml 포함)
source /opt/ros/jazzy/setup.bash; source ~/omx_ws/install/setup.bash; source ~/omx_ws/venv_lerobot/bin/activate
C=~/omx_ws/install/physical_ai_server/share/physical_ai_server/config
python ~/omx_ws/install/physical_ai_server/lib/physical_ai_server/physical_ai_server --ros-args -r __node:=physical_ai_server $(for f in $C/*.yaml; do echo --params-file $f; done)
