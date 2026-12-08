#!/bin/bash
# 주황 물체 걸기 학습. 사용: bash 5_train_orange.sh [스텝수]
S=${1:-10000}; R=~/Downloads/omx-ornament-imitation-main
source ~/omx_train/venv/bin/activate; export PYTHONPATH=~/omx_train/physical_ai_tools/lerobot/src
python -m lerobot.scripts.train --dataset.repo_id=local/omx_f_orange_hang \
  --dataset.root=$HOME/.cache/huggingface/lerobot/local/omx_f_orange_hang \
  --policy.type=act --policy.device=cuda --policy.push_to_hub=false --batch_size=8 --num_workers=4 \
  --steps=$S --save_freq=5000 --log_freq=100 --eval_freq=0 --wandb.enable=false \
  --output_dir=$R/outputs/act_orange_$(date +%m%d_%H%M)
