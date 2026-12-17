// ============================================================================
// tb_zpalu.v -- self-checking bus-level test for work/mac/nl6502_zpalu.v
//
// WHAT IS DRIVEN
//   The testbench is a complete (if tiny) SoC: a 64K RAM model, a CPU-side bus
//   driver that executes escape instructions cycle by cycle, and the bus mux
//   the real system would use (whoever owns the bus picks the memory address).
//   The reference result of every instruction is computed in the testbench with
//   Verilog integer arithmetic -- not by a second copy of the RTL.
//
// WHAT IS CHECKED
//   * every instruction against the reference, byte for byte, over the whole
//     zero page (so a stray write anywhere in $00-$FF fails the run);
//   * the exact bus transaction list (address, read/write, write data, in
//     order) -- this is what proves ADDZ writes ZP[D] and not ZP[zp];
//   * the hold window: never during the escape fetch, never during the operand
//     cycle when RDY_MODE = 0, high in every cycle the block owns the bus, and
//     released again (hold reciprocates);
//   * stolen cycle counts per instruction (LDZ must be 0);
//   * busy, and that only the zero page is ever addressed;
//   * directed corner cases incl. the 16-bit carry/borrow across the byte
//     boundary ($20FF+1 -> $2100, $2000-1 -> $1FFF), D == zp, D = $FF wrap,
//     MOVZ not touching D;
//   * a random sweep of `NOP_ESC (default 2000) operations;
//   * rst: clears D (proved through the next ADDZ) and does not hurt RAM.
//
// THE CPU MODEL -- three knobs, all describing the *chip*, not the DUT
//   The RDY semantics of the netlist are not measured anywhere yet, so the
//   driver models the plausible readings and the DUT is checked against each:
//
//   RDYMODE  selects the DUT's parameter (see the A-block in nl6502_zpalu.v)
//            0: hold covers the steal cycles only          -> cost 2 + stolen
//            1: hold also covers the operand cycle         -> cost 3 + stolen
//   CPU_LAG  0: hold seen in cycle C freezes cycle C        (pairs with RDYMODE 0)
//            1: hold seen in cycle C freezes cycle C+1      (pairs with RDYMODE 1)
//   DUMMY_ZP 0: all eight escape opcodes are 2-cycle NOPs
//            1: 0x04/0x44/0x64 are "NOP zp" and the chip spends a third cycle
//               on the dummy read of ZP[zp]            -> cost +1 for those 3
//
//   Only the two matching pairs are valid configurations.  The defaults are the
//   safe pair (1,1); each line below is one run, from the repo root:
//
//     iverilog -g2012 -o /tmp/a.vvp -s tb_zpalu work/mac/tb_zpalu.v \
//              work/mac/nl6502_zpalu.v && vvp /tmp/a.vvp
//     iverilog -g2012 -DRDYMODE=0 -DCPU_LAG=0 -o /tmp/b.vvp -s tb_zpalu \
//              work/mac/tb_zpalu.v work/mac/nl6502_zpalu.v && vvp /tmp/b.vvp
//     iverilog -g2012 -DDUMMY_ZP=1 ...   (same two pairs, +1 cycle for the
//              three "NOP zp" opcodes; 4 runs in total)
//
//   The two readings of what a frozen CPU does internally ("does nothing" vs
//   "stretches the interrupted cycle") are indistinguishable on the bus with
//   this hold window, so only one of them is modelled.
//
// MAPPING TO THE NETLIST (not a measurement of this testbench -- it says which
// CPU model to trust).  Cross-checked against work/out/trace_rdy_report.txt,
// which is uncommitted work in progress by another agent: rdy=0 freezes the
// cycle in which it is driven, the CPU re-presents that (address, R/W) pair
// once per cycle, and it advances in the first cycle where rdy is high again.
// That is  -DRDYMODE=0 -DCPU_LAG=0, and a real 6502's "NOP zp" dummy read means
// -DDUMMY_ZP=1 for 0x04/0x44/0x64.  With that pair this file predicts:
//   LDZ 3 cycles, MOVZ 4, ADDZ/SUBZ 6, INCW/DECW 6, ADDW/SUBW 8
// (2 extra only for the three dummy-read opcodes).  Those numbers are model
// output, not a CPU run: nl6502_flat cannot execute a program (SPEC.md §9.7).
//
// PASS LINE:  "ZPALU: PASS ..."   (grep for it; the exit code is always 0, the
//              log line is the evidence -- count the errors)
//
// MEASURED (iverilog 12.0, x86-64, this file as it stands):
//
//   RDYMODE=1 CPU_LAG=1 DUMMY_ZP=0   checks=61889 errors=0   ZPALU: PASS
//   RDYMODE=0 CPU_LAG=0 DUMMY_ZP=0   checks=63911 errors=0   ZPALU: PASS
//   RDYMODE=1 CPU_LAG=1 DUMMY_ZP=1   checks=63335 errors=0   ZPALU: PASS
//   RDYMODE=0 CPU_LAG=0 DUMMY_ZP=1   checks=65357 errors=0   ZPALU: PASS
//
//   ... and the testbench is not vacuous: five mutations of nl6502_zpalu.v are
//   all caught (ADDZ writing ZP[zp], the INCW carry dropped, MOVZ loading D,
//   hold tied to 0, and the SUBW borrow inverted) -- see the mutation list in
//   the answer/README of this task; each run reports ZPALU: FAIL.
// ============================================================================
`timescale 1ns/1ps
module tb_zpalu;

`ifndef RDYMODE
 `define RDYMODE 1
`endif
`ifndef CPU_LAG
 `define CPU_LAG 1
