<!-- study-only-notice -->
> [!IMPORTANT]
> **学习用途声明 / Study-Only Notice**
>
> 本仓库仅用于个人学习与记录，内容均为个人学习笔记，不构成正式文档或教学材料。如需使用、引用或转载，请先通过邮箱 **3201344892@qq.com** 联系我取得授权；**禁止将本仓库内容用于任何比赛、竞赛或类似活动**。详见 [NOTICE.md](NOTICE.md) 与 [LICENSE](LICENSE)。
>
> This repository is for personal study and note-taking only. All content is personal study notes, not official documentation or teaching material. Please contact **3201344892@qq.com** before using, quoting, or reposting any content. **Use in any competition, contest, or similar event is strictly prohibited.** See [NOTICE.md](NOTICE.md) and [LICENSE](LICENSE).

---

# LoComposition 复现：能量最小化 vs 步态先验（LEP vs LP）

> 复现论文 *LoComposition: Terrain-Adaptive Energy-Efficient Quadruped Locomotion without Gait Priors*（arXiv 2606.15896, CoRL 2026）的核心消融：**同一个任务奖励下，把"步态先验"换成"能量最小化"，机器人会变成什么样。**

---

## 用途声明

这个仓库是我自己的**学习记录**——照着论文、官方代码和课程手册一行行读、一行行改出来的，用来证明"我确实亲手做过"，不是做产品。

- **使用前先联系我**：如需使用、引用、转载或用于教学，请先通过邮箱 **3201344892@qq.com** 联系我取得许可（详见 [NOTICE.md](NOTICE.md)）。
- **禁止用于比赛**：禁止将本仓库内容用于任何比赛、竞赛或类似活动。
- **别人的东西不是我授权**：论文、官方代码、训练得到的视频与图片版权归原作者（Kordos 等 / CoRL 2026），中文翻译仅供学习。

## 30 秒看懂

**做了什么**：在 1×RTX 3090 上把官方代码跑起来，修好一个 headless 崩溃，跑完两组 600 迭代的对照训练。

**结论**：两组的任务奖励**几乎一样**（0.2162 vs 0.2157，差 0.2%），但 LEP 的**关节力矩约束违反量低 37%**（18.001 → 11.253）。也就是说，去掉步态先验、加上能量项之后，机器人做同样的事，但更少地去拧自己的电机。

**为什么这个结论可信**：地形哈希 `e3f8594b…063bd0` 与官方期望值一致（证明配置没被改坏）；两组用同一个训练脚本、同一个 seed、同样步数；对照组只差一个能量项。

![LP vs LEP](results/figures/lp-vs-lep.png)

> 左：LP（复杂奖励 + 步态先验），前后腿分得开、落地重。
> 右：LEP（+ 能量最小化，无步态先验），腿收得紧、身体低、步频快。
> 同一场景、同一步数（300 it）。

---

## 目录：这个仓库里有什么

