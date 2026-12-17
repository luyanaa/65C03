// ============================================================================
// tb_zpalu_replay.v -- replay a trace_zpalu transaction log against the RTL
//
// Why: work/zpalu_c.c is a *copy* of work/mac/nl6502_zpalu.v expressed in C.
// The only way to make "it matches the RTL" an observation instead of a claim
// is to feed the same instruction stream into the Verilog block and compare the
// transactions.  That is what this file does: it reads the log that the C model
// wrote (I/T/Z lines, see work/trace_zpalu.c) with $fscanf, drives the RTL
// through the same escape instructions, and compares
//
//   * the stolen bus transactions: address, read/write, write data, in order;
//   * the number of stolen cycles per instruction;
//   * the zero page after the replay, against the Z lines applied to the image
//     (for every byte the coprocessor wrote) and against the image for every
//     byte it did not write (so a stray write anywhere fails the run);
//   * the CPU-side cycle count per instruction, which is printed so the report
//     can show where this RTL and the C model differ by one cycle.
//
// THE CPU MODEL HERE IS NOT THE C MODEL'S TIMING.  This testbench obeys the
// RTL's hold with the CPU_LAG = 0 reading measured in SPEC.md §9.9.1 ("a hold
// seen in cycle C freezes C").  With RDY_MODE = 0 the RTL raises hold in the
// cycle *after* the operand fetch, which for a "NOP zp" escape ($04/$44/$64) is
// the dummy-read cycle -- so in this run the CPU never executes that read and
// the RTL is one cycle cheaper than work/zpalu_c.c, which lets the CPU finish
// its own cycles first.  Both are reported; nothing is "fixed" here.
//
// run (from the repo root, iverilog 12):
//   iverilog -g2012 -o /tmp/replay.vvp -s tb_zpalu_replay \
//            work/mac/tb_zpalu_replay.v work/mac/nl6502_zpalu.v
//   vvp /tmp/replay.vvp +log=work/out/zpalu_trans.txt \
//                       +image=work/out/zpalu_prog.bin
//
// PASS LINE: "ZPALU-REPLAY: PASS ..." (grep it; errors are counted, not hidden)
// ============================================================================
`timescale 1ns/1ps
module tb_zpalu_replay;

    // ------------------------------------------------------------------ clock
    reg clk = 1'b0;
    always #5 clk = ~clk;                       // one bus cycle per 10 ns

    // ------------------------------------------------------------------- DUT
    reg         rst  = 1'b1;
    reg  [15:0] ab   = 16'h0000;
    reg         we   = 1'b1;                    // 1 = CPU reads (R/W)
    reg         sync = 1'b0;
    wire [7:0]  din;
    wire        hold, bus_req, bus_we, busy;
    wire [15:0] bus_ab;
    wire [7:0]  bus_do, bus_di;

    nl6502_zpalu #(.RDY_MODE(0)) dut (
        .clk(clk), .rst(rst),
        .ab(ab), .din(din), .we(we), .sync(sync), .hold(hold),
        .bus_req(bus_req), .bus_ab(bus_ab), .bus_we(bus_we),
        .bus_do(bus_do), .bus_di(bus_di), .busy(busy)
    );

    // -------------------------------------------------------------- RAM model
    reg [7:0] ram [0:65535];
    reg [7:0] img [0:65535];                    // the image, never written

    wire [15:0] mem_ab = bus_req ? bus_ab : ab; // the SoC bus mux
    wire        mem_we = bus_req ? bus_we : we; // 1 = read
    wire [7:0]  mem_di = ram[mem_ab];

    assign din    = mem_di;
    assign bus_di = mem_di;

    always @(posedge clk) if (rst === 1'b0 && !mem_we) ram[mem_ab] <= bus_do;

    // ---------------------------------------------------------------- control
    integer errors = 0;
    integer checks = 0;
    integer fd, rc, n, i;
    reg [8*8-1:0] tag;                          // "I", "T", "Z"
    reg [15:0] f_pc, f_ab, f_addr;
    reg [7:0]  f_op, f_x, f_data;
    integer    f_rw;
    reg [8*256-1:0] logpath, imgpath;

    // transactions the DUT produced for the instruction under replay
    reg [15:0] got_ab [0:31];
    reg        got_we [0:31];
    reg  [7:0] got_do [0:31];
    integer    got_n;

    // addresses the coprocessor wrote during the whole replay, and their values
    reg        written [0:65535];
    reg  [7:0] writval [0:65535];
    integer    ninstr, ntxn, ncycles, tot_cpu, tot_stl;

    task chk(input c, input [8*72-1:0] msg);
        begin
            checks = checks + 1;
            if (c !== 1'b1) begin
                errors = errors + 1;
                if (errors <= 25) $display("  ERROR t=%0t: %0s", $time, msg);
            end
        end
    endtask

    // ------------------------------------------------------------- CPU driver
    task cpu_drive(input [15:0] a, input r, input s);
        begin ab = a; we = r; sync = s; #1; end
    endtask

    // fetch + operand, then as many frozen cycles as the DUT holds for.
    // Returns the number of stolen bus cycles in got_n and the number of CPU
    // cycles the instruction took (including the ones the DUT froze) in ncycles.
    task exec_escape;
        input [7:0] opc;
        input [7:0] oper;
        input [15:0] pc;
        integer done, k;
        begin
            got_n = 0;
            ncycles = 0;
            chk(busy === 1'b0 && hold === 1'b0, "DUT not idle at the instruction start");
            // ---- cycle 1: escape fetch
            cpu_drive(pc, 1'b1, 1'b1);
            chk(hold === 1'b0, "hold asserted during the escape fetch");
            chk(bus_req === 1'b0, "bus_req asserted during the escape fetch");
            chk(din === opc, "the log's opcode is not the byte the fetch reads");
            ncycles = ncycles + 1;
            @(posedge clk); @(negedge clk);
            // ---- cycle 2: operand byte
            cpu_drive(pc + 16'd1, 1'b1, 1'b0);
            chk(bus_req === 1'b0, "bus_req asserted during the operand cycle");
            chk(din === oper, "the log's operand is not the byte on the bus");
            ncycles = ncycles + 1;
            @(posedge clk); @(negedge clk);
            // ---- every cycle in which the DUT holds the CPU: it owns the bus
            done = 0;
            while (!done) begin
                if (!hold) done = 1;
                else begin
                    chk(bus_req === 1'b1, "hold without bus_req");
                    chk(dut.bus_ab[15:8] === 8'h00, "bus_ab outside the zero page");
                    chk(got_n < 32, "more stolen cycles than the log can hold");
                    if (bus_req && got_n < 32) begin
                        got_ab[got_n] = bus_ab;
                        got_we[got_n] = bus_we;
                        // for a read the data is what the memory puts on the bus
                        // (bus_do is the write-data mux and is meaningless then)
                        got_do[got_n] = bus_we ? mem_di : bus_do;
                        got_n = got_n + 1;
                    end
                    ncycles = ncycles + 1;
                    @(posedge clk); @(negedge clk);
                end
            end
            chk(bus_req === 1'b0, "bus_req still high after the last stolen cycle");
            // remember the writes for the final zero-page check
            for (k = 0; k < got_n; k = k + 1)
                if (got_we[k] === 1'b0) begin
                    written[got_ab[k]]  = 1'b1;
                    writval[got_ab[k]]  = got_do[k];
                end
        end
    endtask

    // -------------------------------------------------------------- log reader
    task next_tag;
        begin
            rc = $fscanf(fd, "%s", tag);
            if (rc != 1) tag = "EOF";
        end
    endtask

    integer a, mism, zseencpu, zwrong, nwritten;

    initial begin
        if (!$value$plusargs("log=%s", logpath)) begin
            $display("ZPALU-REPLAY: FAIL no +log=<path>"); $finish;
        end
        if (!$value$plusargs("image=%s", imgpath)) begin
            $display("ZPALU-REPLAY: FAIL no +image=<path>"); $finish;
        end
        for (i = 0; i < 65536; i = i + 1) begin
            ram[i] = 8'h00; img[i] = 8'h00; written[i] = 1'b0; writval[i] = 8'h00;
        end
        fd = $fopen(imgpath, "rb");
        if (fd == 0) begin $display("ZPALU-REPLAY: FAIL cannot open %0s", imgpath); $finish; end
        n = $fread(ram, fd);
        $fclose(fd);
        if (n != 65536) begin
            $display("ZPALU-REPLAY: FAIL image is %0d bytes, expected 65536", n);
            $finish;
        end
        for (i = 0; i < 65536; i = i + 1) img[i] = ram[i];

        fd = $fopen(logpath, "r");
        if (fd == 0) begin $display("ZPALU-REPLAY: FAIL cannot open %0s", logpath); $finish; end

        // ---- reset the DUT
        rst = 1'b1; ab = 16'h0000; we = 1'b1; sync = 1'b0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        chk(hold === 1'b0 && bus_req === 1'b0 && busy === 1'b0, "outputs not idle after reset");

        ninstr = 0; ntxn = 0; mism = 0; zseencpu = 0; zwrong = 0;
        tot_cpu = 0; tot_stl = 0;
        next_tag;
        while (tag == "I") begin
            rc = $fscanf(fd, "%h %h %h", f_pc, f_op, f_x);
            chk(rc == 3, "bad I line");
            exec_escape(f_op[7:0], f_x, f_pc);
            ninstr = ninstr + 1;
            tot_cpu = tot_cpu + ncycles;
            tot_stl = tot_stl + got_n;
            $display("  $%02X at %04X: %0d CPU cycles, %0d of them stolen",
                     f_op, f_pc, ncycles, got_n);
            // the log's T lines for this instruction
            next_tag;
            a = 0;
            while (tag == "T") begin
                rc = $fscanf(fd, "%h %d %h", f_addr, f_rw, f_data);
                chk(rc == 3, "bad T line");
                if (a >= got_n) begin
                    chk(1'b0, "the log has more transactions than the RTL produced");
                end else begin
                    if (got_ab[a] !== f_addr || got_we[a] !== f_rw[0] || got_do[a] !== f_data) begin
                        mism = mism + 1;
                        $display("  MISMATCH %04X $%02X #%0d: RTL %04X rw=%b data=%02X, log %04X rw=%0d data=%02X",
                                 f_pc, f_op, a, got_ab[a], got_we[a], got_do[a],
                                 f_addr, f_rw, f_data);
                    end
                end
                a = a + 1;
                ntxn = ntxn + 1;
                next_tag;
            end
            chk(a == got_n, "the log has fewer transactions than the RTL produced");
        end
        // ---- the Z lines
        while (tag == "Z") begin
            rc = $fscanf(fd, "%h %h", f_addr, f_data);
            chk(rc == 2, "bad Z line");
            if (written[f_addr] === 1'b1)
                chk(ram[f_addr] === f_data, "Z line value is not what the RTL wrote");
            else
                zseencpu = zseencpu + 1;             // written by the CPU, not by us
            next_tag;
        end
        chk(tag == "EOF", "trailing garbage in the log");

        // ---- zero page: everything the coprocessor did not write must be intact
        nwritten = 0;
        for (i = 0; i < 256; i = i + 1) if (written[i] === 1'b1) nwritten = nwritten + 1;
        for (i = 0; i < 256; i = i + 1) begin
            checks = checks + 1;
            if (written[i] === 1'b1) begin
                if (ram[i] !== writval[i]) begin
                    errors = errors + 1;
                    $display("  ERROR: ZP[$%02h] = %02h, last write said %02h", i, ram[i], writval[i]);
                end
            end else if (ram[i] !== img[i]) begin
                errors = errors + 1;
                zwrong = zwrong + 1;
                $display("  ERROR: ZP[$%02h] = %02h but nothing in the log wrote it (image %02h)",
                         i, ram[i], img[i]);
            end
        end

        $display("ZPALU-REPLAY: %0d instructions, %0d transactions (%0d mismatching), %0d checks, %0d errors",
                 ninstr, ntxn, mism, checks, errors);
        $display("  CPU-side cycles in this RTL with RDY_MODE=0: %0d total, %0d of them stolen",
                 tot_cpu, tot_stl);
        $display("  (the same program through work/zpalu_c.c costs 47 cycles = 94 half cycles:");
        $display("   +1 each for the three 'NOP zp' escapes, whose dummy read the CPU does");
        $display("   first there -- measured difference, not a fix; see the report)");
        $display("  Z lines for bytes the coprocessor did not write (the CPU's own stores): %0d", zseencpu);
        $display("  zero page: %0d bytes written by the coprocessor and verified, %0d bytes untouched and verified",
                 nwritten, 256 - nwritten);
        if (errors == 0 && mism == 0)
            $display("ZPALU-REPLAY: PASS");
        else
            $display("ZPALU-REPLAY: FAIL");
        $fclose(fd);
        $finish;
    end
endmodule
