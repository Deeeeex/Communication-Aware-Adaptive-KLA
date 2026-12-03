# 通信感知自适应 KLA：论文 v5 完整工程

本仓库提供与 2026-10-16 第二轮修订稿 v5 对应的完整工程代码、实验配置和归档结果。运行实验与核对归档均不需要论文 PDF 或 LaTeX 源码。

## 工程与运行入口

**读代码或扩展工程**：从根目录的 `multisensorLmb/computeAdaptiveFusionWeights.m` 开始，接着看 `gaLmbTrackMerging.m` 和 `RUN/GA/`。完整工程以 Communication-Aware-Adaptive-KLA 的 `02084b7` 为底稿，保留原有工程文件路径、GA/AA、LMB/LMBM、移动传感器示例、文档与测试。项目中的滤波、融合与场景代码直接供论文实验调用。[旧版说明](docs/README_original_02084b7.md)只用于追溯，旧的默认调用不代表 v5 论文配置。

**运行论文实验**：根目录的 `run_paper_v5.m` 读取 `experiments/` 中的配置，调用 `RUN/GA`、`RUN/AA` 和 `multisensorLmb/` 中的实现。修改这些算法文件，下次论文实验就会使用修改后的代码；已有断点若与新代码不一致会被拒绝。

如果只想先看懂完整工程，从根目录运行 `setPath; test_structure_aware_consistency; test_aa_lmb_track_merging;`，分别观察空间与存在性权重、AA 轨迹合并的行为。完整工程的[调用链导读](docs/CORE_CODE_GUIDE_CN.md)和[旧版运行说明](docs/README_original_02084b7.md)保留了基础示例；论文参数以 `experiments/experiment_cases.m` 为准。

从新开的 MATLAB 或 GNU Octave 会话进入解压后的根目录。先选与目的相符的检查：

```matlab
run_paper_v5('check-native')                  % MATLAB / Octave：核验 B/C 配置及本机重复性
run_paper_v5('check')                         % Octave 11.1.0：严格核验历史输入指纹
run_paper_v5('stable', 2, {'reference_B'})    % 运行一个种子、100 步的均衡模式
```

运行结果在根目录的 `runs/<matlab 或 octave>/<suite>/`，两个环境不共用断点。MATLAB R2024a 的种子 2 在本机可重复，但其输入指纹与 Octave 历史记录不同；在该 MATLAB 环境执行严格的 `check` 会报告断言失败。如需逐值核对历史运行，请使用 Octave 11.1.0；如只需核对论文数值，直接从归档结果重建即可。以下是长实验，不必为查看表格而运行：

```matlab
run_paper_v5('paper', 2:51)     % 主比较、文献适配、消融、理想通信、通信等级
run_paper_v5('stable', 2:51)    % 附录 D：原始稳定化配置、匹配对照与敏感性
run_paper_v5('appendix', 2:11)  % 附录 B：AA 诊断，不是 50 种子的主比较
```

## 表格从哪里来

| v5 清稿 | 归档位置（相对根目录的 `results/`） |
| --- | --- |
| 表 1–2：网络分歧与局部精度 | core、pd_weighted；主表 CSV 在 published_tables |
| 表 3：Zheng、Gao 方法适配 | reviewer_adaptations、published_tables |
| 表 4–7：计时、消融、理想链路与通信等级 | historical_mc50；计时须在对应批次内比较 |
| 表 8–9：AA 与其他探索性结果 | aa_diagnostic 和历史汇总；部分仅保留报告或聚合值 |
| 表 10 及附录 D：匹配对照与参数敏感性 | stabilized_formal，复用 core 中 B/C 两组 |

冻结归档说明中沿用过“表 10–12”的历史编号；最终英文清稿为**表 10 及附录 D 正文**。不要将零空间平滑或 10 种子的诊断结果当作附录 D 的正式结果。详细设置及不重跑滤波的统计重建命令见[实验手册](experiments/README.md)。

在根目录运行 `python3 experiments/verify_release.py` 可核对引擎、结果文件的哈希和试验记录数。表 4 保留 v5 原文；PD 相对耗时为 1.233，而按对应批次的两组均值相除约为 1.229，两种统计口径不应混用。根目录中的历史测试和探索脚本不属于全部可独立复跑的论文入口；有些引用了开发时的中间文件。

## 来源与边界

- 完整工程：[Communication-Aware-Adaptive-KLA / 02084b7](https://github.com/Deeeeex/Communication-Aware-Adaptive-KLA/tree/02084b7cc48aeb084c5e39aa9bffab4c5873bd39)。
- 论文固定快照：[Adaptive-KLA / 4b616647](https://github.com/Deeeeex/Adaptive-KLA/tree/4b616647bfb4df9867fd27ad15cf7c3aa9c1a51a)。这是核对论文实现与结果的来源；工程中只保留一套运行代码。见 [来源说明](NOTICE.md)。
- 无外部实测数据；输入由仿真生成。归档不包含所有历史原始输入，实测运行时间依赖硬件。正式结果与软件核验不能替代独立外部验证。