| 入口 | 内容 |
|---|---|
| [结果图表](#结果与验证) | LP/LEP 对照视频、关键指标表 |
| [数字来源](results/README.md) | 每个数字从哪来、哪些拿不出原始文件（必读） |
| [复现步骤](#复现步骤) | 三条命令复跑，含踩坑说明 |
| [文档](docs/) | 论文**中文全译 13 页 PDF**、精读笔记、思维导图 |
| [已知问题](ROADMAP.md) | 哪些没完成、后面怎么迭代 |
| [AI 使用说明](AI_USAGE.md) | 哪些是 AI 写的、哪些是我判断的 |

---

## 流程

![复现流程](docs/figures/复现流程.png)

---

## 关键指标

| 组别 | 配置 | 任务奖励 | 力矩约束违反 | 能量惩罚 |
|---|---|---|---|---|
| **LEP** | 约束 + 能量最小化 + 感知，**无步态先验** | 0.2157 | **11.253** | −0.3678 |
| **LP** | 约束 + **步态先验** + 感知，无能量项 | 0.2162 | **18.001** | 0 |
| **Baseline (RP)** | 论文的复杂奖励基线 | — | 未跑通 | — |

> ⚠️ **两点必须说清**：
> 1. 两组奖励函数不同，标量**不可直接比较**；能横向比的只有约束违反量这种物理量。
> 2. 600 迭代远小于论文预算（论文量级是 5000 it / 300k step，我缩到 600 it / 14.4k step），所以这是**机制级复现**，证明方向一致，不等于复现了论文性能。

---

## 项目结构

```
locomposition-repro/
├── README.md
├── ROADMAP.md                    # 未完成事项 + 迭代计划
├── AI_USAGE.md                   # AI 辅助说明（如实披露）
├── scripts/
│   └── run_batch.sh              # 两组串行训练，可直接复跑
├── CITATION.cff                  # 引用信息（优先引原论文）
├── patches/
│   ├── patch_viewer.py           # 修 headless 下 CaTEnv 缺 scene 的崩溃
│   └── budget_600it.sh           # 课程预算 5000→600 it 的可复跑脚本（幂等）
├── results/
│   ├── metrics.csv               # 六行关键指标 + 来源说明列
│   ├── README.md                 # ⚠️ 这些数字是哪来的、能证明什么、不能证明什么
│   ├── figures/lp-vs-lep.png     # 并排对比
│   └── videos/
│       ├── lp-rough-terrain.mp4  # 26 s / 1280×720 / 50 fps
│       └── lep-rough-terrain.mp4
└── docs/
    ├── 论文中文全译.pdf           # 13 页，带页码与目录
    ├── 论文中文全译.md            # 可检索文本版
    ├── 论文中文全译.docx          # 可编辑
    ├── 论文精读要点.md            # 一页看懂：四机制 / 四假设 / 数字表
    └── figures/
        ├── 复现流程.png
        └── 思维导图.png
```

---

## 复现步骤

### 0. 环境

Isaac Lab + clean_rl，1×RTX 3090（24 GB）。本地 8 GB 显存跑不动，所以训练在 AutoDL 租的机器上。

### 1. 拉官方代码并打补丁

```bash
git clone https://github.com/LouKordos/LoComposition && cd LoComposition
python patches/patch_viewer.py
```

不打这个补丁，headless 训练会**静默退出**（EXIT=0、无 traceback）。原因是 `scripts/clean_rl/train.py` 无条件设置 `env_cfg.viewer.*`，而 headless 下 `CaTEnv` 没有 `scene` 属性。补丁就是把那几行包进 `if not args_cli.headless:`。

### 2. 缩短课程预算（脚本：[patches/budget_600it.sh](patches/budget_600it.sh)）

`exts/.../loco.../loco..._env_cfg.py`：

```python
MAX_CURRICULUM_ITERATIONS = 5000 -> 600
"num_steps_from_start_step": 300000 -> 24*600
```

### 3. 跑两组

```bash
bash scripts/run_batch.sh
```

单组等价命令：

```bash
python scripts/clean_rl/train.py \
  --task=LoComposition-Go2-Rough-Terrain-v0 \
  --seed=46 --headless --num_envs=2048 --num_iterations=600 \
  --video --video_length 500 --video_interval 3000
```

启动后日志里应出现：

```
Terrain hash: e3f8594b1c2755f00290cebc3d98598721063bd0
```

与仓库硬编码的期望值一致才说明地形配置没被改坏 —— **这是判断"复现有没有跑歪"的第一个检查点**。

### 4. 看结果

```bash
tensorboard --logdir logs/
```

关注四条曲线：`Episode_Reward/minimize_power`、`Episode_Constraint_violation/joint_torque`、`.../joint_velocity`、`.../base_orientation`。

---

## 结果与验证

| 检查项 | 做法 | 结果 |
|---|---|---|
| 配置一致性 | 地形哈希比对 | ✅ 一致 |
| 方向一致性 | 奖励持平情况下比约束违反 | ✅ LEP 低 37% |
| 可视化 | 两组各录 500 步 | ✅ 见 `results/videos/` |
| 可复跑 | 命令写进 `scripts/run_batch.sh` | ✅ 换 seed 直接跑 |

视频：

- [`results/videos/lp-rough-terrain.mp4`](results/videos/lp-rough-terrain.mp4)
- [`results/videos/lep-rough-terrain.mp4`](results/videos/lep-rough-terrain.mp4)

---

## 已知问题

1. **Baseline 组没跑通**：任务只注册了 `rsl_rl_cfg_entry_point`，缺 `clean_rl_cfg_entry_point`，报
   `ValueError: Could not find configuration for the environment: 'Baseline-Go2-Rough-Terrain-v0'`
2. **只跑了 1 个 seed**（46），没有均值±方差
3. **没有 COT**：论文的核心指标是运输成本（功率/质量/速度/重力），需要 eval 阶段单独算，尚未接
4. **λ_E 没爬坡**：论文前 12000 迭代线性升到满额，我固定满额，属于偏差
5. **600 迭代未收敛**：曲线还在上升，只能做方向性对比

迭代计划见 [ROADMAP.md](ROADMAP.md)。

---

## 文档（论文中文全译）

| 文件 | 说明 |
|---|---|
| [论文中文全译.pdf](docs/论文中文全译.pdf) | 13 页 A4，逐节翻译，含 4 张数据表 |
| [论文中文全译.md](docs/论文中文全译.md) | 文本版，方便搜索引用 |
| [论文精读要点.md](docs/论文精读要点.md) | 四机制、四个可证伪假设、关键数字 |
| [思维导图](docs/figures/思维导图.png) | 一张图看全文结构 |

![思维导图](docs/figures/思维导图.png)

翻译原则：变体代号（RP/LP/LEP/LCP/LCEP/L(C)P/PEP/LE/EP）与缩写（COT/CaT/PPO）**保留英文**，因为它们在全文是固定指代，硬译反而看不懂。

---

## 参考

- 论文：Kordos, Franz, Rappeneker, Hausdörfer, Schoellig, Kolev, Martius. *LoComposition: Terrain-Adaptive Energy-Efficient Quadruped Locomotion without Gait Priors*. CoRL 2026. [arXiv:2606.15896](https://arxiv.org/abs/2606.15896)
- 官方代码：[LouKordos/LoComposition](https://github.com/LouKordos/LoComposition)
- CaT 约束：[Gepetto/constraints-as-terminations](https://github.com/Gepetto/constraints-as-terminations)（Chane-Sane et al., IROS 2024）

## 授权

见 [LICENSE](LICENSE) 与 [NOTICE.md](NOTICE.md)：原创内容保留所有权利，未经作者事先许可不得使用、复制、修改或分发，禁止用于任何比赛；论文原文、官方代码与训练得到的视频、图片版权归各自作者，按其各自授权。

