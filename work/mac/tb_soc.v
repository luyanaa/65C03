// ============================================================================
// tb_soc.v -- SoC-level integration test for the nl6502 MAC peripheral
//             (nl6502_mac, SPEC.md §9.7) on the RTL 6502 core nl6502_flat.
//
// Two modes, one file:
//
//   CPU mode   (default)      nl6502_flat executes the MAC program below from
//                             $4000; the test checks the 5 bytes it leaves in
//                             $0200-$0204 and that the window never hit memory.
//
//   GEN mode   (-DGEN_ONLY)   no core is instantiated; a bus traffic generator
//                             drives the *same* memory model, the same window
//                             decode and the same MAC instances, so the
//                             peripheral can still be tested when the core
//                             cannot be run (see STATUS at the bottom).
//
// Both MAC implementations exist in both modes; +IMPL=0 puts the "array" one on
// the bus, +IMPL=1 the "serial" one, so the whole thing is two runs per mode.
//
//   iverilog -g2012 -o /tmp/soc.vvp -s tb_soc work/mac/tb_soc.v \
//            work/mac/nl6502_mac.v work/gen/nl6502_flat.v work/gen/nl_cloud.v \
//            work/gen/nl_buf.v work/gen/nl6502_synth_ff.v
//   vvp /tmp/soc.vvp +IMPL=0            # CPU mode, array
//   vvp /tmp/soc.vvp +IMPL=1            # CPU mode, serial
//
//   iverilog -g2012 -DGEN_ONLY -o /tmp/socg.vvp -s tb_soc work/mac/tb_soc.v \
//            work/mac/nl6502_mac.v
//   vvp /tmp/socg.vvp +IMPL=0           # MAC-level bus test, array
//   vvp /tmp/socg.vvp +IMPL=1           # MAC-level bus test, serial
//
// ---------------------------------------------------------------------------
// PROVENANCE of every non-obvious line (nothing here is invented):
//
//   bring-up -- q_init / load pulse / res release / one clk0 toggle + one clk
//   pulse per modelled half cycle -- is copied from work/gen_cosim_tb.py:89-91
//
//       q_init = {...};
//       load = 1; clk = 1; #1 clk = 0; #1; load = 0;
//       rst = 0; din = 8'h00;
//
//   together with the half-cycle body of work/gen_cosim_tb.py:102,105
//
//       if (we) din = mem[ab]; else mem[ab] = dout;
//       clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;
//
//   That is the only bring-up proven in this repo, and it does NOT use the
//   reset pin at all: the core is seeded through load/q_init.  So the number of
//   clk0 half cycles with res asserted is RESH=0 (the argument is kept only so
//   the claim can be re-measured); gen_force_tb.py:104 is the same thing with
//   one extra clk0 toggle.
//
//   resid_in = 183 bits: the `resid` rows of work/gen/flat_residual.csv (185)
//   minus the two power rails 558=vss / 657=vcc, which gen_flat.py:212 excludes
//   from the port (the RTL declares input [182:0] resid_in).  These bits are
//   plain inputs (gen_flat.py:295) with no equation anywhere, so the only thing
//   a testbench can do with them is tie them to a constant -- see STATUS.
//
// ---------------------------------------------------------------------------
// PROGRAM (hand assembled; reset vector $FFFC/$FFFD -> $4000)
//
//   4000 A9 05     LDA #$05
//   4002 85 C0     STA $C0        ; MA = 5
//   4004 A9 07     LDA #$07
//   4006 85 C1     STA $C1        ; MB = 7, starts the first MAC
//   4008 A5 C2     LDA $C2        ; ACCL
//   400A 8D 00 02  STA $0200
//   400D A5 C3     LDA $C3        ; ACCH
//   400F 8D 01 02  STA $0201
//   4012 A9 FF     LDA #$FF
//   4014 85 C0     STA $C0        ; MA = 255
//   4016 A9 02     LDA #$02
//   4018 85 C1     STA $C1        ; MB = 2, second MAC on the same accumulator
//   401A A5 C2     LDA $C2
//   401C 8D 02 02  STA $0202
//   401F A5 C3     LDA $C3
//   4021 8D 03 02  STA $0203
//   4024 A9 01     LDA #$01
//   4026 85 C5     STA $C5        ; clear OVF
//   4028 A5 C4     LDA $C4        ; STAT
//   402A 8D 04 02  STA $0204
//   402D 4C 2D 40  JMP $402D
//
//   expected: $0200/$0201 = 23 00 ; $0202/$0203 = 21 02 ; $0204 ovf bit clear
//             (5*7 = 35, +255*2 = 510 -> 545 = $0221)
//
// ---------------------------------------------------------------------------
// STATUS (measured with this file; iverilog 12.0, verilator 5.032, x86-64):
//
//   * work/gen/nl6502_flat.v, the gate-level core, cannot be simulated at all:
//     it never leaves time 0, even with every pad tied to a constant and no
//     stimulus, and verilator --lint-only reports 27 "Circular combinational
//     logic" (UNOPTFLAT) nets in it.  CPU mode is therefore only runnable
//     against work/gen/nl6502_seq.v, the behavioural model that defines the
//     *same* module (same name, same 17 ports) -- see SPEC.md §1.
//   * That model does not free-run either: with resid_in tied to a constant it
//     puts $FFFF on ab and never fetches $FFFC/$FFFD/$4000, so the program
//     never executes and $0200-$0204 stay $00.  This TB reports that as a FAIL
//     with the bus evidence; it does not paper over it.
//   * The MAC window is therefore verified by GEN mode, which exercises the
//     identical harness (memory model, mac_sel decode, MAC instances).
// ============================================================================
`timescale 1ns/1ps
module tb_soc;

    // ------------------------------------------------------------------ pads
    reg          clk = 0, rst = 1, clk0 = 1, load = 0;
    reg          irq = 1, nmi = 1, rdy = 1, so = 0;
    reg  [7:0]   din = 8'h00;               // data bus into the core
    wire [7:0]   dout, oe;                  // data bus out of the core
    wire [15:0]  ab;
    wire         we, sync;
    wire [409:0] q_dbg;
    wire [1724:0] nd_dbg;
    reg  [182:0] resid_in = 183'b0;         // 183 = resid rows - vss(558)/vcc(657)
    reg  [409:0] q_init   = 410'b0;

    // bus drive from the traffic generator (connected only in GEN_ONLY mode)
    reg  [15:0]  gen_ab   = 16'h0000;
    reg          gen_we   = 1'b1;
    reg  [7:0]   gen_dout = 8'h00;

    // ---------------------------------------------------------- memory model
    reg  [7:0]   mem [0:65535];

    // ------------------------------------------------------------------ MACs
    // both are built; +IMPL selects the one wired to the bus in this run
    integer      impl_sel;
    wire [7:0]   rd_a, rd_s;
    wire [15:0]  acc_a, acc_s;
    wire         busy_a, busy_s;

    // window decode: ab[15:8]==0 && ab[7:3]==5'b11000  ->  $00C0-$00C7
    wire mac_sel = (ab[15:3] == 13'h0018);

    nl6502_mac #(.IMPL("array")) u_mac_a(
        .clk(clk), .rst(rst), .sel(mac_sel), .we(we), .addr(ab[2:0]),
        .wdata(dout), .rdata(rd_a), .acc(acc_a), .busy(busy_a));

    nl6502_mac #(.IMPL("serial")) u_mac_s(
        .clk(clk), .rst(rst), .sel(mac_sel), .we(we), .addr(ab[2:0]),
        .wdata(dout), .rdata(rd_s), .acc(acc_s), .busy(busy_s));

    wire [7:0]  rdata = impl_sel ? rd_s : rd_a;
    wire        busy  = impl_sel ? busy_s : busy_a;
    wire [15:0] acc   = impl_sel ? acc_s : acc_a;

    // ------------------------------------------------------------- the core
`ifdef GEN_ONLY
    assign ab     = gen_ab;
    assign we     = gen_we;
    assign dout   = gen_dout;
    assign oe     = 8'hFF;
    assign sync   = 1'b0;
    assign q_dbg  = 410'b0;
    assign nd_dbg = 1725'b0;
