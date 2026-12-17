# work/ — 6502 网表 → 行为模型的实验资产

配套报告：`../report.md`

## 目录

| 文件 | 作用 |
|---|---|
| `nl.py` | 解析三个来源：`netlist_6502.h`（器件/节点/pullup）、`nodenames.js`（707 个命名）、`6502.spice`（GDS 重抽取） |
| `check_sources.py` | 证明 perfect6502 ≡ visual6502（3239 个唯一器件集合相等）；统计 GDS 差异 |
| `stats.py` | 网表统计 + 92 个同名节点的通道连接数比对（63 一致，29 个是 I/O pad） |
| `sim.py` | 逐行复刻 `netlist_sim.c` 的 Python 开关级仿真器（group 优先级 + 工作队列） |
| `verify_nodes.py` | Python vs C 的全节点逐半周期比对（用于说明求值顺序敏感性） |
| `trace.c` | C 测试台：加载 64K 镜像、跑 N 个周期、dump 架构状态（`.arch`）、全节点位图（`.nodes`）、电荷统计（`.float`） |
| `netlist_sim_i.c` | `netlist_sim.c` 的插桩副本：统计“仅靠电荷决定值”的 group |
| `analyze.py` | 状态节点统计、翻转率、A/X/Y/S/P 交叉核对 |
| `learn.py` | 功能一致性：局部门控支持集 → 节点值 是否为函数（组合 vs 时序） |
| `sp_extract.py` | 串并联门抽取 + 20k 周期逐样本验证 |
| `show_gate.py` | 打印某个命名节点的抽取表达式 |
| `list_gates.py` | 列出 2~4 输入的“干净门”（PLA/ALU 乘积项），用于 RTL 生成 |
| `deps.py` | 相位切环 / 分层 / 扇入统计（566 状态位、20 层、3 个 2-节点 SCC） |
| `alu_carry.py` | ALU 进位链逐位函数与输入覆盖率 |
| `inspect_node.py` | 打印单节点的邻域（人工确认 latch enable 用） |
| `state_table.py` | 生成 566 位状态表 `gen/state_table.csv`（相位、门控、扇出） |
| `name_table.py` | 生成 1725 位命名表 `gen/name_table.csv`（原名 + 派生名） |
| `gen_rtl.py` | 生成 614 个静态门的 Verilog `gen/nl_gates.v` |
| `gen_tb.py` | 生成内联向量的 Icarus testbench `gen/tb_inline.v` |
| `latch_check.py` / `latch_model_test.py` / `latch_phase_split.py` | latch 使能自动推导的验证与失败分析 |
| `glitch.py` | 关联“相位内多次翻转”与 latch 失败 |
| `trace_latch.py` / `trace3.py` | 打印单节点/单个 latch 的逐半周期轨迹 |
| `pla.py` / `pla_gen.py` | 译码阵列抽取：122 条线 × 29 字面量 × 647 项，生成 `gen/pla.v` |
| `pla_stats.py` / `pla_cover.py` | 阵列结构/共享/覆盖率；129 个 op* 节点的覆盖差集 |
| `nextstate.py` | 边界采样学 next-state 函数（28.6% 可解，证明边界不够） |
| `event_analysis.py` | 事件级轨迹 → 258 位 latch 使能，导出 `gen/latch_table.csv` |
| `gen_state.py` | 生成时钟门控 latch → `gen/nl_state.v` |
| `path_extract.py` | 通路枚举抽取（结构精确）：883 个节点 |
| `gen_rtl2.py` | 883 节点 → `gen/nl_gates.v` + 内联向量 tb |
| `event_merge.py` | 合并多段事件轨迹，判定 latch 使能（263 位，195 个时钟门控） |
| `bdd.py` / `sym_extract.py` | ROBDD + 导通函数不动点（定位出 135 个“互相递归”的 ALU/PC 节点） |
| `sym_classify.py` | 把剩余上拉节点分类：21 个恒 1、135 个 BDD 溢出 |
| `topo_extract.py` | **按依赖序**做 BDD 抽取（1037/1039 个上拉节点），ALU 31/32 |
| `bdd2v.py` | BDD → ITE 网表 `gen/nl_bdd.v`（967 条 mux），Icarus 验证 0 失配 |
| `rest_nodes.py` | 统计既非上拉也非状态的 124 个 pass 节点 |
| `pass_extract.py` / `pass_classify.py` | pass 节点函数判定（62 个）+ 其余分类（pad/dpc/时钟） |
| `alias_gen.py` | 62 个 pass 节点 → `gen/nl_alias.v`，Icarus 验证 0 失配 |
| `event_group.py` | 用“导通割集”推导 latch 使能（结果更差：21，作为反例保留） |
| `full_model.py` | 全节点 `A?0:(G?1:hold)` 方程模型（519/1159，证明边界级方程不完整） |
| `fail2.py` | 定位 2 个失败上拉节点 |

