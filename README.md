# LoComposition 复现：能量最小化 vs 步态先验（LEP vs LP）

复现论文 *LoComposition: Terrain-Adaptive Energy-Efficient Quadruped Locomotion without Gait Priors*（arXiv 2606.15896, CoRL 2026）里的核心消融：**同一个任务奖励下，把"步态先验"换成"能量最小化"会发生什么**。

论文地址：https://arxiv.org/abs/2606.15896 ｜ 官方代码：https://github.com/LouKordos/LoComposition

## 当前状态

| 组别 | 配置 | 状态 | 任务奖励 | 力矩约束违反 |
|---|---|---|---|---|
| **LEP** | 约束 + 能量最小化 + 感知，无步态先验 | ✅ 完成 | 0.2157 | **11.253** |
| **LP** | 约束 + 步态先验 + 感知，无能量项 | ✅ 完成 | 0.2162 | **18.001** |
| **Baseline (RP)** | 论文的复杂奖励基线 | ❌ 未跑通 | — | — |

> 结论：两组任务奖励几乎持平（0.2162 vs 0.2157，差 0.2%），但 LEP 的关节力矩约束违反量低 **37%**。方向与论文一致。
> **注意**：奖励函数不同，标量不可直接比较；能横向比的只有约束违反量这类物理量。

## 项目结构

```
locomposition-repro/
├── README.md
├── ROADMAP.md              # 未完成事项与迭代计划
├── AI_USAGE.md             # AI 辅助说明
├── scripts/
│   └── run_batch.sh        # 三组串行训练脚本（可直接复跑）
├── patches/
│   └── patch_viewer.py     # 修复 headless 下 CaTEnv 缺少 scene 的补丁
├── results/
│   ├── figures/lp-vs-lep.png
│   └── videos/{lp,lep}-rough-terrain.mp4
└── docs/
```

## 复现步骤

```bash
git clone https://github.com/LouKordos/LoComposition && cd LoComposition
# 1. 打补丁：train.py 无条件设置 env_cfg.viewer.*，headless 下会崩
python patches/patch_viewer.py
# 2. 缩短课程预算（原 5000 it / 300k step 跑不完）
#    MAX_CURRICULUM_ITERATIONS 5000 -> 600
#     "num_steps_from_start_step" 300000 -> 24*600
# 3. 跑 LEP 和 LP
bash scripts/run_batch.sh
```

实际命令：

```bash
python scripts/clean_rl/train.py --task=LoComposition-Go2-Rough-Terrain-v0 \
  --seed=46 --headless --num_envs=2048 --num_iterations=600 \
  --video --video_length 500 --video_interval 3000
```

环境校验：启动后日志应出现 `Terrain hash: e3f8594b1c2755f00290cebc3d98598721063bd0`，与仓库硬编码期望值一致，说明地形配置没被改坏。

## 结果

![LP vs LEP](results/figures/lp-vs-lep.png)

左边 LP：前后腿分得开、落地重；右边 LEP：腿收得紧、身体低、步频快。同一场景、同一步数（300 it）。

视频：`results/videos/lp-rough-terrain.mp4`、`results/videos/lep-rough-terrain.mp4`

## 已知问题

1. **Baseline 跑不通**：任务只注册了 `rsl_rl_cfg_entry_point`，缺 `clean_rl_cfg_entry_point`，报
   `ValueError: Could not find configuration for the environment: 'Baseline-Go2-Rough-Terrain-v0'`
2. **只跑了 1 个 seed**（46），没有均值±方差
3. **只有约束违反量，没有 COT**：COT 需要 eval 阶段单独算，尚未接
4. **预算比论文小 100 倍**（600 it vs 论文量级），只能做机制级复现

## AI 使用说明

代码实现大量使用 AI 辅助（详见 [AI_USAGE.md](AI_USAGE.md)）。作者负责：确定复现目标、拆分实验、排查失败原因（静默退出 → `--enable_cameras` → `CaTEnv` 无 `scene`）、核对数值与论文方向是否一致。

## 授权

MIT。论文与官方代码版权归原作者。