`endif
`ifndef DUMMY_ZP
 `define DUMMY_ZP 0
`endif
`ifndef NOP_ESC
 `define NOP_ESC 2000
`endif

    localparam integer RDY_MODE = `RDYMODE;
    localparam integer CPU_LAG  = `CPU_LAG;
    localparam integer DUMMY_ZP = `DUMMY_ZP;
    localparam integer NESC     = `NOP_ESC;

    localparam [7:0] OP_LDZ = 8'h04, OP_MOVZ = 8'h80, OP_ADDZ = 8'h44,
                     OP_SUBZ = 8'h64, OP_INCW = 8'h82, OP_DECW = 8'h89,
                     OP_ADDW = 8'hC2, OP_SUBW = 8'hE2;

    // ------------------------------------------------------------------ clock
    reg clk = 1'b0;
    always #5 clk = ~clk;                    // one bus cycle per 10 ns

    // ------------------------------------------------------------------ DUT
    reg         rst  = 1'b1;
    reg  [15:0] ab   = 16'h0000;
    reg         we   = 1'b1;                 // 1 = CPU reads (R/W)
    reg         sync = 1'b0;
    wire [7:0]  din;
    wire        hold, bus_req, bus_we, busy;
    wire [15:0] bus_ab;
    wire [7:0]  bus_do, bus_di;

    nl6502_zpalu #(.RDY_MODE(RDY_MODE)) dut (
        .clk(clk), .rst(rst),
        .ab(ab), .din(din), .we(we), .sync(sync), .hold(hold),
        .bus_req(bus_req), .bus_ab(bus_ab), .bus_we(bus_we),
        .bus_do(bus_do), .bus_di(bus_di), .busy(busy)
    );

    // -------------------------------------------------------------- RAM model
    reg [7:0] ram [0:65535];

    // the SoC bus mux: whoever owns the bus drives the memory
    wire [15:0] mem_ab = bus_req ? bus_ab : ab;
    wire        mem_we = bus_req ? bus_we : we;     // 1 = read
    wire [7:0]  mem_di = ram[mem_ab];

    assign din    = mem_di;      // worst case: the CPU sees the muxed bus
    assign bus_di = mem_di;

    // the only writer in this system is the coprocessor (the CPU driver never
    // writes), one bus cycle per clk
    always @(posedge clk) if (!mem_we) ram[mem_ab] <= bus_do;

    // ---------------------------------------------------------------- control
    integer errors = 0;
    integer checks = 0;
    integer i, k;
    integer seed = 32'h1234_5678;
    integer cycle_cnt = 0;          // bus cycles consumed since the last clear
    integer cycle_total = 0;        // every CPU-side cycle of the whole run

    reg [15:0] pc;                  // PC of the instruction under execution

    // per-opcode statistics (measured, printed at the end)
    integer n_ops [0:7];
    integer n_stl [0:7];
    integer n_pcy [0:7];

    // ------------------------------------------------------- expected bus ops
    // at most 6 stolen cycles per instruction
    reg [15:0] exp_ab [0:5];
    reg        exp_we [0:5];
    reg  [7:0] exp_do [0:5];
    integer    exp_n;

    // reference model
    reg [7:0] rzp  [0:255];
    reg [7:0] rdptr;

    // --------------------------------------------------------------- checkers
    task chk(input c, input [8*56-1:0] msg);
        begin
            checks = checks + 1;
            if (c !== 1'b1) begin
                errors = errors + 1;
                if (errors <= 25) $display("  ERROR t=%0t: %0s", $time, msg);
            end
        end
    endtask

    task chkv(input integer got, input integer ex, input [8*56-1:0] msg);
        begin
            checks = checks + 1;
            if (got !== ex) begin
                errors = errors + 1;
                if (errors <= 25)
                    $display("  ERROR t=%0t: %0s got=%04h exp=%04h", $time, msg, got, ex);
            end
        end
    endtask

    function [7:0] inc8;                     // 8-bit zero-page wrap
        input [7:0] v;
        begin inc8 = v + 8'd1; end
    endfunction

    function integer opidx;
        input [7:0] o;
        begin
            case (o)
                OP_LDZ:  opidx = 0;
                OP_MOVZ: opidx = 1;
                OP_ADDZ: opidx = 2;
                OP_SUBZ: opidx = 3;
                OP_INCW: opidx = 4;
                OP_DECW: opidx = 5;
                OP_ADDW: opidx = 6;
                default: opidx = 7;
            endcase
        end
    endfunction

    // ------------------------------------------------- reference + expectations
    // Builds the expected bus transaction list from the *current* reference
    // state, then applies the instruction to that state.  Arithmetic is integer
    // (16 bit where the instruction is), independent of the RTL.
    task ref_apply;
        input [7:0] o;
        input [7:0] x;                       // operand byte
        integer b16, a16, r16;
        integer i2;
        begin
            for (i2 = 0; i2 < 6; i2 = i2 + 1) begin
                exp_ab[i2] = 16'h0000;
                exp_we[i2] = 1'b1;
                exp_do[i2] = 8'h00;
            end
            exp_n = 0;
            case (o)
            8'h04: begin                     // LDZ zp : D <- zp, no bus cycles
                rdptr = x;
                exp_n = 0;
            end
            8'h80: begin                     // MOVZ zp : ZP[D] <- ZP[zp]
                exp_ab[0] = {8'h00, x};            exp_we[0] = 1'b1;
                exp_ab[1] = {8'h00, rdptr};        exp_we[1] = 1'b0;
                exp_do[1] = rzp[x];
                exp_n = 2;
                rzp[rdptr] = rzp[x];
            end
            8'h44: begin                     // ADDZ zp : ZP[D] <- ZP[D] + ZP[zp]
                exp_ab[0] = {8'h00, x};            exp_we[0] = 1'b1;
                exp_ab[1] = {8'h00, rdptr};        exp_we[1] = 1'b1;
                exp_ab[2] = {8'h00, rdptr};        exp_we[2] = 1'b0;
                exp_do[2] = (rzp[rdptr] + rzp[x]) & 8'hFF;
                exp_n = 3;
                rzp[rdptr] = (rzp[rdptr] + rzp[x]) & 8'hFF;
            end
            8'h64: begin                     // SUBZ zp : ZP[D] <- ZP[D] - ZP[zp]
                exp_ab[0] = {8'h00, x};            exp_we[0] = 1'b1;
                exp_ab[1] = {8'h00, rdptr};        exp_we[1] = 1'b1;
                exp_ab[2] = {8'h00, rdptr};        exp_we[2] = 1'b0;
                exp_do[2] = (rzp[rdptr] - rzp[x]) & 8'hFF;
                exp_n = 3;
                rzp[rdptr] = (rzp[rdptr] - rzp[x]) & 8'hFF;
            end
            8'h82: begin                     // INCW zp
                b16 = rzp[x] + 256 * rzp[inc8(x)];
                r16 = (b16 + 1) & 16'hFFFF;
                exp_ab[0] = {8'h00, x};            exp_we[0] = 1'b1;
                exp_ab[1] = {8'h00, inc8(x)};      exp_we[1] = 1'b1;
                exp_ab[2] = {8'h00, x};            exp_we[2] = 1'b0;
                exp_do[2] = r16 & 8'hFF;
                exp_ab[3] = {8'h00, inc8(x)};      exp_we[3] = 1'b0;
                exp_do[3] = (r16 >> 8) & 8'hFF;
                exp_n = 4;
                rzp[x]       = r16 & 8'hFF;
                rzp[inc8(x)] = (r16 >> 8) & 8'hFF;
            end
            8'h89: begin                     // DECW zp
                b16 = rzp[x] + 256 * rzp[inc8(x)];
                r16 = (b16 - 1) & 16'hFFFF;
                exp_ab[0] = {8'h00, x};            exp_we[0] = 1'b1;
                exp_ab[1] = {8'h00, inc8(x)};      exp_we[1] = 1'b1;
                exp_ab[2] = {8'h00, x};            exp_we[2] = 1'b0;
                exp_do[2] = r16 & 8'hFF;
                exp_ab[3] = {8'h00, inc8(x)};      exp_we[3] = 1'b0;
                exp_do[3] = (r16 >> 8) & 8'hFF;
                exp_n = 4;
                rzp[x]       = r16 & 8'hFF;
                rzp[inc8(x)] = (r16 >> 8) & 8'hFF;
            end
            8'hC2: begin                     // ADDW zp : ZP16[D] <- ZP16[D]+ZP16[zp]
                a16 = rzp[rdptr] + 256 * rzp[inc8(rdptr)];
                b16 = rzp[x]     + 256 * rzp[inc8(x)];
                r16 = (a16 + b16) & 16'hFFFF;
                exp_ab[0] = {8'h00, x};            exp_we[0] = 1'b1;
                exp_ab[1] = {8'h00, inc8(x)};      exp_we[1] = 1'b1;
                exp_ab[2] = {8'h00, rdptr};        exp_we[2] = 1'b1;
                exp_ab[3] = {8'h00, inc8(rdptr)};  exp_we[3] = 1'b1;
                exp_ab[4] = {8'h00, rdptr};        exp_we[4] = 1'b0;
                exp_do[4] = r16 & 8'hFF;
                exp_ab[5] = {8'h00, inc8(rdptr)};  exp_we[5] = 1'b0;
                exp_do[5] = (r16 >> 8) & 8'hFF;
                exp_n = 6;
                rzp[rdptr]       = r16 & 8'hFF;
                rzp[inc8(rdptr)] = (r16 >> 8) & 8'hFF;
            end
            default: begin                   // SUBW zp
                a16 = rzp[rdptr] + 256 * rzp[inc8(rdptr)];
                b16 = rzp[x]     + 256 * rzp[inc8(x)];
                r16 = (a16 - b16) & 16'hFFFF;
                exp_ab[0] = {8'h00, x};            exp_we[0] = 1'b1;
                exp_ab[1] = {8'h00, inc8(x)};      exp_we[1] = 1'b1;
                exp_ab[2] = {8'h00, rdptr};        exp_we[2] = 1'b1;
                exp_ab[3] = {8'h00, inc8(rdptr)};  exp_we[3] = 1'b1;
                exp_ab[4] = {8'h00, rdptr};        exp_we[4] = 1'b0;
                exp_do[4] = r16 & 8'hFF;
                exp_ab[5] = {8'h00, inc8(rdptr)};  exp_we[5] = 1'b0;
                exp_do[5] = (r16 >> 8) & 8'hFF;
                exp_n = 6;
                rzp[rdptr]       = r16 & 8'hFF;
                rzp[inc8(rdptr)] = (r16 >> 8) & 8'hFF;
            end
            endcase
        end
    endtask

    // whole zero page: the RAM must equal the reference
    task cmp_page;
        integer p;
        begin
            for (p = 0; p < 256; p = p + 1)
                if (ram[p] !== rzp[p]) begin
                    errors = errors + 1;
                    if (errors <= 25)
                        $display("  ERROR t=%0t: ZP[$%02h] = %02h, reference %02h",
                                 $time, p[7:0], ram[p], rzp[p]);
                end
        end
    endtask

    // ------------------------------------------------------------- CPU driver
    // Drives one CPU-side bus cycle (values settle before the posedge).
    task cpu_drive(input [15:0] a, input r, input s);
        begin
            ab = a; we = r; sync = s;
            #1;
        end
    endtask

    // Executes one escape instruction at pc and checks every cycle of it.
    // Entry: we are at a negedge (a new CPU cycle starts now).
    // Exit:  we are at a negedge (the next CPU cycle starts now).
    task exec_escape;
        input [7:0] opc;
        input [7:0] oper;
        integer nst, nblk, done;
        reg eff, lag_hold;
        begin
            // ---- cycle 1: fetch of the escape opcode
            cpu_drive(pc, 1'b1, 1'b1);
            chk(hold    === 1'b0, "hold asserted during the escape fetch");
            chk(bus_req === 1'b0, "bus_req asserted during the escape fetch");
            chk(busy    === 1'b0, "busy asserted during the escape fetch");
            chk(din     === opc,  "opcode not on din during the fetch");
            cycle_cnt = cycle_cnt + 1;
            cycle_total = cycle_total + 1;
            @(posedge clk);
            // ---- cycle 2: operand byte
            @(negedge clk);
            cpu_drive(pc + 16'd1, 1'b1, 1'b0);
            chk(bus_req === 1'b0, "bus_req asserted during the operand cycle");
            if (RDY_MODE == 0) chk(hold === 1'b0, "hold asserted during the operand cycle");
            chk(busy    === 1'b1, "busy low during the operand cycle");
            chk(din     === oper, "operand not on din during the operand cycle");
            lag_hold = hold;
            cycle_cnt = cycle_cnt + 1;
            cycle_total = cycle_total + 1;
            @(posedge clk);
            // ---- stall window
            nst = 0; nblk = 0; done = 0;
            while (!done) begin
                @(negedge clk);
                eff      = CPU_LAG ? lag_hold : hold;
                lag_hold = hold;
                if (!eff) done = 1;
                else begin
                    nblk = nblk + 1;
                    cycle_cnt = cycle_cnt + 1;
                    cycle_total = cycle_total + 1;
                    if (bus_req) begin
                        chk(hold === 1'b1, "bus_req while hold is low");
                        chk(busy === 1'b1, "bus_req while busy is low");
                        chk(bus_ab[15:8] === 8'h00, "bus_ab outside the zero page");
                        chk(nst < exp_n, "more stolen cycles than expected");
                        if (nst < exp_n) begin
                            chkv(bus_ab, exp_ab[nst], "stolen address");
                            chkv(bus_we, exp_we[nst], "stolen cycle read/write");
                            if (exp_we[nst] === 1'b0)
                                chkv(bus_do, exp_do[nst], "stolen write data");
                        end
                        nst = nst + 1;
                    end
                    @(posedge clk);
                end
            end
            chkv(nst, exp_n, "stolen cycle count");
            // ---- optional third CPU cycle of a "NOP zp" escape
            if (DUMMY_ZP != 0 && (opc == OP_LDZ || opc == OP_ADDZ || opc == OP_SUBZ)) begin
                cpu_drive({8'h00, oper}, 1'b1, 1'b0);
                chk(hold    === 1'b0, "hold during the NOP-zp dummy read");
                chk(bus_req === 1'b0, "bus_req during the NOP-zp dummy read");
                cycle_cnt = cycle_cnt + 1;
                cycle_total = cycle_total + 1;
                @(posedge clk);
                @(negedge clk);
            end
            // statistics
            n_ops[opidx(opc)] = n_ops[opidx(opc)] + 1;
            n_stl[opidx(opc)] = n_stl[opidx(opc)] + nst;
            n_pcy[opidx(opc)] = n_pcy[opidx(opc)] + nblk + 2 +
                                ((DUMMY_ZP != 0 && (opc == OP_LDZ || opc == OP_ADDZ ||
                                                    opc == OP_SUBZ)) ? 1 : 0);
        end
    endtask

    // one whole instruction: reference, program bytes, execution, comparison
    task do_instr;
        input [7:0] opc;
        input [7:0] oper;
        begin
            ram[pc]       = opc;             // what the CPU will fetch
            ram[pc + 1]   = oper;
            ref_apply(opc, oper);
            exec_escape(opc, oper);
            cmp_page;
            pc = pc + 16'd2;
        end
    endtask

    // --------------------------------------------------------------- program
    reg [7:0] sopc  [0:2499];
    reg [7:0] soper [0:2499];
    integer   nprog;
    integer   tot_ops, tot_stl;

    // fill the zero page with a corner-case-heavy pattern + noise
    task seed_page;
        integer p;
        begin
            for (p = 0; p < 256; p = p + 1) begin
                case (p % 8)
                    0: rzp[p] = 8'h00;
                    1: rzp[p] = 8'hFF;
                    2: rzp[p] = 8'h01;
                    3: rzp[p] = 8'h7F;
                    4: rzp[p] = 8'h80;
                    5: rzp[p] = 8'hFE;
                    default: rzp[p] = $random(seed) & 8'hFF;
                endcase
                ram[p] = rzp[p];
            end
        end
    endtask

    // ------------------------------------------------------------------- main
    initial begin
        if ($test$plusargs("dump")) begin
            $dumpfile("/tmp/tb_zpalu.vcd");
            $dumpvars(0, tb_zpalu);
        end
        for (i = 0; i < 65536; i = i + 1) ram[i] = 8'h00;
        for (i = 0; i < 8; i = i + 1) begin
            n_ops[i] = 0; n_stl[i] = 0; n_pcy[i] = 0;
        end
        cycle_cnt = 0;
        rdptr     = 8'h00;
        pc        = 16'h4000;
        nprog     = 0;
        seed_page;

        // ---- reset
        rst = 1'b1; ab = 16'h0000; we = 1'b1; sync = 1'b0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        chk(hold === 1'b0 && bus_req === 1'b0 && busy === 1'b0,
            "outputs not idle after reset");

        // ================================================================
        // D0: LDZ costs zero stolen cycles and sets D
        // ================================================================
        $display("-- directed tests");
        cycle_cnt = 0;
        do_instr(OP_LDZ, 8'h10);
        chkv(cycle_cnt, DUMMY_ZP ? 3 : 2,
             "LDZ must cost 2 cycles (fetch + operand, 0 stolen)");
        cycle_cnt = 0;

        // ================================================================
        // D1: MOVZ must not touch D  (and must write ZP[D])
        // ================================================================
        rzp[8'h10] = 8'h11; ram[8'h10] = 8'h11;      // D = $10 lives here
        rzp[8'h20] = 8'h5A; ram[8'h20] = 8'h5A;      // source
        rzp[8'h11] = 8'h33; ram[8'h11] = 8'h33;      // D+1, must stay untouched
        do_instr(OP_MOVZ, 8'h20);
        // if MOVZ had changed D to $20, this would land in $20 and $10 stays 0
        rzp[8'h00] = 8'h07; ram[8'h00] = 8'h07;
        do_instr(OP_ADDZ, 8'h00);                    // ZP[$10] <- $5A + 7 = $61
        chkv(rzp[8'h10], 8'h61, "MOVZ changed D (ADDZ $00 landed elsewhere)");

        // ================================================================
        // D2: ADDZ writes ZP[D], not ZP[zp]; SUBZ borrows into 8 bits
        // ================================================================
        rzp[8'h10] = 8'hAA; ram[8'h10] = 8'hAA;
        rzp[8'h21] = 8'h04; ram[8'h21] = 8'h04;
        do_instr(OP_ADDZ, 8'h21);                    // $AA + $04 = $AE
        chkv(rzp[8'h10], 8'hAE, "ADDZ result");
        chkv(rzp[8'h21], 8'h04, "ADDZ wrote the operand byte instead of ZP[D]");
        rzp[8'h10] = 8'h03; ram[8'h10] = 8'h03;
        rzp[8'h21] = 8'h05; ram[8'h21] = 8'h05;
        do_instr(OP_SUBZ, 8'h21);                    // $03 - $05 = $FE
        chkv(rzp[8'h10], 8'hFE, "SUBZ wrap result");
        chkv(rzp[8'h21], 8'h05, "SUBZ wrote the operand byte");

        // ================================================================
        // D3: 16-bit carry / borrow across the byte boundary
        //      ZP16[$FF] = $20FF, INCW -> $2100   (the addresses wrap)
        //      ZP16[$FF] = $2000, DECW -> $1FFF
        // ================================================================
        rzp[8'hFF] = 8'hFF; ram[8'hFF] = 8'hFF;
        rzp[8'h00] = 8'h20; ram[8'h00] = 8'h20;
        do_instr(OP_INCW, 8'hFF);
        chkv(rzp[8'h00], 8'h21, "INCW $FF carry into hi: ZP[$00]");
        chkv(rzp[8'hFF], 8'h00, "INCW $FF low byte");
        rzp[8'hFF] = 8'h00; ram[8'hFF] = 8'h00;
        rzp[8'h00] = 8'h20; ram[8'h00] = 8'h20;
        do_instr(OP_DECW, 8'hFF);
        chkv(rzp[8'h00], 8'h1F, "DECW $FF borrow from hi: ZP[$00]");
        chkv(rzp[8'hFF], 8'hFF, "DECW $FF low byte");
        // no carry path: $12FF -> $1300 with D pointing at a different pair
        rzp[8'hC0] = 8'hFF; ram[8'hC0] = 8'hFF;
        rzp[8'hC1] = 8'h12; ram[8'hC1] = 8'h12;
        do_instr(OP_INCW, 8'hC0);
        chkv(rzp[8'hC0], 8'h00, "INCW $C0 lo");
        chkv(rzp[8'hC1], 8'h13, "INCW $C0 hi");

        // ================================================================
        // D4: ADDW / SUBW incl. carry and borrow across the boundary
        // ================================================================
        do_instr(OP_LDZ, 8'h30);                     // D = $30
        rzp[8'h30] = 8'hFF; ram[8'h30] = 8'hFF;      // ZP16[$30] = $00FF
        rzp[8'h31] = 8'h00; ram[8'h31] = 8'h00;
        rzp[8'h40] = 8'h01; ram[8'h40] = 8'h01;      // ZP16[$40] = $0001
        rzp[8'h41] = 8'h00; ram[8'h41] = 8'h00;
        do_instr(OP_ADDW, 8'h40);                    // $00FF + $0001 = $0100
        chkv(rzp[8'h30], 8'h00, "ADDW carry lo");
        chkv(rzp[8'h31], 8'h01, "ADDW carry hi");
        rzp[8'h30] = 8'h00; ram[8'h30] = 8'h00;
        rzp[8'h31] = 8'h01; ram[8'h31] = 8'h01;      // ZP16[$30] = $0100
        rzp[8'h40] = 8'h01; ram[8'h40] = 8'h01;      // ZP16[$40] = $0001
        rzp[8'h41] = 8'h00; ram[8'h41] = 8'h00;
        do_instr(OP_SUBW, 8'h40);                    // $0100 - $0001 = $00FF
        chkv(rzp[8'h30], 8'hFF, "SUBW borrow lo");
        chkv(rzp[8'h31], 8'h00, "SUBW borrow hi");
        // wrap of the pointer pair: D = $FF -> $FF/$00
        do_instr(OP_LDZ, 8'hFF);                     // D = $FF
        rzp[8'hFF] = 8'hFF; ram[8'hFF] = 8'hFF;
        rzp[8'h00] = 8'hFF; ram[8'h00] = 8'hFF;      // ZP16[$FF] = $FFFF
        rzp[8'h50] = 8'h02; ram[8'h50] = 8'h02;
        rzp[8'h51] = 8'h00; ram[8'h51] = 8'h00;      // ZP16[$50] = $0002
        do_instr(OP_SUBW, 8'h50);                    // $FFFF - $0002 = $FFFD
        chkv(rzp[8'hFF], 8'hFD, "SUBW D=$FF lo");
        chkv(rzp[8'h00], 8'hFF, "SUBW D=$FF hi (D+1 wraps to $00)");

        // ================================================================
        // D5: D == zp (ADDW doubles, SUBW clears, MOVZ is a no-op)
        // ================================================================
        do_instr(OP_LDZ, 8'h60);
        rzp[8'h60] = 8'h34; ram[8'h60] = 8'h34;
        rzp[8'h61] = 8'h12; ram[8'h61] = 8'h12;      // $1234
        do_instr(OP_ADDW, 8'h60);                    // -> $2468
        chkv(rzp[8'h60], 8'h68, "ADDW D==zp lo");
        chkv(rzp[8'h61], 8'h24, "ADDW D==zp hi");
        do_instr(OP_SUBW, 8'h60);                    // -> $0000
        chkv(rzp[8'h60], 8'h00, "SUBW D==zp lo");
        chkv(rzp[8'h61], 8'h00, "SUBW D==zp hi");
        rzp[8'h60] = 8'h99; ram[8'h60] = 8'h99;
        do_instr(OP_MOVZ, 8'h60);                    // no-op
        chkv(rzp[8'h60], 8'h99, "MOVZ D==zp");
        // D+1 == zp (source overlaps the destination high byte)
        do_instr(OP_LDZ, 8'h70);
        rzp[8'h70] = 8'h01; ram[8'h70] = 8'h01;
        rzp[8'h71] = 8'h05; ram[8'h71] = 8'h05;
        rzp[8'h72] = 8'h10; ram[8'h72] = 8'h10;      // ZP16[$70]=$0501, ZP16[$71]=$1005
        do_instr(OP_ADDW, 8'h71);                    // $0501 + $1005 = $1506
        chkv(rzp[8'h70], 8'h06, "ADDW D+1==zp lo");
        chkv(rzp[8'h71], 8'h15, "ADDW D+1==zp hi");

        // ================================================================
        // D6: an escape opcode as *data* must not trigger anything
        // ================================================================
        cycle_cnt = 0;
        do_instr(OP_LDZ, 8'h80);                     // operand byte = MOVZ opcode
        chkv(cycle_cnt, DUMMY_ZP ? 3 : 2,
             "LDZ with an escape opcode as operand must steal 0 cycles");
        // and a plain fetch of a *non*-escape opcode must not start anything
        cycle_cnt = 0;
        @(negedge clk);
        cpu_drive(pc, 1'b1, 1'b1);                   // $EA = NOP on a real 6502
        chk(hold === 1'b0 && bus_req === 1'b0 && busy === 1'b0,
            "a non-escape fetch must not start the coprocessor");
        cycle_total = cycle_total + 1;
        @(posedge clk);
        @(negedge clk);
        cpu_drive(pc + 16'd1, 1'b1, 1'b0);           // its operand cycle
        chk(hold === 1'b0 && bus_req === 1'b0 && busy === 1'b0,
            "a non-escape operand cycle must not start the coprocessor");
        cycle_total = cycle_total + 1;
        @(posedge clk);

        // ================================================================
        // D7: rst clears D  (proved through the next ADDZ)
        // ================================================================
        do_instr(OP_LDZ, 8'h10);                     // D = $10
        @(negedge clk);                              // idle cycle, then reset
        ab = 16'h0000; we = 1'b1; sync = 1'b0;
        rst = 1'b1;
        repeat (2) @(posedge clk);
        @(negedge clk); rst = 1'b0;
        chk(hold === 1'b0 && bus_req === 1'b0, "outputs not idle out of reset");
        rdptr = 8'h00;                               // the reference D is reset too
        rzp[8'h00] = 8'h01; ram[8'h00]  = 8'h01;
        rzp[8'h10] = 8'h40; ram[8'h10]  = 8'h40;
        do_instr(OP_ADDZ, 8'h00);                    // D must be back to $00
        chkv(rzp[8'h00], 8'h02, "rst cleared D (ADDZ landed on $00)");
        chkv(rzp[8'h10], 8'h40, "rst did not clear D");

        // ================================================================
        // RANDOM SWEEP
        // ================================================================
        $display("-- random sweep: %0d operations", NESC);
        nprog = NESC;
        for (k = 0; k < nprog; k = k + 1) begin
            case ($random(seed) & 7)
                0: sopc[k] = OP_LDZ;
                1: sopc[k] = OP_MOVZ;
                2: sopc[k] = OP_ADDZ;
                3: sopc[k] = OP_SUBZ;
                4: sopc[k] = OP_INCW;
                5: sopc[k] = OP_DECW;
                6: sopc[k] = OP_ADDW;
                default: sopc[k] = OP_SUBW;
            endcase
            if (($random(seed) & 3) == 0) begin
                // bias the operand towards the page edges and towards D
                case ($random(seed) & 7)
                    0: soper[k] = 8'h00;
                    1: soper[k] = 8'hFF;
                    2: soper[k] = 8'hFE;
                    3: soper[k] = rdptr;
                    4: soper[k] = inc8(rdptr);
                    5: soper[k] = inc8(rdptr + 8'hFE);   // D-1
                    6: soper[k] = 8'h7F;
                    default: soper[k] = $random(seed) & 8'hFF;
                endcase
            end else begin
                soper[k] = $random(seed) & 8'hFF;
            end
            if (($random(seed) & 15) == 0) begin
                // refresh a random byte of the page (and the reference with it)
                i = $random(seed) & 8'hFF;
                rzp[i] = $random(seed) & 8'hFF;
                ram[i] = rzp[i];
            end
            do_instr(sopc[k], soper[k]);
        end

        // ================================================================
        // report
        // ================================================================
        $display("");
        $display("-- measured cycle counts (stolen bus cycles / program cycles)");
        $display("   op          ops   stolen   cycles   cycles/op");
        if (n_ops[0] > 0) $display("   LDZ     %8d %8d %10d %10d", n_ops[0], n_stl[0], n_pcy[0], n_pcy[0] / n_ops[0]);
        if (n_ops[1] > 0) $display("   MOVZ    %8d %8d %10d %10d", n_ops[1], n_stl[1], n_pcy[1], n_pcy[1] / n_ops[1]);
        if (n_ops[2] > 0) $display("   ADDZ    %8d %8d %10d %10d", n_ops[2], n_stl[2], n_pcy[2], n_pcy[2] / n_ops[2]);
        if (n_ops[3] > 0) $display("   SUBZ    %8d %8d %10d %10d", n_ops[3], n_stl[3], n_pcy[3], n_pcy[3] / n_ops[3]);
        if (n_ops[4] > 0) $display("   INCW    %8d %8d %10d %10d", n_ops[4], n_stl[4], n_pcy[4], n_pcy[4] / n_ops[4]);
        if (n_ops[5] > 0) $display("   DECW    %8d %8d %10d %10d", n_ops[5], n_stl[5], n_pcy[5], n_pcy[5] / n_ops[5]);
        if (n_ops[6] > 0) $display("   ADDW    %8d %8d %10d %10d", n_ops[6], n_stl[6], n_pcy[6], n_pcy[6] / n_ops[6]);
        if (n_ops[7] > 0) $display("   SUBW    %8d %8d %10d %10d", n_ops[7], n_stl[7], n_pcy[7], n_pcy[7] / n_ops[7]);
        tot_ops = 0; tot_stl = 0;
        for (i = 0; i < 8; i = i + 1) begin
            tot_ops = tot_ops + n_ops[i];
            tot_stl = tot_stl + n_stl[i];
        end
        $display("");
        $display("ZPALU: RDY_MODE=%0d CPU_LAG=%0d DUMMY_ZP=%0d ops=%0d stolen=%0d cycles=%0d",
                 RDY_MODE, CPU_LAG, DUMMY_ZP, tot_ops, tot_stl, cycle_total);
        $display("ZPALU: checks=%0d errors=%0d", checks, errors);
        if (errors == 0)
            $display("ZPALU: PASS checks=%0d errors=0", checks);
        else
            $display("ZPALU: FAIL checks=%0d errors=%0d", checks, errors);
        $finish;
    end

endmodule
