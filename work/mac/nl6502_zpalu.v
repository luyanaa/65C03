// nl6502_zpalu.v -- zero-page ALU coprocessor (v1) for the netlist 6502
//
// Same design rule as nl6502_mac.v: this block is *outside* the CPU.  It
// replaces no netlist node equation, so the model stays bit-exact by
// construction and neither yardstick of MEMORY.md §2 can move.
//
// HOW THE CPU IS EXTENDED WITHOUT PATCHING THE NETLIST
//
//   A NOP-family opcode that the netlist already executes legally is used as an
//   "escape": the CPU fetches it (2 bytes, reads one operand byte, writes
//   nothing, touches no flag), and this block watches the CPU bus, decodes the
//   escape externally, pulls rdy low and performs the real operation with its
//   own bus cycles ("stolen" cycles).  From the outside the escape instruction
//   simply gets slower -- that is the whole trick.
//
//   Every instruction is 2 bytes (escape opcode + one zero-page operand),
//   because a third byte would be fetched by the CPU as an opcode.  The second
//   zero-page address comes from D, an 8-bit pointer *inside* this block, set
//   by LDZ.
//
//      opcode  mnemonic   semantics                   stolen bus cycles
//      0x04    LDZ  zp    D <- zp                     0
//      0x80    MOVZ zp    ZP[D]   <- ZP[zp]           1 read + 1 write
//      0x44    ADDZ zp    ZP[D]   <- ZP[D]  + ZP[zp]  2 reads + 1 write
//      0x64    SUBZ zp    ZP[D]   <- ZP[D]  - ZP[zp]  2 reads + 1 write
//      0x82    INCW zp    ZP16[zp]<- ZP16[zp] + 1     2 reads + 2 writes
//      0x89    DECW zp    ZP16[zp]<- ZP16[zp] - 1     2 reads + 2 writes
//      0xC2    ADDW zp    ZP16[D] <- ZP16[D]+ZP16[zp] 4 reads + 2 writes
//      0xE2    SUBW zp    ZP16[D] <- ZP16[D]-ZP16[zp] 4 reads + 2 writes
//
//   All eight are legal 2-byte NOPs on a real NMOS 6502 (0x04/0x44/0x64 are
//   "NOP zp", 0x80/0x82/0x89/0xC2/0xE2 are "NOP #imm"), so the model does not
//   have to define a new opcode and no gate of the CPU changes.
//
//   *** 0x64 is also the opcode SPEC.md §9.2 reserves for a future FEAT=stz
//   "STZ zp".  If that feature is ever enabled the CPU consumes 0x64 itself
//   instead of executing a NOP and the SUBZ escape goes dead.  Flagged, not
//   resolved: the docs and the memory map are the user's. ***
//
//   ZP16[zp] is the little-endian pair ZP[zp] (low) / ZP[zp+1] (high).  The
//   address arithmetic is 8 bit, so the pair is confined to the zero page and
//   wraps: INCW $FF with ZP[$FF]/ZP[$00] = $FF/$20 turns $20FF into $2100.
//   Every *W operation is two 8-bit ALU passes through ONE 9-bit adder with a
//   registered carry/borrow between them -- there is no 16-bit datapath.
//
// NO FLAGS.  P cannot be written from outside the chip, so nothing here can
// produce a carry flag, a comparison or a branch; ADDZ/SUBZ/ADDW/SUBW compute
// and store, they do not report.  CMP/branch belong in the netlist (SPEC §9.2).
//
// PORTS
//
//   CPU side (read-only observation, one bus cycle per clk):
//     ab[15:0], din[7:0], we, sync   -- as on nl6502_flat
//     we: **1 = the CPU reads (R/W), 0 = the CPU writes** -- the polarity of
//         nl6502_flat's `we` and nl6502_mac's `we`.  `sync` marks a fetch.
//     hold                          -- drive the CPU's `rdy` (hold -> rdy = 0)
//   Bus master side (the SoC muxes this onto the real memory bus):
//     bus_req, bus_ab[15:0], bus_we, bus_do[7:0], bus_di[7:0]
//     bus_we has the same polarity as `we` (1 = read); bus_ab[15:8] is always 0.
//   busy                            -- observation/debug
//
//   `ab` is *not* used by the decode: the escape is found from SYNC + din,
//   which is what the CPU itself uses to fetch the opcode.  The input is kept
//   because the port list is the SoC contract and the bus mux needs it.
//
// CYCLE COUNT (measured by work/mac/tb_zpalu.v; "stolen" counts only bus
// cycles owned by this block, the escape instruction itself costs the CPU
// fetch + operand = 2 cycles)
//
//   instruction  stolen  program cycles (RDY_MODE=0, the default and the mode
//                        measured on the switch-level reference)
//   LDZ $04        0      3      (the NOP zp dummy read is real, see below)
//   MOVZ $80       2      4
//   ADDZ $44       3      6
//   SUBZ $64       3      6
//   INCW $82       4      6
//   DECW $89       4      6
//   ADDW $C2       6      8
//   SUBW $E2       6      8
//
//   RDY_MODE=1 -> one cycle more per instruction (2+stolen, 3+stolen).  Which
//   one is right was decided by putting this block into the C reference
//   (work/zpalu_c.c, SPEC.md §9.9.6): the netlist freezes on the cycle in
//   progress, i.e. RDY_MODE=0.  With RDY_MODE=1 the C model latches the OPCODE
//   as the operand and writes garbage -- so 1 is not "conservative", it is
//   wrong.  tb_zpalu.v still sweeps both.
//
// MICRO-SEQUENCER: 8 states (3 bits), no microcode ROM -- every state emits a
//   fixed micro-operation and only the bus-address / ALU selects depend on the
//   opcode.  ST_IDLE, ST_OPND, ST_S1..ST_S6.  ST_S1 is identical for all seven
//   bus-owning instructions (read ZP[zp]); the step count is per opcode: MOVZ
//   2, ADDZ/SUBZ 3, INCW/DECW 4, ADDW/SUBW 6.  bus_req is high exactly in
//   ST_S1..ST_S6; hold is the same window (RDY_MODE = 1) or one cycle shorter
//   (RDY_MODE = 0).
//
// COST (measured, not estimated; flow work/syn_zpalu.ys, yosys 0.68, one fresh
//   process per block.  For scale the CPU is 3592 cells / 5.307 mm^2 / 423 DFF
//   on TR10, SPEC.md §9.6 -- this block is outside the netlist, so the numbers
//   are additive.)
//
//   target     RDY_MODE=0 (default, correct)   RDY_MODE=1 (see A3)
//   TR10 1um   428 cells / 681930 um^2         439 cells / 684817 um^2
//              = 0.682 mm^2, 55 DFF, 31.0% seq = 0.685 mm^2, 55 DFF, 30.9% seq
//              11.9% of the CPU cells,          12.2% / 12.9% of the CPU
//              12.8% of the CPU area            13.0% of its 423 DFF
//   xc7        55 FDRE, 99 LUT (7 LUT2,       55 FDRE, 89 LUT (7 LUT2,
//              12 LUT3, 7 LUT4, 21 LUT5,       14 LUT3, 8 LUT4, 28 LUT5,
//              52 LUT6), 33 MUXF (25 MUXF7,    32 LUT6), 28 MUXF (19 MUXF7,
//              8 MUXF8), 8 CARRY4, 3 INV        9 MUXF8), 8 CARRY4, 3 INV
//              + 36 IBUF / 28 OBUF / 1 BUFG     (the 13 ports are 64 bits)
//
//   Both columns are the same RTL through the same wrapper and the same
//   -flatten/ABC path, so they differ in the hold expression only -- and yet
//   RDY_MODE=0 is 11 cells LARGER here.  That is inside this flow's own spread:
//   the same RDY_MODE=0 netlist came out as 433 cells when the top was the bare
//   chparam'd module instead of the wrapper.  Conclusion: the parameter costs
//   nothing measurable (+-2.5% of 12.8% of the CPU), so pick it by correctness
//   and not by area.  For comparison the MAC is 784 cells / 1.080 mm^2 (array)
//   and 623 / 0.956 (serial), so this block is 55%/63% of the array MAC.
//
//   The 55 DFF are exactly the RTL state: dptr 8, zptr 8, blo 8, bhi 8, alo 8,
//   ahi 8, cbit 1, op 3, state 3.  `check` reports 0 problems and no latch or
//   memory is inferred in any of the four blocks (the log of the first stat,
//   taken right after `proc; opt -fast`, shows only $add/$eq/$mux/$logic cells).
//
// UNVERIFIED -- read this before trusting anything above:
//   * the RDY/stall timing of the netlist -- the A-block below is the only
//     place the design commits to a reading of it, and it is a parameter;
//   * whether SYNC and din line up on the same clk edge in nl6502_flat (A1/A2);
//   * the dummy read of "NOP zp" (0x04/0x44/0x64) on this netlist's cycle
//     count, and that 0x04/0x44/0x64/0x80/0x82/0x89/0xC2/0xE2 really are
//     decoded as NOPs with no side effect inside the netlist;
//   * the program-level cycle count through the real CPU: only the bus
//     protocol is verified, in tb_zpalu.v, against a bus model;
//   * rst aborts an operation wherever it is (state -> ST_IDLE, hold -> 0).  If
//     the CPU is frozen at that moment it is released mid-instruction, so the
//     SoC has to assert the CPU's `res` together with this rst -- A5 is only
//     about the polarity, this is about doing it at all.
`timescale 1ns/1ps
module nl6502_zpalu #(
    // =====================================================================
    // ASSUMPTIONS ABOUT THE CPU-SIDE PROTOCOL -- ALL UNVERIFIED -- one block
    // (the RDY semantics of the netlist are being measured elsewhere; nothing
    // in this block is confirmed by a measurement in this repo)
    //
    // A1. One clk edge = one bus cycle, and ab/we/din/sync of a cycle are
    //     stable when that cycle is sampled at its clk edge, i.e. the SoC hands
    //     over a whole-cycle view.  SPEC.md §9.6 records that in the L2 model
    //     SYNC is already high for one half cycle while din still holds the
    //     previous instruction's data; if the same is true at the edge used
    //     here, the SoC has to align SYNC and din -- a half cycle is invisible
    //     to this block.  Concretely (uncommitted trace work in work/out, see
    //     the note at the end of A3): SYNC goes high in the phi1 half of a T1
    //     cycle, while the opcode byte only appears in din in that cycle's phi2
    //     half, so "one clk edge = one bus cycle" has to mean the phi2 (memory
    //     access) edge.  Presenting the phi1 edge instead would decode the
    //     previous cycle's byte.
    // A2. din is the fetched opcode on a cycle with SYNC & R/W high, and the
    //     operand byte of the escape instruction on the following cycle.
    // A3. hold = 1 during a cycle freezes the CPU.  Every steal cycle is
    //     covered by hold in both values of RDY_MODE -- the ONLY freedom left
    //     is how early hold has to go high:
    //       RDY_MODE = 1 (default)  hold covers the operand cycle too
    //             (OPND..SN).  Safe under BOTH readings below: if a hold seen
    //             in cycle C freezes C, the operand cycle is the one that gets
    //             suspended (the byte is on the bus either way, so nothing is
    //             lost and the instruction costs one extra cycle); if the chip
    //             only acts on a hold one cycle later, this is what blocks
    //             S1..SN+1 at all.
    //       RDY_MODE = 0  hold = the steal cycles (S1..SN) only, i.e. one cycle
    //             cheaper, and only correct if a hold seen in cycle C freezes
    //             cycle C.  If the effect is delayed, the CPU runs one cycle
    //             ahead of the bus and fetches an opcode out of our write data.
    //     Neither value drops hold before the last steal cycle: a CPU that
    //     proceeds on a cycle where the block owns the bus would do the same.
    //     LDZ (0 stolen cycles) never asserts hold at all.
    //
    //     Which value is the right one is decided by one measurement, and
    //     work/out/trace_rdy_report.txt (uncommitted, another agent's work in
    //     progress -- NOT a verification of this block) currently reads like
    //     "same cycle": rdy=0 driven in the phi2 half of a read freezes that
    //     very cycle, the CPU re-presents the same address/R-W once per cycle
    //     until release, and it advances in the first cycle with rdy high
    //     again.  That is RDY_MODE = 0 (one cycle cheaper, 2+stolen).  Set
    //     RDY_MODE = 0 only when that measurement is settled; the value is the
    //     whole difference, nothing else in this file changes.
    // A4. SYNC & R/W marks an opcode fetch; no escape opcode is recognized
    //     while busy (state != ST_IDLE), so an escape byte appearing as data
    //     only costs the CPU its NOP.
    // A5. rst is active high and synchronous (as in nl6502_mac); the chip's RES
    //     is active low, so the SoC inverts.
    // =====================================================================
    parameter integer RDY_MODE = 0   // 0 = measured pairing with the netlist (SPEC.md §9.9.6)
)(
    input  wire        clk,
    input  wire        rst,       // active high, synchronous
    // ---- CPU side (observation only)
    /* verilator lint_off UNUSEDSIGNAL */   // see the port note in the header:
    input  wire [15:0] ab,                 // the decode uses SYNC + din, not ab
    /* verilator lint_on UNUSEDSIGNAL */
    input  wire [7:0]  din,
    input  wire        we,        // 1 = CPU reads (R/W), 0 = CPU writes
    input  wire        sync,      // 1 = this cycle is an opcode fetch
    output wire        hold,      // -> CPU rdy (0 = CPU frozen)
    // ---- bus master side (SoC muxes this onto the memory bus)
    output wire        bus_req,
    output wire [15:0] bus_ab,
    output wire        bus_we,    // 1 = read, 0 = write (same polarity as we)
    output wire [7:0]  bus_do,
    input  wire [7:0]  bus_di,
    // ---- observation
    output wire        busy
);
    // ---------------------------------------------------------------- opcodes
    localparam [2:0] OP_LDZ  = 3'd0,
                     OP_MOVZ = 3'd1,
                     OP_ADDZ = 3'd2,
                     OP_SUBZ = 3'd3,
                     OP_INCW = 3'd4,
                     OP_DECW = 3'd5,
                     OP_ADDW = 3'd6,
                     OP_SUBW = 3'd7;

    // ---------------------------------------------------------------- states
    localparam [2:0] ST_IDLE = 3'd0,
                     ST_OPND = 3'd1,
                     ST_S1   = 3'd2,
                     ST_S2   = 3'd3,
                     ST_S3   = 3'd4,
                     ST_S4   = 3'd5,
                     ST_S5   = 3'd6,
                     ST_S6   = 3'd7;

    // ------------------------------------------------------------- registers
    reg [2:0]  state = ST_IDLE;
    reg [2:0]  op    = OP_LDZ;
    reg [7:0]  dptr  = 8'h00;    // D   : the destination pointer
    reg [7:0]  zptr  = 8'h00;    // zp  : the operand byte of this instruction
    reg [7:0]  blo   = 8'h00;    // ZP[zp]   (source low  / lo byte of INCW/DECW)
    reg [7:0]  bhi   = 8'h00;    // ZP[zp+1] (source high / hi byte of INCW/DECW)
    reg [7:0]  alo   = 8'h00;    // ZP[D]    (destination low)
    reg [7:0]  ahi   = 8'h00;    // ZP[D+1]  (destination high)
    reg        cbit  = 1'b0;     // carry / borrow between the two byte passes

    // ------------------------------------------------------------ opcode map
    // {valid, code}; anything not listed is not an escape opcode.
    function [3:0] decode;
        input [7:0] b;
        begin
            case (b)
                8'h04:   decode = {1'b1, OP_LDZ };
                8'h80:   decode = {1'b1, OP_MOVZ};
                8'h44:   decode = {1'b1, OP_ADDZ};
                8'h64:   decode = {1'b1, OP_SUBZ};
                8'h82:   decode = {1'b1, OP_INCW};
                8'h89:   decode = {1'b1, OP_DECW};
                8'hC2:   decode = {1'b1, OP_ADDW};
                8'hE2:   decode = {1'b1, OP_SUBW};
                default: decode = 4'b0000;
            endcase
        end
    endfunction

    // last micro-step of an opcode, as a state value
    function [2:0] last_state;
        input [2:0] o;
        begin
            case (o)
                OP_MOVZ:          last_state = ST_S2;
                OP_ADDZ, OP_SUBZ: last_state = ST_S3;
                OP_INCW, OP_DECW: last_state = ST_S4;
                default:          last_state = ST_S6;   // ADDW / SUBW
            endcase
        end
    endfunction

    wire [3:0] dec  = decode(din);
    wire       dvld = dec[3];
    wire [2:0] dop  = dec[2:0];

    wire       is_step = (state >= ST_S1);
    wire       is_last = is_step && (state == last_state(op));

    // --------------------------------------------------------- 8-bit datapath
    // one 9-bit add/subtract; a 16-bit operation uses it twice (lo, then hi)
    localparam [2:0] AX_ALO = 3'd0, AX_AHI = 3'd1, AX_BLO = 3'd2, AX_BHI = 3'd3;
    localparam [2:0] BX_ALO = 3'd0, BX_AHI = 3'd1, BX_BLO = 3'd2, BX_BHI = 3'd3,
                     BX_ONE = 3'd4, BX_ZER = 3'd5;
    localparam [1:0] CI_0 = 2'd0, CI_1 = 2'd1, CI_C = 2'd2, CI_NC = 2'd3;

    reg  [1:0] asel;                 // 0 = zp, 1 = zp+1, 2 = D, 3 = D+1
    reg        bwr;                  // 1 = bus write
    reg        ld_blo, ld_bhi, ld_alo, ld_ahi;   // read-data latch enables
    reg  [2:0] axsel, bxsel;
    reg  [1:0] cisel;
    reg        asub, wbypass, cld;

    wire [7:0] ax = (axsel == AX_ALO) ? alo : (axsel == AX_AHI) ? ahi :
                    (axsel == AX_BLO) ? blo : bhi;
    wire [7:0] bx = (bxsel == BX_ALO) ? alo : (bxsel == BX_AHI) ? ahi :
                    (bxsel == BX_BLO) ? blo : (bxsel == BX_BHI) ? bhi :
                    (bxsel == BX_ONE) ? 8'h01 : 8'h00;
    wire       acin = (cisel == CI_0) ? 1'b0 : (cisel == CI_1) ? 1'b1 :
                      (cisel == CI_C) ? cbit : ~cbit;
    // subtract = two's complement: a + ~b + ~borrow_in
    wire [8:0] asum = {1'b0, ax} + {1'b0, (asub ? ~bx : bx)} + {8'b0, acin};
    wire       acout = asub ? ~asum[8] : asum[8];   // carry-out / borrow-out
    wire [7:0] wdata = wbypass ? blo : asum[7:0];

    // --------------------------------------------------------- micro-control
    // Every state emits one fixed micro-operation; only the bus-address and ALU
    // selects depend on the opcode.  All outputs are assigned on every path, so
    // no latch can be inferred.
    always @* begin
        asel    = 2'd0;
        bwr     = 1'b0;
        ld_blo  = 1'b0;
        ld_bhi  = 1'b0;
        ld_alo  = 1'b0;
        ld_ahi  = 1'b0;
        axsel   = AX_ALO;
        bxsel   = BX_ZER;
        cisel   = CI_0;
        asub    = 1'b0;
        cld     = 1'b0;
        wbypass = 1'b0;
        case (state)
            ST_S1: begin                       // read ZP[zp] -> blo (all ops)
                asel   = 2'd0;
                bwr    = 1'b0;
                ld_blo = 1'b1;
            end
            ST_S2: begin
                case (op)
                    OP_MOVZ: begin             // write ZP[D] = blo
                        asel    = 2'd2;
                        bwr     = 1'b1;
                        wbypass = 1'b1;
                    end
                    OP_ADDZ, OP_SUBZ: begin    // read ZP[D] -> alo
                        asel   = 2'd2;
                        bwr    = 1'b0;
                        ld_alo = 1'b1;
                    end
                    default: begin             // read ZP[zp+1] -> bhi
                        asel   = 2'd1;
                        bwr    = 1'b0;
                        ld_bhi = 1'b1;
                    end
                endcase
            end
            ST_S3: begin
                case (op)
                    OP_ADDZ: begin             // write ZP[D] = alo + blo
                        asel = 2'd2; bwr = 1'b1;
                        axsel = AX_ALO; bxsel = BX_BLO; asub = 1'b0; cisel = CI_0;
                    end
                    OP_SUBZ: begin             // write ZP[D] = alo - blo
                        asel = 2'd2; bwr = 1'b1;
                        axsel = AX_ALO; bxsel = BX_BLO; asub = 1'b1; cisel = CI_1;
                    end
                    OP_INCW: begin             // write ZP[zp] = blo + 1
                        asel = 2'd0; bwr = 1'b1; cld = 1'b1;
                        axsel = AX_BLO; bxsel = BX_ONE; asub = 1'b0; cisel = CI_0;
                    end
                    OP_DECW: begin             // write ZP[zp] = blo - 1
                        asel = 2'd0; bwr = 1'b1; cld = 1'b1;
                        axsel = AX_BLO; bxsel = BX_ONE; asub = 1'b1; cisel = CI_1;
                    end
                    default: begin             // ADDW/SUBW: read ZP[D] -> alo
                        asel   = 2'd2;
                        bwr    = 1'b0;
                        ld_alo = 1'b1;
                    end
                endcase
            end
            ST_S4: begin
                case (op)
                    OP_INCW: begin             // write ZP[zp+1] = bhi + carry
                        asel = 2'd1; bwr = 1'b1;
                        axsel = AX_BHI; bxsel = BX_ZER; asub = 1'b0; cisel = CI_C;
                    end
                    OP_DECW: begin             // write ZP[zp+1] = bhi - borrow
                        asel = 2'd1; bwr = 1'b1;
                        axsel = AX_BHI; bxsel = BX_ZER; asub = 1'b1; cisel = CI_NC;
                    end
                    default: begin             // ADDW/SUBW: read ZP[D+1] -> ahi
                        asel   = 2'd3;
                        bwr    = 1'b0;
                        ld_ahi = 1'b1;
                    end
                endcase
            end
            ST_S5: begin                       // ADDW/SUBW: write ZP[D] = alo +/- blo
                asel = 2'd2; bwr = 1'b1; cld = 1'b1;
                axsel = AX_ALO; bxsel = BX_BLO;
                asub  = (op == OP_SUBW);
                cisel = (op == OP_SUBW) ? CI_1 : CI_0;
            end
            ST_S6: begin                       // ADDW/SUBW: write ZP[D+1] with carry
                asel = 2'd3; bwr = 1'b1;
                axsel = AX_AHI; bxsel = BX_BHI;
                asub  = (op == OP_SUBW);
                cisel = (op == OP_SUBW) ? CI_NC : CI_C;
            end
            default: begin
                asel = 2'd0;
                bwr  = 1'b0;
            end
        endcase
    end

    // ------------------------------------------------------- sequencer (FSM)
    wire fetch_hit = (state == ST_IDLE) && sync && we && dvld;

    always @(posedge clk) begin
        if (rst) begin
            state <= ST_IDLE;
            op    <= OP_LDZ;
            dptr  <= 8'h00;
            zptr  <= 8'h00;
            blo   <= 8'h00;
            bhi   <= 8'h00;
            alo   <= 8'h00;
            ahi   <= 8'h00;
            cbit  <= 1'b0;
        end else begin
            case (state)
                ST_IDLE: begin
                    if (fetch_hit) begin
                        op    <= dop;
                        state <= ST_OPND;
                    end
                end
                ST_OPND: begin
                    zptr <= din;                        // the operand byte
                    if (op == OP_LDZ) begin
                        dptr  <= din;                   // D <- zp, zero bus cycles
                        state <= ST_IDLE;
                    end else begin
                        state <= ST_S1;
                    end
                end
                default: begin                          // ST_S1 .. ST_S6
                    if (ld_blo) blo  <= bus_di;
                    if (ld_bhi) bhi  <= bus_di;
                    if (ld_alo) alo  <= bus_di;
                    if (ld_ahi) ahi  <= bus_di;
                    if (cld)    cbit <= acout;
                    state <= is_last ? ST_IDLE : state + 3'd1;
                end
            endcase
        end
    end

    // ---------------------------------------------------------------- outputs
    wire [7:0] zp1 = zptr + 8'd1;      // zero-page wrap is the intended
    wire [7:0] dp1 = dptr + 8'd1;      // 6502 behaviour (see header)

    assign bus_req = is_step;
    assign bus_ab  = (asel == 2'd0) ? {8'h00, zptr} :
                     (asel == 2'd1) ? {8'h00, zp1 } :
                     (asel == 2'd2) ? {8'h00, dptr} : {8'h00, dp1};
    assign bus_we  = ~bwr;
    assign bus_do  = wdata;

    // hold covers every steal cycle, plus (RDY_MODE = 1) the operand cycle
    assign hold = is_step ||
                  ((RDY_MODE != 0) && (state == ST_OPND) && (op != OP_LDZ));
    assign busy = (state != ST_IDLE);
endmodule