`else
    nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),
                    .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
                    .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),
                    .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));
`endif

    // =====================================================================
    //  harness -- identical in both modes
    // =====================================================================
    integer half_count = 0;      // clk0 half cycles since reset release
    integer store_half = -1;     // half cycle at which $0204 was written
    reg [7:0] w0204 = 8'h00;
    integer checks = 0, errors = 0;

    // memory model + window stealing (gen_cosim_tb.py:102, plus the MAC)
    task bus_update;
        begin
            if (we) din = mac_sel ? rdata : mem[ab];
            else begin
                if (!mac_sel) mem[ab] = dout;        // a window write must not
                if (!mac_sel && ab == 16'h0204) begin   // reach memory
                    store_half = half_count;
                    w0204      = dout;
                end
            end
        end
    endtask

    // one modelled half cycle = one clk0 toggle + one clk pulse
    task half_cycle;
        begin
            bus_update;
            clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;   // gen_cosim_tb.py:105
            half_count = half_count + 1;
        end
    endtask

    // -------------------------------------------------- generator bus cycles
    // ab/we/dout are wires driven from gen_*: the #1 lets the decode settle
    // before the memory model and the MAC see the new address.
    task gen_write(input [15:0] a, input [7:0] d);
        begin
            gen_ab = a; gen_we = 1'b0; gen_dout = d;
            #1;
            half_cycle;             // MAC samples sel/we/addr/wdata on this edge
        end
    endtask

    task gen_read(input [15:0] a, output [7:0] d);
        begin
            gen_ab = a; gen_we = 1'b1; gen_dout = 8'h00;
            #1;
            bus_update;             // din = mac_sel ? rdata : mem[ab]
            d = din;                // the value the core would latch
            clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;
            half_count = half_count + 1;
        end
    endtask

    task gen_idle;
        begin
            gen_we = 1'b1; gen_ab = 16'h0000;
            #1;
            half_cycle;
        end
    endtask

    // wait until the selected MAC is idle, then let the result settle
    // ("array" ties busy to 0, one cycle latency; "serial" runs 9 cycles)
    task mac_settle;
        begin
            gen_idle;                   // the start is registered: busy rises here
            while (busy) gen_idle;
            gen_idle;
            gen_idle;
        end
    endtask

    task chk(input [8*24-1:0] what, input [15:0] got, input [15:0] exp);
        begin
            checks = checks + 1;
            if (got !== exp) begin
                errors = errors + 1;
                $display("  FAIL %0s: got %04h exp %04h", what, got, exp);
            end
        end
    endtask

    // =====================================================================
    //  CPU mode -- the core runs the program
    // =====================================================================
`ifndef GEN_ONLY
    integer i, maxh, resh, nz;
    reg saw_fffc, saw_fffd, saw_4000, saw_win;
    reg [15:0] last_ab;

    initial begin
        if (!$value$plusargs("IMPL=%d", impl_sel)) impl_sel = 0;
        if (!$value$plusargs("MAXH=%d", maxh))    maxh = 4000;
        if (!$value$plusargs("RESH=%d", resh))    resh = 0;
        for (i = 0; i < 65536; i = i + 1) mem[i] = 8'h00;

        // ---- program image (listing in the header)
        mem[16'h4000] = 8'hA9; mem[16'h4001] = 8'h05;   // LDA #$05
        mem[16'h4002] = 8'h85; mem[16'h4003] = 8'hC0;   // STA $C0
        mem[16'h4004] = 8'hA9; mem[16'h4005] = 8'h07;   // LDA #$07
        mem[16'h4006] = 8'h85; mem[16'h4007] = 8'hC1;   // STA $C1
        mem[16'h4008] = 8'hA5; mem[16'h4009] = 8'hC2;   // LDA $C2
        mem[16'h400A] = 8'h8D; mem[16'h400B] = 8'h00;   // STA $0200
        mem[16'h400C] = 8'h02;
        mem[16'h400D] = 8'hA5; mem[16'h400E] = 8'hC3;   // LDA $C3
        mem[16'h400F] = 8'h8D; mem[16'h4010] = 8'h01;   // STA $0201
        mem[16'h4011] = 8'h02;
        mem[16'h4012] = 8'hA9; mem[16'h4013] = 8'hFF;   // LDA #$FF
        mem[16'h4014] = 8'h85; mem[16'h4015] = 8'hC0;   // STA $C0
        mem[16'h4016] = 8'hA9; mem[16'h4017] = 8'h02;   // LDA #$02
        mem[16'h4018] = 8'h85; mem[16'h4019] = 8'hC1;   // STA $C1
        mem[16'h401A] = 8'hA5; mem[16'h401B] = 8'hC2;   // LDA $C2
        mem[16'h401C] = 8'h8D; mem[16'h401D] = 8'h02;   // STA $0202
        mem[16'h401E] = 8'h02;
        mem[16'h401F] = 8'hA5; mem[16'h4020] = 8'hC3;   // LDA $C3
        mem[16'h4021] = 8'h8D; mem[16'h4022] = 8'h03;   // STA $0203
        mem[16'h4023] = 8'h02;
        mem[16'h4024] = 8'hA9; mem[16'h4025] = 8'h01;   // LDA #$01
        mem[16'h4026] = 8'h85; mem[16'h4027] = 8'hC5;   // STA $C5 (clear OVF)
        mem[16'h4028] = 8'hA5; mem[16'h4029] = 8'hC4;   // LDA $C4 (STAT)
        mem[16'h402A] = 8'h8D; mem[16'h402B] = 8'h04;   // STA $0204
        mem[16'h402C] = 8'h02;
        mem[16'h402D] = 8'h4C; mem[16'h402E] = 8'h2D;   // JMP $402D
        mem[16'h402F] = 8'h40;
        mem[16'hFFFC] = 8'h00; mem[16'hFFFD] = 8'h40;   // reset vector -> $4000

        // ---- bring-up, gen_cosim_tb.py:89-91 (state comes from q_init/load)
        q_init = 410'b0;
        load = 1; clk = 1; #1 clk = 0; #1; load = 0;
        din = 8'h00;
        // optional: hold the reset pin for RESH half cycles (default 0 = the
        // proven cosim sequence, which never clocks with res asserted)
        for (i = 0; i < resh; i = i + 1) begin
            clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;
        end
        rst = 0;                       // res released; half_count starts at 0

        saw_fffc = 0; saw_fffd = 0; saw_4000 = 0; saw_win = 0;
        i = 0;
        while (i < maxh && store_half < 0) begin
            if (ab == 16'hFFFC) saw_fffc = 1;
            if (ab == 16'hFFFD) saw_fffd = 1;
            if (ab == 16'h4000) saw_4000 = 1;
            if (ab[15:8] == 8'h00 && ab[7:3] == 5'b11000) saw_win = 1;
            half_cycle;
            i = i + 1;
        end
        last_ab = ab;

        // ---- checks
        chk("mem[0200] ACCL1", mem[16'h0200], 16'h0023);
        chk("mem[0201] ACCH1", mem[16'h0201], 16'h0000);
        chk("mem[0202] ACCL2", mem[16'h0202], 16'h0021);
        chk("mem[0203] ACCH2", mem[16'h0203], 16'h0002);
        chk("mem[0204] ovf clear", {15'h0000, mem[16'h0204][0]}, 16'h0000);
        chk("MAC acc", acc, 16'h0221);
        for (i = 0; i < 8; i = i + 1)                  // window never hits memory
            chk("mem[00Cx] untouched", mem[16'h00C0 + i], 16'h0000);

        nz = 0;
        for (i = 0; i < 8; i = i + 1) if (mem[16'h00C0 + i] != 8'h00) nz = nz + 1;

        $display("tb_soc CPU: impl=%0s reset_held_halves=%0d max_half_cycles=%0d resid_in=%02h",
                 impl_sel ? "serial" : "array", resh, maxh, resid_in[7:0]);
        if (store_half < 0)
            $display("tb_soc CPU: TIMEOUT -- $0204 was never written; ab=%04h at stop, saw $FFFC=%b $FFFD=%b $4000=%b $C0-$C7=%b",
                     last_ab, saw_fffc, saw_fffd, saw_4000, saw_win);
        else
            $display("tb_soc CPU: store to $0204 at half cycle %0d -> %0d CPU clock cycles from reset release (count clk0/2)",
                     store_half, store_half / 2);
        $display("tb_soc CPU: mem[0200..0204] = %02h %02h %02h %02h %02h  acc=%04h  window_bytes_nonzero=%0d",
                 mem[16'h0200], mem[16'h0201], mem[16'h0202], mem[16'h0203], mem[16'h0204],
                 acc, nz);
        $display("tb_soc CPU: checks=%0d errors=%0d -> %0s",
                 checks, errors, (errors == 0) ? "PASS" : "FAIL");
        $finish;
    end
`endif

    // =====================================================================
    //  GEN mode -- MAC-level bus test on the identical harness
    // =====================================================================
`ifdef GEN_ONLY
    integer i, t0, busy_half;
    reg [7:0] d, immed;

    initial begin
        if (!$value$plusargs("IMPL=%d", impl_sel)) impl_sel = 0;
        for (i = 0; i < 65536; i = i + 1) mem[i] = 8'h00;
        // pre-fill the window bytes with a marker: a window write that leaked
        // into memory, or a window read served from memory, shows up as $AA
        for (i = 0; i < 8; i = i + 1) mem[16'h00C0 + i] = 8'hAA;

        // ---- bring-up: the same sequence; here rst also initialises the MACs
        //      because there is no core connected to the bus
        q_init = 410'b0;
        load = 1; clk = 1; #1 clk = 0; #1; load = 0;
        rst = 1; repeat (2) half_cycle; rst = 0;
        half_count = 0;

        $display("tb_soc GEN: impl=%0s reset_held_halves=2 (MAC rst) half_cycle_model=gen_cosim_tb",
                 impl_sel ? "serial" : "array");

        // ---- MAC 1: 5 * 7 = 35 ------------------------------------------
        gen_write(16'h00C0, 8'h05);
        gen_write(16'h00C1, 8'h07);            // this write starts the MAC
        // exactly what the CPU program would latch: LDA $C2 is three CPU clock
        // cycles (= 6 half cycles) after the STA $C1 write cycle, no busy-wait
        repeat (6) gen_idle;
        gen_read(16'h00C2, immed);
        if (impl_sel == 0)
            chk("ACCL at the program's own read timing", {8'h00, immed}, 16'h0023);
        else begin
            checks = checks + 1;               // serial must still be busy here
            if (immed === 8'h23) errors = errors + 1;
            $display("tb_soc GEN: at the program's read timing (6 half cycles after the $C1 write) serial returned %02h, busy=%b",
                     immed, busy);
        end

        // ---- the same read, done correctly: wait for !busy first ---------
        mac_settle;
        gen_read(16'h00C2, d); chk("ACCL after 5*7", {8'h00, d}, 16'h0023);
        gen_read(16'h00C3, d); chk("ACCH after 5*7", {8'h00, d}, 16'h0000);

        // ---- MAC 2: + 255*2 -> $0221 ------------------------------------
        gen_write(16'h00C0, 8'hFF);
        gen_write(16'h00C1, 8'h02);
        mac_settle;
        gen_read(16'h00C2, d); chk("ACCL after +FF*02", {8'h00, d}, 16'h0021);
        gen_read(16'h00C3, d); chk("ACCH after +FF*02", {8'h00, d}, 16'h0002);
        chk("MAC acc port", acc, 16'h0221);

        // ---- STAT ($C4) = {5'b0, zf, busy, ovf}: acc!=0 and idle -> 00 ----
        gen_read(16'h00C4, d); chk("STAT", {8'h00, d}, 16'h0000);
        gen_read(16'h00C4, d); chk("STAT ovf bit", {15'h0000, d[0]}, 16'h0000);

        // ---- clear OVF through $C5 --------------------------------------
        gen_write(16'h00C5, 8'h01);
        gen_read(16'h00C4, d); chk("STAT after $C5", {8'h00, d}, 16'h0000);

        // ---- reserved bytes ---------------------------------------------
        gen_read(16'h00C6, d); chk("$C6 reserved", {8'h00, d}, 16'h0000);
        gen_read(16'h00C7, d); chk("$C7 reserved", {8'h00, d}, 16'h0000);

        // ---- no window write reached memory ------------------------------
        for (i = 0; i < 8; i = i + 1)
            chk("window write stolen", {8'h00, mem[16'h00C0 + i]}, 16'h00AA);

        // ---- ordinary memory still works, inside and outside the window --
        gen_write(16'h0040, 8'hA5); gen_read(16'h0040, d);
        chk("mem $0040 readback", {8'h00, d}, 16'h00A5);
        gen_write(16'h00C8, 8'h5A); gen_read(16'h00C8, d);        // just above
        chk("mem $00C8 readback (outside window)", {8'h00, d}, 16'h005A);
        gen_write(16'h01C0, 8'h3C); gen_read(16'h01C0, d);        // ab[15:8]!=0
        chk("mem $01C0 readback (page 1)", {8'h00, d}, 16'h003C);
        gen_read(16'h00C2, d);
        chk("window still answers after outside writes", {8'h00, d}, 16'h0021);

        // ---- a real overflow, so the sticky OVF path is exercised too ----
        gen_write(16'h00C0, 8'hFF);
        gen_write(16'h00C1, 8'hFF);
        mac_settle;
        gen_read(16'h00C4, d);
        checks = checks + 1;
        if (d[0] !== 1'b1) errors = errors + 1;
        $display("tb_soc GEN: after +255*255 STAT=%02h ovf=%b (sticky, expected 1)", d, d[0]);
        gen_write(16'h00C5, 8'h00);            // any write to $C5 clears OVF
        gen_read(16'h00C4, d);
        chk("STAT after clearing a real overflow", {15'h0000, d[0]}, 16'h0000);

        // ---- how long is busy actually high after a $C1 write? -----------
        gen_write(16'h00C0, 8'h01);
        t0 = half_count;
        gen_write(16'h00C1, 8'h01);
        gen_idle;                              // busy rises on this edge
        busy_half = 0;
        while (busy) begin gen_idle; busy_half = busy_half + 1; end
        $display("tb_soc GEN: busy high for %0d half cycles (%0d CPU clock cycles) after a $C1 write; %0d half cycles from the write edge to !busy",
                 busy_half, busy_half / 2, half_count - t0);
        $display("tb_soc GEN: acc=%04h  checks=%0d errors=%0d -> %0s",
                 acc, checks, errors, (errors == 0) ? "PASS" : "FAIL");
        $finish;
    end
`endif

endmodule
