// zpalu_array.v -- synthesis wrapper for work/syn_zpalu.ys
//
// A yosys .ys `-top` must be a module name, so the RDY_MODE parameter of
// nl6502_zpalu is bound here instead of on the yosys command line (same reason
// as work/mac/mac_array.v for the MAC's IMPL).  Ports are identical to
// nl6502_zpalu; the parameter is the only difference.
//
// RDY_MODE is passed straight through, defaulting to 1, the module default: hold
// covers the operand cycle as well, the only setting that cannot silently let
// the CPU run ahead of the bus while the RDY semantics of the netlist are still
// unmeasured.  work/syn_zpalu.ys synthesises both values (`chparam -set
// RDY_MODE 0` for the one-cycle-cheaper variant) through this same wrapper, so
// the two numbers differ in the RTL and not in the flow -- ABC gives ~1% fewer
// cells for the identical netlist if the top is the bare chparam'd module
// instead, which is why both blocks go through this file.
// The "_array" suffix is only there to match work/mac/mac_array.v naming --
// this block has a single implementation, there is nothing to choose.
`timescale 1ns/1ps
module zpalu_array #(
    parameter integer RDY_MODE = 1
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] ab,
    input  wire [7:0]  din,
    input  wire        we,
    input  wire        sync,
    output wire        hold,
    output wire        bus_req,
    output wire [15:0] bus_ab,
    output wire        bus_we,
    output wire [7:0]  bus_do,
    input  wire [7:0]  bus_di,
    output wire        busy
);
    nl6502_zpalu #(.RDY_MODE(RDY_MODE)) u_zpalu (
        .clk(clk), .rst(rst),
        .ab(ab), .din(din), .we(we), .sync(sync), .hold(hold),
        .bus_req(bus_req), .bus_ab(bus_ab), .bus_we(bus_we),
        .bus_do(bus_do), .bus_di(bus_di), .busy(busy)
    );
endmodule
