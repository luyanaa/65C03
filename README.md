# 6502 网表 → L2 行为模型基线

把 NMOS 6502 的**晶体管级网表**（visual6502 / perfect6502 的 1725 节点提取）映射成可读、可仿真、
可综合的 RTL 行为模型，保真度定位在 **L2**。

| 层级 | 判据 | 本项目 |
|---|---|---|
| L1 | 连续时间开关级：电荷共享、亚相位事件 | **不做**（明确不需要） |
| **L2** | 两相非重叠时钟 + 状态位 + **每节点布尔函数精确** | **目标，已落地并量化** |
| L3 | 只对齐端口行为（aholme 风格） | 起点，已超越 |

不只"能跑指令"：每个内部节点的方程都从网表抽出来，并用**教师强制**逐状态位测量
next-state 函数是否精确（误差不累积）。

**本目录只有四样东西**：`README.md`（本文）、`6502-notes.md`（全过程记录，27 章）、
`docs-archive.tar.gz`（合并前的原始笔记，备查）、`src/` + `work/`（参考实现与工具）。

---

## 1 当前指标（都可复现，命令见 §6）

| 指标 | 值 | 说明 |
|---|---|---|
| **状态位 next-state 精确度** | **94.01%**（1966 / 32800 错） | 80 条记录 × 410 个 latch，每条记录重灌状态、只跑一个时钟边沿 |
| 完全精确的 latch | 219 / 410 | |
| 自由跑节点一致性 | 85.9%（17244 / 122160 错） | 80 个半周期 × 1725 节点，误差会累积 |
| 非法指令覆盖 | **256 / 256** | 含 ANE/LXA/SHA/SHX/SHY/TAS/LAS 的实测契约 |
| 可综合基线 | TR10 1 µm：3108 单元 / 4.87 mm²；xc7：394 FDRE / 1064 LUT / 78 MUXF | `gen/nl6502_synth_ff.v`，OpenROAD / yosys 已跑通 |

模型规模（节点账本对平 1725）：

```
410  latch（状态位，每半周期一次提交）
1117 组合方程（527 个 cloud 节点 + 590 个叶子/派生节点）
 13  动态节点（时钟链 cclk/cp1/dpc7_SS + 10 个 hold 节点）
183  residual 输入（预充/电荷节点，从轨迹读）
  8  数据总线 pad + 6 个外部 pad（res/irq/nmi/rdy/so/clk0）
  2  电源轨（558=vss→0，657=vcc→1）
```

---

## 2 三个建模约定（也是硬约束）

1. **每半周期一次提交，次序是"先捕获、后翻转时钟链"**。
   实测：先翻转再 ripple 会让误差从 9.4% 涨到 12.5%；提交点再加也只值 0.1 个百分点。
2. **183 个 residual 节点 + 8 个 pad 是输入**，不是内部逻辑。做 PPA 时不能吸收成常数。
3. **5.99% ≈ 当前抽象的地板**。三个候选解释都已排除：提交点个数（+0.1%）、
   每 latch 的捕获 slot（上界 +2%，真跑 −0.4%）、`en` 脉冲并集（12% 变差）。
   再往下必须引入 L1 的亚相位/电荷耦合信息。

---

## 3 变体参数清单（PPA / 新功能之前必须固定下来）

分三类：**S 类**改了就换一颗芯片；**M 类**是建模选择（改精度不改语义）；
**I 类**是实现旋钮。

### 3.1 S 类：真正的变体

**`ANE`/`LXA` 的悬空常数** —— 结果不是 (A, X, M) 的函数，那个"常数"是一条悬空内部总线的电平：

| 观测来源 | ANE 常数 | 上下文 |
|---|---|---|
| 本网表 + `sweep7` | **0xC0** | X=0, A=F0, imm=FF；8 种前导程序下稳定 |
| 本网表 + `sweep7` | 结果 = A&X | X=AA 时（与 0xC0 不同） |
| 本网表 + 早期 probe | **0x00** | `gen/opcode_probe_*.csv` |
| pmonta 网表 + iverilog 开关级 | **0xFF** | 其自带 `test-illegal-opcode-xaa` |

我们的 RTL 不硬编码它（从网表方程自然产生）。若要为 PPA 简化这条通路，必须参数化：

