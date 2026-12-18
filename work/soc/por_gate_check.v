// Check wrapper for soc/por_sat_gate.ys: does the *mapped* POR core land on the
// generated constant?  Nothing is synthesized from this file.
module por_gate_check(input clk, input res, input [590:0] gin, output ok);
    wire [409:0] q, q_init;
    wire [12:0]  loop_init;
    wire         por_load, por_done;

    nl6502_por_core_gate u(
        .clk(clk), .res(res), .gin(gin), .q(q),
        .por_load(por_load), .por_done(por_done));

    nl6502_por_init u_init(.q_init(q_init), .loop_init(loop_init));

    assign ok = (q == q_init);
endmodule
