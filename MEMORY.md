# MEMORY.md — 给下一次接手的人（或下一次的我）

本文件不是设计文档（那些在 `README.md` 与 `SPEC.md`），只记录**会忘、忘了会重复踩坑**的事。

## 1 已删除且不可恢复

`6502-notes.md`（27 章逐轮过程记录，3749 行）与 `6502-notes-archive.tar.gz` 已于用户要求下删除。
本仓库**没有任何 git 提交**，所以没有版本历史可回溯。

删除前已把结论性内容迁移到：

| 内容 | 现在在哪 |
|---|---|
| L2 定位、当前指标、变体参数、已知限制 | `README.md` §1–§5 |
| 寄存器/端口契约、A/X/Y/S 是逻辑寄存器 | `SPEC.md` §1–§6 |
| 为什么这样建模、四个被否证的假设、已修缺陷、未修项 | `SPEC.md` §7 |
| 每一轮的方法与推理 | 对应脚本的 docstring（`README.md` §7 有索引） |
| 硬约束、节点账本、`LATCH_SLOT`/`DYN_INIT` | `work/gen/nl6502_seq.v` 文件头 |

**已丢失、且不会再有**：逐轮的中间数字轨迹（例如 M14/M15 讨论子相位时的几十张对比表）。
如果以后要重做那条路，只能从脚本重跑。

## 2 改模型时的两把尺子

```bash
cd ~/6503/work && python3 gen_seq.py
iverilog -g2012 -o /tmp/c.vvp -s tb gen/tb_cosim.v gen/nl6502_seq.v && vvp /tmp/c.vvp
#   期望：errors=17244
iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v gen/nl6502_seq.v && vvp /tmp/f.vvp +dump=out/m2.nodes
#   期望：errors=1966 (5.99%)
```

任何一个数字变了，就是改坏了（或是有意的改进，那就同时更新 `README.md` §1 与 RTL 文件头）。

## 3 工具语义（踩过的坑）

- `trace.c` 的第 5 个参数是 **dump 条数**（不是步长），不是"每 N 个半周期"。
- `initAndResetChip()` 之后约 **8 个周期**才脱离复位；在那之前 `readX/readSP` 是垃圾值（`X=C0 S=C0`）。
- 教师强制测试台的 `q` 索引表必须 `q_index → node`，写成 `node` 会让误差虚高 3 倍。

## 4 明确的未完成项

1. 节点 **695 / 700** 是电荷节点却被归类为组合节点（`q_C34_619` 因此 100% 错）——修在提取器。
2. 12 个"80/80 全错"节点，清单见 `work/out/resid_node.csv`（`errors==80`）。
3. `work/gen/blocks.csv` 是"总线 + 地址通路"级粗划分（ctrl 仍占 717 节点）；
   按块发射 RTL 时**必须按求值连续性拆子实例**，否则数字会漂。
4. A/X/Y/S 的物理节点已用 latch / residual / 全节点三种方式排除，`SPEC.md` §6 定稿为逻辑寄存器。

## 5 约定

- 新发现写进**脚本 docstring** 与 `SPEC.md`，不再新建 markdown 过程记录。
- 数字必须有"怎么测的"一条命令；没有复现命令的数字不写进文档。