```verilog
parameter [7:0] ANE_CONST = 8'hC0;   // 现有网表在 sweep7 上下文下的值
parameter [7:0] LXA_CONST = 8'h00;   // LXA 与文献一致：A & M
```

**`ANC`/`ALR`/`ARR` 忽略立即数**（双源确认：本网表对 8 种前导程序完全不敏感）：

| opcode | 行为 | 备注 |
|---|---|---|
| ANC $0B/$2B | 结果 = A，立即数不参与；C = A 的 bit7 | |
| ALR $4B | 结果 = A>>1，立即数不参与；C = A 的 bit0 | pmonta 给 0：模型差异，非语义差异 |
| ARR $6B | 结果 = **带进位循环右移**，立即数不参与 | **C 参与**：C=1 时 F0 → F8 |
| LXA $AB | 结果 = A & M | 与文献一致 |

不要在新功能里"顺手修好"它们——那是另一颗芯片（如 65C02）。

**时钟相位**：`gen/dyn_init.csv` 给出 3 个时钟链节点在加载点的值（cclk=1, cp1=0, dpc7_SS=0）。
`PHASE_ALIGN` 退化为没有该表时的兜底（0 与参考轨迹同相，1 反相；反相时自由跑 21809 vs 19692）。

### 3.2 M 类：建模选择（影响精度，不影响语义）

**每半周期的提交时序 `SEQ_MODE`**

```
0  settle -> 提交 phi1 -> 翻转时钟链 -> settle -> 提交 phi2 -> settle   (M23)
1  先翻转 -> 反复(settle -> 提交全部) x COMMIT_ITER
2  settle -> 提交全部 -> 翻转 -> 反复(settle -> 提交全部)
3  settle -> 提交 slot0 -> 一次翻转全部 -> settle -> slot1 -> settle -> slot2
4  settle -> 提交 slot0 -> 逐个翻转 3 个时钟链节点，每次 settle + 提交 slot(i+1)   [默认]
```

教师强制实测：mode 0 = 9.48%，mode 1 = 12.45%，mode 2 = 12.69%，mode 3 = 9.36%，mode 4 = 9.39%
（在 depth-1 下拉修复之前）。**次序是物理的，不要改；提交点个数是建模选择。**

**每个 latch 的捕获 slot（`gen/latch_slot.csv`，410 bit）**

| slot | latch 数 | 含义 |
|---|---|---|
| 0 | 342 | 时钟链翻转之前捕获（M23 的 phi1 组） |
| 1 | 3 | cclk 翻转之后 |
| 2 | 53 | cp1 翻转之后 |
| 3 | 12 | dpc7_SS 翻转之后 |

统一 slot 0 → 89.77%，统一 slot 3 → 91.27%（单 slot 最好）；拟合 oracle 上界 91.92%，
但真跑 90.85%——latch 之间互相喂，**不能独立优化**。这张表是同一段 80 条记录上拟合的，
换程序可能掉；它也是 PPA 重定时必须保住的东西。

**其它旋钮**

| 参数 | 默认 | 说明 |
|---|---|---|
| `SETTLE_ITER` | 4 | 组合网收敛所需遍数（4 即不动点，8/16/32 逐位相同） |
| `COMMIT_ITER` | 2 | 仅 mode 1/2 使用 |
| `DOUBLE` | 0 | 每 slot 提交两次（透明 latch ripple）：12.00% vs 8.73%，**已排除** |
| `ENUNION` | 0 | `en_now \| en_start` 并集：7.32% vs 5.99%，**已排除** |
| `gen/pd1.json` | 61 节点 | 推挽节点的深度 1 下拉项（精确），已启用 |

### 3.3 I 类：实现旋钮（后续 PPA 用）

| 文件 | 内容 | 用途 |
|---|---|---|
| `gen/nl6502_flat.v` | assign 平面核，1:1 网表方程 | 面积极小、仿真极慢 |
| `gen/nl6502_seq.v` | 单 always 块，拓扑序 + 不变点 | **行为参考模型**（cosim 用） |
| `gen/nl6502_synth_ff.v` | 410 个 `en/dn/up` 触发器 + 590 个外部组合输入 | **可综合基线** |
| `gen/fpga/` | `gen_flat.py` 生成 | 上板用 |

