// tb_mac.v -- self-checking unit test for nl6502_mac (SPEC.md §9.7)
//
// Both implementations are driven with the same bus stimulus; the expected
// result comes from Verilog's own integer arithmetic (independent of the RTL),
// including the two's complement correction rows, wrap and saturation.
`timescale 1ns/1ps
module tb_mac;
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

    integer errors = 0, checks = 0;
    reg [15:0] racc = 16'h0000;
    reg rovfl = 1'b0;
    reg rsgn = 1'b0, rsub = 1'b0, rsat = 1'b0;
    integer ia, ib, ip, isum, as_, bs_, accsv;

    task bus_write(input [2:0] a, input [7:0] d);
        begin
            @(negedge clk) sel = 1'b1; we = 1'b0; addr = a; wdata = d;
            @(posedge clk) #1 sel = 1'b0; we = 1'b0;
        end
    endtask

    task bus_read(input [2:0] a, output [7:0] da, output [7:0] ds);
        begin
            @(negedge clk) sel = 1'b1; we = 1'b1; addr = a;
            #2 da = rda; ds = rds;
            @(posedge clk) #1 sel = 1'b0; we = 1'b0;
        end
    endtask

    // one MAC of MA*MB into ACC; waits for the slow (serial) datapath
    task mac(input [7:0] a, input [7:0] b);
        begin
            bus_write(3'd0, a);
            bus_write(3'd1, b);
            repeat (2) @(posedge clk);
            #1;
            while (busys) @(posedge clk);
            #1;
        end
    endtask

    task expect_acc(input [8*24-1:0] what);
        begin
            checks = checks + 1;
            if (acca !== racc || accs !== racc) begin
                errors = errors + 1;
                if (errors < 15)
                    $display("  FAIL %0s: acc array=%04h serial=%04h exp=%04h (a=%02h b=%02h sub=%b sgn=%b sat=%b)",
                             what, acca, accs, racc, ia, ib, rsub, rsgn, rsat);
            end
        end
    endtask

    // reference model: integer arithmetic, independent of the RTL
    task ref_mac(input [7:0] a, input [7:0] b);
        begin
            ia = a; ib = b;
            if (rsgn) begin
                as_ = a[7] ? (a - 256) : a;
                bs_ = b[7] ? (b - 256) : b;
                ip  = as_ * bs_;
                accsv = (racc >= 32768) ? (racc - 65536) : racc;
                isum = rsub ? (accsv - ip) : (accsv + ip);
                if (isum > 32767 || isum < -32768) begin
                    rovfl = 1'b1;
                    if (rsat) racc = (isum > 0) ? 16'h7FFF : 16'h8000;
                    else      racc = isum[15:0];
                end else racc = isum[15:0];
            end else begin
                ip = a * b;
                isum = rsub ? (racc - ip) : (racc + ip);
                if (isum < 0 || isum > 65535) begin rovfl = 1'b1; racc = isum[15:0]; end
                else racc = isum[15:0];
            end
        end
    endtask

    task set_ctl(input sub, input sgn, input sat, input clr);
        reg [7:0] v;
        begin
            v = {4'b0000, sat, clr, sgn, sub};
            bus_write(3'd4, v);
            @(posedge clk) #1;
            rsub = sub; rsgn = sgn; rsat = sat;
            if (clr) begin racc = 16'h0000; rovfl = 1'b0; end
        end
    endtask

    task check_stat(input [8*16-1:0] what);
        reg [7:0] da, ds;
        begin
            bus_read(3'd4, da, ds);
            checks = checks + 1;
            if (da !== {5'b0, (racc == 16'h0000), 1'b0, rovfl} ||
                ds !== {5'b0, (racc == 16'h0000), busys, rovfl}) begin
                errors = errors + 1;
                $display("  FAIL STAT %0s: array=%02h serial=%02h exp={zf=%b,ovf=%b}",
                         what, da, ds, (racc == 0), rovfl);
            end
        end
    endtask

    integer i;
    reg [7:0] da, ds;
    reg [7:0] ra, rb;

    initial begin
        repeat (3) @(posedge clk);
        rst = 0;

        // ---- directed: unsigned products
        set_ctl(0, 0, 0, 1);
        ref_mac(8'h05, 8'h07); mac(8'h05, 8'h07); expect_acc("5*7");
        ref_mac(8'hFF, 8'hFF); mac(8'hFF, 8'hFF); expect_acc("255*255");
        ref_mac(8'h80, 8'h02); mac(8'h80, 8'h02); expect_acc("128*2");
        check_stat("after 128*2");

        // ---- directed: signed products (correction rows)
        set_ctl(0, 1, 0, 1);
        ref_mac(8'hFF, 8'hFF); mac(8'hFF, 8'hFF); expect_acc("-1*-1");
        ref_mac(8'h80, 8'h80); mac(8'h80, 8'h80); expect_acc("-128*-128");
        ref_mac(8'h7F, 8'h7F); mac(8'h7F, 8'h7F); expect_acc("127*127");
        ref_mac(8'hFF, 8'h7F); mac(8'hFF, 8'h7F); expect_acc("-1*127");
        ref_mac(8'h80, 8'h7F); mac(8'h80, 8'h7F); expect_acc("-128*127");

        // ---- directed: signed overflow + saturation
        set_ctl(0, 1, 1, 1);
        ref_mac(8'h40, 8'h40); mac(8'h40, 8'h40); expect_acc("sat +4096");
        ref_mac(8'h40, 8'h40); mac(8'h40, 8'h40); expect_acc("sat +8192");
        racc = 16'h7F00; bus_write(3'd2, 8'h00); bus_write(3'd3, 8'h7F); rovfl = 1'b0;
        ref_mac(8'h10, 8'h10); mac(8'h10, 8'h10); expect_acc("sat clamp +");
        check_stat("after sat clamp");
        racc = 16'h8000; bus_write(3'd2, 8'h00); bus_write(3'd3, 8'h80); rovfl = 1'b0;
        set_ctl(1, 1, 1, 0);   // sub: -32768 - 256 overflows to the negative rail
        ref_mac(8'h10, 8'h10); mac(8'h10, 8'h10); expect_acc("sat clamp -");

        // ---- directed: subtract and unsigned carry
        set_ctl(1, 0, 0, 1);
        ref_mac(8'h02, 8'h03); mac(8'h02, 8'h03); expect_acc("0-6 (borrow)");
        check_stat("after borrow");

        // ---- sticky OVF clear
        bus_write(3'd5, 8'h01);
        @(posedge clk) #1; rovfl = 1'b0;
        check_stat("after ovf clear");

        // ---- random
        set_ctl(0, 0, 0, 1);
        for (i = 0; i < 300; i = i + 1) begin
            ra = $random;
            rb = $random;
            case (i % 4)
                0: set_ctl(0, 0, 0, 0);
                1: set_ctl(0, 1, 0, 0);
                2: set_ctl(1, 1, 0, 0);
                3: set_ctl(1, 1, 1, 0);
            endcase
            ref_mac(ra, rb); mac(ra, rb); expect_acc("random");
            racc = acca;   // keep the reference aligned with the (possibly saturated) DUT
        end

        $display("mac unit test: checks=%0d errors=%0d", checks, errors);
        if (errors == 0) $display("MAC UNIT: PASS");
        else             $display("MAC UNIT: FAIL");
        $finish;
    end
endmodule
