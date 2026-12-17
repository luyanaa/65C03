// tb_mac_exh.v -- exhaustive 8x8 check of nl6502_mac (SPEC.md §9.7)
//
// All 65536 operand pairs, unsigned and signed, accumulating into a fresh
// accumulator each time, for both implementations.  The reference is Verilog's
// own integer arithmetic (a*b with proper sign extraction), so this is an
// independent oracle, not a copy of the RTL.
//
//   iverilog -g2005 -o exh.vvp nl6502_mac.v tb_mac_exh.v && vvp exh.vvp
`timescale 1ns/1ps
module tb_mac_exh;
    reg clk = 0, rst = 1, sel = 0, we = 0;
    reg [2:0] addr = 0;
    reg [7:0] wdata = 8'h00;
    wire [7:0] rda, rds;
    wire [15:0] acca, accs;
    wire busya, busys;

    nl6502_mac #(.IMPL("array"))  ua(.clk(clk), .rst(rst), .sel(sel), .we(we), .addr(addr),
                                     .wdata(wdata), .rdata(rda), .acc(acca), .busy(busya));
    nl6502_mac #(.IMPL("serial")) us(.clk(clk), .rst(rst), .sel(sel), .we(we), .addr(addr),
                                     .wdata(wdata), .rdata(rds), .acc(accs), .busy(busys));
    always #5 clk = ~clk;

    integer errors = 0, n = 0, a, b, ai, bi;   // 32-bit: the product must not be
                                              // truncated to the operand width

    task bus_write(input [2:0] ad, input [7:0] d);
        begin
            @(negedge clk) sel = 1'b1; we = 1'b0; addr = ad; wdata = d;
            @(posedge clk) #1 sel = 1'b0; we = 1'b0;
        end
    endtask

    task mac(input [7:0] x, input [7:0] y);
        begin
            bus_write(3'd0, x);
            bus_write(3'd1, y);
            repeat (2) @(posedge clk);
            #1;
            while (busys) @(posedge clk);
            #1;
        end
    endtask

    task one(input [7:0] x, input [7:0] y, input sgn, input [15:0] exp);
        begin
            bus_write(3'd4, {4'b0000, 1'b0, 1'b0, sgn, 1'b0});   // signed bit only
            bus_write(3'd2, 8'h00);                            // ACC = 0
            bus_write(3'd3, 8'h00);
            mac(x, y);
            n = n + 1;
            if (acca !== exp || accs !== exp) begin
                errors = errors + 1;
                if (errors < 10)
                    $display("  FAIL sgn=%b %02h*%02h: array=%04h serial=%04h exp=%04h",
                             sgn, x, y, acca, accs, exp);
            end
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        rst = 0;
        for (a = 0; a < 256; a = a + 1)
            for (b = 0; b < 256; b = b + 1) begin
                ai = a[7] ? (a - 256) : a;
                bi = b[7] ? (b - 256) : b;
                one(a[7:0], b[7:0], 1'b0, a * b);
                one(a[7:0], b[7:0], 1'b1, (ai * bi) & 16'hFFFF);
            end
        $display("mac exhaustive: macs=%0d errors=%0d", n, errors);
        if (errors == 0) $display("MAC EXHAUSTIVE: PASS");
        else             $display("MAC EXHAUSTIVE: FAIL");
        $finish;
    end
endmodule