---

## 4 目录

```
README.md              本文（指标 / 约定 / 变体参数 / 复现）
6502-notes.md          全过程记录：27 章，按 M1→M24 时间顺序，含决策总表与早期报告
docs-archive.tar.gz    合并前的原始笔记（备查）
src/                   参考实现（只读）
  perfect6502/           C 开关级仿真器 + netlist_6502.h（权威网表）
  aholme-6502/           早期 Verilog 改造（L3 起点）
  FPGA-netlist-tools/    pmonta SPICE 网表 + iverilog 开关级流程（交叉验证）
  v6502/ klaus/          节点命名表、Klaus Dormann 功能测试
work/                  全部工具（生成器 + 探针）
  gen/                 生成的 RTL、参数表、中间产物
  out/                 仿真轨迹（*.nodes = 81 × 216 字节位图，黄金数据）
```

参数表（都在 `work/gen/`）：`latch_slot.csv`（捕获相位）、`dyn_init.csv`（动态节点初值）、
`pd1.json`（精确下拉）、`latch_rule_class.csv`、`loop_rule.csv`、`map_buf.csv`、`name_table.csv`。

**结构性信息同时写在 RTL 里**（`work/gen/nl6502_seq.v` 文件头 + `localparam`），所以交付 RTL
不需要附带文档也能自证：文件头给出保真度定义、节点账本、3 条硬约束、变体参数与实测指标；
模块内以常量形式带着三张结构性表——

| localparam | 内容 |
|---|---|
| `[819:0] LATCH_SLOT` | 每个 latch 的捕获 slot（2 bit × 410） |
| `[12:0] DYN_INIT` | 13 个动态节点在加载点的值 |
| `[7:0] ANE_CONST` / `LXA_CONST` | 悬空常数（S 类变体，默认 0xC0 / 0x00） |

---

## 5 已知限制（诚实清单）

1. **5.99% 的状态位不精确**，集中在总线 latch（`sb0..7`、`idb0..7`、`adh/adl`）——
   pass-transistor 总线，值由半周期内的电荷耦合决定（L1 信息）。
2. **183 个 residual 节点是输入**，不是被建模的内部逻辑。
3. 推挽节点（`gen/nl_buf.v`）用"上拉形式"，115/123 丢掉了下拉通路；深度 1 的 61 个已精确修补，
   更深的下拉通路需要把通路枚举做全（深度 3 重枚举实测变差：17265 → 20030）。
4. 节点 695 / 700 是电荷节点，被错分类成组合节点（`q_C34_619` 因此 100% 错）——
   修法在提取器，不在打补丁。
5. ANE 常数是**真实变体**，不要硬编码。

---

## 6 复现（约 1 分钟）

```bash
cd ~/6503/work

# 行为参考模型（自由跑）
python3 gen_seq.py
iverilog -g2012 -o /tmp/c.vvp -s tb gen/tb_cosim.v gen/nl6502_seq.v && vvp /tmp/c.vvp
#   → cosim: half_cycles=80 errors=17244

# 状态位 next-state（教师强制，误差不累积）
python3 gen_force_tb.py
iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v gen/nl6502_seq.v
vvp /tmp/f.vvp +dump=out/m2.nodes
#   → force: records=80 errors=1966 (5.99%)

# 重新拟合捕获相位 / 残余构成 / 非法指令契约
SEQ_MODE=4 NSLOT=4 python3 fit_slot.py
python3 gen_resid_tb.py && iverilog -g2012 -o /tmp/x.vvp -s tb gen/tb_resid.v gen/nl6502_seq.v \
  && vvp /tmp/x.vvp && python3 analyze_resid.py
cc -O3 -I../src/perfect6502 -o sweep7 sweep7.c \
  ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o -lm && ./sweep7
```

综合（Docker `hpretl/iic-osic-tools:latest`，PDK 在 `~/TR10`）：

