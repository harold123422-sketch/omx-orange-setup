#!/bin/bash
# 녹화 끝난 뒤 학습 (기존+새 에피소드 전체). 사용: bash 5_train.sh [스텝수]
S=${1:-20000}; R=~/Downloads/omx-ornament-imitation-main
source ~/omx_train/venv/bin/activate; export PYTHONPATH=~/omx_train/physical_ai_tools/lerobot/src
python -m lerobot.scripts.train --dataset.repo_id=local/omx_f_ornament_hang_blue1 \
  --dataset.root=$HOME/.cache/huggingface/lerobot/local/omx_f_ornament_hang_blue1 \
  --policy.type=act --policy.device=cuda --policy.push_to_hub=false --batch_size=8 --num_workers=4 \
  --steps=$S --save_freq=5000 --log_freq=100 --eval_freq=0 --wandb.enable=false \
  --output_dir=$R/outputs/act_more_$(date +%m%d_%H%M)
