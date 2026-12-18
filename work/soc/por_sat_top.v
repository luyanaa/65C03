// Proof top for soc/por_sat.ys.  Not synthesized, not part of the design:
// it exists so the SAT query can be stated as `-prove ok 1` instead of a
// 410-character literal (yosys's script parser choked on that).
//
//     ok = 1  <=>  the 410-bit state of the POR'd core equals POR_Q_INIT
//
// The constant comes from the same generated file the real wrapper uses, so the
// proof is about the actual vector, not a copy of it.
module nl6502_por_sat #(
    parameter N = 1
) (
    input             clk,
    input             res,
    input      [590:0] gin,
    output            ok,
    output     [409:0] q
);
    wire [409:0] q_init;
    wire [12:0]  loop_init;
    wire         por_load, por_done;

    nl6502_por_init u_init(.q_init(q_init), .loop_init(loop_init));

    nl6502_por_core #(.N(N)) u_por(
        .clk(clk), .res(res), .gin(gin), .q(q),
        .por_load(por_load), .por_done(por_done));

    assign ok = (q == q_init);
endmodule
