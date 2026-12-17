// mac_serial.v -- synthesis wrapper for work/syn_mac_xc7.ys, work/syn_mac_asic.ys
//
// A yosys .ys `-top` must be a module name, so the IMPL parameter of
// nl6502_mac is bound here instead of on the yosys command line.
// Ports are identical to nl6502_mac; the parameter is the only difference.
`timescale 1ns/1ps
module mac_serial (
    input  wire        clk,
    input  wire        rst,
    input  wire        sel,
    input  wire        we,
    input  wire [2:0]  addr,
    input  wire [7:0]  wdata,
    output wire [7:0]  rdata,
    output wire [15:0] acc,
    output wire        busy
);
    nl6502_mac #(.IMPL("serial")) u_mac (
        .clk(clk), .rst(rst), .sel(sel), .we(we), .addr(addr),
        .wdata(wdata), .rdata(rdata), .acc(acc), .busy(busy)
    );
endmodule
