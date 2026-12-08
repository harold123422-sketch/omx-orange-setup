#!/usr/bin/env bash
# OMX 새 노트북 준비 (sudo 필요한 단계만). 일반 터미널에서: bash ~/omx_import/setup_sudo.sh
set -euo pipefail

echo "== 1. Docker Engine 설치 (공식 apt 저장소)"
if ! command -v docker >/dev/null; then
  sudo apt-get update
  sudo apt-get install -y ca-certificates curl gnupg
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
else
  echo "   이미 설치됨: $(docker --version)"
fi

echo "== 2. 사용자 그룹 (docker: sudo 없이 docker / dialout: 호스트에서 보드 열기)"
sudo usermod -aG docker,dialout "$USER"

echo "== 3. NVIDIA Container Toolkit (Cyclo 학습용 GPU)"
if ! dpkg -s nvidia-container-toolkit >/dev/null 2>&1; then
  curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --dearmor --yes -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
  curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y nvidia-container-toolkit
fi
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

echo "== 확인"
sudo docker info | grep -i runtimes
echo
echo "완료. 그룹 적용을 위해 로그아웃 후 다시 로그인(또는 재부팅)하세요."
