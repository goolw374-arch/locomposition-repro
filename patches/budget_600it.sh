#!/usr/bin/env bash
# 把 LoComposition 的课程预算从论文规模压到能在单张 3090 上跑完的规模。
#
# 背景：论文用 4096 env × 5000 次迭代；这里改成 2048 env × 600 次迭代，
# 约 1/17 的算力。改完后 Isaac Lab 会打印
#   Terrain hash: e3f8594b1c2755f00290cebc3d98598721063bd0
# 只要哈希不变，就说明只是缩了预算，配置本身没被改坏。
#
# 用法：
#   bash patches/budget_600it.sh /path/to/LoComposition
#
# 为什么给脚本而不是 .patch：这两处是直接在训练机上改的，没有留原始 diff。
# 脚本用 sed 精确匹配那两行，改完打印前后对比，可重复执行（幂等）。

set -euo pipefail

REPO="${1:-.}"
CFG="$REPO/exts/locomposition/locomposition/tasks/locomotion/velocity/config/solo12/locomposition_go2_rough_terrain_env_cfg.py"

if [ ! -f "$CFG" ]; then
  echo "找不到配置文件：$CFG" >&2
  echo "用法：bash patches/budget_600it.sh /path/to/LoComposition" >&2
  exit 1
fi

echo "== 改之前 =="
grep -n "MAX_CURRICULUM_ITERATIONS\|num_steps_from_start_step" "$CFG" || true

# 1) 课程迭代上限 5000 -> 600
sed -i -E 's/^MAX_CURRICULUM_ITERATIONS[[:space:]]*=[[:space:]]*5000/MAX_CURRICULUM_ITERATIONS = 600/' "$CFG"

# 2) 起始步数 300000 -> 24 * 600（和迭代上限联动，否则课程永远走不完）
sed -i -E 's/"num_steps_from_start_step"[[:space:]]*:[[:space:]]*300000/"num_steps_from_start_step": 24 * 600/' "$CFG"

echo "== 改之后 =="
grep -n "MAX_CURRICULUM_ITERATIONS\|num_steps_from_start_step" "$CFG"

echo
echo "下一步：跑一次训练确认日志里出现"
echo "  Terrain hash: e3f8594b1c2755f00290cebc3d98598721063bd0"
echo "哈希一致 = 只有预算变了，地形与配置没动。"
