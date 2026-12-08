#!/bin/bash
# 학습 전용 환경 ~/omx_train (ROS 불필요)
REPO=$(cd "$(dirname "$0")/.." && pwd)
WORK=~/omx_train bash $REPO/train/setup_env.sh
