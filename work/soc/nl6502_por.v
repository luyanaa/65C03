// Power-on-reset wrapper for the verified 6502 core.  NEW FILE, CPU core untouched.
//
// The core (`gen/nl6502_synth_ff.v`, 410 DFF) has no reset: it only has the
// simulation hook  `always @(posedge clk) if (load) q <= q_init; else q <= d;`
// and 13 more registers live outside that path (`loop_q` in gen/nl6502_flat.v).
// So in silicon the state comes up arbitrary and nothing in the netlist walks
// it to a defined value.
//
// This wrapper does not touch the core.  It drives the *existing* load mux from
// a small POR controller with the constant post-reset vector, so the only thing
// that changes is who drives `load`/`q_init`:
//
//     before : load/q_init = simulator hook (410-bit port + pin), tied off in
//              silicon -> core powers up in an arbitrary state.
//     after  : load = 1 for N clock edges after the RES pin goes high, q_init =
//              POR_Q_INIT (constant, = the verified post-reset state).  After
//              N edges `load` is 0 for good and the core is a plain core.
//
// The constant comes from soc/por_init.v (generated): record 0 of
// out/m2.nodes, i.e. the switch-level state right after initAndResetChip()
// released res, projected onto the 410 bits -- see soc/gen_por_init.py.
//
// Why this is not "423 reset flops": a synchronous load of a constant IS a
// reset, but it reuses the mux that the verified state function already has,
// so `d` (the verified next-state function) is not modified at all.  The core
// is instantiated byte-identically.
//
// N: minimum is 1.  The load is a synchronous full-state write, so one clock
// edge writes all 410 bits and every further edge rewrites the same constant
// (proven: work/soc/por_sat.ys).  N only delays the release, i.e. it shifts
// when execution starts; it cannot change what the state is.  The parameter
// exists because a real chip wants margin (RES deassertion is asynchronous and
// the POR window also has to cover the RES pin's minimum low time); the default
// of 4 is a margin choice, not a functional one.

// ---------------------------------------------------------------------------
// POR controller: a saturating counter, asynchronously cleared by the RES pin.
// ---------------------------------------------------------------------------
module nl6502_por_ctrl #(
    parameter N = 4                     // load is held for N clock edges
) (
    input             clk,
    input             res,              // RES pin: active low, asynchronous
    output            load,             // -> core's q_init mux
    output            done,
    output [CW-1:0]   cnt
);
    localparam CW = (N < 2) ? 1 : $clog2(N + 1);

    reg [CW-1:0] cnt_r;

    // Asynchronous clear from the RES pin: while res is low the counter is 0,
    // so the very first clock edge after res goes high has load = 1.
    // While res is low, load is held OFF, so the chip's own res path (the
    // netlist's internal reset sequence, node 159) runs exactly as before; the
    // POR only pins down the state at the end of it.
    always @(posedge clk or negedge res)
        if (!res)               cnt_r <= {CW{1'b0}};
        else if (cnt_r != N)    cnt_r <= cnt_r + 1'b1;

    assign cnt  = cnt_r;
    assign done = (cnt_r == N);
    assign load = res & ~done;

    // `load` is a combinational function of the *pre-edge* counter, so at the
    // first edge after res rises it is 1 whatever that edge does to the
    // counter: no race can skip the load (see the SAT proof).
endmodule

// ---------------------------------------------------------------------------
// ASIC top: POR + the untouched flat core (cloud + push-pull + 410 latches).
// ---------------------------------------------------------------------------
module nl6502_por #(
    parameter N = 4
) (
    input             clk,              // core clock (simulation/scan strobe)
    input             clk0,             // crystal clock pad (phi0)
    input             res,              // RES pin, active low
    input             irq,
    input             nmi,
    input             rdy,
    input             so,
    input      [7:0]  din,              // data bus in
    output     [7:0]  dout,             // data bus out
    output     [7:0]  oe,               // data bus output enable
    output     [15:0] ab,
    output            we,
    output            sync,

    // Model boundary, not silicon pins.  `resid_in` are the 183 nodes the
    // extracted model does not compute (SPEC 9.11/9.12); they are inputs of the
    // model exactly as in gen/nl6502_flat.v, and gate 1 proved the mapped
    // netlist equals the model for *every* assignment of them.  q_dbg/nd_dbg
    // are observation only.
    input      [182:0] resid_in,
    output     [409:0] q_dbg,
    output     [1724:0] nd_dbg,

    // observability of the reset controller itself
    output            por_load,
    output            por_done
);
    wire [409:0] q_init;
    wire [12:0]  loop_init;             // golden value of loop_q; not loadable

    nl6502_por_init u_init(.q_init(q_init), .loop_init(loop_init));

    wire load;

    nl6502_por_ctrl #(.N(N)) u_por(
        .clk(clk), .res(res), .load(load), .done(por_done), .cnt());

    nl6502_flat u_flat(
        .clk(clk), .rst(1'b0), .load(load), .q_init(q_init),
        .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
        .clk0(clk0), .irq(irq), .nmi(nmi), .res(res), .rdy(rdy), .so(so),
        .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));

    assign por_load = load;
endmodule

// ---------------------------------------------------------------------------
// Same controller around the bare state machine -- used for the area
// measurement "cost of POR on the 410-DFF block" and by the SAT proof.
// ---------------------------------------------------------------------------
module nl6502_por_core #(
    parameter N = 4
) (
    input             clk,
    input             res,
    input      [590:0] gin,
    output     [409:0] q,
    output            por_load,
    output            por_done
);
    wire [409:0] q_init;
    wire [12:0]  loop_init;
    wire load;

    nl6502_por_init u_init(.q_init(q_init), .loop_init(loop_init));
    nl6502_por_ctrl #(.N(N)) u_por(
        .clk(clk), .res(res), .load(load), .done(por_done), .cnt());

    nl6502_synth_ff u_core(.clk(clk), .load(load), .q_init(q_init),
                           .gin(gin), .q(q));

    assign por_load = load;
endmodule
