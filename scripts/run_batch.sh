#!/bin/bash
# 三组对照串行跑：LEP（节能） / LP（无节能） / Baseline（常规复杂奖励）
cd /root/mamba_env_data/locomposition/LoComposition || exit 1
source /root/mamba_env_data/locomposition/.venv/bin/activate
export OMNI_KIT_ACCEPT_EULA=YES
export ENV_NAME=locomposition

COMMON="--seed=46 --headless --num_envs=2048 --num_iterations=600 \
        --video --video_length 500 --video_interval 3000 \
        --logger tensorboard"

run_one () {
  name=$1; shift
  echo "[$(date +%H:%M:%S)] ===== $name START =====" >> /root/batch_progress.txt
  python scripts/clean_rl/train.py "$@" $COMMON > /root/run_$name.log 2>&1
  rc=$?
  echo "[$(date +%H:%M:%S)] ===== $name DONE rc=$rc =====" >> /root/batch_progress.txt
}

setsid nohup bash -c '
  echo "[$(date +%H:%M:%S)] batch boot" >> /root/batch_progress.txt
  run_one () {
    name=$1; shift
    echo "[$(date +%H:%M:%S)] ===== $name START =====" >> /root/batch_progress.txt
    python scripts/clean_rl/train.py "$@" $COMMON > /root/run_$name.log 2>&1
    rc=$?
    echo "[$(date +%H:%M:%S)] ===== $name DONE rc=$rc =====" >> /root/batch_progress.txt
  }
  COMMON="--seed=46 --headless --num_envs=2048 --num_iterations=600 --video --video_length 500 --video_interval 3000 --logger tensorboard"

  run_one lep      --task=LoComposition-Go2-Rough-Terrain-Joint-State-History-v0
  run_one lp       --task=LoComposition-Go2-Rough-Terrain-Joint-State-History-v0 --energy_end_weight 0.0
  run_one baseline --task=Baseline-Go2-Rough-Terrain-v0
  echo "[$(date +%H:%M:%S)] batch ALL DONE" >> /root/batch_progress.txt
' > /root/batch_driver.log 2>&1 < /dev/null &

echo "batch PID=$!"
sleep 90
echo "=== 进度 ==="
cat /root/batch_progress.txt 2>/dev/null
echo "=== 进程 ==="
pgrep -c -f clean_rl/train.py
echo "=== GPU ==="
nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader
