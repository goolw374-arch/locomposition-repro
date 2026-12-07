# -*- coding: utf-8 -*-
"""最小补丁：headless 时跳过 viewer 配置（CaTEnv 没有 .scene，会炸 ViewportCameraController）。"""
import sys

p = "/root/mamba_env_data/locomposition/LoComposition/scripts/clean_rl/train.py"
s = open(p, encoding="utf-8").read()

if "skip in headless" in s:
    print("ALREADY_PATCHED")
    sys.exit(0)

old = """    # Follow robot with viewport
    env_cfg.viewer.origin_type = "asset_root"
    env_cfg.viewer.asset_name = "robot"
    env_cfg.viewer.eye = (0.0, -5.0, 5.0)
    env_cfg.viewer.lookat = (0.0, 0.0, 0.5)"""

new = """    # Follow robot with viewport (skip in headless: CaTEnv has no .scene)
    if not args_cli.headless:
        env_cfg.viewer.origin_type = "asset_root"
        env_cfg.viewer.asset_name = "robot"
        env_cfg.viewer.eye = (0.0, -5.0, 5.0)
        env_cfg.viewer.lookat = (0.0, 0.0, 0.5)"""

if old not in s:
    print("PATTERN_NOT_FOUND")
    sys.exit(1)

s = s.replace(old, new, 1)
open(p, "w", encoding="utf-8").write(s)
print("PATCHED")
