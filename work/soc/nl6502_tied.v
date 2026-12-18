// Baseline for "what the POR costs": today's core with the simulation hook tied
// off (load = 0, q_init = 0) -- i.e. exactly what would go to an ASIC now, with
// no mechanism at all to establish the state.  Nothing is synthesized from this
// file into the design; it only exists so the area delta can be measured.
module nl6502_synth_ff_tied(input clk, input [590:0] gin, output [409:0] q);
    nl6502_synth_ff u_core(.clk(clk), .load(1'b0), .q_init(410'b0), .gin(gin), .q(q));
endmodule

module nl6502_flat_tied(
    input clk, input clk0, input res,
    input irq, input nmi, input rdy, input so,
    input [7:0] din, output [7:0] dout, output [7:0] oe,
    output [15:0] ab, output we, output sync,
    input [182:0] resid_in, output [409:0] q_dbg, output [1724:0] nd_dbg);
    nl6502_flat u_flat(.clk(clk), .rst(1'b0), .load(1'b0), .q_init(410'b0),
                       .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
                       .clk0(clk0), .irq(irq), .nmi(nmi), .res(res), .rdy(rdy), .so(so),
                       .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));
endmodule