## M1/M2 产物（`gen/`）

```bash
python3 state_table.py out/a20k gen     # -> gen/state_table.csv  (566 位)
python3 name_table.py  out/a20k gen     # -> gen/name_table.csv   (1725 位)
python3 gen_rtl.py     out/a20k gen     # -> gen/nl_gates.v       (614 个 assign)
python3 gen_tb.py      out/a20k gen     # -> gen/tb_inline.v
iverilog -o /tmp/sim gen/tb_inline.v gen/nl_gates.v && vvp /tmp/sim
# => checked 32 vectors x 614 nodes: 0 mismatches

# 译码阵列（M3）
python3 pla_gen.py out/a20k gen
iverilog -o /tmp/pla gen/tb_pla.v gen/pla.v && vvp /tmp/pla
# => PLA: 24 vectors x 122 lines: 0 mismatches

# 事件级轨迹（M4）
./trace_e ../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin 0x4000 8000 out/ev8k 0
python3 event_analysis.py out/ev8k.ev out/a20k.nodes gen/state_table.csv
python3 gen_state.py && iverilog -o /tmp/st gen/nl_state.v
```

## 构建与运行

```bash
# C 侧
cd src/perfect6502 && make            # 生成 perfect6502.o netlist_sim.o
cd ../../work
cc -O3 -I../src/perfect6502 -o trace      trace.c      ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
cc -O3 -I../src/perfect6502 -o trace_i    trace.c      netlist_sim_i.c ../src/perfect6502/perfect6502.o

# 跑 AllSuiteA（镜像基址 $4000），20k 周期，dump 全节点
./trace_i ../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin 0x4000 20000 out/a20k 40000

# 分析
python3 analyze.py out/a20k       # 560 / 0 / 292
python3 learn.py   out/a20k       # 1479 组合 / 220 时序 / 26 过宽
python3 sp_extract.py out/a20k    # 614 通过 / 1 失败 / 424 跳过
python3 check_sources.py
python3 stats.py
```

## 实测结论（与报告一致）

* AllSuiteA 在网表上跑通：`$0210 = FF`。
* 560/1725 节点至少一次仅由电荷决定值（32.5%）；周期级最小状态 ≈ 220 位。
* 1479 节点可由 ≤14 个局部门控解释；220 个不能（其中 211 与电荷集合重合；8 个是 `db0..db7`）。
* 614 个“干净”串并联门抽取后在 20k 周期上 100% 通过；424 个属于 pass-transistor/ratio 结构。
* Python 复刻版与前 4 个半周期逐位一致，第 5 个半周期在 ALU 进位链上分歧 ⇒ **该语义依赖求值顺序**，`netlist_sim.c` 必须被当作规范。

## 已知问题（记录，不隐藏）

* `sim.py` 尚未做到长程 bit-exact：分歧集中在动态节点（ALU 进位、`C12/C23`、`#(AxBxC)3` 等），
  说明工作队列的依赖顺序仍有细节与 C 版不同；架构级等价尚未在此实现上验证。
* `sp_extract.py` 的“干净门”判据很保守：内部节点必须是私有节点，因此跳过了 424 个节点；
  真正完整的抽取需要引入 latch/mux/多驱动节点三类原语（参见 pmonta 的 `netlist_util.py`）。
* `learn.py` 的支持集是局部的（1 跳 pass 邻居），对时钟/复位这类大扇出节点不适用（26 个“过宽”）。
