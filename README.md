# INT8 脉动阵列矩阵乘法加速器（课程作业第 12 题）

2026 秋《数字集成电路设计》课程作业。设计、验证与后端实现全部使用开源工具，在课程虚拟机（`ssh sim-vm`）上运行。

## 课程设计报告（v2）

[在线阅读 Markdown](outputs/12_脉动阵列_课程设计报告.md) · [单文件 HTML](outputs/12_脉动阵列_课程设计报告.html) · [实验记录索引](outputs/evidence/INDEX.md)

下载 HTML 后可离线查看全部插图。8×8 和 16×16 的网表、约束、时序报告及验证日志归档在 [01_最终版_V2_8x8与16x16](outputs/evidence/01_最终版_V2_8x8与16x16/)。报告第 5.4 节分别列出独立形式验证与流程内置检查的结果，第 6.4 节和第 9 节说明多工艺角时序限制。

在工程根目录重新生成索引和报告：

```bash
python3 scripts/evidence_index.py
python3 scripts/md2html.py outputs/12_脉动阵列_课程设计报告.md outputs/12_脉动阵列_课程设计报告.html
```

## 目录

| 目录 | 内容 |
|---|---|
| `rtl/ref/` | 行为级参考模型（用 `*` 写的 MAC，作为对照组和等价检查的标准答案） |
| `rtl/pe/` | 手工设计的运算单元：Booth 编码、Dadda 压缩树、前缀加法器、MAC |
| `rtl/array/` | 脉动阵列、错拍/排空逻辑、控制器 |
| `model/` | 比特精确的 Python 参考模型（`golden.py`） |
| `tb/` | cocotb 测试平台（`run.py` 为统一入口） |
| `flow/<平台>/<设计>/` | ORFS 配置（`config.mk`）与时序约束（`constraint.sdc`） |
| `scripts/` | 远程运行、证据收集、出图脚本 |
| `outputs/` | 文档（调研、规格、报告）与 `evidence/` 结果留存 |

## 运行方式（在本机执行）

```bash
scripts/vm.sh make model-test                                   # 参考模型自检
scripts/vm.sh make sim BENCH=mac_ref WAVES=1 TAG=08_参考MAC流程测试       # 仿真 + 日志截图 + 波形截图
scripts/vm.sh make pnr DESIGN=mac_ref PLATFORM=nangate45 TAG=08_参考MAC流程测试   # RTL→GDS + 报告/版图收集
scripts/vm.sh make index                                        # 重建 outputs/evidence/INDEX.md
```

`scripts/vm.sh` 先把源码同步到虚拟机的 `~/sa_proj`，再用 `/opt/eda-open/env.sh` 的干净开源环境执行命令（避开 Cadence 登录环境），最后把 `outputs/evidence/` 拉回本机。

## 结果留存规则

每次运行都把证据存到 `outputs/evidence/<TAG>/`。目录按实验内容命名，详见[实验数据导航](outputs/evidence/README.md)。

- `仿真日志与波形/`：仿真日志、日志截图（`*_sim_log.png`）、GTKWave 波形截图（`wave_*.png`）
- `8x8_综合与布局布线_V2_1.2ns/` 等实现目录：
  - `分析报告/`：综合、布局、时钟树、布线、最终时序/功耗/面积报告
  - `运行日志/`：各步骤日志
  - `最终设计文件/`：最终网表、SDC、DEF、GDS
  - `版图与报告截图/`：OpenROAD 版图截图、KLayout 渲染的 GDS、报告截图

[下载 V2 最终设计文件（8×8 和 16×16）](https://github.com/zc100116/course-projects/releases/tag/advanced-digital-ic-v2.0)。每个 ZIP 包含 GDS、DEF、SPEF、网表、SDC 和 SHA-256 校验清单。ODB、FST 等中间文件保留在虚拟机上。

## 环境说明（虚拟机上的两处特殊处理）

- **`scripts/bin/vvp`**：oss-cad-suite 自带的 `vvp` 包装脚本会强制加载它打包的 OpenSSL 和 Python 3.11，与 cocotb 使用的 Python 3.12 冲突。这个包装脚本改用系统动态链接器，只引入 vvp 必需的几个库。
- **GTKWave 截图**：在 Xvfb 虚拟显示上运行时必须设置 `GDK_BACKEND=x11`，否则主窗口不会出现（见 `scripts/wave2png.py`）。
- **出图用的 Python 库**（matplotlib、pillow）装在虚拟机的 `~/sa_proj/.pylib`，出图脚本用 `/opt/eda-open/python-env-20261204/bin/python3` 直接调用。不能用 `python-eda`，因为它会清掉 `PYTHONPATH`。
