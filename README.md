# OMX 주황 물체 걸기 (모방학습, ACT)

리더 암으로 팔로워 암을 조종해 **주황색 물체를 잡아 높은 주황색 위치에 거는** 동작을 녹화하고,
ACT 모델로 학습한 뒤 로봇에서 실행합니다. (ROBOTIS physical_ai_tools, 터미널 명령어 방식)

## 노트북 환경
- Ubuntu 24.04 + ROS 2 Jazzy (`/opt/ros/jazzy` 설치되어 있어야 함)
- NVIDIA RTX 50 시리즈 (Blackwell) — torch 2.7.0 + cu128
- 16GB RAM
- OMX: 팔로워(OMX-F) + 리더(OMX-L), OpenRB-150 보드 2개를 각각 USB로 연결
- 카메라: SNAP U2 (위에서 내려다보는 카메라 A, USB 포트 7.3)

## 1. 노트북 세팅 (처음 한 번)
```bash
git clone <이 저장소 주소> ~/omx-orange-setup
cd ~/omx-orange-setup
bash setup/01_nvidia.sh         # GPU 드라이버 (커널 업데이트 후 GPU 안 잡히면 다시 실행)
bash setup/02_deps.sh           # ROS 패키지, rosdep
bash setup/03_clone_build.sh    # ~/omx_ws 소스(고정 커밋)+패치+빌드 (약 10~20분)
bash setup/04_train_env.sh      # 학습 환경 ~/omx_train
bash setup/05_install_scripts.sh  # 터미널 스크립트 -> ~/omx_import/ornament
```
`setup/00_docker_optional.sh`는 Docker/Cyclo용이며 이 방식에는 필요 없습니다.

### 패치 내용 (`patches/`)
| 파일 | 내용 |
|---|---|
| `open_manipulator.patch` | `omx_ai.launch.py`에 `follower_port`/`leader_port` 인자 추가, 리더 초기 자세 수정 |
| `physical_ai_server_wait_for_enter.patch` | 에피소드마다 "대기" 화면 → Enter 눌러야 녹화 시작 |
| `lerobot_pyproject.patch` | torch 버전 고정 해제 (cu128 torch 사용) |

### USB 포트 확인
`scripts/1_*.sh`의 보드 시리얼(팔로워 `B89C3B42`, 리더 `4283A52B`)과
`scripts/2_camera.sh`의 카메라 USB 자리(`7.3`)는 장비마다 다릅니다.
```bash
ls /dev/serial/by-id/          # 보드 시리얼
ls -l /dev/v4l/by-path/        # 카메라 USB 자리
```

## 2. 녹화 (터미널 4개)
```bash
bash ~/omx_import/ornament/1_teleop.sh          # 리더+팔로워
bash ~/omx_import/ornament/2_camera.sh          # 카메라 A
bash ~/omx_import/ornament/3_server.sh          # 서버
bash ~/omx_import/ornament/4_record_orange.sh   # 녹화 (기본 25개)
```
- Enter → 세션 시작. 에피소드마다 **대기** 화면에서 Enter → 녹화, 동작 끝나면 Enter
- 리셋 10초, 실패한 에피소드는 `r`로 다시 찍기
- 데이터: `~/.cache/huggingface/lerobot/local/omx_f_orange_hang`

## 3. 학습
```bash
bash ~/omx_import/ornament/5_train_orange.sh    # 10000 스텝, RTX 5070 Ti 약 18분
```
모델: `~/Downloads/omx-ornament-imitation-main/outputs/act_orange_<날짜>/checkpoints/last/pretrained_model`

## 4. 로봇에서 실행
```bash
bash ~/omx_import/ornament/1_follower_only.sh   # 팔로워만
bash ~/omx_import/ornament/2_camera.sh
bash ~/omx_import/ornament/3_server.sh
bash ~/omx_import/ornament/4_infer_orange.sh    # Enter 누르면 멈춤
bash ~/omx_import/ornament/home.sh              # 팔 제자리로
```

### 속도
| 명령 | fps | 녹화 대비 |
|---|---|---|
| `4_infer_orange.sh` (기본) | 10 | 3배 느림 |
| `SPEED_FPS=15 bash 4_infer_orange.sh` | 15 | 2배 느림 |
| `SPEED_FPS=30 bash 4_infer_orange.sh` | 30 | 녹화 속도 |

## 스크립트 목록 (`scripts/`)
| 파일 | 용도 |
|---|---|
| `1_teleop.sh` | 리더+팔로워 (녹화용), 켜져 있는 docker 컨테이너 정지 |
| `1_follower_only.sh` | 팔로워만 (실행용) |
| `2_camera.sh` | 카메라 → `/camera1/image_raw/compressed` |
| `3_server.sh` | physical_ai_server |
| `4_record_orange.sh` / `5_train_orange.sh` / `4_infer_orange.sh` | 주황 물체 과제 녹화/학습/실행 |
| `4_record.sh`, `4_record_heart.sh`, `5_train.sh`, `5_train_heart.sh`, `4_infer_heart.sh` | 이전 과제(오너먼트, 하트) |
| `home.sh` | 팔로워 제자리 (10초) |
| `snapshot.sh` | 카메라 사진 1장 저장 |

## 문제 해결
- **`nvidia-smi` 실패 (커널 업데이트 후)**: `bash setup/01_nvidia.sh`
- **`/task/command 서비스가 없습니다`**: 3번 서버가 안 켜짐
- **카메라를 못 잡음**: 다른 프로그램(ffplay 등)이 카메라를 쓰는 중인지 확인
- 모델과 데이터셋은 용량 때문에 저장소에 포함하지 않습니다.
