# 数字的来源与可信度（必读）

老师最容易问的一句是"这个 0.2157 是哪来的"。先把话说在前面：

## 1. 能拿出来的证据

| 证据 | 在哪 | 可信度 |
|------|------|--------|
| 两组训练视频各 26.38 s | `lp-rough-terrain.mp4`、`lep-rough-terrain.mp4` | 真实产物，同场景同步数录制 |
| 控制台训练汇总 | `metrics.csv`（本目录） | **手抄自训练结束时的 console 输出** |
| 地形配置哈希 | `e3f8594b1c2755f00290cebc3d98598721063bd0` | 训练日志里由 Isaac Lab 打印，用于确认配置没被改坏 |
| 训练命令 | 根 README「复现步骤」 | 可重跑 |

## 2. 不能拿出来的证据（老实交代）

- **原始 TensorBoard event 文件没有保留**。训练跑在 AutoDL 租的 3090 上，
  实例释放时 `logs/` 随之删除，只把 console 的关键行和视频拷回本地。
  所以 `results/curves/` 目前是空的——这不是忘了导出，是源文件已经不在了。
- 因此 `metrics.csv` 里每个数字都标了 `note`，说明它是**日志转写**而不是 `eval.py` 的自动导出。
  想拿到"机器可复现"的数字，需要重跑训练 + `eval.py`（见第 4 节）。

## 3. 数值本身能说明什么、不能说明什么

- 能说明：**任务奖励基本不变（0.2162 → 0.2157）时，关节力矩违反量从 18.00 降到 11.25（−37%）**，
  与论文"去掉步态先验、改用能量最小化后约束更好"的方向一致。
- **不能**说明：本复现的绝对值和论文表 2 不可比。原因有三：
  1. 预算只有论文的约 1/17（600 次迭代 vs 5000，2048 env vs 4096）；
  2. λ_E 直接给满额，没做论文里的 12000 次线性爬坡；
  3. 只跑了 1 个种子，没有跨种子统计。
- 也不该把"平均奖励 0.2162 vs 0.2157"当成"LP 更好"——两个变体的奖励函数不同，
  raw reward 不可横向比较，这一点论文自己也强调。

## 4. 想把曲线补上需要做什么

```bash
# 在训练主机上（Isaac Lab 环境）
# LEP（节能开启）
python scripts/clean_rl/train.py \
    --task=LoComposition-Go2-Rough-Terrain-Joint-State-History-v0 \
    --seed=46 --headless --num_envs=2048 --num_iterations=600 \
    --video --video_length 500 --video_interval 3000 --logger tensorboard

# LP（把能量项权重置零 = 去掉能量最小化）
python scripts/clean_rl/train.py \
    --task=LoComposition-Go2-Rough-Terrain-Joint-State-History-v0 \
    --seed=46 --headless --num_envs=2048 --num_iterations=600 \
    --energy_end_weight 0.0 --video --logger tensorboard

# 训练完保留 logs/ 目录，然后导出曲线
tensorboard --logdir logs/clean_rl    # 或脚本里用 SummaryReader 导出 csv
# 把 tensorboard 里的四条曲线导出为 png，放到 results/curves/
```

保留 `logs/<run>/` 下的 `events.out.tfevents.*` 即可，体积通常几十 MB，
比视频小得多，下次训练请务必先拷回来再释放实例。
