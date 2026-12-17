// nl6502_mac.v -- 8x8 multiply/accumulate unit for the netlist 6502 (SPEC.md §9.7)
//
// The MAC is a *peripheral*: it touches no netlist node equation, so the CPU
// model stays bit-exact (the FEAT gates of SPEC.md §9.3 cannot be affected by
// construction).  It answers a 8-byte window in the fixed part of zero page,
//
//     $C0  MA    W     multiplicand                        (latch)
//     $C1  MB    W     multiplier; the write *starts* MAC  (latch + trigger)
//     $C2  ACCL  R/W   accumulator bits 7:0
//     $C3  ACCH  R/W   accumulator bits 15:8
//     $C4  CTL   W     {4'b0, sat, clr, signed, sub}
//     $C4  STAT  R     {5'b0, zf, busy, ovf}
//     $C5  OVF   W     write 1 = clear the sticky overflow flag (any value clears)
//     $C6  reserved    R 0
//     $C7  reserved    R 0
//
// $C0-$FF has A7&A6 = 1, so FEAT=zw never translates it (SEL = 0 in
// gen_flat.py/_zw_feature()); the window is therefore the same physical
// address with or without zero-page windows, and it also works on a vanilla
// 6502 that has no window hardware at all.  Zero-page addressing keeps the
// cost at 3 cycles per access instead of 4 for an absolute address.
//
// Arithmetic:  ACC <- ACC +/- MA*MB, 16-bit, wrap.  With CTL.signed the
// operands are two's complement; the product is exact mod 2^16, computed as
// the unsigned 8x8 product minus two conditional correction terms
// (a7 ? b<<8 : 0) and (b7 ? a<<8 : 0) -- the a7*b7*2^16 term vanishes modulo
// 2^16, so no 16x16 multiplier is built.  With CTL.sat a signed overflow
// clamps to $7FFF / $8000 instead of wrapping.  STAT.ovf is sticky until $C5.
//
// Two implementations, chosen by IMPL (same ports, same cycle behaviour for
// software except the extra busy cycles of "serial"):
//
//     IMPL="array"   8x8 array + correction rows: 1 cycle latency
//                    measured: 784 TR10 cells / 1.080 mm^2 (37 DFF)
//                              37 FDRE, 210 LUT, 27 MUXF, 14 CARRY4 on xc7
//                              with -nodsp; synth_xilinx infers 1 DSP48E1
//     IMPL="serial"  one adder, 8 shift-add steps: 9 cycles, busy high
//                    measured: 623 TR10 cells / 0.956 mm^2 (74 DFF)
//                              74 FDRE, 105 LUT, 3 MUXF, 18 CARRY4 on xc7
//
// The CPU alone is 3592 cells / 5.307 mm^2 on TR10, so either variant is a
// fifth of the CPU there: the "serial" form saves only 11.5% of the MAC area
// because its 37 extra flip-flops eat most of the multiplier saving.  On
// 130/180 nm the array is the better trade (see SPEC.md §9.7/§9.8).
`timescale 1ns/1ps
module nl6502_mac #(
    parameter [8*8-1:0] IMPL = "array"
)(
    input  wire        clk,     // CPU clock; one posedge per simulated half cycle
    input  wire        rst,     // active high, synchronous: clears ACC, CTL, OVF
    input  wire        sel,     // window decode: this bus cycle targets $C0-$C7
    input  wire        we,      // 1 = the CPU reads, 0 = the CPU writes
    input  wire [2:0]  addr,    // A2..A0
    input  wire [7:0]  wdata,   // CPU data out (valid when sel & ~we)
    output wire [7:0]  rdata,   // read data (valid when sel & we)
    output wire [15:0] acc,     // debug / SoC observation
    output wire        busy
);
    localparam ARRAY = (IMPL == "array");

    // ------------------------------------------------------------ registers
    reg [7:0]  ma = 8'h00;
    reg [7:0]  mb = 8'h00;
    reg [15:0] acc_r = 16'h0000;
    reg        ctl_sub = 1'b0, ctl_signed = 1'b0, ctl_sat = 1'b0;
    reg        ovf = 1'b0;          // sticky accumulate overflow
    reg        start = 1'b0;        // a MAC was requested in the previous cycle

    assign acc = acc_r;

    // ------------------------------------------------------------ multiplier
    wire [15:0] prod;
    wire        prod_rdy;

    generate
    if (ARRAY) begin : g_array
        // unsigned 8x8 -> 16, then the two signed correction rows, mod 2^16
        wire [15:0] pu = {8'h00, ma} * {8'h00, mb};
        wire [15:0] c1 = (ctl_signed & ma[7]) ? {mb, 8'h00} : 16'h0000;
        wire [15:0] c2 = (ctl_signed & mb[7]) ? {ma, 8'h00} : 16'h0000;
        assign prod = pu - c1 - c2;
        assign prod_rdy = start;
        assign busy = 1'b0;
    end else begin : g_serial
        // classic shift-add: the 16-bit register holds the partial product in
        // the high byte and the remaining multiplier bits in the low byte; each
        // step adds MA into the high byte when the low bit is set, then shifts
        // the whole register right.  8 steps -> the product sits in `sr`.
        reg [15:0] sr;      // {partial product, remaining multiplier}
        reg [7:0]  mcand;   // latched MA
        reg [7:0]  mb0;     // latched MB, for the signed correction rows
        reg [3:0]  cnt;
        reg        run;
        wire        bit0 = sr[0];
        wire [16:0] wide = {1'b0, sr} + (bit0 ? {1'b0, mcand, 8'h00} : 17'h00000);
        wire        done = run & (cnt == 4'd8);
        wire [15:0] pu = sr;
        wire [15:0] c1 = (ctl_signed & mcand[7]) ? {mb0, 8'h00} : 16'h0000;
        wire [15:0] c2 = (ctl_signed & mb0[7])   ? {mcand, 8'h00} : 16'h0000;
        assign prod = pu - c1 - c2;
        assign prod_rdy = done;
        assign busy = run;
        always @(posedge clk) begin
            if (rst) begin
                run <= 1'b0; cnt <= 4'd0; sr <= 16'h0000;
                mcand <= 8'h00; mb0 <= 8'h00;
            end else if (start) begin
                run <= 1'b1; cnt <= 4'd0;
                sr <= {8'h00, mb}; mcand <= ma; mb0 <= mb;
            end else if (run) begin
                sr  <= wide[16:1];
                cnt <= cnt + 4'd1;
                if (done) run <= 1'b0;
            end
        end
    end
    endgenerate

    // ------------------------------------------------------------ accumulate
    wire        sig = ctl_signed;
    wire [16:0] sum_a = {1'b0, acc_r} + {1'b0, prod};
    wire [16:0] sum_s = {1'b0, acc_r} - {1'b0, prod};
    wire [16:0] sum   = ctl_sub ? sum_s : sum_a;
    // overflow: signed = operands agree, result disagrees; unsigned = carry
    wire ovf_s = ctl_sub ? ((acc_r[15] ^ prod[15]) & (sum[15] ^ acc_r[15]))
                         : (~(acc_r[15] ^ prod[15]) & (sum[15] ^ acc_r[15]));
    wire ovf_u = sum[16];
    wire ovfl  = sig ? ovf_s : ovf_u;
    // signed saturation: positive overflow wraps to a negative-looking sum and
    // vice versa, so the clamp rail follows the *wrapped* sign bit
    wire [15:0] sat_v = sum[15] ? 16'h7FFF : 16'h8000;
    wire [15:0] acc_n = (sig & ctl_sat & ovfl) ? sat_v : sum[15:0];

    // ------------------------------------------------------------ bus slave
    wire wr = sel & ~we;
    wire rd = sel &  we;

    always @(posedge clk) begin
        if (rst) begin
            ma <= 8'h00; mb <= 8'h00; acc_r <= 16'h0000;
            ctl_sub <= 1'b0; ctl_signed <= 1'b0; ctl_sat <= 1'b0;
            ovf <= 1'b0; start <= 1'b0;
        end else begin
            start <= wr & (addr == 3'd1);
            if (wr) begin
                case (addr)
                    3'd0: ma <= wdata;
                    3'd1: mb <= wdata;
                    3'd2: acc_r[7:0]  <= wdata;
                    3'd3: acc_r[15:8] <= wdata;
                    3'd4: begin
                        ctl_sub    <= wdata[0];
                        ctl_signed <= wdata[1];
                        ctl_sat    <= wdata[3];
                        if (wdata[2]) begin acc_r <= 16'h0000; ovf <= 1'b0; end
                    end
                    3'd5: ovf <= 1'b0;
                    default: ;
                endcase
            end else if (prod_rdy) begin
                acc_r <= acc_n;
                ovf   <= ovf | ovfl;
            end
        end
    end

    assign rdata = (addr == 3'd2) ? acc_r[7:0] :
                   (addr == 3'd3) ? acc_r[15:8] :
                   (addr == 3'd4) ? {5'b0, (acc_r == 16'h0000), busy, ovf} :
                   8'h00;
endmodule