```bash
cd ~/6503/work && yosys -s syn_xc7.ys      # FPGA：394 FDRE / 1064 LUT / 78 MUXF
cd ~/6503/work && yosys -s syn_flat.ys     # TR10 1um：3108 单元 / 4.87 mm²

# FEAT=zw（zero-page windows，SPEC.md §9.6）：先带特性重新生成平面核
cd ~/6503/work && FEAT=zw OUT_SUFFIX=_zw python3 gen_flat.py
cd ~/6503/work && yosys -s syn_xc7_zw.ys       # 同一镜像下 +10 FDRE / +10 LUT / +16 MUXF / +7 CARRY4
cd ~/6503/work && yosys -s syn_flat_asic_zw.ys # 同一镜像下 +98 单元 / +10 DFF / +0.169 mm²
```

注：上面两行基线数是旧版 yosys 记的；当前镜像（Yosys 0.68）下基线本身是
407 FDRE / 1492 LUT / 205 MUXF、3592 单元 / 5.307 mm²（面积用 `stat -liberty` 取），
所以 `FEAT=zw` 的代价按**同一镜像的前后差**记，详见 `SPEC.md` §9.6。

---

## 7 代码即记录：想找什么去哪个脚本

过程记录不再单独维护——**每个脚本的 docstring 就是那一轮的推理与结论**，跑一次就能复现。
按用途索引：

| 想找 | 去这里 |
|---|---|
| 生成行为参考模型（唯一入口） | `work/gen_seq.py`（`SEQ_MODE`/`SLOT_CSV`/`ENUNION`/`DOUBLE` 都在文件头注释里） |
| 生成 assign 平面核 / 可综合基线 / FPGA 版 | `work/gen_flat.py`（`FEAT=` 特性开关同 `gen_seq.py`）、`work/gen_synth.py`、`work/gen_cloud.py` |
| 综合脚本（xc7 / TR10，另有 `FEAT=zw` 版） | `work/syn_xc7.ys`、`work/syn_flat_asic.ys`、`work/syn_xc7_zw.ys`、`work/syn_flat_asic_zw.ys` |
| 教师强制测量（状态位 next-state） | `work/gen_force_tb.py`（含"为什么误差不能累积"的说明） |
| 自由跑 cosim 测试台 | `work/gen_cosim_tb.py` |
| 残余构成分析 | `work/gen_resid_tb.py` + `work/analyze_resid.py` |
| 逐 latch 规则反解 / 相位集中度 | `work/analyze_latch_transition.py`、`work/analyze_loop_phase.py` |
| 捕获 slot 拟合 | `work/fit_slot.py`（含"oracle ≠ 真跑"的原因） |
| A/G 可达性、BDD、云方程 | `work/full_model.py`、`work/bdd.py`、`work/learn.py`、`work/nl.py` |
| 推挽节点通路枚举（及为何深度 3 不可用） | `work/pp_extract.py`、`work/buf_pullupdown.py`、`work/split_buf.py` |
| 节点→块划分 / latch→寄存器归属 | `work/blocks_spec.py`、`work/gen_blocks.py`、`work/latch_attr.py`、`work/slice_attr.py` |
| 非法指令契约（256 opcode 扫描） | `work/sweep3.c` … `work/sweep6.c`、`work/annotate_opcodes.py` |
| 非法指令的历史依赖实验 | `work/sweep7.c` |
| 开关级轨迹（含逐周期节点 dump） | `work/trace.c`、`work/regtrace.c` |
| 定义可综合模块的边界 | `SPEC.md` |
| zero-page windows（`FEAT=zw`）的门禁 | `work/zw_gate.py`（说明见 `SPEC.md` §9.6） |

约定：新发现写进**脚本 docstring** 与 `SPEC.md`，不再新建 markdown 过程记录。

---

## 8 许可证

本项目（生成器、RTL、测试台、文档）以 **Apache License 2.0** 发布，见 `LICENSE`。

**关于网表来源**：模型由 visual6502 / perfect6502 的晶体管网表推导而来，该网表数据由
Greg James、Brian Silverman、Barry Silverman 以 **CC BY-NC-SA 3.0**（署名—非商业—相同方式共享）
发布。网表本身不在本仓库内（`src/` 下的克隆仅作本地参考、不纳入提交）。
若要把本模型用于**商业用途**，需要自行取得网表数据的相应授权——Apache-2.0 只覆盖本项目
自己写的代码与文档，不改变上游数据集的条款。
