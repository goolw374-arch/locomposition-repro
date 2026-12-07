# 迭代计划

## v0.1（已完成）
- [x] 打通 Isaac Lab + clean_rl 训练链路
- [x] 定位并修复 headless 下 `CaTEnv object has no attribute 'scene'`
- [x] LEP / LP 两组 600 it 对照跑完，出视频与指标

## v0.2（下一步，预计 1–2 天）
- [ ] **补 Baseline(RP) 组**：给任务注册 `clean_rl_cfg_entry_point`，或退回 `rsl_rl` 入口跑
- [ ] **出 COT**：接 `eval.py`，按论文口径算运输成本（功率 / 质量 / 速度 / 重力），让 LEP vs LP 有与论文可比的第二个指标
- [ ] **补 TensorBoard 曲线**：`Episode_Reward/minimize_power`、`Episode_Constraint_violation/joint_torque` 截图进 README

## v0.3（多 seed，预计 3–5 天）
- [ ] seed 46/47/48 三跑，给均值±标准差
- [ ] 把纪律写死：奖励函数不同就不比绝对奖励，只比约束违反量与 COT

## v0.4（拉长预算，视算力）
- [ ] 3000 it 看收敛趋势（当前 600 it 明显未收敛）
- [ ] λ_E 爬坡打开（论文前 12000 迭代线性升到满额，我固定满额，属于偏差）
- [ ] 与论文 Table 2 逐项对照，列出偏差原因

## 长期
- [ ] 跨机体（Spot / ANYmal C）：论文只改两个设置，可验证迁移性
- [ ] 真机部署（需硬件，暂不做）
