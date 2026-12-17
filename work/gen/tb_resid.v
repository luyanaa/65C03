`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1, clk0 = 1;
  reg irq = 1, nmi = 1, rdy = 1, so = 0;
  reg [7:0] din;
  wire [7:0] dout, oe;
  wire [15:0] ab;
  wire we, sync;
  wire [409:0] q_dbg;
  reg [182:0] resid_in;
  reg [7:0] mem [0:65535];
  reg [7:0] bytes [0:215];
  reg [7:0] gold [0:215];
  reg [255*8:1] fname;
  integer fd, b, c, h, errors, badnode, done;
    integer nerr[0:1724];
    integer firsth[0:1724];
    integer eh, fnode, fhalf, fbits, fval, kx;
    integer nb, np, kk;
  wire [1724:0] nd_dbg;
  reg load = 0;
  reg [409:0] q_init;
  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),
                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),
                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));
  initial begin
    if (!$value$plusargs("dump=%s", fname)) fname = "out/m2.nodes";
    $readmemh("gen/cosim_mem.hex", mem);
    fd = $fopen(fname, "rb");
    for (b = 0; b < 216; b = b + 1) begin c = $fgetc(fd); gold[b] = c[7:0]; end
    errors = 0; badnode = -1; h = 0;
    for (kx = 0; kx < 1725; kx = kx + 1) begin nerr[kx] = 0; firsth[kx] = -1; end
    fnode = $fopen("out/resid_node.csv", "w");
    fhalf = $fopen("out/resid_half.csv", "w");
    fbits = $fopen("out/resid_bits.csv", "w");
    fval = $fopen("out/resid_val.csv", "w");
    q_init = {gold[215][3], gold[213][2], gold[212][3], gold[211][5], gold[211][4], gold[210][3], gold[210][0], gold[209][7], gold[209][2], gold[209][1], gold[208][6], gold[208][3], gold[207][3], gold[206][4], gold[206][3], gold[205][4], gold[204][7], gold[204][4], gold[204][1], gold[203][6], gold[203][1], gold[203][0], gold[202][0], gold[201][7], gold[201][3], gold[201][0], gold[200][6], gold[200][2], gold[199][6], gold[198][6], gold[198][0], gold[197][5], gold[197][3], gold[197][1], gold[196][6], gold[196][2], gold[196][0], gold[195][5], gold[195][3], gold[194][7], gold[194][3], gold[194][1], gold[193][7], gold[193][1], gold[192][3], gold[192][2], gold[191][5], gold[191][4], gold[191][2], gold[191][1], gold[191][0], gold[190][2], gold[189][2], gold[189][1], gold[188][6], gold[188][4], gold[188][1], gold[187][7], gold[187][5], gold[186][5], gold[185][3], gold[185][0], gold[184][5], gold[184][1], gold[184][0], gold[183][6], gold[183][3], gold[182][0], gold[181][4], gold[181][3], gold[181][2], gold[180][7], gold[180][5], gold[179][6], gold[179][5], gold[179][4], gold[179][3], gold[178][7], gold[178][2], gold[177][2], gold[177][1], gold[176][1], gold[175][6], gold[175][5], gold[175][4], gold[174][3], gold[172][2], gold[171][5], gold[170][5], gold[170][2], gold[170][0], gold[169][7], gold[169][1], gold[167][5], gold[167][2], gold[167][0], gold[165][5], gold[163][3], gold[162][6], gold[162][3], gold[162][2], gold[162][0], gold[161][3], gold[161][0], gold[160][7], gold[160][4], gold[160][3], gold[160][2], gold[159][7], gold[159][6], gold[159][4], gold[159][2], gold[159][0], gold[158][5], gold[158][2], gold[158][0], gold[156][6], gold[156][4], gold[156][1], gold[156][0], gold[155][7], gold[155][2], gold[154][5], gold[154][3], gold[151][4], gold[149][6], gold[148][7], gold[148][5], gold[148][4], gold[147][7], gold[147][1], gold[145][1], gold[145][0], gold[143][7], gold[143][6], gold[143][5], gold[142][3], gold[141][4], gold[141][3], gold[141][0], gold[140][6], gold[140][4], gold[140][1], gold[139][6], gold[139][1], gold[138][4], gold[138][1], gold[138][0], gold[137][7], gold[137][4], gold[137][2], gold[136][4], gold[135][0], gold[134][4], gold[133][7], gold[132][6], gold[132][3], gold[131][1], gold[130][1], gold[129][4], gold[129][0], gold[128][6], gold[127][6], gold[126][0], gold[125][1], gold[124][7], gold[124][2], gold[123][7], gold[122][6], gold[121][7], gold[121][6], gold[121][4], gold[121][0], gold[120][3], gold[120][0], gold[119][5], gold[118][5], gold[118][4], gold[117][4], gold[115][2], gold[114][2], gold[114][0], gold[113][7], gold[113][3], gold[112][7], gold[112][6], gold[112][4], gold[112][3], gold[111][6], gold[111][4], gold[111][3], gold[110][7], gold[110][6], gold[110][1], gold[109][6], gold[109][1], gold[108][5], gold[108][1], gold[108][0], gold[107][7], gold[107][0], gold[106][7], gold[106][6], gold[106][0], gold[104][4], gold[104][3], gold[104][1], gold[103][2], gold[103][1], gold[102][7], gold[102][0], gold[100][7], gold[100][5], gold[99][7], gold[99][6], gold[99][4], gold[99][1], gold[99][0], gold[98][1], gold[97][4], gold[96][0], gold[95][6], gold[95][0], gold[94][7], gold[94][6], gold[94][4], gold[92][6], gold[92][4], gold[92][2], gold[91][1], gold[90][4], gold[90][2], gold[89][4], gold[88][7], gold[88][3], gold[88][2], gold[88][1], gold[87][7], gold[87][2], gold[86][0], gold[85][4], gold[85][3], gold[85][0], gold[84][3], gold[84][0], gold[83][7], gold[83][4], gold[83][2], gold[82][5], gold[82][3], gold[82][0], gold[81][7], gold[81][5], gold[80][4], gold[80][3], gold[80][2], gold[79][3], gold[79][2], gold[79][1], gold[78][3], gold[77][6], gold[77][5], gold[77][3], gold[76][6], gold[76][4], gold[74][7], gold[74][5], gold[73][6], gold[73][1], gold[73][0], gold[72][5], gold[72][4], gold[72][1], gold[71][1], gold[70][2], gold[70][1], gold[69][7], gold[69][5], gold[68][1], gold[67][3], gold[66][2], gold[65][7], gold[65][4], gold[65][1], gold[65][0], gold[64][2], gold[63][7], gold[62][6], gold[61][5], gold[60][3], gold[59][3], gold[57][7], gold[57][4], gold[57][3], gold[57][0], gold[56][7], gold[56][6], gold[56][4], gold[56][1], gold[55][3], gold[53][7], gold[53][6], gold[53][5], gold[53][2], gold[52][0], gold[51][7], gold[51][5], gold[51][0], gold[50][7], gold[50][2], gold[49][7], gold[49][6], gold[49][3], gold[49][2], gold[49][1], gold[48][3], gold[47][5], gold[47][4], gold[47][1], gold[46][5], gold[45][7], gold[45][4], gold[45][2], gold[44][7], gold[44][5], gold[44][4], gold[44][1], gold[43][5], gold[43][4], gold[43][2], gold[42][7], gold[42][3], gold[42][2], gold[41][2], gold[40][3], gold[40][2], gold[39][4], gold[39][3], gold[38][6], gold[38][0], gold[37][2], gold[37][1], gold[36][6], gold[36][4], gold[36][1], gold[33][2], gold[31][2], gold[30][6], gold[29][5], gold[28][6], gold[28][2], gold[27][7], gold[27][6], gold[26][7], gold[26][6], gold[26][2], gold[25][5], gold[25][3], gold[25][2], gold[24][7], gold[24][5], gold[23][6], gold[22][7], gold[21][3], gold[21][2], gold[20][6], gold[20][4], gold[19][6], gold[19][1], gold[18][7], gold[18][6], gold[18][3], gold[17][4], gold[17][2], gold[17][1], gold[16][7], gold[15][1], gold[14][4], gold[13][3], gold[13][2], gold[12][5], gold[12][4], gold[11][7], gold[11][6], gold[11][4], gold[11][0], gold[10][6], gold[9][2], gold[9][1], gold[8][5], gold[8][2], gold[7][0], gold[6][7], gold[6][4], gold[6][2], gold[6][1], gold[5][7], gold[5][5], gold[5][3], gold[5][2], gold[4][5], gold[4][0], gold[3][4], gold[3][0], gold[2][2], gold[1][5], gold[1][4], gold[1][1], gold[0][7], gold[0][2]};
    load = 1; clk = 1; #1 clk = 0; #1; load = 0;
    rst = 0; din = 8'h00;
    done = 0;
    while (!done) begin
      for (b = 0; b < 216; b = b + 1)
        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end
      if (!done) begin
        h = h + 1;
        if (we) din = mem[ab]; else mem[ab] = dout;
        resid_in = {bytes[214][1], bytes[213][3], bytes[212][6], bytes[211][7], bytes[211][2], bytes[210][5], bytes[210][1], bytes[209][6], bytes[209][3], bytes[208][5], bytes[207][5], bytes[206][5], bytes[206][0], bytes[205][5], bytes[203][3], bytes[202][4], bytes[202][1], bytes[201][1], bytes[200][7], bytes[200][4], bytes[200][3], bytes[196][4], bytes[194][4], bytes[193][6], bytes[193][2], bytes[192][1], bytes[191][7], bytes[190][7], bytes[189][4], bytes[189][3], bytes[188][5], bytes[187][2], bytes[186][2], bytes[186][1], bytes[185][5], bytes[180][2], bytes[179][0], bytes[178][0], bytes[176][3], bytes[175][3], bytes[174][5], bytes[173][6], bytes[173][4], bytes[173][3], bytes[169][2], bytes[168][7], bytes[166][5], bytes[166][4], bytes[166][2], bytes[165][6], bytes[165][1], bytes[163][6], bytes[162][4], bytes[160][0], bytes[154][2], bytes[152][5], bytes[152][0], bytes[147][0], bytes[145][7], bytes[145][2], bytes[144][6], bytes[143][4], bytes[143][3], bytes[142][6], bytes[142][0], bytes[140][3], bytes[137][6], bytes[136][7], bytes[134][6], bytes[133][0], bytes[132][5], bytes[131][5], bytes[131][3], bytes[128][5], bytes[128][3], bytes[127][4], bytes[126][6], bytes[126][5], bytes[126][4], bytes[126][3], bytes[125][0], bytes[124][1], bytes[123][5], bytes[122][2], bytes[122][1], bytes[121][2], bytes[119][3], bytes[117][6], bytes[117][3], bytes[115][7], bytes[115][4], bytes[112][1], bytes[111][5], bytes[108][4], bytes[108][2], bytes[107][2], bytes[105][3], bytes[104][0], bytes[103][5], bytes[103][4], bytes[102][4], bytes[101][6], bytes[100][6], bytes[100][2], bytes[97][1], bytes[94][0], bytes[93][7], bytes[93][1], bytes[92][1], bytes[91][6], bytes[90][7], bytes[89][7], bytes[88][0], bytes[87][1], bytes[85][5], bytes[82][7], bytes[81][0], bytes[76][7], bytes[76][2], bytes[75][1], bytes[74][6], bytes[74][4], bytes[73][7], bytes[73][5], bytes[72][0], bytes[71][5], bytes[70][0], bytes[69][2], bytes[68][3], bytes[67][5], bytes[67][1], bytes[67][0], bytes[66][1], bytes[65][6], bytes[64][0], bytes[63][5], bytes[63][4], bytes[62][2], bytes[61][7], bytes[59][5], bytes[58][5], bytes[56][0], bytes[54][1], bytes[52][2], bytes[50][6], bytes[50][5], bytes[46][7], bytes[46][1], bytes[45][1], bytes[45][0], bytes[39][1], bytes[38][1], bytes[37][0], bytes[34][5], bytes[34][4], bytes[33][1], bytes[29][3], bytes[23][5], bytes[23][2], bytes[23][1], bytes[22][5], bytes[20][5], bytes[20][2], bytes[17][0], bytes[15][6], bytes[14][7], bytes[14][3], bytes[14][2], bytes[14][0], bytes[12][3], bytes[12][2], bytes[12][0], bytes[10][7], bytes[10][5], bytes[10][1], bytes[8][4], bytes[8][0], bytes[6][6], bytes[6][3], bytes[5][4], bytes[5][0], bytes[1][7], bytes[0][1]};
        clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;
        for (b = 0; b < 216; b = b + 1) gold[b] = bytes[b];
        eh = 0;
        if (nd_dbg[0] !== gold[0][0]) begin
          nerr[0] = nerr[0] + 1; eh = eh + 1; if (firsth[0] < 0) begin firsth[0] = h; $fwrite(fbits, "%0d,%0d\n", h, 0); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 0; $display("  first mismatch node op-T5-rts (0) at half cycle %0d", h); end
        end
        if (nd_dbg[2] !== gold[0][2]) begin
          nerr[2] = nerr[2] + 1; eh = eh + 1; if (firsth[2] < 0) begin firsth[2] = h; $fwrite(fbits, "%0d,%0d\n", h, 2); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 2; $display("  first mismatch node n_2 (2) at half cycle %0d", h); end
        end
        if (nd_dbg[3] !== gold[0][3]) begin
          nerr[3] = nerr[3] + 1; eh = eh + 1; if (firsth[3] < 0) begin firsth[3] = h; $fwrite(fbits, "%0d,%0d\n", h, 3); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 3; $display("  first mismatch node n_3 (3) at half cycle %0d", h); end
        end
        if (nd_dbg[4] !== gold[0][4]) begin
          nerr[4] = nerr[4] + 1; eh = eh + 1; if (firsth[4] < 0) begin firsth[4] = h; $fwrite(fbits, "%0d,%0d\n", h, 4); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 4; $display("  first mismatch node op-T0-tay (4) at half cycle %0d", h); end
        end
        if (nd_dbg[5] !== gold[0][5]) begin
          nerr[5] = nerr[5] + 1; eh = eh + 1; if (firsth[5] < 0) begin firsth[5] = h; $fwrite(fbits, "%0d,%0d\n", h, 5); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 5; $display("  first mismatch node  (5) at half cycle %0d", h); end
        end
        if (nd_dbg[6] !== gold[0][6]) begin
          nerr[6] = nerr[6] + 1; eh = eh + 1; if (firsth[6] < 0) begin firsth[6] = h; $fwrite(fbits, "%0d,%0d\n", h, 6); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 6; $display("  first mismatch node n_6 (6) at half cycle %0d", h); end
        end
        if (nd_dbg[7] !== gold[0][7]) begin
          nerr[7] = nerr[7] + 1; eh = eh + 1; if (firsth[7] < 0) begin firsth[7] = h; $fwrite(fbits, "%0d,%0d\n", h, 7); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 7; $display("  first mismatch node n_7 (7) at half cycle %0d", h); end
        end
        if (nd_dbg[8] !== gold[1][0]) begin
          nerr[8] = nerr[8] + 1; eh = eh + 1; if (firsth[8] < 0) begin firsth[8] = h; $fwrite(fbits, "%0d,%0d\n", h, 8); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 8; $display("  first mismatch node n_8 (8) at half cycle %0d", h); end
        end
        if (nd_dbg[9] !== gold[1][1]) begin
          nerr[9] = nerr[9] + 1; eh = eh + 1; if (firsth[9] < 0) begin firsth[9] = h; $fwrite(fbits, "%0d,%0d\n", h, 9); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 9; $display("  first mismatch node n_9 (9) at half cycle %0d", h); end
        end
        if (nd_dbg[10] !== gold[1][2]) begin
          nerr[10] = nerr[10] + 1; eh = eh + 1; if (firsth[10] < 0) begin firsth[10] = h; $fwrite(fbits, "%0d,%0d\n", h, 10); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 10; $display("  first mismatch node  (10) at half cycle %0d", h); end
        end
        if (nd_dbg[11] !== gold[1][3]) begin
          nerr[11] = nerr[11] + 1; eh = eh + 1; if (firsth[11] < 0) begin firsth[11] = h; $fwrite(fbits, "%0d,%0d\n", h, 11); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 11; $display("  first mismatch node n_11 (11) at half cycle %0d", h); end
        end
        if (nd_dbg[12] !== gold[1][4]) begin
          nerr[12] = nerr[12] + 1; eh = eh + 1; if (firsth[12] < 0) begin firsth[12] = h; $fwrite(fbits, "%0d,%0d\n", h, 12); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 12; $display("  first mismatch node n_12 (12) at half cycle %0d", h); end
        end
        if (nd_dbg[13] !== gold[1][5]) begin
          nerr[13] = nerr[13] + 1; eh = eh + 1; if (firsth[13] < 0) begin firsth[13] = h; $fwrite(fbits, "%0d,%0d\n", h, 13); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 13; $display("  first mismatch node adh6 (13) at half cycle %0d", h); end
        end
        if (nd_dbg[14] !== gold[1][6]) begin
          nerr[14] = nerr[14] + 1; eh = eh + 1; if (firsth[14] < 0) begin firsth[14] = h; $fwrite(fbits, "%0d,%0d\n", h, 14); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 14; $display("  first mismatch node n_14 (14) at half cycle %0d", h); end
        end
        if (nd_dbg[16] !== gold[2][0]) begin
          nerr[16] = nerr[16] + 1; eh = eh + 1; if (firsth[16] < 0) begin firsth[16] = h; $fwrite(fbits, "%0d,%0d\n", h, 16); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 16; $display("  first mismatch node  (16) at half cycle %0d", h); end
        end
        if (nd_dbg[17] !== gold[2][1]) begin
          nerr[17] = nerr[17] + 1; eh = eh + 1; if (firsth[17] < 0) begin firsth[17] = h; $fwrite(fbits, "%0d,%0d\n", h, 17); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 17; $display("  first mismatch node n_17 (17) at half cycle %0d", h); end
        end
        if (nd_dbg[18] !== gold[2][2]) begin
          nerr[18] = nerr[18] + 1; eh = eh + 1; if (firsth[18] < 0) begin firsth[18] = h; $fwrite(fbits, "%0d,%0d\n", h, 18); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 18; $display("  first mismatch node n_18 (18) at half cycle %0d", h); end
        end
        if (nd_dbg[19] !== gold[2][3]) begin
          nerr[19] = nerr[19] + 1; eh = eh + 1; if (firsth[19] < 0) begin firsth[19] = h; $fwrite(fbits, "%0d,%0d\n", h, 19); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 19; $display("  first mismatch node n_19 (19) at half cycle %0d", h); end
        end
        if (nd_dbg[20] !== gold[2][4]) begin
          nerr[20] = nerr[20] + 1; eh = eh + 1; if (firsth[20] < 0) begin firsth[20] = h; $fwrite(fbits, "%0d,%0d\n", h, 20); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 20; $display("  first mismatch node n_20 (20) at half cycle %0d", h); end
        end
        if (nd_dbg[21] !== gold[2][5]) begin
          nerr[21] = nerr[21] + 1; eh = eh + 1; if (firsth[21] < 0) begin firsth[21] = h; $fwrite(fbits, "%0d,%0d\n", h, 21); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 21; $display("  first mismatch node n_21 (21) at half cycle %0d", h); end
        end
        if (nd_dbg[22] !== gold[2][6]) begin
          nerr[22] = nerr[22] + 1; eh = eh + 1; if (firsth[22] < 0) begin firsth[22] = h; $fwrite(fbits, "%0d,%0d\n", h, 22); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 22; $display("  first mismatch node #(AxBxC)2 (22) at half cycle %0d", h); end
        end
        if (nd_dbg[23] !== gold[2][7]) begin
          nerr[23] = nerr[23] + 1; eh = eh + 1; if (firsth[23] < 0) begin firsth[23] = h; $fwrite(fbits, "%0d,%0d\n", h, 23); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 23; $display("  first mismatch node n_23 (23) at half cycle %0d", h); end
        end
        if (nd_dbg[24] !== gold[3][0]) begin
          nerr[24] = nerr[24] + 1; eh = eh + 1; if (firsth[24] < 0) begin firsth[24] = h; $fwrite(fbits, "%0d,%0d\n", h, 24); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 24; $display("  first mismatch node n_24 (24) at half cycle %0d", h); end
        end
        if (nd_dbg[25] !== gold[3][1]) begin
          nerr[25] = nerr[25] + 1; eh = eh + 1; if (firsth[25] < 0) begin firsth[25] = h; $fwrite(fbits, "%0d,%0d\n", h, 25); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 25; $display("  first mismatch node  (25) at half cycle %0d", h); end
        end
        if (nd_dbg[26] !== gold[3][2]) begin
          nerr[26] = nerr[26] + 1; eh = eh + 1; if (firsth[26] < 0) begin firsth[26] = h; $fwrite(fbits, "%0d,%0d\n", h, 26); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 26; $display("  first mismatch node notir4 (26) at half cycle %0d", h); end
        end
        if (nd_dbg[27] !== gold[3][3]) begin
          nerr[27] = nerr[27] + 1; eh = eh + 1; if (firsth[27] < 0) begin firsth[27] = h; $fwrite(fbits, "%0d,%0d\n", h, 27); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 27; $display("  first mismatch node pchp4 (27) at half cycle %0d", h); end
        end
        if (nd_dbg[28] !== gold[3][4]) begin
          nerr[28] = nerr[28] + 1; eh = eh + 1; if (firsth[28] < 0) begin firsth[28] = h; $fwrite(fbits, "%0d,%0d\n", h, 28); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 28; $display("  first mismatch node #ABL7 (28) at half cycle %0d", h); end
        end
        if (nd_dbg[29] !== gold[3][5]) begin
          nerr[29] = nerr[29] + 1; eh = eh + 1; if (firsth[29] < 0) begin firsth[29] = h; $fwrite(fbits, "%0d,%0d\n", h, 29); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 29; $display("  first mismatch node n_29 (29) at half cycle %0d", h); end
        end
        if (nd_dbg[30] !== gold[3][6]) begin
          nerr[30] = nerr[30] + 1; eh = eh + 1; if (firsth[30] < 0) begin firsth[30] = h; $fwrite(fbits, "%0d,%0d\n", h, 30); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 30; $display("  first mismatch node  (30) at half cycle %0d", h); end
        end
        if (nd_dbg[31] !== gold[3][7]) begin
          nerr[31] = nerr[31] + 1; eh = eh + 1; if (firsth[31] < 0) begin firsth[31] = h; $fwrite(fbits, "%0d,%0d\n", h, 31); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 31; $display("  first mismatch node  (31) at half cycle %0d", h); end
        end
        if (nd_dbg[32] !== gold[4][0]) begin
          nerr[32] = nerr[32] + 1; eh = eh + 1; if (firsth[32] < 0) begin firsth[32] = h; $fwrite(fbits, "%0d,%0d\n", h, 32); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 32; $display("  first mismatch node p0 (32) at half cycle %0d", h); end
        end
        if (nd_dbg[33] !== gold[4][1]) begin
          nerr[33] = nerr[33] + 1; eh = eh + 1; if (firsth[33] < 0) begin firsth[33] = h; $fwrite(fbits, "%0d,%0d\n", h, 33); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 33; $display("  first mismatch node #pchp5 (33) at half cycle %0d", h); end
        end
        if (nd_dbg[34] !== gold[4][2]) begin
          nerr[34] = nerr[34] + 1; eh = eh + 1; if (firsth[34] < 0) begin firsth[34] = h; $fwrite(fbits, "%0d,%0d\n", h, 34); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 34; $display("  first mismatch node  (34) at half cycle %0d", h); end
        end
        if (nd_dbg[35] !== gold[4][3]) begin
          nerr[35] = nerr[35] + 1; eh = eh + 1; if (firsth[35] < 0) begin firsth[35] = h; $fwrite(fbits, "%0d,%0d\n", h, 35); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 35; $display("  first mismatch node n_35 (35) at half cycle %0d", h); end
        end
        if (nd_dbg[36] !== gold[4][4]) begin
          nerr[36] = nerr[36] + 1; eh = eh + 1; if (firsth[36] < 0) begin firsth[36] = h; $fwrite(fbits, "%0d,%0d\n", h, 36); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 36; $display("  first mismatch node  (36) at half cycle %0d", h); end
        end
        if (nd_dbg[37] !== gold[4][5]) begin
          nerr[37] = nerr[37] + 1; eh = eh + 1; if (firsth[37] < 0) begin firsth[37] = h; $fwrite(fbits, "%0d,%0d\n", h, 37); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 37; $display("  first mismatch node n_37 (37) at half cycle %0d", h); end
        end
        if (nd_dbg[38] !== gold[4][6]) begin
          nerr[38] = nerr[38] + 1; eh = eh + 1; if (firsth[38] < 0) begin firsth[38] = h; $fwrite(fbits, "%0d,%0d\n", h, 38); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 38; $display("  first mismatch node n_38 (38) at half cycle %0d", h); end
        end
        if (nd_dbg[39] !== gold[4][7]) begin
          nerr[39] = nerr[39] + 1; eh = eh + 1; if (firsth[39] < 0) begin firsth[39] = h; $fwrite(fbits, "%0d,%0d\n", h, 39); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 39; $display("  first mismatch node #pclp4 (39) at half cycle %0d", h); end
        end
        if (nd_dbg[41] !== gold[5][1]) begin
          nerr[41] = nerr[41] + 1; eh = eh + 1; if (firsth[41] < 0) begin firsth[41] = h; $fwrite(fbits, "%0d,%0d\n", h, 41); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 41; $display("  first mismatch node dpc42_DL/ADH (41) at half cycle %0d", h); end
        end
        if (nd_dbg[42] !== gold[5][2]) begin
          nerr[42] = nerr[42] + 1; eh = eh + 1; if (firsth[42] < 0) begin firsth[42] = h; $fwrite(fbits, "%0d,%0d\n", h, 42); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 42; $display("  first mismatch node n_42 (42) at half cycle %0d", h); end
        end
        if (nd_dbg[43] !== gold[5][3]) begin
          nerr[43] = nerr[43] + 1; eh = eh + 1; if (firsth[43] < 0) begin firsth[43] = h; $fwrite(fbits, "%0d,%0d\n", h, 43); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 43; $display("  first mismatch node n_43 (43) at half cycle %0d", h); end
        end
        if (nd_dbg[45] !== gold[5][5]) begin
          nerr[45] = nerr[45] + 1; eh = eh + 1; if (firsth[45] < 0) begin firsth[45] = h; $fwrite(fbits, "%0d,%0d\n", h, 45); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 45; $display("  first mismatch node pipeVectorA2 (45) at half cycle %0d", h); end
        end
        if (nd_dbg[46] !== gold[5][6]) begin
          nerr[46] = nerr[46] + 1; eh = eh + 1; if (firsth[46] < 0) begin firsth[46] = h; $fwrite(fbits, "%0d,%0d\n", h, 46); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 46; $display("  first mismatch node n_46 (46) at half cycle %0d", h); end
        end
        if (nd_dbg[47] !== gold[5][7]) begin
          nerr[47] = nerr[47] + 1; eh = eh + 1; if (firsth[47] < 0) begin firsth[47] = h; $fwrite(fbits, "%0d,%0d\n", h, 47); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 47; $display("  first mismatch node n_47 (47) at half cycle %0d", h); end
        end
        if (nd_dbg[48] !== gold[6][0]) begin
          nerr[48] = nerr[48] + 1; eh = eh + 1; if (firsth[48] < 0) begin firsth[48] = h; $fwrite(fbits, "%0d,%0d\n", h, 48); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 48; $display("  first mismatch node dpc30_ADHPCH (48) at half cycle %0d", h); end
        end
        if (nd_dbg[49] !== gold[6][1]) begin
          nerr[49] = nerr[49] + 1; eh = eh + 1; if (firsth[49] < 0) begin firsth[49] = h; $fwrite(fbits, "%0d,%0d\n", h, 49); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 49; $display("  first mismatch node pch5 (49) at half cycle %0d", h); end
        end
        if (nd_dbg[50] !== gold[6][2]) begin
          nerr[50] = nerr[50] + 1; eh = eh + 1; if (firsth[50] < 0) begin firsth[50] = h; $fwrite(fbits, "%0d,%0d\n", h, 50); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 50; $display("  first mismatch node n_50 (50) at half cycle %0d", h); end
        end
        if (nd_dbg[52] !== gold[6][4]) begin
          nerr[52] = nerr[52] + 1; eh = eh + 1; if (firsth[52] < 0) begin firsth[52] = h; $fwrite(fbits, "%0d,%0d\n", h, 52); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 52; $display("  first mismatch node adh1 (52) at half cycle %0d", h); end
        end
        if (nd_dbg[53] !== gold[6][5]) begin
          nerr[53] = nerr[53] + 1; eh = eh + 1; if (firsth[53] < 0) begin firsth[53] = h; $fwrite(fbits, "%0d,%0d\n", h, 53); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 53; $display("  first mismatch node op-lsr/ror/dec/inc (53) at half cycle %0d", h); end
        end
        if (nd_dbg[55] !== gold[6][7]) begin
          nerr[55] = nerr[55] + 1; eh = eh + 1; if (firsth[55] < 0) begin firsth[55] = h; $fwrite(fbits, "%0d,%0d\n", h, 55); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 55; $display("  first mismatch node n_55 (55) at half cycle %0d", h); end
        end
        if (nd_dbg[56] !== gold[7][0]) begin
          nerr[56] = nerr[56] + 1; eh = eh + 1; if (firsth[56] < 0) begin firsth[56] = h; $fwrite(fbits, "%0d,%0d\n", h, 56); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 56; $display("  first mismatch node pipeUNK34 (56) at half cycle %0d", h); end
        end
        if (nd_dbg[57] !== gold[7][1]) begin
          nerr[57] = nerr[57] + 1; eh = eh + 1; if (firsth[57] < 0) begin firsth[57] = h; $fwrite(fbits, "%0d,%0d\n", h, 57); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 57; $display("  first mismatch node  (57) at half cycle %0d", h); end
        end
        if (nd_dbg[58] !== gold[7][2]) begin
          nerr[58] = nerr[58] + 1; eh = eh + 1; if (firsth[58] < 0) begin firsth[58] = h; $fwrite(fbits, "%0d,%0d\n", h, 58); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 58; $display("  first mismatch node op-T3-abs-idx (58) at half cycle %0d", h); end
        end
        if (nd_dbg[59] !== gold[7][3]) begin
          nerr[59] = nerr[59] + 1; eh = eh + 1; if (firsth[59] < 0) begin firsth[59] = h; $fwrite(fbits, "%0d,%0d\n", h, 59); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 59; $display("  first mismatch node dpc13_ORS (59) at half cycle %0d", h); end
        end
        if (nd_dbg[60] !== gold[7][4]) begin
          nerr[60] = nerr[60] + 1; eh = eh + 1; if (firsth[60] < 0) begin firsth[60] = h; $fwrite(fbits, "%0d,%0d\n", h, 60); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 60; $display("  first mismatch node op-T3-ind-y (60) at half cycle %0d", h); end
        end
        if (nd_dbg[61] !== gold[7][5]) begin
          nerr[61] = nerr[61] + 1; eh = eh + 1; if (firsth[61] < 0) begin firsth[61] = h; $fwrite(fbits, "%0d,%0d\n", h, 61); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 61; $display("  first mismatch node  (61) at half cycle %0d", h); end
        end
        if (nd_dbg[62] !== gold[7][6]) begin
          nerr[62] = nerr[62] + 1; eh = eh + 1; if (firsth[62] < 0) begin firsth[62] = h; $fwrite(fbits, "%0d,%0d\n", h, 62); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 62; $display("  first mismatch node  (62) at half cycle %0d", h); end
        end
        if (nd_dbg[63] !== gold[7][7]) begin
          nerr[63] = nerr[63] + 1; eh = eh + 1; if (firsth[63] < 0) begin firsth[63] = h; $fwrite(fbits, "%0d,%0d\n", h, 63); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 63; $display("  first mismatch node dor7 (63) at half cycle %0d", h); end
        end
        if (nd_dbg[65] !== gold[8][1]) begin
          nerr[65] = nerr[65] + 1; eh = eh + 1; if (firsth[65] < 0) begin firsth[65] = h; $fwrite(fbits, "%0d,%0d\n", h, 65); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 65; $display("  first mismatch node (AxB)4.#C34 (65) at half cycle %0d", h); end
        end
        if (nd_dbg[66] !== gold[8][2]) begin
          nerr[66] = nerr[66] + 1; eh = eh + 1; if (firsth[66] < 0) begin firsth[66] = h; $fwrite(fbits, "%0d,%0d\n", h, 66); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 66; $display("  first mismatch node n_66 (66) at half cycle %0d", h); end
        end
        if (nd_dbg[67] !== gold[8][3]) begin
          nerr[67] = nerr[67] + 1; eh = eh + 1; if (firsth[67] < 0) begin firsth[67] = h; $fwrite(fbits, "%0d,%0d\n", h, 67); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 67; $display("  first mismatch node Reset0 (67) at half cycle %0d", h); end
        end
        if (nd_dbg[69] !== gold[8][5]) begin
          nerr[69] = nerr[69] + 1; eh = eh + 1; if (firsth[69] < 0) begin firsth[69] = h; $fwrite(fbits, "%0d,%0d\n", h, 69); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 69; $display("  first mismatch node p7 (69) at half cycle %0d", h); end
        end
        if (nd_dbg[70] !== gold[8][6]) begin
          nerr[70] = nerr[70] + 1; eh = eh + 1; if (firsth[70] < 0) begin firsth[70] = h; $fwrite(fbits, "%0d,%0d\n", h, 70); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 70; $display("  first mismatch node  (70) at half cycle %0d", h); end
        end
        if (nd_dbg[71] !== gold[8][7]) begin
          nerr[71] = nerr[71] + 1; eh = eh + 1; if (firsth[71] < 0) begin firsth[71] = h; $fwrite(fbits, "%0d,%0d\n", h, 71); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 71; $display("  first mismatch node  (71) at half cycle %0d", h); end
        end
        if (nd_dbg[72] !== gold[9][0]) begin
          nerr[72] = nerr[72] + 1; eh = eh + 1; if (firsth[72] < 0) begin firsth[72] = h; $fwrite(fbits, "%0d,%0d\n", h, 72); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 72; $display("  first mismatch node pclp5 (72) at half cycle %0d", h); end
        end
        if (nd_dbg[73] !== gold[9][1]) begin
          nerr[73] = nerr[73] + 1; eh = eh + 1; if (firsth[73] < 0) begin firsth[73] = h; $fwrite(fbits, "%0d,%0d\n", h, 73); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 73; $display("  first mismatch node pipeUNK27 (73) at half cycle %0d", h); end
        end
        if (nd_dbg[74] !== gold[9][2]) begin
          nerr[74] = nerr[74] + 1; eh = eh + 1; if (firsth[74] < 0) begin firsth[74] = h; $fwrite(fbits, "%0d,%0d\n", h, 74); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 74; $display("  first mismatch node n_74 (74) at half cycle %0d", h); end
        end
        if (nd_dbg[75] !== gold[9][3]) begin
          nerr[75] = nerr[75] + 1; eh = eh + 1; if (firsth[75] < 0) begin firsth[75] = h; $fwrite(fbits, "%0d,%0d\n", h, 75); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 75; $display("  first mismatch node n_75 (75) at half cycle %0d", h); end
        end
        if (nd_dbg[76] !== gold[9][4]) begin
          nerr[76] = nerr[76] + 1; eh = eh + 1; if (firsth[76] < 0) begin firsth[76] = h; $fwrite(fbits, "%0d,%0d\n", h, 76); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 76; $display("  first mismatch node op-T0-dex (76) at half cycle %0d", h); end
        end
        if (nd_dbg[77] !== gold[9][5]) begin
          nerr[77] = nerr[77] + 1; eh = eh + 1; if (firsth[77] < 0) begin firsth[77] = h; $fwrite(fbits, "%0d,%0d\n", h, 77); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 77; $display("  first mismatch node Pout6 (77) at half cycle %0d", h); end
        end
        if (nd_dbg[78] !== gold[9][6]) begin
          nerr[78] = nerr[78] + 1; eh = eh + 1; if (firsth[78] < 0) begin firsth[78] = h; $fwrite(fbits, "%0d,%0d\n", h, 78); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 78; $display("  first mismatch node C34 (78) at half cycle %0d", h); end
        end
        if (nd_dbg[79] !== gold[9][7]) begin
          nerr[79] = nerr[79] + 1; eh = eh + 1; if (firsth[79] < 0) begin firsth[79] = h; $fwrite(fbits, "%0d,%0d\n", h, 79); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 79; $display("  first mismatch node n_79 (79) at half cycle %0d", h); end
        end
        if (nd_dbg[80] !== gold[10][0]) begin
          nerr[80] = nerr[80] + 1; eh = eh + 1; if (firsth[80] < 0) begin firsth[80] = h; $fwrite(fbits, "%0d,%0d\n", h, 80); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 80; $display("  first mismatch node  (80) at half cycle %0d", h); end
        end
        if (nd_dbg[83] !== gold[10][3]) begin
          nerr[83] = nerr[83] + 1; eh = eh + 1; if (firsth[83] < 0) begin firsth[83] = h; $fwrite(fbits, "%0d,%0d\n", h, 83); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 83; $display("  first mismatch node n_83 (83) at half cycle %0d", h); end
        end
        if (nd_dbg[84] !== gold[10][4]) begin
          nerr[84] = nerr[84] + 1; eh = eh + 1; if (firsth[84] < 0) begin firsth[84] = h; $fwrite(fbits, "%0d,%0d\n", h, 84); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 84; $display("  first mismatch node op-T2-ind-x (84) at half cycle %0d", h); end
        end
        if (nd_dbg[86] !== gold[10][6]) begin
          nerr[86] = nerr[86] + 1; eh = eh + 1; if (firsth[86] < 0) begin firsth[86] = h; $fwrite(fbits, "%0d,%0d\n", h, 86); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 86; $display("  first mismatch node n_86 (86) at half cycle %0d", h); end
        end
        if (nd_dbg[88] !== gold[11][0]) begin
          nerr[88] = nerr[88] + 1; eh = eh + 1; if (firsth[88] < 0) begin firsth[88] = h; $fwrite(fbits, "%0d,%0d\n", h, 88); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 88; $display("  first mismatch node n_88 (88) at half cycle %0d", h); end
        end
        if (nd_dbg[89] !== gold[11][1]) begin
          nerr[89] = nerr[89] + 1; eh = eh + 1; if (firsth[89] < 0) begin firsth[89] = h; $fwrite(fbits, "%0d,%0d\n", h, 89); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 89; $display("  first mismatch node rdy (89) at half cycle %0d", h); end
        end
        if (nd_dbg[90] !== gold[11][2]) begin
          nerr[90] = nerr[90] + 1; eh = eh + 1; if (firsth[90] < 0) begin firsth[90] = h; $fwrite(fbits, "%0d,%0d\n", h, 90); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 90; $display("  first mismatch node  (90) at half cycle %0d", h); end
        end
        if (nd_dbg[91] !== gold[11][3]) begin
          nerr[91] = nerr[91] + 1; eh = eh + 1; if (firsth[91] < 0) begin firsth[91] = h; $fwrite(fbits, "%0d,%0d\n", h, 91); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 91; $display("  first mismatch node n_91 (91) at half cycle %0d", h); end
        end
        if (nd_dbg[92] !== gold[11][4]) begin
          nerr[92] = nerr[92] + 1; eh = eh + 1; if (firsth[92] < 0) begin firsth[92] = h; $fwrite(fbits, "%0d,%0d\n", h, 92); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 92; $display("  first mismatch node #ABH3 (92) at half cycle %0d", h); end
        end
        if (nd_dbg[93] !== gold[11][5]) begin
          nerr[93] = nerr[93] + 1; eh = eh + 1; if (firsth[93] < 0) begin firsth[93] = h; $fwrite(fbits, "%0d,%0d\n", h, 93); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 93; $display("  first mismatch node n_93 (93) at half cycle %0d", h); end
        end
        if (nd_dbg[94] !== gold[11][6]) begin
          nerr[94] = nerr[94] + 1; eh = eh + 1; if (firsth[94] < 0) begin firsth[94] = h; $fwrite(fbits, "%0d,%0d\n", h, 94); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 94; $display("  first mismatch node n_94 (94) at half cycle %0d", h); end
        end
        if (nd_dbg[95] !== gold[11][7]) begin
          nerr[95] = nerr[95] + 1; eh = eh + 1; if (firsth[95] < 0) begin firsth[95] = h; $fwrite(fbits, "%0d,%0d\n", h, 95); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 95; $display("  first mismatch node n_95 (95) at half cycle %0d", h); end
        end
        if (nd_dbg[97] !== gold[12][1]) begin
          nerr[97] = nerr[97] + 1; eh = eh + 1; if (firsth[97] < 0) begin firsth[97] = h; $fwrite(fbits, "%0d,%0d\n", h, 97); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 97; $display("  first mismatch node dor0 (97) at half cycle %0d", h); end
        end
        if (nd_dbg[100] !== gold[12][4]) begin
          nerr[100] = nerr[100] + 1; eh = eh + 1; if (firsth[100] < 0) begin firsth[100] = h; $fwrite(fbits, "%0d,%0d\n", h, 100); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 100; $display("  first mismatch node n_100 (100) at half cycle %0d", h); end
        end
        if (nd_dbg[101] !== gold[12][5]) begin
          nerr[101] = nerr[101] + 1; eh = eh + 1; if (firsth[101] < 0) begin firsth[101] = h; $fwrite(fbits, "%0d,%0d\n", h, 101); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 101; $display("  first mismatch node n_101 (101) at half cycle %0d", h); end
        end
        if (nd_dbg[102] !== gold[12][6]) begin
          nerr[102] = nerr[102] + 1; eh = eh + 1; if (firsth[102] < 0) begin firsth[102] = h; $fwrite(fbits, "%0d,%0d\n", h, 102); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 102; $display("  first mismatch node n_102 (102) at half cycle %0d", h); end
        end
        if (nd_dbg[104] !== gold[13][0]) begin
          nerr[104] = nerr[104] + 1; eh = eh + 1; if (firsth[104] < 0) begin firsth[104] = h; $fwrite(fbits, "%0d,%0d\n", h, 104); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 104; $display("  first mismatch node  (104) at half cycle %0d", h); end
        end
        if (nd_dbg[105] !== gold[13][1]) begin
          nerr[105] = nerr[105] + 1; eh = eh + 1; if (firsth[105] < 0) begin firsth[105] = h; $fwrite(fbits, "%0d,%0d\n", h, 105); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 105; $display("  first mismatch node  (105) at half cycle %0d", h); end
        end
        if (nd_dbg[106] !== gold[13][2]) begin
          nerr[106] = nerr[106] + 1; eh = eh + 1; if (firsth[106] < 0) begin firsth[106] = h; $fwrite(fbits, "%0d,%0d\n", h, 106); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 106; $display("  first mismatch node n_106 (106) at half cycle %0d", h); end
        end
        if (nd_dbg[107] !== gold[13][3]) begin
          nerr[107] = nerr[107] + 1; eh = eh + 1; if (firsth[107] < 0) begin firsth[107] = h; $fwrite(fbits, "%0d,%0d\n", h, 107); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 107; $display("  first mismatch node #ABL1 (107) at half cycle %0d", h); end
        end
        if (nd_dbg[108] !== gold[13][4]) begin
          nerr[108] = nerr[108] + 1; eh = eh + 1; if (firsth[108] < 0) begin firsth[108] = h; $fwrite(fbits, "%0d,%0d\n", h, 108); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 108; $display("  first mismatch node n_108 (108) at half cycle %0d", h); end
        end
        if (nd_dbg[109] !== gold[13][5]) begin
          nerr[109] = nerr[109] + 1; eh = eh + 1; if (firsth[109] < 0) begin firsth[109] = h; $fwrite(fbits, "%0d,%0d\n", h, 109); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 109; $display("  first mismatch node n_109 (109) at half cycle %0d", h); end
        end
        if (nd_dbg[110] !== gold[13][6]) begin
          nerr[110] = nerr[110] + 1; eh = eh + 1; if (firsth[110] < 0) begin firsth[110] = h; $fwrite(fbits, "%0d,%0d\n", h, 110); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 110; $display("  first mismatch node A+B2 (110) at half cycle %0d", h); end
        end
        if (nd_dbg[111] !== gold[13][7]) begin
          nerr[111] = nerr[111] + 1; eh = eh + 1; if (firsth[111] < 0) begin firsth[111] = h; $fwrite(fbits, "%0d,%0d\n", h, 111); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 111; $display("  first mismatch node  (111) at half cycle %0d", h); end
        end
        if (nd_dbg[113] !== gold[14][1]) begin
          nerr[113] = nerr[113] + 1; eh = eh + 1; if (firsth[113] < 0) begin firsth[113] = h; $fwrite(fbits, "%0d,%0d\n", h, 113); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 113; $display("  first mismatch node #pchp1 (113) at half cycle %0d", h); end
        end
        if (nd_dbg[116] !== gold[14][4]) begin
          nerr[116] = nerr[116] + 1; eh = eh + 1; if (firsth[116] < 0) begin firsth[116] = h; $fwrite(fbits, "%0d,%0d\n", h, 116); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 116; $display("  first mismatch node notidl0 (116) at half cycle %0d", h); end
        end
        if (nd_dbg[117] !== gold[14][5]) begin
          nerr[117] = nerr[117] + 1; eh = eh + 1; if (firsth[117] < 0) begin firsth[117] = h; $fwrite(fbits, "%0d,%0d\n", h, 117); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 117; $display("  first mismatch node A+B7 (117) at half cycle %0d", h); end
        end
        if (nd_dbg[118] !== gold[14][6]) begin
          nerr[118] = nerr[118] + 1; eh = eh + 1; if (firsth[118] < 0) begin firsth[118] = h; $fwrite(fbits, "%0d,%0d\n", h, 118); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 118; $display("  first mismatch node n_118 (118) at half cycle %0d", h); end
        end
        if (nd_dbg[120] !== gold[15][0]) begin
          nerr[120] = nerr[120] + 1; eh = eh + 1; if (firsth[120] < 0) begin firsth[120] = h; $fwrite(fbits, "%0d,%0d\n", h, 120); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 120; $display("  first mismatch node op-T3 (120) at half cycle %0d", h); end
        end
        if (nd_dbg[121] !== gold[15][1]) begin
          nerr[121] = nerr[121] + 1; eh = eh + 1; if (firsth[121] < 0) begin firsth[121] = h; $fwrite(fbits, "%0d,%0d\n", h, 121); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 121; $display("  first mismatch node adl6 (121) at half cycle %0d", h); end
        end
        if (nd_dbg[122] !== gold[15][2]) begin
          nerr[122] = nerr[122] + 1; eh = eh + 1; if (firsth[122] < 0) begin firsth[122] = h; $fwrite(fbits, "%0d,%0d\n", h, 122); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 122; $display("  first mismatch node  (122) at half cycle %0d", h); end
        end
        if (nd_dbg[123] !== gold[15][3]) begin
          nerr[123] = nerr[123] + 1; eh = eh + 1; if (firsth[123] < 0) begin firsth[123] = h; $fwrite(fbits, "%0d,%0d\n", h, 123); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 123; $display("  first mismatch node n_123 (123) at half cycle %0d", h); end
        end
        if (nd_dbg[124] !== gold[15][4]) begin
          nerr[124] = nerr[124] + 1; eh = eh + 1; if (firsth[124] < 0) begin firsth[124] = h; $fwrite(fbits, "%0d,%0d\n", h, 124); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 124; $display("  first mismatch node #pchp3 (124) at half cycle %0d", h); end
        end
        if (nd_dbg[125] !== gold[15][5]) begin
          nerr[125] = nerr[125] + 1; eh = eh + 1; if (firsth[125] < 0) begin firsth[125] = h; $fwrite(fbits, "%0d,%0d\n", h, 125); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 125; $display("  first mismatch node PD-n-0xx0xx0x (125) at half cycle %0d", h); end
        end
        if (nd_dbg[127] !== gold[15][7]) begin
          nerr[127] = nerr[127] + 1; eh = eh + 1; if (firsth[127] < 0) begin firsth[127] = h; $fwrite(fbits, "%0d,%0d\n", h, 127); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 127; $display("  first mismatch node n_127 (127) at half cycle %0d", h); end
        end
        if (nd_dbg[128] !== gold[16][0]) begin
          nerr[128] = nerr[128] + 1; eh = eh + 1; if (firsth[128] < 0) begin firsth[128] = h; $fwrite(fbits, "%0d,%0d\n", h, 128); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 128; $display("  first mismatch node  (128) at half cycle %0d", h); end
        end
        if (nd_dbg[129] !== gold[16][1]) begin
          nerr[129] = nerr[129] + 1; eh = eh + 1; if (firsth[129] < 0) begin firsth[129] = h; $fwrite(fbits, "%0d,%0d\n", h, 129); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 129; $display("  first mismatch node dpc20_ADDSB06 (129) at half cycle %0d", h); end
        end
        if (nd_dbg[130] !== gold[16][2]) begin
          nerr[130] = nerr[130] + 1; eh = eh + 1; if (firsth[130] < 0) begin firsth[130] = h; $fwrite(fbits, "%0d,%0d\n", h, 130); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 130; $display("  first mismatch node n_130 (130) at half cycle %0d", h); end
        end
        if (nd_dbg[131] !== gold[16][3]) begin
          nerr[131] = nerr[131] + 1; eh = eh + 1; if (firsth[131] < 0) begin firsth[131] = h; $fwrite(fbits, "%0d,%0d\n", h, 131); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 131; $display("  first mismatch node op-T0-pla (131) at half cycle %0d", h); end
        end
        if (nd_dbg[132] !== gold[16][4]) begin
          nerr[132] = nerr[132] + 1; eh = eh + 1; if (firsth[132] < 0) begin firsth[132] = h; $fwrite(fbits, "%0d,%0d\n", h, 132); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 132; $display("  first mismatch node  (132) at half cycle %0d", h); end
        end
        if (nd_dbg[133] !== gold[16][5]) begin
          nerr[133] = nerr[133] + 1; eh = eh + 1; if (firsth[133] < 0) begin firsth[133] = h; $fwrite(fbits, "%0d,%0d\n", h, 133); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 133; $display("  first mismatch node n_133 (133) at half cycle %0d", h); end
        end
        if (nd_dbg[134] !== gold[16][6]) begin
          nerr[134] = nerr[134] + 1; eh = eh + 1; if (firsth[134] < 0) begin firsth[134] = h; $fwrite(fbits, "%0d,%0d\n", h, 134); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 134; $display("  first mismatch node  (134) at half cycle %0d", h); end
        end
        if (nd_dbg[135] !== gold[16][7]) begin
          nerr[135] = nerr[135] + 1; eh = eh + 1; if (firsth[135] < 0) begin firsth[135] = h; $fwrite(fbits, "%0d,%0d\n", h, 135); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 135; $display("  first mismatch node n_135 (135) at half cycle %0d", h); end
        end
        if (nd_dbg[137] !== gold[17][1]) begin
          nerr[137] = nerr[137] + 1; eh = eh + 1; if (firsth[137] < 0) begin firsth[137] = h; $fwrite(fbits, "%0d,%0d\n", h, 137); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 137; $display("  first mismatch node n_137 (137) at half cycle %0d", h); end
        end
        if (nd_dbg[138] !== gold[17][2]) begin
          nerr[138] = nerr[138] + 1; eh = eh + 1; if (firsth[138] < 0) begin firsth[138] = h; $fwrite(fbits, "%0d,%0d\n", h, 138); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 138; $display("  first mismatch node n_138 (138) at half cycle %0d", h); end
        end
        if (nd_dbg[139] !== gold[17][3]) begin
          nerr[139] = nerr[139] + 1; eh = eh + 1; if (firsth[139] < 0) begin firsth[139] = h; $fwrite(fbits, "%0d,%0d\n", h, 139); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 139; $display("  first mismatch node  (139) at half cycle %0d", h); end
        end
        if (nd_dbg[140] !== gold[17][4]) begin
          nerr[140] = nerr[140] + 1; eh = eh + 1; if (firsth[140] < 0) begin firsth[140] = h; $fwrite(fbits, "%0d,%0d\n", h, 140); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 140; $display("  first mismatch node dpc27_SBADH (140) at half cycle %0d", h); end
        end
        if (nd_dbg[141] !== gold[17][5]) begin
          nerr[141] = nerr[141] + 1; eh = eh + 1; if (firsth[141] < 0) begin firsth[141] = h; $fwrite(fbits, "%0d,%0d\n", h, 141); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 141; $display("  first mismatch node pchp3 (141) at half cycle %0d", h); end
        end
        if (nd_dbg[142] !== gold[17][6]) begin
          nerr[142] = nerr[142] + 1; eh = eh + 1; if (firsth[142] < 0) begin firsth[142] = h; $fwrite(fbits, "%0d,%0d\n", h, 142); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 142; $display("  first mismatch node C45 (142) at half cycle %0d", h); end
        end
        if (nd_dbg[143] !== gold[17][7]) begin
          nerr[143] = nerr[143] + 1; eh = eh + 1; if (firsth[143] < 0) begin firsth[143] = h; $fwrite(fbits, "%0d,%0d\n", h, 143); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 143; $display("  first mismatch node #(A+B)0 (143) at half cycle %0d", h); end
        end
        if (nd_dbg[144] !== gold[18][0]) begin
          nerr[144] = nerr[144] + 1; eh = eh + 1; if (firsth[144] < 0) begin firsth[144] = h; $fwrite(fbits, "%0d,%0d\n", h, 144); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 144; $display("  first mismatch node  (144) at half cycle %0d", h); end
        end
        if (nd_dbg[145] !== gold[18][1]) begin
          nerr[145] = nerr[145] + 1; eh = eh + 1; if (firsth[145] < 0) begin firsth[145] = h; $fwrite(fbits, "%0d,%0d\n", h, 145); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 145; $display("  first mismatch node op-sta/cmp (145) at half cycle %0d", h); end
        end
        if (nd_dbg[146] !== gold[18][2]) begin
          nerr[146] = nerr[146] + 1; eh = eh + 1; if (firsth[146] < 0) begin firsth[146] = h; $fwrite(fbits, "%0d,%0d\n", h, 146); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 146; $display("  first mismatch node n_146 (146) at half cycle %0d", h); end
        end
        if (nd_dbg[147] !== gold[18][3]) begin
          nerr[147] = nerr[147] + 1; eh = eh + 1; if (firsth[147] < 0) begin firsth[147] = h; $fwrite(fbits, "%0d,%0d\n", h, 147); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 147; $display("  first mismatch node n_147 (147) at half cycle %0d", h); end
        end
        if (nd_dbg[148] !== gold[18][4]) begin
          nerr[148] = nerr[148] + 1; eh = eh + 1; if (firsth[148] < 0) begin firsth[148] = h; $fwrite(fbits, "%0d,%0d\n", h, 148); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 148; $display("  first mismatch node ab9 (148) at half cycle %0d", h); end
        end
        if (nd_dbg[149] !== gold[18][5]) begin
          nerr[149] = nerr[149] + 1; eh = eh + 1; if (firsth[149] < 0) begin firsth[149] = h; $fwrite(fbits, "%0d,%0d\n", h, 149); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 149; $display("  first mismatch node  (149) at half cycle %0d", h); end
        end
        if (nd_dbg[150] !== gold[18][6]) begin
          nerr[150] = nerr[150] + 1; eh = eh + 1; if (firsth[150] < 0) begin firsth[150] = h; $fwrite(fbits, "%0d,%0d\n", h, 150); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 150; $display("  first mismatch node n_150 (150) at half cycle %0d", h); end
        end
        if (nd_dbg[151] !== gold[18][7]) begin
          nerr[151] = nerr[151] + 1; eh = eh + 1; if (firsth[151] < 0) begin firsth[151] = h; $fwrite(fbits, "%0d,%0d\n", h, 151); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 151; $display("  first mismatch node pipeUNK39 (151) at half cycle %0d", h); end
        end
        if (nd_dbg[152] !== gold[19][0]) begin
          nerr[152] = nerr[152] + 1; eh = eh + 1; if (firsth[152] < 0) begin firsth[152] = h; $fwrite(fbits, "%0d,%0d\n", h, 152); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 152; $display("  first mismatch node  (152) at half cycle %0d", h); end
        end
        if (nd_dbg[153] !== gold[19][1]) begin
          nerr[153] = nerr[153] + 1; eh = eh + 1; if (firsth[153] < 0) begin firsth[153] = h; $fwrite(fbits, "%0d,%0d\n", h, 153); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 153; $display("  first mismatch node #ABL0 (153) at half cycle %0d", h); end
        end
        if (nd_dbg[154] !== gold[19][2]) begin
          nerr[154] = nerr[154] + 1; eh = eh + 1; if (firsth[154] < 0) begin firsth[154] = h; $fwrite(fbits, "%0d,%0d\n", h, 154); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 154; $display("  first mismatch node n_154 (154) at half cycle %0d", h); end
        end
        if (nd_dbg[155] !== gold[19][3]) begin
          nerr[155] = nerr[155] + 1; eh = eh + 1; if (firsth[155] < 0) begin firsth[155] = h; $fwrite(fbits, "%0d,%0d\n", h, 155); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 155; $display("  first mismatch node #(A+B)1 (155) at half cycle %0d", h); end
        end
        if (nd_dbg[156] !== gold[19][4]) begin
          nerr[156] = nerr[156] + 1; eh = eh + 1; if (firsth[156] < 0) begin firsth[156] = h; $fwrite(fbits, "%0d,%0d\n", h, 156); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 156; $display("  first mismatch node clock2 (156) at half cycle %0d", h); end
        end
        if (nd_dbg[157] !== gold[19][5]) begin
          nerr[157] = nerr[157] + 1; eh = eh + 1; if (firsth[157] < 0) begin firsth[157] = h; $fwrite(fbits, "%0d,%0d\n", h, 157); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 157; $display("  first mismatch node op-T2-stack-access (157) at half cycle %0d", h); end
        end
        if (nd_dbg[158] !== gold[19][6]) begin
          nerr[158] = nerr[158] + 1; eh = eh + 1; if (firsth[158] < 0) begin firsth[158] = h; $fwrite(fbits, "%0d,%0d\n", h, 158); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 158; $display("  first mismatch node notdor7 (158) at half cycle %0d", h); end
        end
        if (nd_dbg[160] !== gold[20][0]) begin
          nerr[160] = nerr[160] + 1; eh = eh + 1; if (firsth[160] < 0) begin firsth[160] = h; $fwrite(fbits, "%0d,%0d\n", h, 160); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 160; $display("  first mismatch node n_160 (160) at half cycle %0d", h); end
        end
        if (nd_dbg[161] !== gold[20][1]) begin
          nerr[161] = nerr[161] + 1; eh = eh + 1; if (firsth[161] < 0) begin firsth[161] = h; $fwrite(fbits, "%0d,%0d\n", h, 161); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 161; $display("  first mismatch node n_161 (161) at half cycle %0d", h); end
        end
        if (nd_dbg[163] !== gold[20][3]) begin
          nerr[163] = nerr[163] + 1; eh = eh + 1; if (firsth[163] < 0) begin firsth[163] = h; $fwrite(fbits, "%0d,%0d\n", h, 163); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 163; $display("  first mismatch node n_163 (163) at half cycle %0d", h); end
        end
        if (nd_dbg[164] !== gold[20][4]) begin
          nerr[164] = nerr[164] + 1; eh = eh + 1; if (firsth[164] < 0) begin firsth[164] = h; $fwrite(fbits, "%0d,%0d\n", h, 164); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 164; $display("  first mismatch node DC78.phi2 (164) at half cycle %0d", h); end
        end
        if (nd_dbg[166] !== gold[20][6]) begin
          nerr[166] = nerr[166] + 1; eh = eh + 1; if (firsth[166] < 0) begin firsth[166] = h; $fwrite(fbits, "%0d,%0d\n", h, 166); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 166; $display("  first mismatch node sb5 (166) at half cycle %0d", h); end
        end
        if (nd_dbg[167] !== gold[20][7]) begin
          nerr[167] = nerr[167] + 1; eh = eh + 1; if (firsth[167] < 0) begin firsth[167] = h; $fwrite(fbits, "%0d,%0d\n", h, 167); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 167; $display("  first mismatch node op-T0-tax (167) at half cycle %0d", h); end
        end
        if (nd_dbg[168] !== gold[21][0]) begin
          nerr[168] = nerr[168] + 1; eh = eh + 1; if (firsth[168] < 0) begin firsth[168] = h; $fwrite(fbits, "%0d,%0d\n", h, 168); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 168; $display("  first mismatch node n_168 (168) at half cycle %0d", h); end
        end
        if (nd_dbg[169] !== gold[21][1]) begin
          nerr[169] = nerr[169] + 1; eh = eh + 1; if (firsth[169] < 0) begin firsth[169] = h; $fwrite(fbits, "%0d,%0d\n", h, 169); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 169; $display("  first mismatch node n_169 (169) at half cycle %0d", h); end
        end
        if (nd_dbg[170] !== gold[21][2]) begin
          nerr[170] = nerr[170] + 1; eh = eh + 1; if (firsth[170] < 0) begin firsth[170] = h; $fwrite(fbits, "%0d,%0d\n", h, 170); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 170; $display("  first mismatch node pipeVectorA1 (170) at half cycle %0d", h); end
        end
        if (nd_dbg[171] !== gold[21][3]) begin
          nerr[171] = nerr[171] + 1; eh = eh + 1; if (firsth[171] < 0) begin firsth[171] = h; $fwrite(fbits, "%0d,%0d\n", h, 171); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 171; $display("  first mismatch node n_171 (171) at half cycle %0d", h); end
        end
        if (nd_dbg[172] !== gold[21][4]) begin
          nerr[172] = nerr[172] + 1; eh = eh + 1; if (firsth[172] < 0) begin firsth[172] = h; $fwrite(fbits, "%0d,%0d\n", h, 172); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 172; $display("  first mismatch node n_172 (172) at half cycle %0d", h); end
        end
        if (nd_dbg[173] !== gold[21][5]) begin
          nerr[173] = nerr[173] + 1; eh = eh + 1; if (firsth[173] < 0) begin firsth[173] = h; $fwrite(fbits, "%0d,%0d\n", h, 173); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 173; $display("  first mismatch node  (173) at half cycle %0d", h); end
        end
        if (nd_dbg[174] !== gold[21][6]) begin
          nerr[174] = nerr[174] + 1; eh = eh + 1; if (firsth[174] < 0) begin firsth[174] = h; $fwrite(fbits, "%0d,%0d\n", h, 174); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 174; $display("  first mismatch node (AxB)6.#C56 (174) at half cycle %0d", h); end
        end
        if (nd_dbg[176] !== gold[22][0]) begin
          nerr[176] = nerr[176] + 1; eh = eh + 1; if (firsth[176] < 0) begin firsth[176] = h; $fwrite(fbits, "%0d,%0d\n", h, 176); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 176; $display("  first mismatch node  (176) at half cycle %0d", h); end
        end
        if (nd_dbg[177] !== gold[22][1]) begin
          nerr[177] = nerr[177] + 1; eh = eh + 1; if (firsth[177] < 0) begin firsth[177] = h; $fwrite(fbits, "%0d,%0d\n", h, 177); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 177; $display("  first mismatch node #(AxB)7 (177) at half cycle %0d", h); end
        end
        if (nd_dbg[178] !== gold[22][2]) begin
          nerr[178] = nerr[178] + 1; eh = eh + 1; if (firsth[178] < 0) begin firsth[178] = h; $fwrite(fbits, "%0d,%0d\n", h, 178); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 178; $display("  first mismatch node abl6 (178) at half cycle %0d", h); end
        end
        if (nd_dbg[179] !== gold[22][3]) begin
          nerr[179] = nerr[179] + 1; eh = eh + 1; if (firsth[179] < 0) begin firsth[179] = h; $fwrite(fbits, "%0d,%0d\n", h, 179); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 179; $display("  first mismatch node op-T0-txa (179) at half cycle %0d", h); end
        end
        if (nd_dbg[180] !== gold[22][4]) begin
          nerr[180] = nerr[180] + 1; eh = eh + 1; if (firsth[180] < 0) begin firsth[180] = h; $fwrite(fbits, "%0d,%0d\n", h, 180); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 180; $display("  first mismatch node  (180) at half cycle %0d", h); end
        end
        if (nd_dbg[182] !== gold[22][6]) begin
          nerr[182] = nerr[182] + 1; eh = eh + 1; if (firsth[182] < 0) begin firsth[182] = h; $fwrite(fbits, "%0d,%0d\n", h, 182); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 182; $display("  first mismatch node n_182 (182) at half cycle %0d", h); end
        end
        if (nd_dbg[183] !== gold[22][7]) begin
          nerr[183] = nerr[183] + 1; eh = eh + 1; if (firsth[183] < 0) begin firsth[183] = h; $fwrite(fbits, "%0d,%0d\n", h, 183); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 183; $display("  first mismatch node s1 (183) at half cycle %0d", h); end
        end
        if (nd_dbg[184] !== gold[23][0]) begin
          nerr[184] = nerr[184] + 1; eh = eh + 1; if (firsth[184] < 0) begin firsth[184] = h; $fwrite(fbits, "%0d,%0d\n", h, 184); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 184; $display("  first mismatch node noty3 (184) at half cycle %0d", h); end
        end
        if (nd_dbg[187] !== gold[23][3]) begin
          nerr[187] = nerr[187] + 1; eh = eh + 1; if (firsth[187] < 0) begin firsth[187] = h; $fwrite(fbits, "%0d,%0d\n", h, 187); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 187; $display("  first mismatch node notRnWprepad (187) at half cycle %0d", h); end
        end
        if (nd_dbg[188] !== gold[23][4]) begin
          nerr[188] = nerr[188] + 1; eh = eh + 1; if (firsth[188] < 0) begin firsth[188] = h; $fwrite(fbits, "%0d,%0d\n", h, 188); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 188; $display("  first mismatch node n_188 (188) at half cycle %0d", h); end
        end
        if (nd_dbg[190] !== gold[23][6]) begin
          nerr[190] = nerr[190] + 1; eh = eh + 1; if (firsth[190] < 0) begin firsth[190] = h; $fwrite(fbits, "%0d,%0d\n", h, 190); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 190; $display("  first mismatch node n_190 (190) at half cycle %0d", h); end
        end
        if (nd_dbg[191] !== gold[23][7]) begin
          nerr[191] = nerr[191] + 1; eh = eh + 1; if (firsth[191] < 0) begin firsth[191] = h; $fwrite(fbits, "%0d,%0d\n", h, 191); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 191; $display("  first mismatch node n_191 (191) at half cycle %0d", h); end
        end
        if (nd_dbg[192] !== gold[24][0]) begin
          nerr[192] = nerr[192] + 1; eh = eh + 1; if (firsth[192] < 0) begin firsth[192] = h; $fwrite(fbits, "%0d,%0d\n", h, 192); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 192; $display("  first mismatch node  (192) at half cycle %0d", h); end
        end
        if (nd_dbg[193] !== gold[24][1]) begin
          nerr[193] = nerr[193] + 1; eh = eh + 1; if (firsth[193] < 0) begin firsth[193] = h; $fwrite(fbits, "%0d,%0d\n", h, 193); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 193; $display("  first mismatch node (AxB)2.#C12 (193) at half cycle %0d", h); end
        end
        if (nd_dbg[194] !== gold[24][2]) begin
          nerr[194] = nerr[194] + 1; eh = eh + 1; if (firsth[194] < 0) begin firsth[194] = h; $fwrite(fbits, "%0d,%0d\n", h, 194); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 194; $display("  first mismatch node notir0 (194) at half cycle %0d", h); end
        end
        if (nd_dbg[195] !== gold[24][3]) begin
          nerr[195] = nerr[195] + 1; eh = eh + 1; if (firsth[195] < 0) begin firsth[195] = h; $fwrite(fbits, "%0d,%0d\n", h, 195); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 195; $display("  first mismatch node ab15 (195) at half cycle %0d", h); end
        end
        if (nd_dbg[196] !== gold[24][4]) begin
          nerr[196] = nerr[196] + 1; eh = eh + 1; if (firsth[196] < 0) begin firsth[196] = h; $fwrite(fbits, "%0d,%0d\n", h, 196); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 196; $display("  first mismatch node n_196 (196) at half cycle %0d", h); end
        end
        if (nd_dbg[197] !== gold[24][5]) begin
          nerr[197] = nerr[197] + 1; eh = eh + 1; if (firsth[197] < 0) begin firsth[197] = h; $fwrite(fbits, "%0d,%0d\n", h, 197); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 197; $display("  first mismatch node pipeUNK37 (197) at half cycle %0d", h); end
        end
        if (nd_dbg[198] !== gold[24][6]) begin
          nerr[198] = nerr[198] + 1; eh = eh + 1; if (firsth[198] < 0) begin firsth[198] = h; $fwrite(fbits, "%0d,%0d\n", h, 198); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 198; $display("  first mismatch node n_198 (198) at half cycle %0d", h); end
        end
        if (nd_dbg[199] !== gold[24][7]) begin
          nerr[199] = nerr[199] + 1; eh = eh + 1; if (firsth[199] < 0) begin firsth[199] = h; $fwrite(fbits, "%0d,%0d\n", h, 199); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 199; $display("  first mismatch node pipeUNK09 (199) at half cycle %0d", h); end
        end
        if (nd_dbg[200] !== gold[25][0]) begin
          nerr[200] = nerr[200] + 1; eh = eh + 1; if (firsth[200] < 0) begin firsth[200] = h; $fwrite(fbits, "%0d,%0d\n", h, 200); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 200; $display("  first mismatch node  (200) at half cycle %0d", h); end
        end
        if (nd_dbg[201] !== gold[25][1]) begin
          nerr[201] = nerr[201] + 1; eh = eh + 1; if (firsth[201] < 0) begin firsth[201] = h; $fwrite(fbits, "%0d,%0d\n", h, 201); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 201; $display("  first mismatch node  (201) at half cycle %0d", h); end
        end
        if (nd_dbg[202] !== gold[25][2]) begin
          nerr[202] = nerr[202] + 1; eh = eh + 1; if (firsth[202] < 0) begin firsth[202] = h; $fwrite(fbits, "%0d,%0d\n", h, 202); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 202; $display("  first mismatch node n_202 (202) at half cycle %0d", h); end
        end
        if (nd_dbg[203] !== gold[25][3]) begin
          nerr[203] = nerr[203] + 1; eh = eh + 1; if (firsth[203] < 0) begin firsth[203] = h; $fwrite(fbits, "%0d,%0d\n", h, 203); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 203; $display("  first mismatch node dpc29_0ADH17 (203) at half cycle %0d", h); end
        end
        if (nd_dbg[204] !== gold[25][4]) begin
          nerr[204] = nerr[204] + 1; eh = eh + 1; if (firsth[204] < 0) begin firsth[204] = h; $fwrite(fbits, "%0d,%0d\n", h, 204); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 204; $display("  first mismatch node op-T2-ADL/ADD (204) at half cycle %0d", h); end
        end
        if (nd_dbg[205] !== gold[25][5]) begin
          nerr[205] = nerr[205] + 1; eh = eh + 1; if (firsth[205] < 0) begin firsth[205] = h; $fwrite(fbits, "%0d,%0d\n", h, 205); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 205; $display("  first mismatch node pch7 (205) at half cycle %0d", h); end
        end
        if (nd_dbg[206] !== gold[25][6]) begin
          nerr[206] = nerr[206] + 1; eh = eh + 1; if (firsth[206] < 0) begin firsth[206] = h; $fwrite(fbits, "%0d,%0d\n", h, 206); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 206; $display("  first mismatch node #alucout (206) at half cycle %0d", h); end
        end
        if (nd_dbg[207] !== gold[25][7]) begin
          nerr[207] = nerr[207] + 1; eh = eh + 1; if (firsth[207] < 0) begin firsth[207] = h; $fwrite(fbits, "%0d,%0d\n", h, 207); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 207; $display("  first mismatch node n_207 (207) at half cycle %0d", h); end
        end
        if (nd_dbg[208] !== gold[26][0]) begin
          nerr[208] = nerr[208] + 1; eh = eh + 1; if (firsth[208] < 0) begin firsth[208] = h; $fwrite(fbits, "%0d,%0d\n", h, 208); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 208; $display("  first mismatch node pclp4 (208) at half cycle %0d", h); end
        end
        if (nd_dbg[209] !== gold[26][1]) begin
          nerr[209] = nerr[209] + 1; eh = eh + 1; if (firsth[209] < 0) begin firsth[209] = h; $fwrite(fbits, "%0d,%0d\n", h, 209); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 209; $display("  first mismatch node pchp1 (209) at half cycle %0d", h); end
        end
        if (nd_dbg[210] !== gold[26][2]) begin
          nerr[210] = nerr[210] + 1; eh = eh + 1; if (firsth[210] < 0) begin firsth[210] = h; $fwrite(fbits, "%0d,%0d\n", h, 210); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 210; $display("  first mismatch node n_210 (210) at half cycle %0d", h); end
        end
        if (nd_dbg[211] !== gold[26][3]) begin
          nerr[211] = nerr[211] + 1; eh = eh + 1; if (firsth[211] < 0) begin firsth[211] = h; $fwrite(fbits, "%0d,%0d\n", h, 211); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 211; $display("  first mismatch node ab3 (211) at half cycle %0d", h); end
        end
        if (nd_dbg[212] !== gold[26][4]) begin
          nerr[212] = nerr[212] + 1; eh = eh + 1; if (firsth[212] < 0) begin firsth[212] = h; $fwrite(fbits, "%0d,%0d\n", h, 212); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 212; $display("  first mismatch node n_212 (212) at half cycle %0d", h); end
        end
        if (nd_dbg[213] !== gold[26][5]) begin
          nerr[213] = nerr[213] + 1; eh = eh + 1; if (firsth[213] < 0) begin firsth[213] = h; $fwrite(fbits, "%0d,%0d\n", h, 213); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 213; $display("  first mismatch node  (213) at half cycle %0d", h); end
        end
        if (nd_dbg[214] !== gold[26][6]) begin
          nerr[214] = nerr[214] + 1; eh = eh + 1; if (firsth[214] < 0) begin firsth[214] = h; $fwrite(fbits, "%0d,%0d\n", h, 214); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 214; $display("  first mismatch node dpc19_ADDSB7 (214) at half cycle %0d", h); end
        end
        if (nd_dbg[215] !== gold[26][7]) begin
          nerr[215] = nerr[215] + 1; eh = eh + 1; if (firsth[215] < 0) begin firsth[215] = h; $fwrite(fbits, "%0d,%0d\n", h, 215); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 215; $display("  first mismatch node pipeUNK07 (215) at half cycle %0d", h); end
        end
        if (nd_dbg[216] !== gold[27][0]) begin
          nerr[216] = nerr[216] + 1; eh = eh + 1; if (firsth[216] < 0) begin firsth[216] = h; $fwrite(fbits, "%0d,%0d\n", h, 216); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 216; $display("  first mismatch node DA-AB2 (216) at half cycle %0d", h); end
        end
        if (nd_dbg[217] !== gold[27][1]) begin
          nerr[217] = nerr[217] + 1; eh = eh + 1; if (firsth[217] < 0) begin firsth[217] = h; $fwrite(fbits, "%0d,%0d\n", h, 217); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 217; $display("  first mismatch node 0/ADL0 (217) at half cycle %0d", h); end
        end
        if (nd_dbg[218] !== gold[27][2]) begin
          nerr[218] = nerr[218] + 1; eh = eh + 1; if (firsth[218] < 0) begin firsth[218] = h; $fwrite(fbits, "%0d,%0d\n", h, 218); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 218; $display("  first mismatch node  (218) at half cycle %0d", h); end
        end
        if (nd_dbg[219] !== gold[27][3]) begin
          nerr[219] = nerr[219] + 1; eh = eh + 1; if (firsth[219] < 0) begin firsth[219] = h; $fwrite(fbits, "%0d,%0d\n", h, 219); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 219; $display("  first mismatch node op-T2-mem-zp (219) at half cycle %0d", h); end
        end
        if (nd_dbg[220] !== gold[27][4]) begin
          nerr[220] = nerr[220] + 1; eh = eh + 1; if (firsth[220] < 0) begin firsth[220] = h; $fwrite(fbits, "%0d,%0d\n", h, 220); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 220; $display("  first mismatch node n_220 (220) at half cycle %0d", h); end
        end
        if (nd_dbg[221] !== gold[27][5]) begin
          nerr[221] = nerr[221] + 1; eh = eh + 1; if (firsth[221] < 0) begin firsth[221] = h; $fwrite(fbits, "%0d,%0d\n", h, 221); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 221; $display("  first mismatch node  (221) at half cycle %0d", h); end
        end
        if (nd_dbg[222] !== gold[27][6]) begin
          nerr[222] = nerr[222] + 1; eh = eh + 1; if (firsth[222] < 0) begin firsth[222] = h; $fwrite(fbits, "%0d,%0d\n", h, 222); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 222; $display("  first mismatch node notdor0 (222) at half cycle %0d", h); end
        end
        if (nd_dbg[223] !== gold[27][7]) begin
          nerr[223] = nerr[223] + 1; eh = eh + 1; if (firsth[223] < 0) begin firsth[223] = h; $fwrite(fbits, "%0d,%0d\n", h, 223); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 223; $display("  first mismatch node n_223 (223) at half cycle %0d", h); end
        end
        if (nd_dbg[224] !== gold[28][0]) begin
          nerr[224] = nerr[224] + 1; eh = eh + 1; if (firsth[224] < 0) begin firsth[224] = h; $fwrite(fbits, "%0d,%0d\n", h, 224); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 224; $display("  first mismatch node n_224 (224) at half cycle %0d", h); end
        end
        if (nd_dbg[225] !== gold[28][1]) begin
          nerr[225] = nerr[225] + 1; eh = eh + 1; if (firsth[225] < 0) begin firsth[225] = h; $fwrite(fbits, "%0d,%0d\n", h, 225); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 225; $display("  first mismatch node  (225) at half cycle %0d", h); end
        end
        if (nd_dbg[226] !== gold[28][2]) begin
          nerr[226] = nerr[226] + 1; eh = eh + 1; if (firsth[226] < 0) begin firsth[226] = h; $fwrite(fbits, "%0d,%0d\n", h, 226); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 226; $display("  first mismatch node n_226 (226) at half cycle %0d", h); end
        end
        if (nd_dbg[227] !== gold[28][3]) begin
          nerr[227] = nerr[227] + 1; eh = eh + 1; if (firsth[227] < 0) begin firsth[227] = h; $fwrite(fbits, "%0d,%0d\n", h, 227); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 227; $display("  first mismatch node n_227 (227) at half cycle %0d", h); end
        end
        if (nd_dbg[228] !== gold[28][4]) begin
          nerr[228] = nerr[228] + 1; eh = eh + 1; if (firsth[228] < 0) begin firsth[228] = h; $fwrite(fbits, "%0d,%0d\n", h, 228); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 228; $display("  first mismatch node  (228) at half cycle %0d", h); end
        end
        if (nd_dbg[229] !== gold[28][5]) begin
          nerr[229] = nerr[229] + 1; eh = eh + 1; if (firsth[229] < 0) begin firsth[229] = h; $fwrite(fbits, "%0d,%0d\n", h, 229); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 229; $display("  first mismatch node dpc28_0ADH0 (229) at half cycle %0d", h); end
        end
        if (nd_dbg[230] !== gold[28][6]) begin
          nerr[230] = nerr[230] + 1; eh = eh + 1; if (firsth[230] < 0) begin firsth[230] = h; $fwrite(fbits, "%0d,%0d\n", h, 230); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 230; $display("  first mismatch node ab8 (230) at half cycle %0d", h); end
        end
        if (nd_dbg[231] !== gold[28][7]) begin
          nerr[231] = nerr[231] + 1; eh = eh + 1; if (firsth[231] < 0) begin firsth[231] = h; $fwrite(fbits, "%0d,%0d\n", h, 231); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 231; $display("  first mismatch node  (231) at half cycle %0d", h); end
        end
        if (nd_dbg[232] !== gold[29][0]) begin
          nerr[232] = nerr[232] + 1; eh = eh + 1; if (firsth[232] < 0) begin firsth[232] = h; $fwrite(fbits, "%0d,%0d\n", h, 232); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 232; $display("  first mismatch node n_232 (232) at half cycle %0d", h); end
        end
        if (nd_dbg[233] !== gold[29][1]) begin
          nerr[233] = nerr[233] + 1; eh = eh + 1; if (firsth[233] < 0) begin firsth[233] = h; $fwrite(fbits, "%0d,%0d\n", h, 233); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 233; $display("  first mismatch node n_233 (233) at half cycle %0d", h); end
        end
        if (nd_dbg[234] !== gold[29][2]) begin
          nerr[234] = nerr[234] + 1; eh = eh + 1; if (firsth[234] < 0) begin firsth[234] = h; $fwrite(fbits, "%0d,%0d\n", h, 234); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 234; $display("  first mismatch node abl5 (234) at half cycle %0d", h); end
        end
        if (nd_dbg[236] !== gold[29][4]) begin
          nerr[236] = nerr[236] + 1; eh = eh + 1; if (firsth[236] < 0) begin firsth[236] = h; $fwrite(fbits, "%0d,%0d\n", h, 236); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 236; $display("  first mismatch node n_236 (236) at half cycle %0d", h); end
        end
        if (nd_dbg[237] !== gold[29][5]) begin
          nerr[237] = nerr[237] + 1; eh = eh + 1; if (firsth[237] < 0) begin firsth[237] = h; $fwrite(fbits, "%0d,%0d\n", h, 237); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 237; $display("  first mismatch node n_237 (237) at half cycle %0d", h); end
        end
        if (nd_dbg[238] !== gold[29][6]) begin
          nerr[238] = nerr[238] + 1; eh = eh + 1; if (firsth[238] < 0) begin firsth[238] = h; $fwrite(fbits, "%0d,%0d\n", h, 238); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 238; $display("  first mismatch node  (238) at half cycle %0d", h); end
        end
        if (nd_dbg[239] !== gold[29][7]) begin
          nerr[239] = nerr[239] + 1; eh = eh + 1; if (firsth[239] < 0) begin firsth[239] = h; $fwrite(fbits, "%0d,%0d\n", h, 239); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 239; $display("  first mismatch node  (239) at half cycle %0d", h); end
        end
        if (nd_dbg[240] !== gold[30][0]) begin
          nerr[240] = nerr[240] + 1; eh = eh + 1; if (firsth[240] < 0) begin firsth[240] = h; $fwrite(fbits, "%0d,%0d\n", h, 240); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 240; $display("  first mismatch node idl5 (240) at half cycle %0d", h); end
        end
        if (nd_dbg[241] !== gold[30][1]) begin
          nerr[241] = nerr[241] + 1; eh = eh + 1; if (firsth[241] < 0) begin firsth[241] = h; $fwrite(fbits, "%0d,%0d\n", h, 241); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 241; $display("  first mismatch node n_241 (241) at half cycle %0d", h); end
        end
        if (nd_dbg[242] !== gold[30][2]) begin
          nerr[242] = nerr[242] + 1; eh = eh + 1; if (firsth[242] < 0) begin firsth[242] = h; $fwrite(fbits, "%0d,%0d\n", h, 242); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 242; $display("  first mismatch node n_242 (242) at half cycle %0d", h); end
        end
        if (nd_dbg[243] !== gold[30][3]) begin
          nerr[243] = nerr[243] + 1; eh = eh + 1; if (firsth[243] < 0) begin firsth[243] = h; $fwrite(fbits, "%0d,%0d\n", h, 243); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 243; $display("  first mismatch node  (243) at half cycle %0d", h); end
        end
        if (nd_dbg[244] !== gold[30][4]) begin
          nerr[244] = nerr[244] + 1; eh = eh + 1; if (firsth[244] < 0) begin firsth[244] = h; $fwrite(fbits, "%0d,%0d\n", h, 244); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 244; $display("  first mismatch node op-ror (244) at half cycle %0d", h); end
        end
        if (nd_dbg[245] !== gold[30][5]) begin
          nerr[245] = nerr[245] + 1; eh = eh + 1; if (firsth[245] < 0) begin firsth[245] = h; $fwrite(fbits, "%0d,%0d\n", h, 245); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 245; $display("  first mismatch node op-T0-txs (245) at half cycle %0d", h); end
        end
        if (nd_dbg[246] !== gold[30][6]) begin
          nerr[246] = nerr[246] + 1; eh = eh + 1; if (firsth[246] < 0) begin firsth[246] = h; $fwrite(fbits, "%0d,%0d\n", h, 246); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 246; $display("  first mismatch node n_246 (246) at half cycle %0d", h); end
        end
        if (nd_dbg[247] !== gold[30][7]) begin
          nerr[247] = nerr[247] + 1; eh = eh + 1; if (firsth[247] < 0) begin firsth[247] = h; $fwrite(fbits, "%0d,%0d\n", h, 247); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 247; $display("  first mismatch node dpc33_PCHDB (247) at half cycle %0d", h); end
        end
        if (nd_dbg[248] !== gold[31][0]) begin
          nerr[248] = nerr[248] + 1; eh = eh + 1; if (firsth[248] < 0) begin firsth[248] = h; $fwrite(fbits, "%0d,%0d\n", h, 248); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 248; $display("  first mismatch node notRdy0 (248) at half cycle %0d", h); end
        end
        if (nd_dbg[249] !== gold[31][1]) begin
          nerr[249] = nerr[249] + 1; eh = eh + 1; if (firsth[249] < 0) begin firsth[249] = h; $fwrite(fbits, "%0d,%0d\n", h, 249); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 249; $display("  first mismatch node  (249) at half cycle %0d", h); end
        end
        if (nd_dbg[250] !== gold[31][2]) begin
          nerr[250] = nerr[250] + 1; eh = eh + 1; if (firsth[250] < 0) begin firsth[250] = h; $fwrite(fbits, "%0d,%0d\n", h, 250); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 250; $display("  first mismatch node #aluresult1 (250) at half cycle %0d", h); end
        end
        if (nd_dbg[251] !== gold[31][3]) begin
          nerr[251] = nerr[251] + 1; eh = eh + 1; if (firsth[251] < 0) begin firsth[251] = h; $fwrite(fbits, "%0d,%0d\n", h, 251); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 251; $display("  first mismatch node n_251 (251) at half cycle %0d", h); end
        end
        if (nd_dbg[252] !== gold[31][4]) begin
          nerr[252] = nerr[252] + 1; eh = eh + 1; if (firsth[252] < 0) begin firsth[252] = h; $fwrite(fbits, "%0d,%0d\n", h, 252); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 252; $display("  first mismatch node #op-set-C (252) at half cycle %0d", h); end
        end
        if (nd_dbg[253] !== gold[31][5]) begin
          nerr[253] = nerr[253] + 1; eh = eh + 1; if (firsth[253] < 0) begin firsth[253] = h; $fwrite(fbits, "%0d,%0d\n", h, 253); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 253; $display("  first mismatch node n_253 (253) at half cycle %0d", h); end
        end
        if (nd_dbg[254] !== gold[31][6]) begin
          nerr[254] = nerr[254] + 1; eh = eh + 1; if (firsth[254] < 0) begin firsth[254] = h; $fwrite(fbits, "%0d,%0d\n", h, 254); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 254; $display("  first mismatch node n_254 (254) at half cycle %0d", h); end
        end
        if (nd_dbg[255] !== gold[31][7]) begin
          nerr[255] = nerr[255] + 1; eh = eh + 1; if (firsth[255] < 0) begin firsth[255] = h; $fwrite(fbits, "%0d,%0d\n", h, 255); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 255; $display("  first mismatch node  (255) at half cycle %0d", h); end
        end
        if (nd_dbg[256] !== gold[32][0]) begin
          nerr[256] = nerr[256] + 1; eh = eh + 1; if (firsth[256] < 0) begin firsth[256] = h; $fwrite(fbits, "%0d,%0d\n", h, 256); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 256; $display("  first mismatch node  (256) at half cycle %0d", h); end
        end
        if (nd_dbg[257] !== gold[32][1]) begin
          nerr[257] = nerr[257] + 1; eh = eh + 1; if (firsth[257] < 0) begin firsth[257] = h; $fwrite(fbits, "%0d,%0d\n", h, 257); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 257; $display("  first mismatch node op-T0-tya (257) at half cycle %0d", h); end
        end
        if (nd_dbg[258] !== gold[32][2]) begin
          nerr[258] = nerr[258] + 1; eh = eh + 1; if (firsth[258] < 0) begin firsth[258] = h; $fwrite(fbits, "%0d,%0d\n", h, 258); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 258; $display("  first mismatch node op-T2-idx-x-xy (258) at half cycle %0d", h); end
        end
        if (nd_dbg[259] !== gold[32][3]) begin
          nerr[259] = nerr[259] + 1; eh = eh + 1; if (firsth[259] < 0) begin firsth[259] = h; $fwrite(fbits, "%0d,%0d\n", h, 259); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 259; $display("  first mismatch node op-jsr (259) at half cycle %0d", h); end
        end
        if (nd_dbg[260] !== gold[32][4]) begin
          nerr[260] = nerr[260] + 1; eh = eh + 1; if (firsth[260] < 0) begin firsth[260] = h; $fwrite(fbits, "%0d,%0d\n", h, 260); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 260; $display("  first mismatch node  (260) at half cycle %0d", h); end
        end
        if (nd_dbg[261] !== gold[32][5]) begin
          nerr[261] = nerr[261] + 1; eh = eh + 1; if (firsth[261] < 0) begin firsth[261] = h; $fwrite(fbits, "%0d,%0d\n", h, 261); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 261; $display("  first mismatch node n_261 (261) at half cycle %0d", h); end
        end
        if (nd_dbg[262] !== gold[32][6]) begin
          nerr[262] = nerr[262] + 1; eh = eh + 1; if (firsth[262] < 0) begin firsth[262] = h; $fwrite(fbits, "%0d,%0d\n", h, 262); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 262; $display("  first mismatch node n_262 (262) at half cycle %0d", h); end
        end
        if (nd_dbg[263] !== gold[32][7]) begin
          nerr[263] = nerr[263] + 1; eh = eh + 1; if (firsth[263] < 0) begin firsth[263] = h; $fwrite(fbits, "%0d,%0d\n", h, 263); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 263; $display("  first mismatch node dasb5 (263) at half cycle %0d", h); end
        end
        if (nd_dbg[264] !== gold[33][0]) begin
          nerr[264] = nerr[264] + 1; eh = eh + 1; if (firsth[264] < 0) begin firsth[264] = h; $fwrite(fbits, "%0d,%0d\n", h, 264); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 264; $display("  first mismatch node #NMIG (264) at half cycle %0d", h); end
        end
        if (nd_dbg[266] !== gold[33][2]) begin
          nerr[266] = nerr[266] + 1; eh = eh + 1; if (firsth[266] < 0) begin firsth[266] = h; $fwrite(fbits, "%0d,%0d\n", h, 266); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 266; $display("  first mismatch node n_266 (266) at half cycle %0d", h); end
        end
        if (nd_dbg[267] !== gold[33][3]) begin
          nerr[267] = nerr[267] + 1; eh = eh + 1; if (firsth[267] < 0) begin firsth[267] = h; $fwrite(fbits, "%0d,%0d\n", h, 267); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 267; $display("  first mismatch node  (267) at half cycle %0d", h); end
        end
        if (nd_dbg[268] !== gold[33][4]) begin
          nerr[268] = nerr[268] + 1; eh = eh + 1; if (firsth[268] < 0) begin firsth[268] = h; $fwrite(fbits, "%0d,%0d\n", h, 268); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 268; $display("  first mismatch node ab0 (268) at half cycle %0d", h); end
        end
        if (nd_dbg[269] !== gold[33][5]) begin
          nerr[269] = nerr[269] + 1; eh = eh + 1; if (firsth[269] < 0) begin firsth[269] = h; $fwrite(fbits, "%0d,%0d\n", h, 269); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 269; $display("  first mismatch node n_269 (269) at half cycle %0d", h); end
        end
        if (nd_dbg[270] !== gold[33][6]) begin
          nerr[270] = nerr[270] + 1; eh = eh + 1; if (firsth[270] < 0) begin firsth[270] = h; $fwrite(fbits, "%0d,%0d\n", h, 270); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 270; $display("  first mismatch node n_270 (270) at half cycle %0d", h); end
        end
        if (nd_dbg[271] !== gold[33][7]) begin
          nerr[271] = nerr[271] + 1; eh = eh + 1; if (firsth[271] < 0) begin firsth[271] = h; $fwrite(fbits, "%0d,%0d\n", h, 271); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 271; $display("  first mismatch node op-T0-jsr (271) at half cycle %0d", h); end
        end
        if (nd_dbg[272] !== gold[34][0]) begin
          nerr[272] = nerr[272] + 1; eh = eh + 1; if (firsth[272] < 0) begin firsth[272] = h; $fwrite(fbits, "%0d,%0d\n", h, 272); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 272; $display("  first mismatch node  (272) at half cycle %0d", h); end
        end
        if (nd_dbg[273] !== gold[34][1]) begin
          nerr[273] = nerr[273] + 1; eh = eh + 1; if (firsth[273] < 0) begin firsth[273] = h; $fwrite(fbits, "%0d,%0d\n", h, 273); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 273; $display("  first mismatch node op-T2-abs-access (273) at half cycle %0d", h); end
        end
        if (nd_dbg[274] !== gold[34][2]) begin
          nerr[274] = nerr[274] + 1; eh = eh + 1; if (firsth[274] < 0) begin firsth[274] = h; $fwrite(fbits, "%0d,%0d\n", h, 274); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 274; $display("  first mismatch node #(AxBxC)3 (274) at half cycle %0d", h); end
        end
        if (nd_dbg[275] !== gold[34][3]) begin
          nerr[275] = nerr[275] + 1; eh = eh + 1; if (firsth[275] < 0) begin firsth[275] = h; $fwrite(fbits, "%0d,%0d\n", h, 275); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 275; $display("  first mismatch node  (275) at half cycle %0d", h); end
        end
        if (nd_dbg[278] !== gold[34][6]) begin
          nerr[278] = nerr[278] + 1; eh = eh + 1; if (firsth[278] < 0) begin firsth[278] = h; $fwrite(fbits, "%0d,%0d\n", h, 278); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 278; $display("  first mismatch node  (278) at half cycle %0d", h); end
        end
        if (nd_dbg[279] !== gold[34][7]) begin
          nerr[279] = nerr[279] + 1; eh = eh + 1; if (firsth[279] < 0) begin firsth[279] = h; $fwrite(fbits, "%0d,%0d\n", h, 279); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 279; $display("  first mismatch node n_279 (279) at half cycle %0d", h); end
        end
        if (nd_dbg[280] !== gold[35][0]) begin
          nerr[280] = nerr[280] + 1; eh = eh + 1; if (firsth[280] < 0) begin firsth[280] = h; $fwrite(fbits, "%0d,%0d\n", h, 280); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 280; $display("  first mismatch node n_280 (280) at half cycle %0d", h); end
        end
        if (nd_dbg[281] !== gold[35][1]) begin
          nerr[281] = nerr[281] + 1; eh = eh + 1; if (firsth[281] < 0) begin firsth[281] = h; $fwrite(fbits, "%0d,%0d\n", h, 281); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 281; $display("  first mismatch node op-T4-mem-abs-idx (281) at half cycle %0d", h); end
        end
        if (nd_dbg[282] !== gold[35][2]) begin
          nerr[282] = nerr[282] + 1; eh = eh + 1; if (firsth[282] < 0) begin firsth[282] = h; $fwrite(fbits, "%0d,%0d\n", h, 282); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 282; $display("  first mismatch node  (282) at half cycle %0d", h); end
        end
        if (nd_dbg[283] !== gold[35][3]) begin
          nerr[283] = nerr[283] + 1; eh = eh + 1; if (firsth[283] < 0) begin firsth[283] = h; $fwrite(fbits, "%0d,%0d\n", h, 283); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 283; $display("  first mismatch node dpc37_PCLDB (283) at half cycle %0d", h); end
        end
        if (nd_dbg[284] !== gold[35][4]) begin
          nerr[284] = nerr[284] + 1; eh = eh + 1; if (firsth[284] < 0) begin firsth[284] = h; $fwrite(fbits, "%0d,%0d\n", h, 284); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 284; $display("  first mismatch node n_284 (284) at half cycle %0d", h); end
        end
        if (nd_dbg[285] !== gold[35][5]) begin
          nerr[285] = nerr[285] + 1; eh = eh + 1; if (firsth[285] < 0) begin firsth[285] = h; $fwrite(fbits, "%0d,%0d\n", h, 285); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 285; $display("  first mismatch node op-T2-zp/zp-idx (285) at half cycle %0d", h); end
        end
        if (nd_dbg[286] !== gold[35][6]) begin
          nerr[286] = nerr[286] + 1; eh = eh + 1; if (firsth[286] < 0) begin firsth[286] = h; $fwrite(fbits, "%0d,%0d\n", h, 286); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 286; $display("  first mismatch node op-T0-tay/ldy-not-idx (286) at half cycle %0d", h); end
        end
        if (nd_dbg[287] !== gold[35][7]) begin
          nerr[287] = nerr[287] + 1; eh = eh + 1; if (firsth[287] < 0) begin firsth[287] = h; $fwrite(fbits, "%0d,%0d\n", h, 287); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 287; $display("  first mismatch node abh2 (287) at half cycle %0d", h); end
        end
        if (nd_dbg[288] !== gold[36][0]) begin
          nerr[288] = nerr[288] + 1; eh = eh + 1; if (firsth[288] < 0) begin firsth[288] = h; $fwrite(fbits, "%0d,%0d\n", h, 288); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 288; $display("  first mismatch node n_288 (288) at half cycle %0d", h); end
        end
        if (nd_dbg[289] !== gold[36][1]) begin
          nerr[289] = nerr[289] + 1; eh = eh + 1; if (firsth[289] < 0) begin firsth[289] = h; $fwrite(fbits, "%0d,%0d\n", h, 289); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 289; $display("  first mismatch node #ABH6 (289) at half cycle %0d", h); end
        end
        if (nd_dbg[290] !== gold[36][2]) begin
          nerr[290] = nerr[290] + 1; eh = eh + 1; if (firsth[290] < 0) begin firsth[290] = h; $fwrite(fbits, "%0d,%0d\n", h, 290); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 290; $display("  first mismatch node  (290) at half cycle %0d", h); end
        end
        if (nd_dbg[291] !== gold[36][3]) begin
          nerr[291] = nerr[291] + 1; eh = eh + 1; if (firsth[291] < 0) begin firsth[291] = h; $fwrite(fbits, "%0d,%0d\n", h, 291); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 291; $display("  first mismatch node n_291 (291) at half cycle %0d", h); end
        end
        if (nd_dbg[292] !== gold[36][4]) begin
          nerr[292] = nerr[292] + 1; eh = eh + 1; if (firsth[292] < 0) begin firsth[292] = h; $fwrite(fbits, "%0d,%0d\n", h, 292); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 292; $display("  first mismatch node pch1 (292) at half cycle %0d", h); end
        end
        if (nd_dbg[293] !== gold[36][5]) begin
          nerr[293] = nerr[293] + 1; eh = eh + 1; if (firsth[293] < 0) begin firsth[293] = h; $fwrite(fbits, "%0d,%0d\n", h, 293); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 293; $display("  first mismatch node n_293 (293) at half cycle %0d", h); end
        end
        if (nd_dbg[294] !== gold[36][6]) begin
          nerr[294] = nerr[294] + 1; eh = eh + 1; if (firsth[294] < 0) begin firsth[294] = h; $fwrite(fbits, "%0d,%0d\n", h, 294); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 294; $display("  first mismatch node pipeUNK20 (294) at half cycle %0d", h); end
        end
        if (nd_dbg[295] !== gold[36][7]) begin
          nerr[295] = nerr[295] + 1; eh = eh + 1; if (firsth[295] < 0) begin firsth[295] = h; $fwrite(fbits, "%0d,%0d\n", h, 295); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 295; $display("  first mismatch node #(AxB1).C01 (295) at half cycle %0d", h); end
        end
        if (nd_dbg[297] !== gold[37][1]) begin
          nerr[297] = nerr[297] + 1; eh = eh + 1; if (firsth[297] < 0) begin firsth[297] = h; $fwrite(fbits, "%0d,%0d\n", h, 297); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 297; $display("  first mismatch node #NMIP (297) at half cycle %0d", h); end
        end
        if (nd_dbg[298] !== gold[37][2]) begin
          nerr[298] = nerr[298] + 1; eh = eh + 1; if (firsth[298] < 0) begin firsth[298] = h; $fwrite(fbits, "%0d,%0d\n", h, 298); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 298; $display("  first mismatch node n_298 (298) at half cycle %0d", h); end
        end
        if (nd_dbg[299] !== gold[37][3]) begin
          nerr[299] = nerr[299] + 1; eh = eh + 1; if (firsth[299] < 0) begin firsth[299] = h; $fwrite(fbits, "%0d,%0d\n", h, 299); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 299; $display("  first mismatch node n_299 (299) at half cycle %0d", h); end
        end
        if (nd_dbg[300] !== gold[37][4]) begin
          nerr[300] = nerr[300] + 1; eh = eh + 1; if (firsth[300] < 0) begin firsth[300] = h; $fwrite(fbits, "%0d,%0d\n", h, 300); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 300; $display("  first mismatch node  (300) at half cycle %0d", h); end
        end
        if (nd_dbg[301] !== gold[37][5]) begin
          nerr[301] = nerr[301] + 1; eh = eh + 1; if (firsth[301] < 0) begin firsth[301] = h; $fwrite(fbits, "%0d,%0d\n", h, 301); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 301; $display("  first mismatch node op-T+-cmp (301) at half cycle %0d", h); end
        end
        if (nd_dbg[302] !== gold[37][6]) begin
          nerr[302] = nerr[302] + 1; eh = eh + 1; if (firsth[302] < 0) begin firsth[302] = h; $fwrite(fbits, "%0d,%0d\n", h, 302); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 302; $display("  first mismatch node PD-xxx010x1 (302) at half cycle %0d", h); end
        end
        if (nd_dbg[303] !== gold[37][7]) begin
          nerr[303] = nerr[303] + 1; eh = eh + 1; if (firsth[303] < 0) begin firsth[303] = h; $fwrite(fbits, "%0d,%0d\n", h, 303); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 303; $display("  first mismatch node op-T0-bit (303) at half cycle %0d", h); end
        end
        if (nd_dbg[304] !== gold[38][0]) begin
          nerr[304] = nerr[304] + 1; eh = eh + 1; if (firsth[304] < 0) begin firsth[304] = h; $fwrite(fbits, "%0d,%0d\n", h, 304); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 304; $display("  first mismatch node #aluresult7 (304) at half cycle %0d", h); end
        end
        if (nd_dbg[306] !== gold[38][2]) begin
          nerr[306] = nerr[306] + 1; eh = eh + 1; if (firsth[306] < 0) begin firsth[306] = h; $fwrite(fbits, "%0d,%0d\n", h, 306); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 306; $display("  first mismatch node n_306 (306) at half cycle %0d", h); end
        end
        if (nd_dbg[307] !== gold[38][3]) begin
          nerr[307] = nerr[307] + 1; eh = eh + 1; if (firsth[307] < 0) begin firsth[307] = h; $fwrite(fbits, "%0d,%0d\n", h, 307); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 307; $display("  first mismatch node  (307) at half cycle %0d", h); end
        end
        if (nd_dbg[308] !== gold[38][4]) begin
          nerr[308] = nerr[308] + 1; eh = eh + 1; if (firsth[308] < 0) begin firsth[308] = h; $fwrite(fbits, "%0d,%0d\n", h, 308); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 308; $display("  first mismatch node #(AxB)4 (308) at half cycle %0d", h); end
        end
        if (nd_dbg[309] !== gold[38][5]) begin
          nerr[309] = nerr[309] + 1; eh = eh + 1; if (firsth[309] < 0) begin firsth[309] = h; $fwrite(fbits, "%0d,%0d\n", h, 309); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 309; $display("  first mismatch node op-T2-jmp-abs (309) at half cycle %0d", h); end
        end
        if (nd_dbg[310] !== gold[38][6]) begin
          nerr[310] = nerr[310] + 1; eh = eh + 1; if (firsth[310] < 0) begin firsth[310] = h; $fwrite(fbits, "%0d,%0d\n", h, 310); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 310; $display("  first mismatch node n_310 (310) at half cycle %0d", h); end
        end
        if (nd_dbg[311] !== gold[38][7]) begin
          nerr[311] = nerr[311] + 1; eh = eh + 1; if (firsth[311] < 0) begin firsth[311] = h; $fwrite(fbits, "%0d,%0d\n", h, 311); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 311; $display("  first mismatch node n_311 (311) at half cycle %0d", h); end
        end
        if (nd_dbg[312] !== gold[39][0]) begin
          nerr[312] = nerr[312] + 1; eh = eh + 1; if (firsth[312] < 0) begin firsth[312] = h; $fwrite(fbits, "%0d,%0d\n", h, 312); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 312; $display("  first mismatch node n_312 (312) at half cycle %0d", h); end
        end
        if (nd_dbg[314] !== gold[39][2]) begin
          nerr[314] = nerr[314] + 1; eh = eh + 1; if (firsth[314] < 0) begin firsth[314] = h; $fwrite(fbits, "%0d,%0d\n", h, 314); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 314; $display("  first mismatch node alu5 (314) at half cycle %0d", h); end
        end
        if (nd_dbg[315] !== gold[39][3]) begin
          nerr[315] = nerr[315] + 1; eh = eh + 1; if (firsth[315] < 0) begin firsth[315] = h; $fwrite(fbits, "%0d,%0d\n", h, 315); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 315; $display("  first mismatch node adh3 (315) at half cycle %0d", h); end
        end
        if (nd_dbg[316] !== gold[39][4]) begin
          nerr[316] = nerr[316] + 1; eh = eh + 1; if (firsth[316] < 0) begin firsth[316] = h; $fwrite(fbits, "%0d,%0d\n", h, 316); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 316; $display("  first mismatch node n_316 (316) at half cycle %0d", h); end
        end
        if (nd_dbg[317] !== gold[39][5]) begin
          nerr[317] = nerr[317] + 1; eh = eh + 1; if (firsth[317] < 0) begin firsth[317] = h; $fwrite(fbits, "%0d,%0d\n", h, 317); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 317; $display("  first mismatch node n_317 (317) at half cycle %0d", h); end
        end
        if (nd_dbg[318] !== gold[39][6]) begin
          nerr[318] = nerr[318] + 1; eh = eh + 1; if (firsth[318] < 0) begin firsth[318] = h; $fwrite(fbits, "%0d,%0d\n", h, 318); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 318; $display("  first mismatch node  (318) at half cycle %0d", h); end
        end
        if (nd_dbg[319] !== gold[39][7]) begin
          nerr[319] = nerr[319] + 1; eh = eh + 1; if (firsth[319] < 0) begin firsth[319] = h; $fwrite(fbits, "%0d,%0d\n", h, 319); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 319; $display("  first mismatch node n_319 (319) at half cycle %0d", h); end
        end
        if (nd_dbg[320] !== gold[40][0]) begin
          nerr[320] = nerr[320] + 1; eh = eh + 1; if (firsth[320] < 0) begin firsth[320] = h; $fwrite(fbits, "%0d,%0d\n", h, 320); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 320; $display("  first mismatch node  (320) at half cycle %0d", h); end
        end
        if (nd_dbg[321] !== gold[40][1]) begin
          nerr[321] = nerr[321] + 1; eh = eh + 1; if (firsth[321] < 0) begin firsth[321] = h; $fwrite(fbits, "%0d,%0d\n", h, 321); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 321; $display("  first mismatch node n_321 (321) at half cycle %0d", h); end
        end
        if (nd_dbg[322] !== gold[40][2]) begin
          nerr[322] = nerr[322] + 1; eh = eh + 1; if (firsth[322] < 0) begin firsth[322] = h; $fwrite(fbits, "%0d,%0d\n", h, 322); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 322; $display("  first mismatch node n_322 (322) at half cycle %0d", h); end
        end
        if (nd_dbg[323] !== gold[40][3]) begin
          nerr[323] = nerr[323] + 1; eh = eh + 1; if (firsth[323] < 0) begin firsth[323] = h; $fwrite(fbits, "%0d,%0d\n", h, 323); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 323; $display("  first mismatch node n_323 (323) at half cycle %0d", h); end
        end
        if (nd_dbg[324] !== gold[40][4]) begin
          nerr[324] = nerr[324] + 1; eh = eh + 1; if (firsth[324] < 0) begin firsth[324] = h; $fwrite(fbits, "%0d,%0d\n", h, 324); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 324; $display("  first mismatch node op-inc/nop (324) at half cycle %0d", h); end
        end
        if (nd_dbg[325] !== gold[40][5]) begin
          nerr[325] = nerr[325] + 1; eh = eh + 1; if (firsth[325] < 0) begin firsth[325] = h; $fwrite(fbits, "%0d,%0d\n", h, 325); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 325; $display("  first mismatch node dpc1_SBY (325) at half cycle %0d", h); end
        end
        if (nd_dbg[326] !== gold[40][6]) begin
          nerr[326] = nerr[326] + 1; eh = eh + 1; if (firsth[326] < 0) begin firsth[326] = h; $fwrite(fbits, "%0d,%0d\n", h, 326); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 326; $display("  first mismatch node n_326 (326) at half cycle %0d", h); end
        end
        if (nd_dbg[327] !== gold[40][7]) begin
          nerr[327] = nerr[327] + 1; eh = eh + 1; if (firsth[327] < 0) begin firsth[327] = h; $fwrite(fbits, "%0d,%0d\n", h, 327); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 327; $display("  first mismatch node n_327 (327) at half cycle %0d", h); end
        end
        if (nd_dbg[328] !== gold[41][0]) begin
          nerr[328] = nerr[328] + 1; eh = eh + 1; if (firsth[328] < 0) begin firsth[328] = h; $fwrite(fbits, "%0d,%0d\n", h, 328); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 328; $display("  first mismatch node ir0 (328) at half cycle %0d", h); end
        end
        if (nd_dbg[329] !== gold[41][1]) begin
          nerr[329] = nerr[329] + 1; eh = eh + 1; if (firsth[329] < 0) begin firsth[329] = h; $fwrite(fbits, "%0d,%0d\n", h, 329); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 329; $display("  first mismatch node  (329) at half cycle %0d", h); end
        end
        if (nd_dbg[330] !== gold[41][2]) begin
          nerr[330] = nerr[330] + 1; eh = eh + 1; if (firsth[330] < 0) begin firsth[330] = h; $fwrite(fbits, "%0d,%0d\n", h, 330); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 330; $display("  first mismatch node n_330 (330) at half cycle %0d", h); end
        end
        if (nd_dbg[331] !== gold[41][3]) begin
          nerr[331] = nerr[331] + 1; eh = eh + 1; if (firsth[331] < 0) begin firsth[331] = h; $fwrite(fbits, "%0d,%0d\n", h, 331); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 331; $display("  first mismatch node alu6 (331) at half cycle %0d", h); end
        end
        if (nd_dbg[332] !== gold[41][4]) begin
          nerr[332] = nerr[332] + 1; eh = eh + 1; if (firsth[332] < 0) begin firsth[332] = h; $fwrite(fbits, "%0d,%0d\n", h, 332); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 332; $display("  first mismatch node n_332 (332) at half cycle %0d", h); end
        end
        if (nd_dbg[333] !== gold[41][5]) begin
          nerr[333] = nerr[333] + 1; eh = eh + 1; if (firsth[333] < 0) begin firsth[333] = h; $fwrite(fbits, "%0d,%0d\n", h, 333); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 333; $display("  first mismatch node DC78 (333) at half cycle %0d", h); end
        end
        if (nd_dbg[334] !== gold[41][6]) begin
          nerr[334] = nerr[334] + 1; eh = eh + 1; if (firsth[334] < 0) begin firsth[334] = h; $fwrite(fbits, "%0d,%0d\n", h, 334); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 334; $display("  first mismatch node  (334) at half cycle %0d", h); end
        end
        if (nd_dbg[335] !== gold[41][7]) begin
          nerr[335] = nerr[335] + 1; eh = eh + 1; if (firsth[335] < 0) begin firsth[335] = h; $fwrite(fbits, "%0d,%0d\n", h, 335); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 335; $display("  first mismatch node  (335) at half cycle %0d", h); end
        end
        if (nd_dbg[336] !== gold[42][0]) begin
          nerr[336] = nerr[336] + 1; eh = eh + 1; if (firsth[336] < 0) begin firsth[336] = h; $fwrite(fbits, "%0d,%0d\n", h, 336); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 336; $display("  first mismatch node #A.B6 (336) at half cycle %0d", h); end
        end
        if (nd_dbg[337] !== gold[42][1]) begin
          nerr[337] = nerr[337] + 1; eh = eh + 1; if (firsth[337] < 0) begin firsth[337] = h; $fwrite(fbits, "%0d,%0d\n", h, 337); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 337; $display("  first mismatch node ir6 (337) at half cycle %0d", h); end
        end
        if (nd_dbg[338] !== gold[42][2]) begin
          nerr[338] = nerr[338] + 1; eh = eh + 1; if (firsth[338] < 0) begin firsth[338] = h; $fwrite(fbits, "%0d,%0d\n", h, 338); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 338; $display("  first mismatch node pipeUNK08 (338) at half cycle %0d", h); end
        end
        if (nd_dbg[339] !== gold[42][3]) begin
          nerr[339] = nerr[339] + 1; eh = eh + 1; if (firsth[339] < 0) begin firsth[339] = h; $fwrite(fbits, "%0d,%0d\n", h, 339); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 339; $display("  first mismatch node n_339 (339) at half cycle %0d", h); end
        end
        if (nd_dbg[340] !== gold[42][4]) begin
          nerr[340] = nerr[340] + 1; eh = eh + 1; if (firsth[340] < 0) begin firsth[340] = h; $fwrite(fbits, "%0d,%0d\n", h, 340); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 340; $display("  first mismatch node n_340 (340) at half cycle %0d", h); end
        end
        if (nd_dbg[341] !== gold[42][5]) begin
          nerr[341] = nerr[341] + 1; eh = eh + 1; if (firsth[341] < 0) begin firsth[341] = h; $fwrite(fbits, "%0d,%0d\n", h, 341); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 341; $display("  first mismatch node op-T4 (341) at half cycle %0d", h); end
        end
        if (nd_dbg[342] !== gold[42][6]) begin
          nerr[342] = nerr[342] + 1; eh = eh + 1; if (firsth[342] < 0) begin firsth[342] = h; $fwrite(fbits, "%0d,%0d\n", h, 342); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 342; $display("  first mismatch node x-op-T3-ind-y (342) at half cycle %0d", h); end
        end
        if (nd_dbg[343] !== gold[42][7]) begin
          nerr[343] = nerr[343] + 1; eh = eh + 1; if (firsth[343] < 0) begin firsth[343] = h; $fwrite(fbits, "%0d,%0d\n", h, 343); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 343; $display("  first mismatch node n_343 (343) at half cycle %0d", h); end
        end
        if (nd_dbg[344] !== gold[43][0]) begin
          nerr[344] = nerr[344] + 1; eh = eh + 1; if (firsth[344] < 0) begin firsth[344] = h; $fwrite(fbits, "%0d,%0d\n", h, 344); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 344; $display("  first mismatch node n_344 (344) at half cycle %0d", h); end
        end
        if (nd_dbg[345] !== gold[43][1]) begin
          nerr[345] = nerr[345] + 1; eh = eh + 1; if (firsth[345] < 0) begin firsth[345] = h; $fwrite(fbits, "%0d,%0d\n", h, 345); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 345; $display("  first mismatch node n_345 (345) at half cycle %0d", h); end
        end
        if (nd_dbg[346] !== gold[43][2]) begin
          nerr[346] = nerr[346] + 1; eh = eh + 1; if (firsth[346] < 0) begin firsth[346] = h; $fwrite(fbits, "%0d,%0d\n", h, 346); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 346; $display("  first mismatch node n_346 (346) at half cycle %0d", h); end
        end
        if (nd_dbg[347] !== gold[43][3]) begin
          nerr[347] = nerr[347] + 1; eh = eh + 1; if (firsth[347] < 0) begin firsth[347] = h; $fwrite(fbits, "%0d,%0d\n", h, 347); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 347; $display("  first mismatch node  (347) at half cycle %0d", h); end
        end
        if (nd_dbg[348] !== gold[43][4]) begin
          nerr[348] = nerr[348] + 1; eh = eh + 1; if (firsth[348] < 0) begin firsth[348] = h; $fwrite(fbits, "%0d,%0d\n", h, 348); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 348; $display("  first mismatch node p3 (348) at half cycle %0d", h); end
        end
        if (nd_dbg[349] !== gold[43][5]) begin
          nerr[349] = nerr[349] + 1; eh = eh + 1; if (firsth[349] < 0) begin firsth[349] = h; $fwrite(fbits, "%0d,%0d\n", h, 349); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 349; $display("  first mismatch node ab13 (349) at half cycle %0d", h); end
        end
        if (nd_dbg[350] !== gold[43][6]) begin
          nerr[350] = nerr[350] + 1; eh = eh + 1; if (firsth[350] < 0) begin firsth[350] = h; $fwrite(fbits, "%0d,%0d\n", h, 350); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 350; $display("  first mismatch node #A.B3 (350) at half cycle %0d", h); end
        end
        if (nd_dbg[351] !== gold[43][7]) begin
          nerr[351] = nerr[351] + 1; eh = eh + 1; if (firsth[351] < 0) begin firsth[351] = h; $fwrite(fbits, "%0d,%0d\n", h, 351); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 351; $display("  first mismatch node  (351) at half cycle %0d", h); end
        end
        if (nd_dbg[352] !== gold[44][0]) begin
          nerr[352] = nerr[352] + 1; eh = eh + 1; if (firsth[352] < 0) begin firsth[352] = h; $fwrite(fbits, "%0d,%0d\n", h, 352); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 352; $display("  first mismatch node op-T4-brk (352) at half cycle %0d", h); end
        end
        if (nd_dbg[353] !== gold[44][1]) begin
          nerr[353] = nerr[353] + 1; eh = eh + 1; if (firsth[353] < 0) begin firsth[353] = h; $fwrite(fbits, "%0d,%0d\n", h, 353); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 353; $display("  first mismatch node RnWstretched (353) at half cycle %0d", h); end
        end
        if (nd_dbg[354] !== gold[44][2]) begin
          nerr[354] = nerr[354] + 1; eh = eh + 1; if (firsth[354] < 0) begin firsth[354] = h; $fwrite(fbits, "%0d,%0d\n", h, 354); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 354; $display("  first mismatch node op-T4-abs-idx (354) at half cycle %0d", h); end
        end
        if (nd_dbg[355] !== gold[44][3]) begin
          nerr[355] = nerr[355] + 1; eh = eh + 1; if (firsth[355] < 0) begin firsth[355] = h; $fwrite(fbits, "%0d,%0d\n", h, 355); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 355; $display("  first mismatch node n_355 (355) at half cycle %0d", h); end
        end
        if (nd_dbg[356] !== gold[44][4]) begin
          nerr[356] = nerr[356] + 1; eh = eh + 1; if (firsth[356] < 0) begin firsth[356] = h; $fwrite(fbits, "%0d,%0d\n", h, 356); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 356; $display("  first mismatch node n_356 (356) at half cycle %0d", h); end
        end
        if (nd_dbg[357] !== gold[44][5]) begin
          nerr[357] = nerr[357] + 1; eh = eh + 1; if (firsth[357] < 0) begin firsth[357] = h; $fwrite(fbits, "%0d,%0d\n", h, 357); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 357; $display("  first mismatch node pipeVectorA0 (357) at half cycle %0d", h); end
        end
        if (nd_dbg[358] !== gold[44][6]) begin
          nerr[358] = nerr[358] + 1; eh = eh + 1; if (firsth[358] < 0) begin firsth[358] = h; $fwrite(fbits, "%0d,%0d\n", h, 358); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 358; $display("  first mismatch node n_358 (358) at half cycle %0d", h); end
        end
        if (nd_dbg[359] !== gold[44][7]) begin
          nerr[359] = nerr[359] + 1; eh = eh + 1; if (firsth[359] < 0) begin firsth[359] = h; $fwrite(fbits, "%0d,%0d\n", h, 359); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 359; $display("  first mismatch node n_359 (359) at half cycle %0d", h); end
        end
        if (nd_dbg[362] !== gold[45][2]) begin
          nerr[362] = nerr[362] + 1; eh = eh + 1; if (firsth[362] < 0) begin firsth[362] = h; $fwrite(fbits, "%0d,%0d\n", h, 362); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 362; $display("  first mismatch node dpc14_SRS (362) at half cycle %0d", h); end
        end
        if (nd_dbg[363] !== gold[45][3]) begin
          nerr[363] = nerr[363] + 1; eh = eh + 1; if (firsth[363] < 0) begin firsth[363] = h; $fwrite(fbits, "%0d,%0d\n", h, 363); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 363; $display("  first mismatch node  (363) at half cycle %0d", h); end
        end
        if (nd_dbg[364] !== gold[45][4]) begin
          nerr[364] = nerr[364] + 1; eh = eh + 1; if (firsth[364] < 0) begin firsth[364] = h; $fwrite(fbits, "%0d,%0d\n", h, 364); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 364; $display("  first mismatch node #ABL4 (364) at half cycle %0d", h); end
        end
        if (nd_dbg[365] !== gold[45][5]) begin
          nerr[365] = nerr[365] + 1; eh = eh + 1; if (firsth[365] < 0) begin firsth[365] = h; $fwrite(fbits, "%0d,%0d\n", h, 365); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 365; $display("  first mismatch node PD-0xx0xx0x (365) at half cycle %0d", h); end
        end
        if (nd_dbg[366] !== gold[45][6]) begin
          nerr[366] = nerr[366] + 1; eh = eh + 1; if (firsth[366] < 0) begin firsth[366] = h; $fwrite(fbits, "%0d,%0d\n", h, 366); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 366; $display("  first mismatch node  (366) at half cycle %0d", h); end
        end
        if (nd_dbg[367] !== gold[45][7]) begin
          nerr[367] = nerr[367] + 1; eh = eh + 1; if (firsth[367] < 0) begin firsth[367] = h; $fwrite(fbits, "%0d,%0d\n", h, 367); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 367; $display("  first mismatch node n_367 (367) at half cycle %0d", h); end
        end
        if (nd_dbg[368] !== gold[46][0]) begin
          nerr[368] = nerr[368] + 1; eh = eh + 1; if (firsth[368] < 0) begin firsth[368] = h; $fwrite(fbits, "%0d,%0d\n", h, 368); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 368; $display("  first mismatch node  (368) at half cycle %0d", h); end
        end
        if (nd_dbg[370] !== gold[46][2]) begin
          nerr[370] = nerr[370] + 1; eh = eh + 1; if (firsth[370] < 0) begin firsth[370] = h; $fwrite(fbits, "%0d,%0d\n", h, 370); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 370; $display("  first mismatch node op-T5-brk (370) at half cycle %0d", h); end
        end
        if (nd_dbg[371] !== gold[46][3]) begin
          nerr[371] = nerr[371] + 1; eh = eh + 1; if (firsth[371] < 0) begin firsth[371] = h; $fwrite(fbits, "%0d,%0d\n", h, 371); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 371; $display("  first mismatch node #(AxBxC)0 (371) at half cycle %0d", h); end
        end
        if (nd_dbg[372] !== gold[46][4]) begin
          nerr[372] = nerr[372] + 1; eh = eh + 1; if (firsth[372] < 0) begin firsth[372] = h; $fwrite(fbits, "%0d,%0d\n", h, 372); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 372; $display("  first mismatch node  (372) at half cycle %0d", h); end
        end
        if (nd_dbg[373] !== gold[46][5]) begin
          nerr[373] = nerr[373] + 1; eh = eh + 1; if (firsth[373] < 0) begin firsth[373] = h; $fwrite(fbits, "%0d,%0d\n", h, 373); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 373; $display("  first mismatch node n_373 (373) at half cycle %0d", h); end
        end
        if (nd_dbg[374] !== gold[46][6]) begin
          nerr[374] = nerr[374] + 1; eh = eh + 1; if (firsth[374] < 0) begin firsth[374] = h; $fwrite(fbits, "%0d,%0d\n", h, 374); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 374; $display("  first mismatch node  (374) at half cycle %0d", h); end
        end
        if (nd_dbg[376] !== gold[47][0]) begin
          nerr[376] = nerr[376] + 1; eh = eh + 1; if (firsth[376] < 0) begin firsth[376] = h; $fwrite(fbits, "%0d,%0d\n", h, 376); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 376; $display("  first mismatch node abl1 (376) at half cycle %0d", h); end
        end
        if (nd_dbg[377] !== gold[47][1]) begin
          nerr[377] = nerr[377] + 1; eh = eh + 1; if (firsth[377] < 0) begin firsth[377] = h; $fwrite(fbits, "%0d,%0d\n", h, 377); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 377; $display("  first mismatch node pcl6 (377) at half cycle %0d", h); end
        end
        if (nd_dbg[378] !== gold[47][2]) begin
          nerr[378] = nerr[378] + 1; eh = eh + 1; if (firsth[378] < 0) begin firsth[378] = h; $fwrite(fbits, "%0d,%0d\n", h, 378); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 378; $display("  first mismatch node n_378 (378) at half cycle %0d", h); end
        end
        if (nd_dbg[379] !== gold[47][3]) begin
          nerr[379] = nerr[379] + 1; eh = eh + 1; if (firsth[379] < 0) begin firsth[379] = h; $fwrite(fbits, "%0d,%0d\n", h, 379); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 379; $display("  first mismatch node dpc36_#IPC (379) at half cycle %0d", h); end
        end
        if (nd_dbg[380] !== gold[47][4]) begin
          nerr[380] = nerr[380] + 1; eh = eh + 1; if (firsth[380] < 0) begin firsth[380] = h; $fwrite(fbits, "%0d,%0d\n", h, 380); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 380; $display("  first mismatch node n_380 (380) at half cycle %0d", h); end
        end
        if (nd_dbg[381] !== gold[47][5]) begin
          nerr[381] = nerr[381] + 1; eh = eh + 1; if (firsth[381] < 0) begin firsth[381] = h; $fwrite(fbits, "%0d,%0d\n", h, 381); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 381; $display("  first mismatch node n_381 (381) at half cycle %0d", h); end
        end
        if (nd_dbg[382] !== gold[47][6]) begin
          nerr[382] = nerr[382] + 1; eh = eh + 1; if (firsth[382] < 0) begin firsth[382] = h; $fwrite(fbits, "%0d,%0d\n", h, 382); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 382; $display("  first mismatch node op-T0-iny/dey (382) at half cycle %0d", h); end
        end
        if (nd_dbg[383] !== gold[47][7]) begin
          nerr[383] = nerr[383] + 1; eh = eh + 1; if (firsth[383] < 0) begin firsth[383] = h; $fwrite(fbits, "%0d,%0d\n", h, 383); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 383; $display("  first mismatch node  (383) at half cycle %0d", h); end
        end
        if (nd_dbg[384] !== gold[48][0]) begin
          nerr[384] = nerr[384] + 1; eh = eh + 1; if (firsth[384] < 0) begin firsth[384] = h; $fwrite(fbits, "%0d,%0d\n", h, 384); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 384; $display("  first mismatch node  (384) at half cycle %0d", h); end
        end
        if (nd_dbg[385] !== gold[48][1]) begin
          nerr[385] = nerr[385] + 1; eh = eh + 1; if (firsth[385] < 0) begin firsth[385] = h; $fwrite(fbits, "%0d,%0d\n", h, 385); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 385; $display("  first mismatch node n_385 (385) at half cycle %0d", h); end
        end
        if (nd_dbg[386] !== gold[48][2]) begin
          nerr[386] = nerr[386] + 1; eh = eh + 1; if (firsth[386] < 0) begin firsth[386] = h; $fwrite(fbits, "%0d,%0d\n", h, 386); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 386; $display("  first mismatch node  (386) at half cycle %0d", h); end
        end
        if (nd_dbg[387] !== gold[48][3]) begin
          nerr[387] = nerr[387] + 1; eh = eh + 1; if (firsth[387] < 0) begin firsth[387] = h; $fwrite(fbits, "%0d,%0d\n", h, 387); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 387; $display("  first mismatch node n_387 (387) at half cycle %0d", h); end
        end
        if (nd_dbg[388] !== gold[48][4]) begin
          nerr[388] = nerr[388] + 1; eh = eh + 1; if (firsth[388] < 0) begin firsth[388] = h; $fwrite(fbits, "%0d,%0d\n", h, 388); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 388; $display("  first mismatch node n_388 (388) at half cycle %0d", h); end
        end
        if (nd_dbg[389] !== gold[48][5]) begin
          nerr[389] = nerr[389] + 1; eh = eh + 1; if (firsth[389] < 0) begin firsth[389] = h; $fwrite(fbits, "%0d,%0d\n", h, 389); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 389; $display("  first mismatch node n_389 (389) at half cycle %0d", h); end
        end
        if (nd_dbg[390] !== gold[48][6]) begin
          nerr[390] = nerr[390] + 1; eh = eh + 1; if (firsth[390] < 0) begin firsth[390] = h; $fwrite(fbits, "%0d,%0d\n", h, 390); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 390; $display("  first mismatch node  (390) at half cycle %0d", h); end
        end
        if (nd_dbg[391] !== gold[48][7]) begin
          nerr[391] = nerr[391] + 1; eh = eh + 1; if (firsth[391] < 0) begin firsth[391] = h; $fwrite(fbits, "%0d,%0d\n", h, 391); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 391; $display("  first mismatch node idl7 (391) at half cycle %0d", h); end
        end
        if (nd_dbg[392] !== gold[49][0]) begin
          nerr[392] = nerr[392] + 1; eh = eh + 1; if (firsth[392] < 0) begin firsth[392] = h; $fwrite(fbits, "%0d,%0d\n", h, 392); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 392; $display("  first mismatch node n_392 (392) at half cycle %0d", h); end
        end
        if (nd_dbg[393] !== gold[49][1]) begin
          nerr[393] = nerr[393] + 1; eh = eh + 1; if (firsth[393] < 0) begin firsth[393] = h; $fwrite(fbits, "%0d,%0d\n", h, 393); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 393; $display("  first mismatch node n_393 (393) at half cycle %0d", h); end
        end
        if (nd_dbg[394] !== gold[49][2]) begin
          nerr[394] = nerr[394] + 1; eh = eh + 1; if (firsth[394] < 0) begin firsth[394] = h; $fwrite(fbits, "%0d,%0d\n", h, 394); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 394; $display("  first mismatch node notalu0 (394) at half cycle %0d", h); end
        end
        if (nd_dbg[395] !== gold[49][3]) begin
          nerr[395] = nerr[395] + 1; eh = eh + 1; if (firsth[395] < 0) begin firsth[395] = h; $fwrite(fbits, "%0d,%0d\n", h, 395); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 395; $display("  first mismatch node n_395 (395) at half cycle %0d", h); end
        end
        if (nd_dbg[396] !== gold[49][4]) begin
          nerr[396] = nerr[396] + 1; eh = eh + 1; if (firsth[396] < 0) begin firsth[396] = h; $fwrite(fbits, "%0d,%0d\n", h, 396); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 396; $display("  first mismatch node n_396 (396) at half cycle %0d", h); end
        end
        if (nd_dbg[397] !== gold[49][5]) begin
          nerr[397] = nerr[397] + 1; eh = eh + 1; if (firsth[397] < 0) begin firsth[397] = h; $fwrite(fbits, "%0d,%0d\n", h, 397); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 397; $display("  first mismatch node n_397 (397) at half cycle %0d", h); end
        end
        if (nd_dbg[398] !== gold[49][6]) begin
          nerr[398] = nerr[398] + 1; eh = eh + 1; if (firsth[398] < 0) begin firsth[398] = h; $fwrite(fbits, "%0d,%0d\n", h, 398); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 398; $display("  first mismatch node n_398 (398) at half cycle %0d", h); end
        end
        if (nd_dbg[399] !== gold[49][7]) begin
          nerr[399] = nerr[399] + 1; eh = eh + 1; if (firsth[399] < 0) begin firsth[399] = h; $fwrite(fbits, "%0d,%0d\n", h, 399); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 399; $display("  first mismatch node ab11 (399) at half cycle %0d", h); end
        end
        if (nd_dbg[400] !== gold[50][0]) begin
          nerr[400] = nerr[400] + 1; eh = eh + 1; if (firsth[400] < 0) begin firsth[400] = h; $fwrite(fbits, "%0d,%0d\n", h, 400); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 400; $display("  first mismatch node n_400 (400) at half cycle %0d", h); end
        end
        if (nd_dbg[401] !== gold[50][1]) begin
          nerr[401] = nerr[401] + 1; eh = eh + 1; if (firsth[401] < 0) begin firsth[401] = h; $fwrite(fbits, "%0d,%0d\n", h, 401); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 401; $display("  first mismatch node alu0 (401) at half cycle %0d", h); end
        end
        if (nd_dbg[402] !== gold[50][2]) begin
          nerr[402] = nerr[402] + 1; eh = eh + 1; if (firsth[402] < 0) begin firsth[402] = h; $fwrite(fbits, "%0d,%0d\n", h, 402); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 402; $display("  first mismatch node n_402 (402) at half cycle %0d", h); end
        end
        if (nd_dbg[403] !== gold[50][3]) begin
          nerr[403] = nerr[403] + 1; eh = eh + 1; if (firsth[403] < 0) begin firsth[403] = h; $fwrite(fbits, "%0d,%0d\n", h, 403); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 403; $display("  first mismatch node op-T0-ora (403) at half cycle %0d", h); end
        end
        if (nd_dbg[404] !== gold[50][4]) begin
          nerr[404] = nerr[404] + 1; eh = eh + 1; if (firsth[404] < 0) begin firsth[404] = h; $fwrite(fbits, "%0d,%0d\n", h, 404); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 404; $display("  first mismatch node #(A+B)4 (404) at half cycle %0d", h); end
        end
        if (nd_dbg[407] !== gold[50][7]) begin
          nerr[407] = nerr[407] + 1; eh = eh + 1; if (firsth[407] < 0) begin firsth[407] = h; $fwrite(fbits, "%0d,%0d\n", h, 407); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 407; $display("  first mismatch node adh0 (407) at half cycle %0d", h); end
        end
        if (nd_dbg[408] !== gold[51][0]) begin
          nerr[408] = nerr[408] + 1; eh = eh + 1; if (firsth[408] < 0) begin firsth[408] = h; $fwrite(fbits, "%0d,%0d\n", h, 408); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 408; $display("  first mismatch node n_408 (408) at half cycle %0d", h); end
        end
        if (nd_dbg[409] !== gold[51][1]) begin
          nerr[409] = nerr[409] + 1; eh = eh + 1; if (firsth[409] < 0) begin firsth[409] = h; $fwrite(fbits, "%0d,%0d\n", h, 409); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 409; $display("  first mismatch node n_409 (409) at half cycle %0d", h); end
        end
        if (nd_dbg[410] !== gold[51][2]) begin
          nerr[410] = nerr[410] + 1; eh = eh + 1; if (firsth[410] < 0) begin firsth[410] = h; $fwrite(fbits, "%0d,%0d\n", h, 410); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 410; $display("  first mismatch node n_410 (410) at half cycle %0d", h); end
        end
        if (nd_dbg[411] !== gold[51][3]) begin
          nerr[411] = nerr[411] + 1; eh = eh + 1; if (firsth[411] < 0) begin firsth[411] = h; $fwrite(fbits, "%0d,%0d\n", h, 411); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 411; $display("  first mismatch node  (411) at half cycle %0d", h); end
        end
        if (nd_dbg[412] !== gold[51][4]) begin
          nerr[412] = nerr[412] + 1; eh = eh + 1; if (firsth[412] < 0) begin firsth[412] = h; $fwrite(fbits, "%0d,%0d\n", h, 412); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 412; $display("  first mismatch node notalucout (412) at half cycle %0d", h); end
        end
        if (nd_dbg[413] !== gold[51][5]) begin
          nerr[413] = nerr[413] + 1; eh = eh + 1; if (firsth[413] < 0) begin firsth[413] = h; $fwrite(fbits, "%0d,%0d\n", h, 413); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 413; $display("  first mismatch node adl0 (413) at half cycle %0d", h); end
        end
        if (nd_dbg[414] !== gold[51][6]) begin
          nerr[414] = nerr[414] + 1; eh = eh + 1; if (firsth[414] < 0) begin firsth[414] = h; $fwrite(fbits, "%0d,%0d\n", h, 414); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 414; $display("  first mismatch node dpc40_ADLPCL (414) at half cycle %0d", h); end
        end
        if (nd_dbg[415] !== gold[51][7]) begin
          nerr[415] = nerr[415] + 1; eh = eh + 1; if (firsth[415] < 0) begin firsth[415] = h; $fwrite(fbits, "%0d,%0d\n", h, 415); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 415; $display("  first mismatch node n_415 (415) at half cycle %0d", h); end
        end
        if (nd_dbg[416] !== gold[52][0]) begin
          nerr[416] = nerr[416] + 1; eh = eh + 1; if (firsth[416] < 0) begin firsth[416] = h; $fwrite(fbits, "%0d,%0d\n", h, 416); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 416; $display("  first mismatch node n_416 (416) at half cycle %0d", h); end
        end
        if (nd_dbg[417] !== gold[52][1]) begin
          nerr[417] = nerr[417] + 1; eh = eh + 1; if (firsth[417] < 0) begin firsth[417] = h; $fwrite(fbits, "%0d,%0d\n", h, 417); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 417; $display("  first mismatch node n_417 (417) at half cycle %0d", h); end
        end
        if (nd_dbg[419] !== gold[52][3]) begin
          nerr[419] = nerr[419] + 1; eh = eh + 1; if (firsth[419] < 0) begin firsth[419] = h; $fwrite(fbits, "%0d,%0d\n", h, 419); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 419; $display("  first mismatch node  (419) at half cycle %0d", h); end
        end
        if (nd_dbg[420] !== gold[52][4]) begin
          nerr[420] = nerr[420] + 1; eh = eh + 1; if (firsth[420] < 0) begin firsth[420] = h; $fwrite(fbits, "%0d,%0d\n", h, 420); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 420; $display("  first mismatch node n_420 (420) at half cycle %0d", h); end
        end
        if (nd_dbg[421] !== gold[52][5]) begin
          nerr[421] = nerr[421] + 1; eh = eh + 1; if (firsth[421] < 0) begin firsth[421] = h; $fwrite(fbits, "%0d,%0d\n", h, 421); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 421; $display("  first mismatch node clk2out (421) at half cycle %0d", h); end
        end
        if (nd_dbg[422] !== gold[52][6]) begin
          nerr[422] = nerr[422] + 1; eh = eh + 1; if (firsth[422] < 0) begin firsth[422] = h; $fwrite(fbits, "%0d,%0d\n", h, 422); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 422; $display("  first mismatch node abh3 (422) at half cycle %0d", h); end
        end
        if (nd_dbg[423] !== gold[52][7]) begin
          nerr[423] = nerr[423] + 1; eh = eh + 1; if (firsth[423] < 0) begin firsth[423] = h; $fwrite(fbits, "%0d,%0d\n", h, 423); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 423; $display("  first mismatch node  (423) at half cycle %0d", h); end
        end
        if (nd_dbg[424] !== gold[53][0]) begin
          nerr[424] = nerr[424] + 1; eh = eh + 1; if (firsth[424] < 0) begin firsth[424] = h; $fwrite(fbits, "%0d,%0d\n", h, 424); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 424; $display("  first mismatch node n_424 (424) at half cycle %0d", h); end
        end
        if (nd_dbg[425] !== gold[53][1]) begin
          nerr[425] = nerr[425] + 1; eh = eh + 1; if (firsth[425] < 0) begin firsth[425] = h; $fwrite(fbits, "%0d,%0d\n", h, 425); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 425; $display("  first mismatch node AxB1 (425) at half cycle %0d", h); end
        end
        if (nd_dbg[426] !== gold[53][2]) begin
          nerr[426] = nerr[426] + 1; eh = eh + 1; if (firsth[426] < 0) begin firsth[426] = h; $fwrite(fbits, "%0d,%0d\n", h, 426); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 426; $display("  first mismatch node n_426 (426) at half cycle %0d", h); end
        end
        if (nd_dbg[427] !== gold[53][3]) begin
          nerr[427] = nerr[427] + 1; eh = eh + 1; if (firsth[427] < 0) begin firsth[427] = h; $fwrite(fbits, "%0d,%0d\n", h, 427); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 427; $display("  first mismatch node #C56 (427) at half cycle %0d", h); end
        end
        if (nd_dbg[428] !== gold[53][4]) begin
          nerr[428] = nerr[428] + 1; eh = eh + 1; if (firsth[428] < 0) begin firsth[428] = h; $fwrite(fbits, "%0d,%0d\n", h, 428); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 428; $display("  first mismatch node n_428 (428) at half cycle %0d", h); end
        end
        if (nd_dbg[429] !== gold[53][5]) begin
          nerr[429] = nerr[429] + 1; eh = eh + 1; if (firsth[429] < 0) begin firsth[429] = h; $fwrite(fbits, "%0d,%0d\n", h, 429); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 429; $display("  first mismatch node #ABH7 (429) at half cycle %0d", h); end
        end
        if (nd_dbg[430] !== gold[53][6]) begin
          nerr[430] = nerr[430] + 1; eh = eh + 1; if (firsth[430] < 0) begin firsth[430] = h; $fwrite(fbits, "%0d,%0d\n", h, 430); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 430; $display("  first mismatch node short-circuit-branch-add (430) at half cycle %0d", h); end
        end
        if (nd_dbg[431] !== gold[53][7]) begin
          nerr[431] = nerr[431] + 1; eh = eh + 1; if (firsth[431] < 0) begin firsth[431] = h; $fwrite(fbits, "%0d,%0d\n", h, 431); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 431; $display("  first mismatch node n_431 (431) at half cycle %0d", h); end
        end
        if (nd_dbg[432] !== gold[54][0]) begin
          nerr[432] = nerr[432] + 1; eh = eh + 1; if (firsth[432] < 0) begin firsth[432] = h; $fwrite(fbits, "%0d,%0d\n", h, 432); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 432; $display("  first mismatch node  (432) at half cycle %0d", h); end
        end
        if (nd_dbg[434] !== gold[54][2]) begin
          nerr[434] = nerr[434] + 1; eh = eh + 1; if (firsth[434] < 0) begin firsth[434] = h; $fwrite(fbits, "%0d,%0d\n", h, 434); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 434; $display("  first mismatch node op-rmw (434) at half cycle %0d", h); end
        end
        if (nd_dbg[435] !== gold[54][3]) begin
          nerr[435] = nerr[435] + 1; eh = eh + 1; if (firsth[435] < 0) begin firsth[435] = h; $fwrite(fbits, "%0d,%0d\n", h, 435); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 435; $display("  first mismatch node ab4 (435) at half cycle %0d", h); end
        end
        if (nd_dbg[436] !== gold[54][4]) begin
          nerr[436] = nerr[436] + 1; eh = eh + 1; if (firsth[436] < 0) begin firsth[436] = h; $fwrite(fbits, "%0d,%0d\n", h, 436); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 436; $display("  first mismatch node n_436 (436) at half cycle %0d", h); end
        end
        if (nd_dbg[437] !== gold[54][5]) begin
          nerr[437] = nerr[437] + 1; eh = eh + 1; if (firsth[437] < 0) begin firsth[437] = h; $fwrite(fbits, "%0d,%0d\n", h, 437); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 437; $display("  first mismatch node dpc10_ADLADD (437) at half cycle %0d", h); end
        end
        if (nd_dbg[438] !== gold[54][6]) begin
          nerr[438] = nerr[438] + 1; eh = eh + 1; if (firsth[438] < 0) begin firsth[438] = h; $fwrite(fbits, "%0d,%0d\n", h, 438); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 438; $display("  first mismatch node dpc38_PCLADL (438) at half cycle %0d", h); end
        end
        if (nd_dbg[439] !== gold[54][7]) begin
          nerr[439] = nerr[439] + 1; eh = eh + 1; if (firsth[439] < 0) begin firsth[439] = h; $fwrite(fbits, "%0d,%0d\n", h, 439); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 439; $display("  first mismatch node Pout3 (439) at half cycle %0d", h); end
        end
        if (nd_dbg[440] !== gold[55][0]) begin
          nerr[440] = nerr[440] + 1; eh = eh + 1; if (firsth[440] < 0) begin firsth[440] = h; $fwrite(fbits, "%0d,%0d\n", h, 440); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 440; $display("  first mismatch node n_440 (440) at half cycle %0d", h); end
        end
        if (nd_dbg[441] !== gold[55][1]) begin
          nerr[441] = nerr[441] + 1; eh = eh + 1; if (firsth[441] < 0) begin firsth[441] = h; $fwrite(fbits, "%0d,%0d\n", h, 441); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 441; $display("  first mismatch node  (441) at half cycle %0d", h); end
        end
        if (nd_dbg[442] !== gold[55][2]) begin
          nerr[442] = nerr[442] + 1; eh = eh + 1; if (firsth[442] < 0) begin firsth[442] = h; $fwrite(fbits, "%0d,%0d\n", h, 442); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 442; $display("  first mismatch node  (442) at half cycle %0d", h); end
        end
        if (nd_dbg[443] !== gold[55][3]) begin
          nerr[443] = nerr[443] + 1; eh = eh + 1; if (firsth[443] < 0) begin firsth[443] = h; $fwrite(fbits, "%0d,%0d\n", h, 443); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 443; $display("  first mismatch node pipeUNK06 (443) at half cycle %0d", h); end
        end
        if (nd_dbg[444] !== gold[55][4]) begin
          nerr[444] = nerr[444] + 1; eh = eh + 1; if (firsth[444] < 0) begin firsth[444] = h; $fwrite(fbits, "%0d,%0d\n", h, 444); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 444; $display("  first mismatch node dor3 (444) at half cycle %0d", h); end
        end
        if (nd_dbg[445] !== gold[55][5]) begin
          nerr[445] = nerr[445] + 1; eh = eh + 1; if (firsth[445] < 0) begin firsth[445] = h; $fwrite(fbits, "%0d,%0d\n", h, 445); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 445; $display("  first mismatch node n_445 (445) at half cycle %0d", h); end
        end
        if (nd_dbg[446] !== gold[55][6]) begin
          nerr[446] = nerr[446] + 1; eh = eh + 1; if (firsth[446] < 0) begin firsth[446] = h; $fwrite(fbits, "%0d,%0d\n", h, 446); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 446; $display("  first mismatch node op-T5-rti/rts (446) at half cycle %0d", h); end
        end
        if (nd_dbg[447] !== gold[55][7]) begin
          nerr[447] = nerr[447] + 1; eh = eh + 1; if (firsth[447] < 0) begin firsth[447] = h; $fwrite(fbits, "%0d,%0d\n", h, 447); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 447; $display("  first mismatch node x-op-T3-abs-idx (447) at half cycle %0d", h); end
        end
        if (nd_dbg[449] !== gold[56][1]) begin
          nerr[449] = nerr[449] + 1; eh = eh + 1; if (firsth[449] < 0) begin firsth[449] = h; $fwrite(fbits, "%0d,%0d\n", h, 449); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 449; $display("  first mismatch node pipephi2Reset0 (449) at half cycle %0d", h); end
        end
        if (nd_dbg[450] !== gold[56][2]) begin
          nerr[450] = nerr[450] + 1; eh = eh + 1; if (firsth[450] < 0) begin firsth[450] = h; $fwrite(fbits, "%0d,%0d\n", h, 450); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 450; $display("  first mismatch node dasb2 (450) at half cycle %0d", h); end
        end
        if (nd_dbg[451] !== gold[56][3]) begin
          nerr[451] = nerr[451] + 1; eh = eh + 1; if (firsth[451] < 0) begin firsth[451] = h; $fwrite(fbits, "%0d,%0d\n", h, 451); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 451; $display("  first mismatch node ab1 (451) at half cycle %0d", h); end
        end
        if (nd_dbg[452] !== gold[56][4]) begin
          nerr[452] = nerr[452] + 1; eh = eh + 1; if (firsth[452] < 0) begin firsth[452] = h; $fwrite(fbits, "%0d,%0d\n", h, 452); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 452; $display("  first mismatch node n_452 (452) at half cycle %0d", h); end
        end
        if (nd_dbg[453] !== gold[56][5]) begin
          nerr[453] = nerr[453] + 1; eh = eh + 1; if (firsth[453] < 0) begin firsth[453] = h; $fwrite(fbits, "%0d,%0d\n", h, 453); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 453; $display("  first mismatch node n_453 (453) at half cycle %0d", h); end
        end
        if (nd_dbg[454] !== gold[56][6]) begin
          nerr[454] = nerr[454] + 1; eh = eh + 1; if (firsth[454] < 0) begin firsth[454] = h; $fwrite(fbits, "%0d,%0d\n", h, 454); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 454; $display("  first mismatch node n_454 (454) at half cycle %0d", h); end
        end
        if (nd_dbg[455] !== gold[56][7]) begin
          nerr[455] = nerr[455] + 1; eh = eh + 1; if (firsth[455] < 0) begin firsth[455] = h; $fwrite(fbits, "%0d,%0d\n", h, 455); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 455; $display("  first mismatch node n_455 (455) at half cycle %0d", h); end
        end
        if (nd_dbg[456] !== gold[57][0]) begin
          nerr[456] = nerr[456] + 1; eh = eh + 1; if (firsth[456] < 0) begin firsth[456] = h; $fwrite(fbits, "%0d,%0d\n", h, 456); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 456; $display("  first mismatch node pipeUNK40 (456) at half cycle %0d", h); end
        end
        if (nd_dbg[457] !== gold[57][1]) begin
          nerr[457] = nerr[457] + 1; eh = eh + 1; if (firsth[457] < 0) begin firsth[457] = h; $fwrite(fbits, "%0d,%0d\n", h, 457); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 457; $display("  first mismatch node n_457 (457) at half cycle %0d", h); end
        end
        if (nd_dbg[458] !== gold[57][2]) begin
          nerr[458] = nerr[458] + 1; eh = eh + 1; if (firsth[458] < 0) begin firsth[458] = h; $fwrite(fbits, "%0d,%0d\n", h, 458); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 458; $display("  first mismatch node  (458) at half cycle %0d", h); end
        end
        if (nd_dbg[459] !== gold[57][3]) begin
          nerr[459] = nerr[459] + 1; eh = eh + 1; if (firsth[459] < 0) begin firsth[459] = h; $fwrite(fbits, "%0d,%0d\n", h, 459); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 459; $display("  first mismatch node n_459 (459) at half cycle %0d", h); end
        end
        if (nd_dbg[460] !== gold[57][4]) begin
          nerr[460] = nerr[460] + 1; eh = eh + 1; if (firsth[460] < 0) begin firsth[460] = h; $fwrite(fbits, "%0d,%0d\n", h, 460); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 460; $display("  first mismatch node n_460 (460) at half cycle %0d", h); end
        end
        if (nd_dbg[461] !== gold[57][5]) begin
          nerr[461] = nerr[461] + 1; eh = eh + 1; if (firsth[461] < 0) begin firsth[461] = h; $fwrite(fbits, "%0d,%0d\n", h, 461); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 461; $display("  first mismatch node x-op-T4-ind-y (461) at half cycle %0d", h); end
        end
        if (nd_dbg[462] !== gold[57][6]) begin
          nerr[462] = nerr[462] + 1; eh = eh + 1; if (firsth[462] < 0) begin firsth[462] = h; $fwrite(fbits, "%0d,%0d\n", h, 462); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 462; $display("  first mismatch node n_462 (462) at half cycle %0d", h); end
        end
        if (nd_dbg[463] !== gold[57][7]) begin
          nerr[463] = nerr[463] + 1; eh = eh + 1; if (firsth[463] < 0) begin firsth[463] = h; $fwrite(fbits, "%0d,%0d\n", h, 463); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 463; $display("  first mismatch node n_463 (463) at half cycle %0d", h); end
        end
        if (nd_dbg[464] !== gold[58][0]) begin
          nerr[464] = nerr[464] + 1; eh = eh + 1; if (firsth[464] < 0) begin firsth[464] = h; $fwrite(fbits, "%0d,%0d\n", h, 464); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 464; $display("  first mismatch node idl3 (464) at half cycle %0d", h); end
        end
        if (nd_dbg[465] !== gold[58][1]) begin
          nerr[465] = nerr[465] + 1; eh = eh + 1; if (firsth[465] < 0) begin firsth[465] = h; $fwrite(fbits, "%0d,%0d\n", h, 465); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 465; $display("  first mismatch node ##alucout (465) at half cycle %0d", h); end
        end
        if (nd_dbg[466] !== gold[58][2]) begin
          nerr[466] = nerr[466] + 1; eh = eh + 1; if (firsth[466] < 0) begin firsth[466] = h; $fwrite(fbits, "%0d,%0d\n", h, 466); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 466; $display("  first mismatch node n_466 (466) at half cycle %0d", h); end
        end
        if (nd_dbg[467] !== gold[58][3]) begin
          nerr[467] = nerr[467] + 1; eh = eh + 1; if (firsth[467] < 0) begin firsth[467] = h; $fwrite(fbits, "%0d,%0d\n", h, 467); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 467; $display("  first mismatch node  (467) at half cycle %0d", h); end
        end
        if (nd_dbg[468] !== gold[58][4]) begin
          nerr[468] = nerr[468] + 1; eh = eh + 1; if (firsth[468] < 0) begin firsth[468] = h; $fwrite(fbits, "%0d,%0d\n", h, 468); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 468; $display("  first mismatch node n_468 (468) at half cycle %0d", h); end
        end
        if (nd_dbg[470] !== gold[58][6]) begin
          nerr[470] = nerr[470] + 1; eh = eh + 1; if (firsth[470] < 0) begin firsth[470] = h; $fwrite(fbits, "%0d,%0d\n", h, 470); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 470; $display("  first mismatch node  (470) at half cycle %0d", h); end
        end
        if (nd_dbg[471] !== gold[58][7]) begin
          nerr[471] = nerr[471] + 1; eh = eh + 1; if (firsth[471] < 0) begin firsth[471] = h; $fwrite(fbits, "%0d,%0d\n", h, 471); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 471; $display("  first mismatch node n_471 (471) at half cycle %0d", h); end
        end
        if (nd_dbg[472] !== gold[59][0]) begin
          nerr[472] = nerr[472] + 1; eh = eh + 1; if (firsth[472] < 0) begin firsth[472] = h; $fwrite(fbits, "%0d,%0d\n", h, 472); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 472; $display("  first mismatch node n_472 (472) at half cycle %0d", h); end
        end
        if (nd_dbg[473] !== gold[59][1]) begin
          nerr[473] = nerr[473] + 1; eh = eh + 1; if (firsth[473] < 0) begin firsth[473] = h; $fwrite(fbits, "%0d,%0d\n", h, 473); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 473; $display("  first mismatch node n_473 (473) at half cycle %0d", h); end
        end
        if (nd_dbg[474] !== gold[59][2]) begin
          nerr[474] = nerr[474] + 1; eh = eh + 1; if (firsth[474] < 0) begin firsth[474] = h; $fwrite(fbits, "%0d,%0d\n", h, 474); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 474; $display("  first mismatch node n_474 (474) at half cycle %0d", h); end
        end
        if (nd_dbg[475] !== gold[59][3]) begin
          nerr[475] = nerr[475] + 1; eh = eh + 1; if (firsth[475] < 0) begin firsth[475] = h; $fwrite(fbits, "%0d,%0d\n", h, 475); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 475; $display("  first mismatch node n_475 (475) at half cycle %0d", h); end
        end
        if (nd_dbg[476] !== gold[59][4]) begin
          nerr[476] = nerr[476] + 1; eh = eh + 1; if (firsth[476] < 0) begin firsth[476] = h; $fwrite(fbits, "%0d,%0d\n", h, 476); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 476; $display("  first mismatch node n_476 (476) at half cycle %0d", h); end
        end
        if (nd_dbg[478] !== gold[59][6]) begin
          nerr[478] = nerr[478] + 1; eh = eh + 1; if (firsth[478] < 0) begin firsth[478] = h; $fwrite(fbits, "%0d,%0d\n", h, 478); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 478; $display("  first mismatch node  (478) at half cycle %0d", h); end
        end
        if (nd_dbg[479] !== gold[59][7]) begin
          nerr[479] = nerr[479] + 1; eh = eh + 1; if (firsth[479] < 0) begin firsth[479] = h; $fwrite(fbits, "%0d,%0d\n", h, 479); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 479; $display("  first mismatch node  (479) at half cycle %0d", h); end
        end
        if (nd_dbg[480] !== gold[60][0]) begin
          nerr[480] = nerr[480] + 1; eh = eh + 1; if (firsth[480] < 0) begin firsth[480] = h; $fwrite(fbits, "%0d,%0d\n", h, 480); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 480; $display("  first mismatch node n_480 (480) at half cycle %0d", h); end
        end
        if (nd_dbg[481] !== gold[60][1]) begin
          nerr[481] = nerr[481] + 1; eh = eh + 1; if (firsth[481] < 0) begin firsth[481] = h; $fwrite(fbits, "%0d,%0d\n", h, 481); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 481; $display("  first mismatch node pclp2 (481) at half cycle %0d", h); end
        end
        if (nd_dbg[482] !== gold[60][2]) begin
          nerr[482] = nerr[482] + 1; eh = eh + 1; if (firsth[482] < 0) begin firsth[482] = h; $fwrite(fbits, "%0d,%0d\n", h, 482); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 482; $display("  first mismatch node  (482) at half cycle %0d", h); end
        end
        if (nd_dbg[483] !== gold[60][3]) begin
          nerr[483] = nerr[483] + 1; eh = eh + 1; if (firsth[483] < 0) begin firsth[483] = h; $fwrite(fbits, "%0d,%0d\n", h, 483); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 483; $display("  first mismatch node adh5 (483) at half cycle %0d", h); end
        end
        if (nd_dbg[484] !== gold[60][4]) begin
          nerr[484] = nerr[484] + 1; eh = eh + 1; if (firsth[484] < 0) begin firsth[484] = h; $fwrite(fbits, "%0d,%0d\n", h, 484); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 484; $display("  first mismatch node n_484 (484) at half cycle %0d", h); end
        end
        if (nd_dbg[485] !== gold[60][5]) begin
          nerr[485] = nerr[485] + 1; eh = eh + 1; if (firsth[485] < 0) begin firsth[485] = h; $fwrite(fbits, "%0d,%0d\n", h, 485); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 485; $display("  first mismatch node notx4 (485) at half cycle %0d", h); end
        end
        if (nd_dbg[486] !== gold[60][6]) begin
          nerr[486] = nerr[486] + 1; eh = eh + 1; if (firsth[486] < 0) begin firsth[486] = h; $fwrite(fbits, "%0d,%0d\n", h, 486); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 486; $display("  first mismatch node #(AxBxC)5 (486) at half cycle %0d", h); end
        end
        if (nd_dbg[487] !== gold[60][7]) begin
          nerr[487] = nerr[487] + 1; eh = eh + 1; if (firsth[487] < 0) begin firsth[487] = h; $fwrite(fbits, "%0d,%0d\n", h, 487); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 487; $display("  first mismatch node op-T2-brk (487) at half cycle %0d", h); end
        end
        if (nd_dbg[488] !== gold[61][0]) begin
          nerr[488] = nerr[488] + 1; eh = eh + 1; if (firsth[488] < 0) begin firsth[488] = h; $fwrite(fbits, "%0d,%0d\n", h, 488); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 488; $display("  first mismatch node pclp0 (488) at half cycle %0d", h); end
        end
        if (nd_dbg[489] !== gold[61][1]) begin
          nerr[489] = nerr[489] + 1; eh = eh + 1; if (firsth[489] < 0) begin firsth[489] = h; $fwrite(fbits, "%0d,%0d\n", h, 489); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 489; $display("  first mismatch node abh7 (489) at half cycle %0d", h); end
        end
        if (nd_dbg[490] !== gold[61][2]) begin
          nerr[490] = nerr[490] + 1; eh = eh + 1; if (firsth[490] < 0) begin firsth[490] = h; $fwrite(fbits, "%0d,%0d\n", h, 490); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 490; $display("  first mismatch node  (490) at half cycle %0d", h); end
        end
        if (nd_dbg[491] !== gold[61][3]) begin
          nerr[491] = nerr[491] + 1; eh = eh + 1; if (firsth[491] < 0) begin firsth[491] = h; $fwrite(fbits, "%0d,%0d\n", h, 491); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 491; $display("  first mismatch node n_491 (491) at half cycle %0d", h); end
        end
        if (nd_dbg[492] !== gold[61][4]) begin
          nerr[492] = nerr[492] + 1; eh = eh + 1; if (firsth[492] < 0) begin firsth[492] = h; $fwrite(fbits, "%0d,%0d\n", h, 492); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 492; $display("  first mismatch node op-T4-ind-y (492) at half cycle %0d", h); end
        end
        if (nd_dbg[493] !== gold[61][5]) begin
          nerr[493] = nerr[493] + 1; eh = eh + 1; if (firsth[493] < 0) begin firsth[493] = h; $fwrite(fbits, "%0d,%0d\n", h, 493); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 493; $display("  first mismatch node idb7 (493) at half cycle %0d", h); end
        end
        if (nd_dbg[494] !== gold[61][6]) begin
          nerr[494] = nerr[494] + 1; eh = eh + 1; if (firsth[494] < 0) begin firsth[494] = h; $fwrite(fbits, "%0d,%0d\n", h, 494); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 494; $display("  first mismatch node n_494 (494) at half cycle %0d", h); end
        end
        if (nd_dbg[496] !== gold[62][0]) begin
          nerr[496] = nerr[496] + 1; eh = eh + 1; if (firsth[496] < 0) begin firsth[496] = h; $fwrite(fbits, "%0d,%0d\n", h, 496); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 496; $display("  first mismatch node  (496) at half cycle %0d", h); end
        end
        if (nd_dbg[497] !== gold[62][1]) begin
          nerr[497] = nerr[497] + 1; eh = eh + 1; if (firsth[497] < 0) begin firsth[497] = h; $fwrite(fbits, "%0d,%0d\n", h, 497); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 497; $display("  first mismatch node  (497) at half cycle %0d", h); end
        end
        if (nd_dbg[499] !== gold[62][3]) begin
          nerr[499] = nerr[499] + 1; eh = eh + 1; if (firsth[499] < 0) begin firsth[499] = h; $fwrite(fbits, "%0d,%0d\n", h, 499); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 499; $display("  first mismatch node n_499 (499) at half cycle %0d", h); end
        end
        if (nd_dbg[500] !== gold[62][4]) begin
          nerr[500] = nerr[500] + 1; eh = eh + 1; if (firsth[500] < 0) begin firsth[500] = h; $fwrite(fbits, "%0d,%0d\n", h, 500); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 500; $display("  first mismatch node C56 (500) at half cycle %0d", h); end
        end
        if (nd_dbg[501] !== gold[62][5]) begin
          nerr[501] = nerr[501] + 1; eh = eh + 1; if (firsth[501] < 0) begin firsth[501] = h; $fwrite(fbits, "%0d,%0d\n", h, 501); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 501; $display("  first mismatch node  (501) at half cycle %0d", h); end
        end
        if (nd_dbg[502] !== gold[62][6]) begin
          nerr[502] = nerr[502] + 1; eh = eh + 1; if (firsth[502] < 0) begin firsth[502] = h; $fwrite(fbits, "%0d,%0d\n", h, 502); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 502; $display("  first mismatch node pch2 (502) at half cycle %0d", h); end
        end
        if (nd_dbg[503] !== gold[62][7]) begin
          nerr[503] = nerr[503] + 1; eh = eh + 1; if (firsth[503] < 0) begin firsth[503] = h; $fwrite(fbits, "%0d,%0d\n", h, 503); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 503; $display("  first mismatch node  (503) at half cycle %0d", h); end
        end
        if (nd_dbg[504] !== gold[63][0]) begin
          nerr[504] = nerr[504] + 1; eh = eh + 1; if (firsth[504] < 0) begin firsth[504] = h; $fwrite(fbits, "%0d,%0d\n", h, 504); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 504; $display("  first mismatch node n_504 (504) at half cycle %0d", h); end
        end
        if (nd_dbg[505] !== gold[63][1]) begin
          nerr[505] = nerr[505] + 1; eh = eh + 1; if (firsth[505] < 0) begin firsth[505] = h; $fwrite(fbits, "%0d,%0d\n", h, 505); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 505; $display("  first mismatch node C12 (505) at half cycle %0d", h); end
        end
        if (nd_dbg[506] !== gold[63][2]) begin
          nerr[506] = nerr[506] + 1; eh = eh + 1; if (firsth[506] < 0) begin firsth[506] = h; $fwrite(fbits, "%0d,%0d\n", h, 506); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 506; $display("  first mismatch node n_506 (506) at half cycle %0d", h); end
        end
        if (nd_dbg[507] !== gold[63][3]) begin
          nerr[507] = nerr[507] + 1; eh = eh + 1; if (firsth[507] < 0) begin firsth[507] = h; $fwrite(fbits, "%0d,%0d\n", h, 507); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 507; $display("  first mismatch node  (507) at half cycle %0d", h); end
        end
        if (nd_dbg[510] !== gold[63][6]) begin
          nerr[510] = nerr[510] + 1; eh = eh + 1; if (firsth[510] < 0) begin firsth[510] = h; $fwrite(fbits, "%0d,%0d\n", h, 510); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 510; $display("  first mismatch node  (510) at half cycle %0d", h); end
        end
        if (nd_dbg[511] !== gold[63][7]) begin
          nerr[511] = nerr[511] + 1; eh = eh + 1; if (firsth[511] < 0) begin firsth[511] = h; $fwrite(fbits, "%0d,%0d\n", h, 511); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 511; $display("  first mismatch node n_511 (511) at half cycle %0d", h); end
        end
        if (nd_dbg[513] !== gold[64][1]) begin
          nerr[513] = nerr[513] + 1; eh = eh + 1; if (firsth[513] < 0) begin firsth[513] = h; $fwrite(fbits, "%0d,%0d\n", h, 513); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 513; $display("  first mismatch node n_513 (513) at half cycle %0d", h); end
        end
        if (nd_dbg[514] !== gold[64][2]) begin
          nerr[514] = nerr[514] + 1; eh = eh + 1; if (firsth[514] < 0) begin firsth[514] = h; $fwrite(fbits, "%0d,%0d\n", h, 514); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 514; $display("  first mismatch node n_514 (514) at half cycle %0d", h); end
        end
        if (nd_dbg[515] !== gold[64][3]) begin
          nerr[515] = nerr[515] + 1; eh = eh + 1; if (firsth[515] < 0) begin firsth[515] = h; $fwrite(fbits, "%0d,%0d\n", h, 515); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 515; $display("  first mismatch node  (515) at half cycle %0d", h); end
        end
        if (nd_dbg[516] !== gold[64][4]) begin
          nerr[516] = nerr[516] + 1; eh = eh + 1; if (firsth[516] < 0) begin firsth[516] = h; $fwrite(fbits, "%0d,%0d\n", h, 516); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 516; $display("  first mismatch node DA-AxB2 (516) at half cycle %0d", h); end
        end
        if (nd_dbg[517] !== gold[64][5]) begin
          nerr[517] = nerr[517] + 1; eh = eh + 1; if (firsth[517] < 0) begin firsth[517] = h; $fwrite(fbits, "%0d,%0d\n", h, 517); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 517; $display("  first mismatch node op-store (517) at half cycle %0d", h); end
        end
        if (nd_dbg[518] !== gold[64][6]) begin
          nerr[518] = nerr[518] + 1; eh = eh + 1; if (firsth[518] < 0) begin firsth[518] = h; $fwrite(fbits, "%0d,%0d\n", h, 518); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 518; $display("  first mismatch node n_518 (518) at half cycle %0d", h); end
        end
        if (nd_dbg[519] !== gold[64][7]) begin
          nerr[519] = nerr[519] + 1; eh = eh + 1; if (firsth[519] < 0) begin firsth[519] = h; $fwrite(fbits, "%0d,%0d\n", h, 519); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 519; $display("  first mismatch node n_519 (519) at half cycle %0d", h); end
        end
        if (nd_dbg[520] !== gold[65][0]) begin
          nerr[520] = nerr[520] + 1; eh = eh + 1; if (firsth[520] < 0) begin firsth[520] = h; $fwrite(fbits, "%0d,%0d\n", h, 520); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 520; $display("  first mismatch node n_520 (520) at half cycle %0d", h); end
        end
        if (nd_dbg[521] !== gold[65][1]) begin
          nerr[521] = nerr[521] + 1; eh = eh + 1; if (firsth[521] < 0) begin firsth[521] = h; $fwrite(fbits, "%0d,%0d\n", h, 521); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 521; $display("  first mismatch node n_521 (521) at half cycle %0d", h); end
        end
        if (nd_dbg[522] !== gold[65][2]) begin
          nerr[522] = nerr[522] + 1; eh = eh + 1; if (firsth[522] < 0) begin firsth[522] = h; $fwrite(fbits, "%0d,%0d\n", h, 522); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 522; $display("  first mismatch node op-ORS (522) at half cycle %0d", h); end
        end
        if (nd_dbg[523] !== gold[65][3]) begin
          nerr[523] = nerr[523] + 1; eh = eh + 1; if (firsth[523] < 0) begin firsth[523] = h; $fwrite(fbits, "%0d,%0d\n", h, 523); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 523; $display("  first mismatch node n_523 (523) at half cycle %0d", h); end
        end
        if (nd_dbg[524] !== gold[65][4]) begin
          nerr[524] = nerr[524] + 1; eh = eh + 1; if (firsth[524] < 0) begin firsth[524] = h; $fwrite(fbits, "%0d,%0d\n", h, 524); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 524; $display("  first mismatch node n_524 (524) at half cycle %0d", h); end
        end
        if (nd_dbg[525] !== gold[65][5]) begin
          nerr[525] = nerr[525] + 1; eh = eh + 1; if (firsth[525] < 0) begin firsth[525] = h; $fwrite(fbits, "%0d,%0d\n", h, 525); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 525; $display("  first mismatch node n_525 (525) at half cycle %0d", h); end
        end
        if (nd_dbg[527] !== gold[65][7]) begin
          nerr[527] = nerr[527] + 1; eh = eh + 1; if (firsth[527] < 0) begin firsth[527] = h; $fwrite(fbits, "%0d,%0d\n", h, 527); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 527; $display("  first mismatch node notdor1 (527) at half cycle %0d", h); end
        end
        if (nd_dbg[528] !== gold[66][0]) begin
          nerr[528] = nerr[528] + 1; eh = eh + 1; if (firsth[528] < 0) begin firsth[528] = h; $fwrite(fbits, "%0d,%0d\n", h, 528); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 528; $display("  first mismatch node xx-op-T5-jsr (528) at half cycle %0d", h); end
        end
        if (nd_dbg[530] !== gold[66][2]) begin
          nerr[530] = nerr[530] + 1; eh = eh + 1; if (firsth[530] < 0) begin firsth[530] = h; $fwrite(fbits, "%0d,%0d\n", h, 530); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 530; $display("  first mismatch node alua5 (530) at half cycle %0d", h); end
        end
        if (nd_dbg[531] !== gold[66][3]) begin
          nerr[531] = nerr[531] + 1; eh = eh + 1; if (firsth[531] < 0) begin firsth[531] = h; $fwrite(fbits, "%0d,%0d\n", h, 531); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 531; $display("  first mismatch node n_531 (531) at half cycle %0d", h); end
        end
        if (nd_dbg[532] !== gold[66][4]) begin
          nerr[532] = nerr[532] + 1; eh = eh + 1; if (firsth[532] < 0) begin firsth[532] = h; $fwrite(fbits, "%0d,%0d\n", h, 532); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 532; $display("  first mismatch node #(AxBxC)7 (532) at half cycle %0d", h); end
        end
        if (nd_dbg[533] !== gold[66][5]) begin
          nerr[533] = nerr[533] + 1; eh = eh + 1; if (firsth[533] < 0) begin firsth[533] = h; $fwrite(fbits, "%0d,%0d\n", h, 533); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 533; $display("  first mismatch node n_533 (533) at half cycle %0d", h); end
        end
        if (nd_dbg[534] !== gold[66][6]) begin
          nerr[534] = nerr[534] + 1; eh = eh + 1; if (firsth[534] < 0) begin firsth[534] = h; $fwrite(fbits, "%0d,%0d\n", h, 534); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 534; $display("  first mismatch node dpc23_SBAC (534) at half cycle %0d", h); end
        end
        if (nd_dbg[535] !== gold[66][7]) begin
          nerr[535] = nerr[535] + 1; eh = eh + 1; if (firsth[535] < 0) begin firsth[535] = h; $fwrite(fbits, "%0d,%0d\n", h, 535); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 535; $display("  first mismatch node #pchp7 (535) at half cycle %0d", h); end
        end
        if (nd_dbg[538] !== gold[67][2]) begin
          nerr[538] = nerr[538] + 1; eh = eh + 1; if (firsth[538] < 0) begin firsth[538] = h; $fwrite(fbits, "%0d,%0d\n", h, 538); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 538; $display("  first mismatch node n_538 (538) at half cycle %0d", h); end
        end
        if (nd_dbg[539] !== gold[67][3]) begin
          nerr[539] = nerr[539] + 1; eh = eh + 1; if (firsth[539] < 0) begin firsth[539] = h; $fwrite(fbits, "%0d,%0d\n", h, 539); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 539; $display("  first mismatch node sync (539) at half cycle %0d", h); end
        end
        if (nd_dbg[540] !== gold[67][4]) begin
          nerr[540] = nerr[540] + 1; eh = eh + 1; if (firsth[540] < 0) begin firsth[540] = h; $fwrite(fbits, "%0d,%0d\n", h, 540); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 540; $display("  first mismatch node pd4.clearIR (540) at half cycle %0d", h); end
        end
        if (nd_dbg[542] !== gold[67][6]) begin
          nerr[542] = nerr[542] + 1; eh = eh + 1; if (firsth[542] < 0) begin firsth[542] = h; $fwrite(fbits, "%0d,%0d\n", h, 542); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 542; $display("  first mismatch node  (542) at half cycle %0d", h); end
        end
        if (nd_dbg[543] !== gold[67][7]) begin
          nerr[543] = nerr[543] + 1; eh = eh + 1; if (firsth[543] < 0) begin firsth[543] = h; $fwrite(fbits, "%0d,%0d\n", h, 543); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 543; $display("  first mismatch node n_543 (543) at half cycle %0d", h); end
        end
        if (nd_dbg[544] !== gold[68][0]) begin
          nerr[544] = nerr[544] + 1; eh = eh + 1; if (firsth[544] < 0) begin firsth[544] = h; $fwrite(fbits, "%0d,%0d\n", h, 544); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 544; $display("  first mismatch node  (544) at half cycle %0d", h); end
        end
        if (nd_dbg[545] !== gold[68][1]) begin
          nerr[545] = nerr[545] + 1; eh = eh + 1; if (firsth[545] < 0) begin firsth[545] = h; $fwrite(fbits, "%0d,%0d\n", h, 545); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 545; $display("  first mismatch node n_545 (545) at half cycle %0d", h); end
        end
        if (nd_dbg[546] !== gold[68][2]) begin
          nerr[546] = nerr[546] + 1; eh = eh + 1; if (firsth[546] < 0) begin firsth[546] = h; $fwrite(fbits, "%0d,%0d\n", h, 546); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 546; $display("  first mismatch node op-shift (546) at half cycle %0d", h); end
        end
        if (nd_dbg[548] !== gold[68][4]) begin
          nerr[548] = nerr[548] + 1; eh = eh + 1; if (firsth[548] < 0) begin firsth[548] = h; $fwrite(fbits, "%0d,%0d\n", h, 548); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 548; $display("  first mismatch node  (548) at half cycle %0d", h); end
        end
        if (nd_dbg[549] !== gold[68][5]) begin
          nerr[549] = nerr[549] + 1; eh = eh + 1; if (firsth[549] < 0) begin firsth[549] = h; $fwrite(fbits, "%0d,%0d\n", h, 549); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 549; $display("  first mismatch node dpc11_SBADD (549) at half cycle %0d", h); end
        end
        if (nd_dbg[550] !== gold[68][6]) begin
          nerr[550] = nerr[550] + 1; eh = eh + 1; if (firsth[550] < 0) begin firsth[550] = h; $fwrite(fbits, "%0d,%0d\n", h, 550); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 550; $display("  first mismatch node  (550) at half cycle %0d", h); end
        end
        if (nd_dbg[551] !== gold[68][7]) begin
          nerr[551] = nerr[551] + 1; eh = eh + 1; if (firsth[551] < 0) begin firsth[551] = h; $fwrite(fbits, "%0d,%0d\n", h, 551); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 551; $display("  first mismatch node  (551) at half cycle %0d", h); end
        end
        if (nd_dbg[552] !== gold[69][0]) begin
          nerr[552] = nerr[552] + 1; eh = eh + 1; if (firsth[552] < 0) begin firsth[552] = h; $fwrite(fbits, "%0d,%0d\n", h, 552); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 552; $display("  first mismatch node op-T0-php/pha (552) at half cycle %0d", h); end
        end
        if (nd_dbg[553] !== gold[69][1]) begin
          nerr[553] = nerr[553] + 1; eh = eh + 1; if (firsth[553] < 0) begin firsth[553] = h; $fwrite(fbits, "%0d,%0d\n", h, 553); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 553; $display("  first mismatch node n_553 (553) at half cycle %0d", h); end
        end
        if (nd_dbg[555] !== gold[69][3]) begin
          nerr[555] = nerr[555] + 1; eh = eh + 1; if (firsth[555] < 0) begin firsth[555] = h; $fwrite(fbits, "%0d,%0d\n", h, 555); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 555; $display("  first mismatch node (AxB)0.#C0in (555) at half cycle %0d", h); end
        end
        if (nd_dbg[556] !== gold[69][4]) begin
          nerr[556] = nerr[556] + 1; eh = eh + 1; if (firsth[556] < 0) begin firsth[556] = h; $fwrite(fbits, "%0d,%0d\n", h, 556); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 556; $display("  first mismatch node  (556) at half cycle %0d", h); end
        end
        if (nd_dbg[557] !== gold[69][5]) begin
          nerr[557] = nerr[557] + 1; eh = eh + 1; if (firsth[557] < 0) begin firsth[557] = h; $fwrite(fbits, "%0d,%0d\n", h, 557); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 557; $display("  first mismatch node n_557 (557) at half cycle %0d", h); end
        end
        if (nd_dbg[559] !== gold[69][7]) begin
          nerr[559] = nerr[559] + 1; eh = eh + 1; if (firsth[559] < 0) begin firsth[559] = h; $fwrite(fbits, "%0d,%0d\n", h, 559); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 559; $display("  first mismatch node #notRdy0.delay (559) at half cycle %0d", h); end
        end
        if (nd_dbg[561] !== gold[70][1]) begin
          nerr[561] = nerr[561] + 1; eh = eh + 1; if (firsth[561] < 0) begin firsth[561] = h; $fwrite(fbits, "%0d,%0d\n", h, 561); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 561; $display("  first mismatch node pipeUNK22 (561) at half cycle %0d", h); end
        end
        if (nd_dbg[562] !== gold[70][2]) begin
          nerr[562] = nerr[562] + 1; eh = eh + 1; if (firsth[562] < 0) begin firsth[562] = h; $fwrite(fbits, "%0d,%0d\n", h, 562); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 562; $display("  first mismatch node n_562 (562) at half cycle %0d", h); end
        end
        if (nd_dbg[563] !== gold[70][3]) begin
          nerr[563] = nerr[563] + 1; eh = eh + 1; if (firsth[563] < 0) begin firsth[563] = h; $fwrite(fbits, "%0d,%0d\n", h, 563); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 563; $display("  first mismatch node  (563) at half cycle %0d", h); end
        end
        if (nd_dbg[564] !== gold[70][4]) begin
          nerr[564] = nerr[564] + 1; eh = eh + 1; if (firsth[564] < 0) begin firsth[564] = h; $fwrite(fbits, "%0d,%0d\n", h, 564); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 564; $display("  first mismatch node  (564) at half cycle %0d", h); end
        end
        if (nd_dbg[565] !== gold[70][5]) begin
          nerr[565] = nerr[565] + 1; eh = eh + 1; if (firsth[565] < 0) begin firsth[565] = h; $fwrite(fbits, "%0d,%0d\n", h, 565); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 565; $display("  first mismatch node noty4 (565) at half cycle %0d", h); end
        end
        if (nd_dbg[566] !== gold[70][6]) begin
          nerr[566] = nerr[566] + 1; eh = eh + 1; if (firsth[566] < 0) begin firsth[566] = h; $fwrite(fbits, "%0d,%0d\n", h, 566); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 566; $display("  first mismatch node n_566 (566) at half cycle %0d", h); end
        end
        if (nd_dbg[567] !== gold[70][7]) begin
          nerr[567] = nerr[567] + 1; eh = eh + 1; if (firsth[567] < 0) begin firsth[567] = h; $fwrite(fbits, "%0d,%0d\n", h, 567); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 567; $display("  first mismatch node abl7 (567) at half cycle %0d", h); end
        end
        if (nd_dbg[568] !== gold[71][0]) begin
          nerr[568] = nerr[568] + 1; eh = eh + 1; if (firsth[568] < 0) begin firsth[568] = h; $fwrite(fbits, "%0d,%0d\n", h, 568); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 568; $display("  first mismatch node  (568) at half cycle %0d", h); end
        end
        if (nd_dbg[569] !== gold[71][1]) begin
          nerr[569] = nerr[569] + 1; eh = eh + 1; if (firsth[569] < 0) begin firsth[569] = h; $fwrite(fbits, "%0d,%0d\n", h, 569); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 569; $display("  first mismatch node n_569 (569) at half cycle %0d", h); end
        end
        if (nd_dbg[570] !== gold[71][2]) begin
          nerr[570] = nerr[570] + 1; eh = eh + 1; if (firsth[570] < 0) begin firsth[570] = h; $fwrite(fbits, "%0d,%0d\n", h, 570); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 570; $display("  first mismatch node n_570 (570) at half cycle %0d", h); end
        end
        if (nd_dbg[571] !== gold[71][3]) begin
          nerr[571] = nerr[571] + 1; eh = eh + 1; if (firsth[571] < 0) begin firsth[571] = h; $fwrite(fbits, "%0d,%0d\n", h, 571); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 571; $display("  first mismatch node n_571 (571) at half cycle %0d", h); end
        end
        if (nd_dbg[572] !== gold[71][4]) begin
          nerr[572] = nerr[572] + 1; eh = eh + 1; if (firsth[572] < 0) begin firsth[572] = h; $fwrite(fbits, "%0d,%0d\n", h, 572); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 572; $display("  first mismatch node  (572) at half cycle %0d", h); end
        end
        if (nd_dbg[574] !== gold[71][6]) begin
          nerr[574] = nerr[574] + 1; eh = eh + 1; if (firsth[574] < 0) begin firsth[574] = h; $fwrite(fbits, "%0d,%0d\n", h, 574); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 574; $display("  first mismatch node dpc15_ANDS (574) at half cycle %0d", h); end
        end
        if (nd_dbg[575] !== gold[71][7]) begin
          nerr[575] = nerr[575] + 1; eh = eh + 1; if (firsth[575] < 0) begin firsth[575] = h; $fwrite(fbits, "%0d,%0d\n", h, 575); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 575; $display("  first mismatch node op-T0-adc/sbc (575) at half cycle %0d", h); end
        end
        if (nd_dbg[577] !== gold[72][1]) begin
          nerr[577] = nerr[577] + 1; eh = eh + 1; if (firsth[577] < 0) begin firsth[577] = h; $fwrite(fbits, "%0d,%0d\n", h, 577); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 577; $display("  first mismatch node n_577 (577) at half cycle %0d", h); end
        end
        if (nd_dbg[578] !== gold[72][2]) begin
          nerr[578] = nerr[578] + 1; eh = eh + 1; if (firsth[578] < 0) begin firsth[578] = h; $fwrite(fbits, "%0d,%0d\n", h, 578); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 578; $display("  first mismatch node n_578 (578) at half cycle %0d", h); end
        end
        if (nd_dbg[579] !== gold[72][3]) begin
          nerr[579] = nerr[579] + 1; eh = eh + 1; if (firsth[579] < 0) begin firsth[579] = h; $fwrite(fbits, "%0d,%0d\n", h, 579); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 579; $display("  first mismatch node op-T3-jsr (579) at half cycle %0d", h); end
        end
        if (nd_dbg[580] !== gold[72][4]) begin
          nerr[580] = nerr[580] + 1; eh = eh + 1; if (firsth[580] < 0) begin firsth[580] = h; $fwrite(fbits, "%0d,%0d\n", h, 580); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 580; $display("  first mismatch node n_580 (580) at half cycle %0d", h); end
        end
        if (nd_dbg[581] !== gold[72][5]) begin
          nerr[581] = nerr[581] + 1; eh = eh + 1; if (firsth[581] < 0) begin firsth[581] = h; $fwrite(fbits, "%0d,%0d\n", h, 581); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 581; $display("  first mismatch node n_581 (581) at half cycle %0d", h); end
        end
        if (nd_dbg[582] !== gold[72][6]) begin
          nerr[582] = nerr[582] + 1; eh = eh + 1; if (firsth[582] < 0) begin firsth[582] = h; $fwrite(fbits, "%0d,%0d\n", h, 582); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 582; $display("  first mismatch node n_582 (582) at half cycle %0d", h); end
        end
        if (nd_dbg[583] !== gold[72][7]) begin
          nerr[583] = nerr[583] + 1; eh = eh + 1; if (firsth[583] < 0) begin firsth[583] = h; $fwrite(fbits, "%0d,%0d\n", h, 583); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 583; $display("  first mismatch node  (583) at half cycle %0d", h); end
        end
        if (nd_dbg[584] !== gold[73][0]) begin
          nerr[584] = nerr[584] + 1; eh = eh + 1; if (firsth[584] < 0) begin firsth[584] = h; $fwrite(fbits, "%0d,%0d\n", h, 584); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 584; $display("  first mismatch node pch3 (584) at half cycle %0d", h); end
        end
        if (nd_dbg[585] !== gold[73][1]) begin
          nerr[585] = nerr[585] + 1; eh = eh + 1; if (firsth[585] < 0) begin firsth[585] = h; $fwrite(fbits, "%0d,%0d\n", h, 585); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 585; $display("  first mismatch node n_585 (585) at half cycle %0d", h); end
        end
        if (nd_dbg[586] !== gold[73][2]) begin
          nerr[586] = nerr[586] + 1; eh = eh + 1; if (firsth[586] < 0) begin firsth[586] = h; $fwrite(fbits, "%0d,%0d\n", h, 586); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 586; $display("  first mismatch node  (586) at half cycle %0d", h); end
        end
        if (nd_dbg[587] !== gold[73][3]) begin
          nerr[587] = nerr[587] + 1; eh = eh + 1; if (firsth[587] < 0) begin firsth[587] = h; $fwrite(fbits, "%0d,%0d\n", h, 587); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 587; $display("  first mismatch node  (587) at half cycle %0d", h); end
        end
        if (nd_dbg[588] !== gold[73][4]) begin
          nerr[588] = nerr[588] + 1; eh = eh + 1; if (firsth[588] < 0) begin firsth[588] = h; $fwrite(fbits, "%0d,%0d\n", h, 588); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 588; $display("  first mismatch node  (588) at half cycle %0d", h); end
        end
        if (nd_dbg[590] !== gold[73][6]) begin
          nerr[590] = nerr[590] + 1; eh = eh + 1; if (firsth[590] < 0) begin firsth[590] = h; $fwrite(fbits, "%0d,%0d\n", h, 590); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 590; $display("  first mismatch node n_590 (590) at half cycle %0d", h); end
        end
        if (nd_dbg[592] !== gold[74][0]) begin
          nerr[592] = nerr[592] + 1; eh = eh + 1; if (firsth[592] < 0) begin firsth[592] = h; $fwrite(fbits, "%0d,%0d\n", h, 592); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 592; $display("  first mismatch node #C67 (592) at half cycle %0d", h); end
        end
        if (nd_dbg[593] !== gold[74][1]) begin
          nerr[593] = nerr[593] + 1; eh = eh + 1; if (firsth[593] < 0) begin firsth[593] = h; $fwrite(fbits, "%0d,%0d\n", h, 593); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 593; $display("  first mismatch node n_593 (593) at half cycle %0d", h); end
        end
        if (nd_dbg[594] !== gold[74][2]) begin
          nerr[594] = nerr[594] + 1; eh = eh + 1; if (firsth[594] < 0) begin firsth[594] = h; $fwrite(fbits, "%0d,%0d\n", h, 594); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 594; $display("  first mismatch node op-T0-jmp (594) at half cycle %0d", h); end
        end
        if (nd_dbg[595] !== gold[74][3]) begin
          nerr[595] = nerr[595] + 1; eh = eh + 1; if (firsth[595] < 0) begin firsth[595] = h; $fwrite(fbits, "%0d,%0d\n", h, 595); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 595; $display("  first mismatch node  (595) at half cycle %0d", h); end
        end
        if (nd_dbg[597] !== gold[74][5]) begin
          nerr[597] = nerr[597] + 1; eh = eh + 1; if (firsth[597] < 0) begin firsth[597] = h; $fwrite(fbits, "%0d,%0d\n", h, 597); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 597; $display("  first mismatch node n_597 (597) at half cycle %0d", h); end
        end
        if (nd_dbg[599] !== gold[74][7]) begin
          nerr[599] = nerr[599] + 1; eh = eh + 1; if (firsth[599] < 0) begin firsth[599] = h; $fwrite(fbits, "%0d,%0d\n", h, 599); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 599; $display("  first mismatch node n_599 (599) at half cycle %0d", h); end
        end
        if (nd_dbg[600] !== gold[75][0]) begin
          nerr[600] = nerr[600] + 1; eh = eh + 1; if (firsth[600] < 0) begin firsth[600] = h; $fwrite(fbits, "%0d,%0d\n", h, 600); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 600; $display("  first mismatch node n_600 (600) at half cycle %0d", h); end
        end
        if (nd_dbg[602] !== gold[75][2]) begin
          nerr[602] = nerr[602] + 1; eh = eh + 1; if (firsth[602] < 0) begin firsth[602] = h; $fwrite(fbits, "%0d,%0d\n", h, 602); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 602; $display("  first mismatch node  (602) at half cycle %0d", h); end
        end
        if (nd_dbg[603] !== gold[75][3]) begin
          nerr[603] = nerr[603] + 1; eh = eh + 1; if (firsth[603] < 0) begin firsth[603] = h; $fwrite(fbits, "%0d,%0d\n", h, 603); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 603; $display("  first mismatch node  (603) at half cycle %0d", h); end
        end
        if (nd_dbg[604] !== gold[75][4]) begin
          nerr[604] = nerr[604] + 1; eh = eh + 1; if (firsth[604] < 0) begin firsth[604] = h; $fwrite(fbits, "%0d,%0d\n", h, 604); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 604; $display("  first mismatch node n_604 (604) at half cycle %0d", h); end
        end
        if (nd_dbg[605] !== gold[75][5]) begin
          nerr[605] = nerr[605] + 1; eh = eh + 1; if (firsth[605] < 0) begin firsth[605] = h; $fwrite(fbits, "%0d,%0d\n", h, 605); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 605; $display("  first mismatch node  (605) at half cycle %0d", h); end
        end
        if (nd_dbg[606] !== gold[75][6]) begin
          nerr[606] = nerr[606] + 1; eh = eh + 1; if (firsth[606] < 0) begin firsth[606] = h; $fwrite(fbits, "%0d,%0d\n", h, 606); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 606; $display("  first mismatch node alu4 (606) at half cycle %0d", h); end
        end
        if (nd_dbg[607] !== gold[75][7]) begin
          nerr[607] = nerr[607] + 1; eh = eh + 1; if (firsth[607] < 0) begin firsth[607] = h; $fwrite(fbits, "%0d,%0d\n", h, 607); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 607; $display("  first mismatch node op-T3-mem-abs (607) at half cycle %0d", h); end
        end
        if (nd_dbg[608] !== gold[76][0]) begin
          nerr[608] = nerr[608] + 1; eh = eh + 1; if (firsth[608] < 0) begin firsth[608] = h; $fwrite(fbits, "%0d,%0d\n", h, 608); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 608; $display("  first mismatch node n_608 (608) at half cycle %0d", h); end
        end
        if (nd_dbg[609] !== gold[76][1]) begin
          nerr[609] = nerr[609] + 1; eh = eh + 1; if (firsth[609] < 0) begin firsth[609] = h; $fwrite(fbits, "%0d,%0d\n", h, 609); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 609; $display("  first mismatch node n_609 (609) at half cycle %0d", h); end
        end
        if (nd_dbg[611] !== gold[76][3]) begin
          nerr[611] = nerr[611] + 1; eh = eh + 1; if (firsth[611] < 0) begin firsth[611] = h; $fwrite(fbits, "%0d,%0d\n", h, 611); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 611; $display("  first mismatch node n_611 (611) at half cycle %0d", h); end
        end
        if (nd_dbg[612] !== gold[76][4]) begin
          nerr[612] = nerr[612] + 1; eh = eh + 1; if (firsth[612] < 0) begin firsth[612] = h; $fwrite(fbits, "%0d,%0d\n", h, 612); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 612; $display("  first mismatch node n_612 (612) at half cycle %0d", h); end
        end
        if (nd_dbg[613] !== gold[76][5]) begin
          nerr[613] = nerr[613] + 1; eh = eh + 1; if (firsth[613] < 0) begin firsth[613] = h; $fwrite(fbits, "%0d,%0d\n", h, 613); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 613; $display("  first mismatch node n_613 (613) at half cycle %0d", h); end
        end
        if (nd_dbg[614] !== gold[76][6]) begin
          nerr[614] = nerr[614] + 1; eh = eh + 1; if (firsth[614] < 0) begin firsth[614] = h; $fwrite(fbits, "%0d,%0d\n", h, 614); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 614; $display("  first mismatch node pipeUNK31 (614) at half cycle %0d", h); end
        end
        if (nd_dbg[616] !== gold[77][0]) begin
          nerr[616] = nerr[616] + 1; eh = eh + 1; if (firsth[616] < 0) begin firsth[616] = h; $fwrite(fbits, "%0d,%0d\n", h, 616); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 616; $display("  first mismatch node n_616 (616) at half cycle %0d", h); end
        end
        if (nd_dbg[617] !== gold[77][1]) begin
          nerr[617] = nerr[617] + 1; eh = eh + 1; if (firsth[617] < 0) begin firsth[617] = h; $fwrite(fbits, "%0d,%0d\n", h, 617); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 617; $display("  first mismatch node n_617 (617) at half cycle %0d", h); end
        end
        if (nd_dbg[618] !== gold[77][2]) begin
          nerr[618] = nerr[618] + 1; eh = eh + 1; if (firsth[618] < 0) begin firsth[618] = h; $fwrite(fbits, "%0d,%0d\n", h, 618); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 618; $display("  first mismatch node n_618 (618) at half cycle %0d", h); end
        end
        if (nd_dbg[619] !== gold[77][3]) begin
          nerr[619] = nerr[619] + 1; eh = eh + 1; if (firsth[619] < 0) begin firsth[619] = h; $fwrite(fbits, "%0d,%0d\n", h, 619); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 619; $display("  first mismatch node n_619 (619) at half cycle %0d", h); end
        end
        if (nd_dbg[620] !== gold[77][4]) begin
          nerr[620] = nerr[620] + 1; eh = eh + 1; if (firsth[620] < 0) begin firsth[620] = h; $fwrite(fbits, "%0d,%0d\n", h, 620); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 620; $display("  first mismatch node n_620 (620) at half cycle %0d", h); end
        end
        if (nd_dbg[621] !== gold[77][5]) begin
          nerr[621] = nerr[621] + 1; eh = eh + 1; if (firsth[621] < 0) begin firsth[621] = h; $fwrite(fbits, "%0d,%0d\n", h, 621); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 621; $display("  first mismatch node n_621 (621) at half cycle %0d", h); end
        end
        if (nd_dbg[622] !== gold[77][6]) begin
          nerr[622] = nerr[622] + 1; eh = eh + 1; if (firsth[622] < 0) begin firsth[622] = h; $fwrite(fbits, "%0d,%0d\n", h, 622); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 622; $display("  first mismatch node pcl5 (622) at half cycle %0d", h); end
        end
        if (nd_dbg[623] !== gold[77][7]) begin
          nerr[623] = nerr[623] + 1; eh = eh + 1; if (firsth[623] < 0) begin firsth[623] = h; $fwrite(fbits, "%0d,%0d\n", h, 623); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 623; $display("  first mismatch node DA-C01 (623) at half cycle %0d", h); end
        end
        if (nd_dbg[624] !== gold[78][0]) begin
          nerr[624] = nerr[624] + 1; eh = eh + 1; if (firsth[624] < 0) begin firsth[624] = h; $fwrite(fbits, "%0d,%0d\n", h, 624); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 624; $display("  first mismatch node  (624) at half cycle %0d", h); end
        end
        if (nd_dbg[625] !== gold[78][1]) begin
          nerr[625] = nerr[625] + 1; eh = eh + 1; if (firsth[625] < 0) begin firsth[625] = h; $fwrite(fbits, "%0d,%0d\n", h, 625); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 625; $display("  first mismatch node n_625 (625) at half cycle %0d", h); end
        end
        if (nd_dbg[626] !== gold[78][2]) begin
          nerr[626] = nerr[626] + 1; eh = eh + 1; if (firsth[626] < 0) begin firsth[626] = h; $fwrite(fbits, "%0d,%0d\n", h, 626); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 626; $display("  first mismatch node branch-back (626) at half cycle %0d", h); end
        end
        if (nd_dbg[627] !== gold[78][3]) begin
          nerr[627] = nerr[627] + 1; eh = eh + 1; if (firsth[627] < 0) begin firsth[627] = h; $fwrite(fbits, "%0d,%0d\n", h, 627); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 627; $display("  first mismatch node p1 (627) at half cycle %0d", h); end
        end
        if (nd_dbg[628] !== gold[78][4]) begin
          nerr[628] = nerr[628] + 1; eh = eh + 1; if (firsth[628] < 0) begin firsth[628] = h; $fwrite(fbits, "%0d,%0d\n", h, 628); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 628; $display("  first mismatch node n_628 (628) at half cycle %0d", h); end
        end
        if (nd_dbg[629] !== gold[78][5]) begin
          nerr[629] = nerr[629] + 1; eh = eh + 1; if (firsth[629] < 0) begin firsth[629] = h; $fwrite(fbits, "%0d,%0d\n", h, 629); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 629; $display("  first mismatch node n_629 (629) at half cycle %0d", h); end
        end
        if (nd_dbg[630] !== gold[78][6]) begin
          nerr[630] = nerr[630] + 1; eh = eh + 1; if (firsth[630] < 0) begin firsth[630] = h; $fwrite(fbits, "%0d,%0d\n", h, 630); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 630; $display("  first mismatch node  (630) at half cycle %0d", h); end
        end
        if (nd_dbg[631] !== gold[78][7]) begin
          nerr[631] = nerr[631] + 1; eh = eh + 1; if (firsth[631] < 0) begin firsth[631] = h; $fwrite(fbits, "%0d,%0d\n", h, 631); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 631; $display("  first mismatch node n_631 (631) at half cycle %0d", h); end
        end
        if (nd_dbg[632] !== gold[79][0]) begin
          nerr[632] = nerr[632] + 1; eh = eh + 1; if (firsth[632] < 0) begin firsth[632] = h; $fwrite(fbits, "%0d,%0d\n", h, 632); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 632; $display("  first mismatch node n_632 (632) at half cycle %0d", h); end
        end
        if (nd_dbg[633] !== gold[79][1]) begin
          nerr[633] = nerr[633] + 1; eh = eh + 1; if (firsth[633] < 0) begin firsth[633] = h; $fwrite(fbits, "%0d,%0d\n", h, 633); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 633; $display("  first mismatch node n_633 (633) at half cycle %0d", h); end
        end
        if (nd_dbg[634] !== gold[79][2]) begin
          nerr[634] = nerr[634] + 1; eh = eh + 1; if (firsth[634] < 0) begin firsth[634] = h; $fwrite(fbits, "%0d,%0d\n", h, 634); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 634; $display("  first mismatch node n_634 (634) at half cycle %0d", h); end
        end
        if (nd_dbg[635] !== gold[79][3]) begin
          nerr[635] = nerr[635] + 1; eh = eh + 1; if (firsth[635] < 0) begin firsth[635] = h; $fwrite(fbits, "%0d,%0d\n", h, 635); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 635; $display("  first mismatch node n_635 (635) at half cycle %0d", h); end
        end
        if (nd_dbg[636] !== gold[79][4]) begin
          nerr[636] = nerr[636] + 1; eh = eh + 1; if (firsth[636] < 0) begin firsth[636] = h; $fwrite(fbits, "%0d,%0d\n", h, 636); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 636; $display("  first mismatch node  (636) at half cycle %0d", h); end
        end
        if (nd_dbg[637] !== gold[79][5]) begin
          nerr[637] = nerr[637] + 1; eh = eh + 1; if (firsth[637] < 0) begin firsth[637] = h; $fwrite(fbits, "%0d,%0d\n", h, 637); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 637; $display("  first mismatch node  (637) at half cycle %0d", h); end
        end
        if (nd_dbg[638] !== gold[79][6]) begin
          nerr[638] = nerr[638] + 1; eh = eh + 1; if (firsth[638] < 0) begin firsth[638] = h; $fwrite(fbits, "%0d,%0d\n", h, 638); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 638; $display("  first mismatch node n_638 (638) at half cycle %0d", h); end
        end
        if (nd_dbg[639] !== gold[79][7]) begin
          nerr[639] = nerr[639] + 1; eh = eh + 1; if (firsth[639] < 0) begin firsth[639] = h; $fwrite(fbits, "%0d,%0d\n", h, 639); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 639; $display("  first mismatch node ADL/ABL (639) at half cycle %0d", h); end
        end
        if (nd_dbg[640] !== gold[80][0]) begin
          nerr[640] = nerr[640] + 1; eh = eh + 1; if (firsth[640] < 0) begin firsth[640] = h; $fwrite(fbits, "%0d,%0d\n", h, 640); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 640; $display("  first mismatch node AxB3 (640) at half cycle %0d", h); end
        end
        if (nd_dbg[641] !== gold[80][1]) begin
          nerr[641] = nerr[641] + 1; eh = eh + 1; if (firsth[641] < 0) begin firsth[641] = h; $fwrite(fbits, "%0d,%0d\n", h, 641); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 641; $display("  first mismatch node  (641) at half cycle %0d", h); end
        end
        if (nd_dbg[642] !== gold[80][2]) begin
          nerr[642] = nerr[642] + 1; eh = eh + 1; if (firsth[642] < 0) begin firsth[642] = h; $fwrite(fbits, "%0d,%0d\n", h, 642); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 642; $display("  first mismatch node n_642 (642) at half cycle %0d", h); end
        end
        if (nd_dbg[643] !== gold[80][3]) begin
          nerr[643] = nerr[643] + 1; eh = eh + 1; if (firsth[643] < 0) begin firsth[643] = h; $fwrite(fbits, "%0d,%0d\n", h, 643); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 643; $display("  first mismatch node n_643 (643) at half cycle %0d", h); end
        end
        if (nd_dbg[644] !== gold[80][4]) begin
          nerr[644] = nerr[644] + 1; eh = eh + 1; if (firsth[644] < 0) begin firsth[644] = h; $fwrite(fbits, "%0d,%0d\n", h, 644); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 644; $display("  first mismatch node n_644 (644) at half cycle %0d", h); end
        end
        if (nd_dbg[645] !== gold[80][5]) begin
          nerr[645] = nerr[645] + 1; eh = eh + 1; if (firsth[645] < 0) begin firsth[645] = h; $fwrite(fbits, "%0d,%0d\n", h, 645); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 645; $display("  first mismatch node n_645 (645) at half cycle %0d", h); end
        end
        if (nd_dbg[646] !== gold[80][6]) begin
          nerr[646] = nerr[646] + 1; eh = eh + 1; if (firsth[646] < 0) begin firsth[646] = h; $fwrite(fbits, "%0d,%0d\n", h, 646); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 646; $display("  first mismatch node n_646 (646) at half cycle %0d", h); end
        end
        if (nd_dbg[647] !== gold[80][7]) begin
          nerr[647] = nerr[647] + 1; eh = eh + 1; if (firsth[647] < 0) begin firsth[647] = h; $fwrite(fbits, "%0d,%0d\n", h, 647); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 647; $display("  first mismatch node  (647) at half cycle %0d", h); end
        end
        if (nd_dbg[649] !== gold[81][1]) begin
          nerr[649] = nerr[649] + 1; eh = eh + 1; if (firsth[649] < 0) begin firsth[649] = h; $fwrite(fbits, "%0d,%0d\n", h, 649); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 649; $display("  first mismatch node #(A+B)3 (649) at half cycle %0d", h); end
        end
        if (nd_dbg[651] !== gold[81][3]) begin
          nerr[651] = nerr[651] + 1; eh = eh + 1; if (firsth[651] < 0) begin firsth[651] = h; $fwrite(fbits, "%0d,%0d\n", h, 651); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 651; $display("  first mismatch node #(AxBxC)4 (651) at half cycle %0d", h); end
        end
        if (nd_dbg[652] !== gold[81][4]) begin
          nerr[652] = nerr[652] + 1; eh = eh + 1; if (firsth[652] < 0) begin firsth[652] = h; $fwrite(fbits, "%0d,%0d\n", h, 652); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 652; $display("  first mismatch node pchp6 (652) at half cycle %0d", h); end
        end
        if (nd_dbg[653] !== gold[81][5]) begin
          nerr[653] = nerr[653] + 1; eh = eh + 1; if (firsth[653] < 0) begin firsth[653] = h; $fwrite(fbits, "%0d,%0d\n", h, 653); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 653; $display("  first mismatch node n_653 (653) at half cycle %0d", h); end
        end
        if (nd_dbg[654] !== gold[81][6]) begin
          nerr[654] = nerr[654] + 1; eh = eh + 1; if (firsth[654] < 0) begin firsth[654] = h; $fwrite(fbits, "%0d,%0d\n", h, 654); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 654; $display("  first mismatch node dpc7_SS (654) at half cycle %0d", h); end
        end
        if (nd_dbg[655] !== gold[81][7]) begin
          nerr[655] = nerr[655] + 1; eh = eh + 1; if (firsth[655] < 0) begin firsth[655] = h; $fwrite(fbits, "%0d,%0d\n", h, 655); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 655; $display("  first mismatch node pcl2 (655) at half cycle %0d", h); end
        end
        if (nd_dbg[656] !== gold[82][0]) begin
          nerr[656] = nerr[656] + 1; eh = eh + 1; if (firsth[656] < 0) begin firsth[656] = h; $fwrite(fbits, "%0d,%0d\n", h, 656); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 656; $display("  first mismatch node n_656 (656) at half cycle %0d", h); end
        end
        if (nd_dbg[658] !== gold[82][2]) begin
          nerr[658] = nerr[658] + 1; eh = eh + 1; if (firsth[658] < 0) begin firsth[658] = h; $fwrite(fbits, "%0d,%0d\n", h, 658); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 658; $display("  first mismatch node n_658 (658) at half cycle %0d", h); end
        end
        if (nd_dbg[659] !== gold[82][3]) begin
          nerr[659] = nerr[659] + 1; eh = eh + 1; if (firsth[659] < 0) begin firsth[659] = h; $fwrite(fbits, "%0d,%0d\n", h, 659); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 659; $display("  first mismatch node n_659 (659) at half cycle %0d", h); end
        end
        if (nd_dbg[660] !== gold[82][4]) begin
          nerr[660] = nerr[660] + 1; eh = eh + 1; if (firsth[660] < 0) begin firsth[660] = h; $fwrite(fbits, "%0d,%0d\n", h, 660); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 660; $display("  first mismatch node op-T3-branch (660) at half cycle %0d", h); end
        end
        if (nd_dbg[661] !== gold[82][5]) begin
          nerr[661] = nerr[661] + 1; eh = eh + 1; if (firsth[661] < 0) begin firsth[661] = h; $fwrite(fbits, "%0d,%0d\n", h, 661); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 661; $display("  first mismatch node n_661 (661) at half cycle %0d", h); end
        end
        if (nd_dbg[662] !== gold[82][6]) begin
          nerr[662] = nerr[662] + 1; eh = eh + 1; if (firsth[662] < 0) begin firsth[662] = h; $fwrite(fbits, "%0d,%0d\n", h, 662); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 662; $display("  first mismatch node  (662) at half cycle %0d", h); end
        end
        if (nd_dbg[664] !== gold[83][0]) begin
          nerr[664] = nerr[664] + 1; eh = eh + 1; if (firsth[664] < 0) begin firsth[664] = h; $fwrite(fbits, "%0d,%0d\n", h, 664); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 664; $display("  first mismatch node  (664) at half cycle %0d", h); end
        end
        if (nd_dbg[665] !== gold[83][1]) begin
          nerr[665] = nerr[665] + 1; eh = eh + 1; if (firsth[665] < 0) begin firsth[665] = h; $fwrite(fbits, "%0d,%0d\n", h, 665); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 665; $display("  first mismatch node op-T0-ldy-mem (665) at half cycle %0d", h); end
        end
        if (nd_dbg[666] !== gold[83][2]) begin
          nerr[666] = nerr[666] + 1; eh = eh + 1; if (firsth[666] < 0) begin firsth[666] = h; $fwrite(fbits, "%0d,%0d\n", h, 666); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 666; $display("  first mismatch node n_666 (666) at half cycle %0d", h); end
        end
        if (nd_dbg[667] !== gold[83][3]) begin
          nerr[667] = nerr[667] + 1; eh = eh + 1; if (firsth[667] < 0) begin firsth[667] = h; $fwrite(fbits, "%0d,%0d\n", h, 667); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 667; $display("  first mismatch node pd5.clearIR (667) at half cycle %0d", h); end
        end
        if (nd_dbg[668] !== gold[83][4]) begin
          nerr[668] = nerr[668] + 1; eh = eh + 1; if (firsth[668] < 0) begin firsth[668] = h; $fwrite(fbits, "%0d,%0d\n", h, 668); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 668; $display("  first mismatch node #ABH4 (668) at half cycle %0d", h); end
        end
        if (nd_dbg[669] !== gold[83][5]) begin
          nerr[669] = nerr[669] + 1; eh = eh + 1; if (firsth[669] < 0) begin firsth[669] = h; $fwrite(fbits, "%0d,%0d\n", h, 669); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 669; $display("  first mismatch node  (669) at half cycle %0d", h); end
        end
        if (nd_dbg[670] !== gold[83][6]) begin
          nerr[670] = nerr[670] + 1; eh = eh + 1; if (firsth[670] < 0) begin firsth[670] = h; $fwrite(fbits, "%0d,%0d\n", h, 670); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 670; $display("  first mismatch node n_670 (670) at half cycle %0d", h); end
        end
        if (nd_dbg[671] !== gold[83][7]) begin
          nerr[671] = nerr[671] + 1; eh = eh + 1; if (firsth[671] < 0) begin firsth[671] = h; $fwrite(fbits, "%0d,%0d\n", h, 671); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 671; $display("  first mismatch node n_671 (671) at half cycle %0d", h); end
        end
        if (nd_dbg[672] !== gold[84][0]) begin
          nerr[672] = nerr[672] + 1; eh = eh + 1; if (firsth[672] < 0) begin firsth[672] = h; $fwrite(fbits, "%0d,%0d\n", h, 672); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 672; $display("  first mismatch node ab14 (672) at half cycle %0d", h); end
        end
        if (nd_dbg[673] !== gold[84][1]) begin
          nerr[673] = nerr[673] + 1; eh = eh + 1; if (firsth[673] < 0) begin firsth[673] = h; $fwrite(fbits, "%0d,%0d\n", h, 673); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 673; $display("  first mismatch node  (673) at half cycle %0d", h); end
        end
        if (nd_dbg[674] !== gold[84][2]) begin
          nerr[674] = nerr[674] + 1; eh = eh + 1; if (firsth[674] < 0) begin firsth[674] = h; $fwrite(fbits, "%0d,%0d\n", h, 674); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 674; $display("  first mismatch node  (674) at half cycle %0d", h); end
        end
        if (nd_dbg[675] !== gold[84][3]) begin
          nerr[675] = nerr[675] + 1; eh = eh + 1; if (firsth[675] < 0) begin firsth[675] = h; $fwrite(fbits, "%0d,%0d\n", h, 675); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 675; $display("  first mismatch node IRQP (675) at half cycle %0d", h); end
        end
        if (nd_dbg[676] !== gold[84][4]) begin
          nerr[676] = nerr[676] + 1; eh = eh + 1; if (firsth[676] < 0) begin firsth[676] = h; $fwrite(fbits, "%0d,%0d\n", h, 676); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 676; $display("  first mismatch node n_676 (676) at half cycle %0d", h); end
        end
        if (nd_dbg[677] !== gold[84][5]) begin
          nerr[677] = nerr[677] + 1; eh = eh + 1; if (firsth[677] < 0) begin firsth[677] = h; $fwrite(fbits, "%0d,%0d\n", h, 677); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 677; $display("  first mismatch node op-T3-abs/idx/ind (677) at half cycle %0d", h); end
        end
        if (nd_dbg[678] !== gold[84][6]) begin
          nerr[678] = nerr[678] + 1; eh = eh + 1; if (firsth[678] < 0) begin firsth[678] = h; $fwrite(fbits, "%0d,%0d\n", h, 678); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 678; $display("  first mismatch node n_678 (678) at half cycle %0d", h); end
        end
        if (nd_dbg[679] !== gold[84][7]) begin
          nerr[679] = nerr[679] + 1; eh = eh + 1; if (firsth[679] < 0) begin firsth[679] = h; $fwrite(fbits, "%0d,%0d\n", h, 679); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 679; $display("  first mismatch node dasb6 (679) at half cycle %0d", h); end
        end
        if (nd_dbg[680] !== gold[85][0]) begin
          nerr[680] = nerr[680] + 1; eh = eh + 1; if (firsth[680] < 0) begin firsth[680] = h; $fwrite(fbits, "%0d,%0d\n", h, 680); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 680; $display("  first mismatch node n_680 (680) at half cycle %0d", h); end
        end
        if (nd_dbg[681] !== gold[85][1]) begin
          nerr[681] = nerr[681] + 1; eh = eh + 1; if (firsth[681] < 0) begin firsth[681] = h; $fwrite(fbits, "%0d,%0d\n", h, 681); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 681; $display("  first mismatch node #A.B2 (681) at half cycle %0d", h); end
        end
        if (nd_dbg[682] !== gold[85][2]) begin
          nerr[682] = nerr[682] + 1; eh = eh + 1; if (firsth[682] < 0) begin firsth[682] = h; $fwrite(fbits, "%0d,%0d\n", h, 682); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 682; $display("  first mismatch node op-T0-tsx (682) at half cycle %0d", h); end
        end
        if (nd_dbg[683] !== gold[85][3]) begin
          nerr[683] = nerr[683] + 1; eh = eh + 1; if (firsth[683] < 0) begin firsth[683] = h; $fwrite(fbits, "%0d,%0d\n", h, 683); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 683; $display("  first mismatch node pipedpc28 (683) at half cycle %0d", h); end
        end
        if (nd_dbg[684] !== gold[85][4]) begin
          nerr[684] = nerr[684] + 1; eh = eh + 1; if (firsth[684] < 0) begin firsth[684] = h; $fwrite(fbits, "%0d,%0d\n", h, 684); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 684; $display("  first mismatch node adl3 (684) at half cycle %0d", h); end
        end
        if (nd_dbg[686] !== gold[85][6]) begin
          nerr[686] = nerr[686] + 1; eh = eh + 1; if (firsth[686] < 0) begin firsth[686] = h; $fwrite(fbits, "%0d,%0d\n", h, 686); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 686; $display("  first mismatch node 0/ADL1 (686) at half cycle %0d", h); end
        end
        if (nd_dbg[687] !== gold[85][7]) begin
          nerr[687] = nerr[687] + 1; eh = eh + 1; if (firsth[687] < 0) begin firsth[687] = h; $fwrite(fbits, "%0d,%0d\n", h, 687); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 687; $display("  first mismatch node Pout0 (687) at half cycle %0d", h); end
        end
        if (nd_dbg[688] !== gold[86][0]) begin
          nerr[688] = nerr[688] + 1; eh = eh + 1; if (firsth[688] < 0) begin firsth[688] = h; $fwrite(fbits, "%0d,%0d\n", h, 688); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 688; $display("  first mismatch node n_688 (688) at half cycle %0d", h); end
        end
        if (nd_dbg[689] !== gold[86][1]) begin
          nerr[689] = nerr[689] + 1; eh = eh + 1; if (firsth[689] < 0) begin firsth[689] = h; $fwrite(fbits, "%0d,%0d\n", h, 689); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 689; $display("  first mismatch node  (689) at half cycle %0d", h); end
        end
        if (nd_dbg[690] !== gold[86][2]) begin
          nerr[690] = nerr[690] + 1; eh = eh + 1; if (firsth[690] < 0) begin firsth[690] = h; $fwrite(fbits, "%0d,%0d\n", h, 690); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 690; $display("  first mismatch node t4 (690) at half cycle %0d", h); end
        end
        if (nd_dbg[691] !== gold[86][3]) begin
          nerr[691] = nerr[691] + 1; eh = eh + 1; if (firsth[691] < 0) begin firsth[691] = h; $fwrite(fbits, "%0d,%0d\n", h, 691); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 691; $display("  first mismatch node op-asl/rol (691) at half cycle %0d", h); end
        end
        if (nd_dbg[692] !== gold[86][4]) begin
          nerr[692] = nerr[692] + 1; eh = eh + 1; if (firsth[692] < 0) begin firsth[692] = h; $fwrite(fbits, "%0d,%0d\n", h, 692); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 692; $display("  first mismatch node n_692 (692) at half cycle %0d", h); end
        end
        if (nd_dbg[693] !== gold[86][5]) begin
          nerr[693] = nerr[693] + 1; eh = eh + 1; if (firsth[693] < 0) begin firsth[693] = h; $fwrite(fbits, "%0d,%0d\n", h, 693); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 693; $display("  first mismatch node A+B0 (693) at half cycle %0d", h); end
        end
        if (nd_dbg[694] !== gold[86][6]) begin
          nerr[694] = nerr[694] + 1; eh = eh + 1; if (firsth[694] < 0) begin firsth[694] = h; $fwrite(fbits, "%0d,%0d\n", h, 694); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 694; $display("  first mismatch node n_694 (694) at half cycle %0d", h); end
        end
        if (nd_dbg[695] !== gold[86][7]) begin
          nerr[695] = nerr[695] + 1; eh = eh + 1; if (firsth[695] < 0) begin firsth[695] = h; $fwrite(fbits, "%0d,%0d\n", h, 695); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 695; $display("  first mismatch node n_695 (695) at half cycle %0d", h); end
        end
        if (nd_dbg[696] !== gold[87][0]) begin
          nerr[696] = nerr[696] + 1; eh = eh + 1; if (firsth[696] < 0) begin firsth[696] = h; $fwrite(fbits, "%0d,%0d\n", h, 696); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 696; $display("  first mismatch node n_696 (696) at half cycle %0d", h); end
        end
        if (nd_dbg[698] !== gold[87][2]) begin
          nerr[698] = nerr[698] + 1; eh = eh + 1; if (firsth[698] < 0) begin firsth[698] = h; $fwrite(fbits, "%0d,%0d\n", h, 698); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 698; $display("  first mismatch node n_698 (698) at half cycle %0d", h); end
        end
        if (nd_dbg[699] !== gold[87][3]) begin
          nerr[699] = nerr[699] + 1; eh = eh + 1; if (firsth[699] < 0) begin firsth[699] = h; $fwrite(fbits, "%0d,%0d\n", h, 699); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 699; $display("  first mismatch node #DA-ADD2 (699) at half cycle %0d", h); end
        end
        if (nd_dbg[700] !== gold[87][4]) begin
          nerr[700] = nerr[700] + 1; eh = eh + 1; if (firsth[700] < 0) begin firsth[700] = h; $fwrite(fbits, "%0d,%0d\n", h, 700); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 700; $display("  first mismatch node n_700 (700) at half cycle %0d", h); end
        end
        if (nd_dbg[701] !== gold[87][5]) begin
          nerr[701] = nerr[701] + 1; eh = eh + 1; if (firsth[701] < 0) begin firsth[701] = h; $fwrite(fbits, "%0d,%0d\n", h, 701); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 701; $display("  first mismatch node #(AxB)2 (701) at half cycle %0d", h); end
        end
        if (nd_dbg[702] !== gold[87][6]) begin
          nerr[702] = nerr[702] + 1; eh = eh + 1; if (firsth[702] < 0) begin firsth[702] = h; $fwrite(fbits, "%0d,%0d\n", h, 702); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 702; $display("  first mismatch node notir1 (702) at half cycle %0d", h); end
        end
        if (nd_dbg[703] !== gold[87][7]) begin
          nerr[703] = nerr[703] + 1; eh = eh + 1; if (firsth[703] < 0) begin firsth[703] = h; $fwrite(fbits, "%0d,%0d\n", h, 703); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 703; $display("  first mismatch node n_703 (703) at half cycle %0d", h); end
        end
        if (nd_dbg[705] !== gold[88][1]) begin
          nerr[705] = nerr[705] + 1; eh = eh + 1; if (firsth[705] < 0) begin firsth[705] = h; $fwrite(fbits, "%0d,%0d\n", h, 705); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 705; $display("  first mismatch node n_705 (705) at half cycle %0d", h); end
        end
        if (nd_dbg[706] !== gold[88][2]) begin
          nerr[706] = nerr[706] + 1; eh = eh + 1; if (firsth[706] < 0) begin firsth[706] = h; $fwrite(fbits, "%0d,%0d\n", h, 706); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 706; $display("  first mismatch node pipeT3out (706) at half cycle %0d", h); end
        end
        if (nd_dbg[707] !== gold[88][3]) begin
          nerr[707] = nerr[707] + 1; eh = eh + 1; if (firsth[707] < 0) begin firsth[707] = h; $fwrite(fbits, "%0d,%0d\n", h, 707); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 707; $display("  first mismatch node #ABL2 (707) at half cycle %0d", h); end
        end
        if (nd_dbg[708] !== gold[88][4]) begin
          nerr[708] = nerr[708] + 1; eh = eh + 1; if (firsth[708] < 0) begin firsth[708] = h; $fwrite(fbits, "%0d,%0d\n", h, 708); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 708; $display("  first mismatch node  (708) at half cycle %0d", h); end
        end
        if (nd_dbg[709] !== gold[88][5]) begin
          nerr[709] = nerr[709] + 1; eh = eh + 1; if (firsth[709] < 0) begin firsth[709] = h; $fwrite(fbits, "%0d,%0d\n", h, 709); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 709; $display("  first mismatch node n_709 (709) at half cycle %0d", h); end
        end
        if (nd_dbg[710] !== gold[88][6]) begin
          nerr[710] = nerr[710] + 1; eh = eh + 1; if (firsth[710] < 0) begin firsth[710] = h; $fwrite(fbits, "%0d,%0d\n", h, 710); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 710; $display("  first mismatch node cp1 (710) at half cycle %0d", h); end
        end
        if (nd_dbg[711] !== gold[88][7]) begin
          nerr[711] = nerr[711] + 1; eh = eh + 1; if (firsth[711] < 0) begin firsth[711] = h; $fwrite(fbits, "%0d,%0d\n", h, 711); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 711; $display("  first mismatch node n_711 (711) at half cycle %0d", h); end
        end
        if (nd_dbg[712] !== gold[89][0]) begin
          nerr[712] = nerr[712] + 1; eh = eh + 1; if (firsth[712] < 0) begin firsth[712] = h; $fwrite(fbits, "%0d,%0d\n", h, 712); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 712; $display("  first mismatch node op-T2-jsr (712) at half cycle %0d", h); end
        end
        if (nd_dbg[713] !== gold[89][1]) begin
          nerr[713] = nerr[713] + 1; eh = eh + 1; if (firsth[713] < 0) begin firsth[713] = h; $fwrite(fbits, "%0d,%0d\n", h, 713); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 713; $display("  first mismatch node abh1 (713) at half cycle %0d", h); end
        end
        if (nd_dbg[714] !== gold[89][2]) begin
          nerr[714] = nerr[714] + 1; eh = eh + 1; if (firsth[714] < 0) begin firsth[714] = h; $fwrite(fbits, "%0d,%0d\n", h, 714); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 714; $display("  first mismatch node n_714 (714) at half cycle %0d", h); end
        end
        if (nd_dbg[715] !== gold[89][3]) begin
          nerr[715] = nerr[715] + 1; eh = eh + 1; if (firsth[715] < 0) begin firsth[715] = h; $fwrite(fbits, "%0d,%0d\n", h, 715); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 715; $display("  first mismatch node n_715 (715) at half cycle %0d", h); end
        end
        if (nd_dbg[716] !== gold[89][4]) begin
          nerr[716] = nerr[716] + 1; eh = eh + 1; if (firsth[716] < 0) begin firsth[716] = h; $fwrite(fbits, "%0d,%0d\n", h, 716); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 716; $display("  first mismatch node n_716 (716) at half cycle %0d", h); end
        end
        if (nd_dbg[717] !== gold[89][5]) begin
          nerr[717] = nerr[717] + 1; eh = eh + 1; if (firsth[717] < 0) begin firsth[717] = h; $fwrite(fbits, "%0d,%0d\n", h, 717); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 717; $display("  first mismatch node  (717) at half cycle %0d", h); end
        end
        if (nd_dbg[718] !== gold[89][6]) begin
          nerr[718] = nerr[718] + 1; eh = eh + 1; if (firsth[718] < 0) begin firsth[718] = h; $fwrite(fbits, "%0d,%0d\n", h, 718); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 718; $display("  first mismatch node n_718 (718) at half cycle %0d", h); end
        end
        if (nd_dbg[720] !== gold[90][0]) begin
          nerr[720] = nerr[720] + 1; eh = eh + 1; if (firsth[720] < 0) begin firsth[720] = h; $fwrite(fbits, "%0d,%0d\n", h, 720); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 720; $display("  first mismatch node n_720 (720) at half cycle %0d", h); end
        end
        if (nd_dbg[721] !== gold[90][1]) begin
          nerr[721] = nerr[721] + 1; eh = eh + 1; if (firsth[721] < 0) begin firsth[721] = h; $fwrite(fbits, "%0d,%0d\n", h, 721); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 721; $display("  first mismatch node n_721 (721) at half cycle %0d", h); end
        end
        if (nd_dbg[722] !== gold[90][2]) begin
          nerr[722] = nerr[722] + 1; eh = eh + 1; if (firsth[722] < 0) begin firsth[722] = h; $fwrite(fbits, "%0d,%0d\n", h, 722); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 722; $display("  first mismatch node #aluresult6 (722) at half cycle %0d", h); end
        end
        if (nd_dbg[723] !== gold[90][3]) begin
          nerr[723] = nerr[723] + 1; eh = eh + 1; if (firsth[723] < 0) begin firsth[723] = h; $fwrite(fbits, "%0d,%0d\n", h, 723); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 723; $display("  first mismatch node pclp3 (723) at half cycle %0d", h); end
        end
        if (nd_dbg[724] !== gold[90][4]) begin
          nerr[724] = nerr[724] + 1; eh = eh + 1; if (firsth[724] < 0) begin firsth[724] = h; $fwrite(fbits, "%0d,%0d\n", h, 724); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 724; $display("  first mismatch node n_724 (724) at half cycle %0d", h); end
        end
        if (nd_dbg[725] !== gold[90][5]) begin
          nerr[725] = nerr[725] + 1; eh = eh + 1; if (firsth[725] < 0) begin firsth[725] = h; $fwrite(fbits, "%0d,%0d\n", h, 725); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 725; $display("  first mismatch node dpc22_#DSA (725) at half cycle %0d", h); end
        end
        if (nd_dbg[726] !== gold[90][6]) begin
          nerr[726] = nerr[726] + 1; eh = eh + 1; if (firsth[726] < 0) begin firsth[726] = h; $fwrite(fbits, "%0d,%0d\n", h, 726); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 726; $display("  first mismatch node  (726) at half cycle %0d", h); end
        end
        if (nd_dbg[728] !== gold[91][0]) begin
          nerr[728] = nerr[728] + 1; eh = eh + 1; if (firsth[728] < 0) begin firsth[728] = h; $fwrite(fbits, "%0d,%0d\n", h, 728); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 728; $display("  first mismatch node n_728 (728) at half cycle %0d", h); end
        end
        if (nd_dbg[729] !== gold[91][1]) begin
          nerr[729] = nerr[729] + 1; eh = eh + 1; if (firsth[729] < 0) begin firsth[729] = h; $fwrite(fbits, "%0d,%0d\n", h, 729); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 729; $display("  first mismatch node pipeUNK36 (729) at half cycle %0d", h); end
        end
        if (nd_dbg[730] !== gold[91][2]) begin
          nerr[730] = nerr[730] + 1; eh = eh + 1; if (firsth[730] < 0) begin firsth[730] = h; $fwrite(fbits, "%0d,%0d\n", h, 730); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 730; $display("  first mismatch node notx6 (730) at half cycle %0d", h); end
        end
        if (nd_dbg[731] !== gold[91][3]) begin
          nerr[731] = nerr[731] + 1; eh = eh + 1; if (firsth[731] < 0) begin firsth[731] = h; $fwrite(fbits, "%0d,%0d\n", h, 731); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 731; $display("  first mismatch node #pclp6 (731) at half cycle %0d", h); end
        end
        if (nd_dbg[732] !== gold[91][4]) begin
          nerr[732] = nerr[732] + 1; eh = eh + 1; if (firsth[732] < 0) begin firsth[732] = h; $fwrite(fbits, "%0d,%0d\n", h, 732); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 732; $display("  first mismatch node n_732 (732) at half cycle %0d", h); end
        end
        if (nd_dbg[733] !== gold[91][5]) begin
          nerr[733] = nerr[733] + 1; eh = eh + 1; if (firsth[733] < 0) begin firsth[733] = h; $fwrite(fbits, "%0d,%0d\n", h, 733); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 733; $display("  first mismatch node n_733 (733) at half cycle %0d", h); end
        end
        if (nd_dbg[735] !== gold[91][7]) begin
          nerr[735] = nerr[735] + 1; eh = eh + 1; if (firsth[735] < 0) begin firsth[735] = h; $fwrite(fbits, "%0d,%0d\n", h, 735); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 735; $display("  first mismatch node  (735) at half cycle %0d", h); end
        end
        if (nd_dbg[736] !== gold[92][0]) begin
          nerr[736] = nerr[736] + 1; eh = eh + 1; if (firsth[736] < 0) begin firsth[736] = h; $fwrite(fbits, "%0d,%0d\n", h, 736); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 736; $display("  first mismatch node ab5 (736) at half cycle %0d", h); end
        end
        if (nd_dbg[738] !== gold[92][2]) begin
          nerr[738] = nerr[738] + 1; eh = eh + 1; if (firsth[738] < 0) begin firsth[738] = h; $fwrite(fbits, "%0d,%0d\n", h, 738); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 738; $display("  first mismatch node n_738 (738) at half cycle %0d", h); end
        end
        if (nd_dbg[739] !== gold[92][3]) begin
          nerr[739] = nerr[739] + 1; eh = eh + 1; if (firsth[739] < 0) begin firsth[739] = h; $fwrite(fbits, "%0d,%0d\n", h, 739); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 739; $display("  first mismatch node n_739 (739) at half cycle %0d", h); end
        end
        if (nd_dbg[740] !== gold[92][4]) begin
          nerr[740] = nerr[740] + 1; eh = eh + 1; if (firsth[740] < 0) begin firsth[740] = h; $fwrite(fbits, "%0d,%0d\n", h, 740); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 740; $display("  first mismatch node #aluresult2 (740) at half cycle %0d", h); end
        end
        if (nd_dbg[741] !== gold[92][5]) begin
          nerr[741] = nerr[741] + 1; eh = eh + 1; if (firsth[741] < 0) begin firsth[741] = h; $fwrite(fbits, "%0d,%0d\n", h, 741); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 741; $display("  first mismatch node dpc31_PCHPCH (741) at half cycle %0d", h); end
        end
        if (nd_dbg[742] !== gold[92][6]) begin
          nerr[742] = nerr[742] + 1; eh = eh + 1; if (firsth[742] < 0) begin firsth[742] = h; $fwrite(fbits, "%0d,%0d\n", h, 742); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 742; $display("  first mismatch node n_742 (742) at half cycle %0d", h); end
        end
        if (nd_dbg[743] !== gold[92][7]) begin
          nerr[743] = nerr[743] + 1; eh = eh + 1; if (firsth[743] < 0) begin firsth[743] = h; $fwrite(fbits, "%0d,%0d\n", h, 743); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 743; $display("  first mismatch node n_743 (743) at half cycle %0d", h); end
        end
        if (nd_dbg[744] !== gold[93][0]) begin
          nerr[744] = nerr[744] + 1; eh = eh + 1; if (firsth[744] < 0) begin firsth[744] = h; $fwrite(fbits, "%0d,%0d\n", h, 744); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 744; $display("  first mismatch node DBZ (744) at half cycle %0d", h); end
        end
        if (nd_dbg[746] !== gold[93][2]) begin
          nerr[746] = nerr[746] + 1; eh = eh + 1; if (firsth[746] < 0) begin firsth[746] = h; $fwrite(fbits, "%0d,%0d\n", h, 746); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 746; $display("  first mismatch node dor1 (746) at half cycle %0d", h); end
        end
        if (nd_dbg[747] !== gold[93][3]) begin
          nerr[747] = nerr[747] + 1; eh = eh + 1; if (firsth[747] < 0) begin firsth[747] = h; $fwrite(fbits, "%0d,%0d\n", h, 747); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 747; $display("  first mismatch node n_747 (747) at half cycle %0d", h); end
        end
        if (nd_dbg[748] !== gold[93][4]) begin
          nerr[748] = nerr[748] + 1; eh = eh + 1; if (firsth[748] < 0) begin firsth[748] = h; $fwrite(fbits, "%0d,%0d\n", h, 748); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 748; $display("  first mismatch node  (748) at half cycle %0d", h); end
        end
        if (nd_dbg[749] !== gold[93][5]) begin
          nerr[749] = nerr[749] + 1; eh = eh + 1; if (firsth[749] < 0) begin firsth[749] = h; $fwrite(fbits, "%0d,%0d\n", h, 749); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 749; $display("  first mismatch node  (749) at half cycle %0d", h); end
        end
        if (nd_dbg[750] !== gold[93][6]) begin
          nerr[750] = nerr[750] + 1; eh = eh + 1; if (firsth[750] < 0) begin firsth[750] = h; $fwrite(fbits, "%0d,%0d\n", h, 750); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 750; $display("  first mismatch node op-T2-php (750) at half cycle %0d", h); end
        end
        if (nd_dbg[753] !== gold[94][1]) begin
          nerr[753] = nerr[753] + 1; eh = eh + 1; if (firsth[753] < 0) begin firsth[753] = h; $fwrite(fbits, "%0d,%0d\n", h, 753); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 753; $display("  first mismatch node  (753) at half cycle %0d", h); end
        end
        if (nd_dbg[754] !== gold[94][2]) begin
          nerr[754] = nerr[754] + 1; eh = eh + 1; if (firsth[754] < 0) begin firsth[754] = h; $fwrite(fbits, "%0d,%0d\n", h, 754); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 754; $display("  first mismatch node  (754) at half cycle %0d", h); end
        end
        if (nd_dbg[755] !== gold[94][3]) begin
          nerr[755] = nerr[755] + 1; eh = eh + 1; if (firsth[755] < 0) begin firsth[755] = h; $fwrite(fbits, "%0d,%0d\n", h, 755); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 755; $display("  first mismatch node n_755 (755) at half cycle %0d", h); end
        end
        if (nd_dbg[756] !== gold[94][4]) begin
          nerr[756] = nerr[756] + 1; eh = eh + 1; if (firsth[756] < 0) begin firsth[756] = h; $fwrite(fbits, "%0d,%0d\n", h, 756); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 756; $display("  first mismatch node n_756 (756) at half cycle %0d", h); end
        end
        if (nd_dbg[757] !== gold[94][5]) begin
          nerr[757] = nerr[757] + 1; eh = eh + 1; if (firsth[757] < 0) begin firsth[757] = h; $fwrite(fbits, "%0d,%0d\n", h, 757); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 757; $display("  first mismatch node n_757 (757) at half cycle %0d", h); end
        end
        if (nd_dbg[758] !== gold[94][6]) begin
          nerr[758] = nerr[758] + 1; eh = eh + 1; if (firsth[758] < 0) begin firsth[758] = h; $fwrite(fbits, "%0d,%0d\n", h, 758); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 758; $display("  first mismatch node pd0 (758) at half cycle %0d", h); end
        end
        if (nd_dbg[759] !== gold[94][7]) begin
          nerr[759] = nerr[759] + 1; eh = eh + 1; if (firsth[759] < 0) begin firsth[759] = h; $fwrite(fbits, "%0d,%0d\n", h, 759); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 759; $display("  first mismatch node n_759 (759) at half cycle %0d", h); end
        end
        if (nd_dbg[760] !== gold[95][0]) begin
          nerr[760] = nerr[760] + 1; eh = eh + 1; if (firsth[760] < 0) begin firsth[760] = h; $fwrite(fbits, "%0d,%0d\n", h, 760); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 760; $display("  first mismatch node n_760 (760) at half cycle %0d", h); end
        end
        if (nd_dbg[761] !== gold[95][1]) begin
          nerr[761] = nerr[761] + 1; eh = eh + 1; if (firsth[761] < 0) begin firsth[761] = h; $fwrite(fbits, "%0d,%0d\n", h, 761); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 761; $display("  first mismatch node n_761 (761) at half cycle %0d", h); end
        end
        if (nd_dbg[762] !== gold[95][2]) begin
          nerr[762] = nerr[762] + 1; eh = eh + 1; if (firsth[762] < 0) begin firsth[762] = h; $fwrite(fbits, "%0d,%0d\n", h, 762); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 762; $display("  first mismatch node  (762) at half cycle %0d", h); end
        end
        if (nd_dbg[763] !== gold[95][3]) begin
          nerr[763] = nerr[763] + 1; eh = eh + 1; if (firsth[763] < 0) begin firsth[763] = h; $fwrite(fbits, "%0d,%0d\n", h, 763); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 763; $display("  first mismatch node n_763 (763) at half cycle %0d", h); end
        end
        if (nd_dbg[764] !== gold[95][4]) begin
          nerr[764] = nerr[764] + 1; eh = eh + 1; if (firsth[764] < 0) begin firsth[764] = h; $fwrite(fbits, "%0d,%0d\n", h, 764); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 764; $display("  first mismatch node op-jmp (764) at half cycle %0d", h); end
        end
        if (nd_dbg[765] !== gold[95][5]) begin
          nerr[765] = nerr[765] + 1; eh = eh + 1; if (firsth[765] < 0) begin firsth[765] = h; $fwrite(fbits, "%0d,%0d\n", h, 765); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 765; $display("  first mismatch node alu7 (765) at half cycle %0d", h); end
        end
        if (nd_dbg[766] !== gold[95][6]) begin
          nerr[766] = nerr[766] + 1; eh = eh + 1; if (firsth[766] < 0) begin firsth[766] = h; $fwrite(fbits, "%0d,%0d\n", h, 766); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 766; $display("  first mismatch node n_766 (766) at half cycle %0d", h); end
        end
        if (nd_dbg[767] !== gold[95][7]) begin
          nerr[767] = nerr[767] + 1; eh = eh + 1; if (firsth[767] < 0) begin firsth[767] = h; $fwrite(fbits, "%0d,%0d\n", h, 767); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 767; $display("  first mismatch node n_767 (767) at half cycle %0d", h); end
        end
        if (nd_dbg[768] !== gold[96][0]) begin
          nerr[768] = nerr[768] + 1; eh = eh + 1; if (firsth[768] < 0) begin firsth[768] = h; $fwrite(fbits, "%0d,%0d\n", h, 768); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 768; $display("  first mismatch node #ABH2 (768) at half cycle %0d", h); end
        end
        if (nd_dbg[769] !== gold[96][1]) begin
          nerr[769] = nerr[769] + 1; eh = eh + 1; if (firsth[769] < 0) begin firsth[769] = h; $fwrite(fbits, "%0d,%0d\n", h, 769); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 769; $display("  first mismatch node n_769 (769) at half cycle %0d", h); end
        end
        if (nd_dbg[770] !== gold[96][2]) begin
          nerr[770] = nerr[770] + 1; eh = eh + 1; if (firsth[770] < 0) begin firsth[770] = h; $fwrite(fbits, "%0d,%0d\n", h, 770); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 770; $display("  first mismatch node notRdy0.delay (770) at half cycle %0d", h); end
        end
        if (nd_dbg[771] !== gold[96][3]) begin
          nerr[771] = nerr[771] + 1; eh = eh + 1; if (firsth[771] < 0) begin firsth[771] = h; $fwrite(fbits, "%0d,%0d\n", h, 771); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 771; $display("  first mismatch node branch-back.phi1 (771) at half cycle %0d", h); end
        end
        if (nd_dbg[772] !== gold[96][4]) begin
          nerr[772] = nerr[772] + 1; eh = eh + 1; if (firsth[772] < 0) begin firsth[772] = h; $fwrite(fbits, "%0d,%0d\n", h, 772); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 772; $display("  first mismatch node n_772 (772) at half cycle %0d", h); end
        end
        if (nd_dbg[773] !== gold[96][5]) begin
          nerr[773] = nerr[773] + 1; eh = eh + 1; if (firsth[773] < 0) begin firsth[773] = h; $fwrite(fbits, "%0d,%0d\n", h, 773); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 773; $display("  first mismatch node  (773) at half cycle %0d", h); end
        end
        if (nd_dbg[774] !== gold[96][6]) begin
          nerr[774] = nerr[774] + 1; eh = eh + 1; if (firsth[774] < 0) begin firsth[774] = h; $fwrite(fbits, "%0d,%0d\n", h, 774); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 774; $display("  first mismatch node n_774 (774) at half cycle %0d", h); end
        end
        if (nd_dbg[775] !== gold[96][7]) begin
          nerr[775] = nerr[775] + 1; eh = eh + 1; if (firsth[775] < 0) begin firsth[775] = h; $fwrite(fbits, "%0d,%0d\n", h, 775); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 775; $display("  first mismatch node abh5 (775) at half cycle %0d", h); end
        end
        if (nd_dbg[776] !== gold[97][0]) begin
          nerr[776] = nerr[776] + 1; eh = eh + 1; if (firsth[776] < 0) begin firsth[776] = h; $fwrite(fbits, "%0d,%0d\n", h, 776); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 776; $display("  first mismatch node op-T5-jsr (776) at half cycle %0d", h); end
        end
        if (nd_dbg[778] !== gold[97][2]) begin
          nerr[778] = nerr[778] + 1; eh = eh + 1; if (firsth[778] < 0) begin firsth[778] = h; $fwrite(fbits, "%0d,%0d\n", h, 778); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 778; $display("  first mismatch node ONEBYTE (778) at half cycle %0d", h); end
        end
        if (nd_dbg[779] !== gold[97][3]) begin
          nerr[779] = nerr[779] + 1; eh = eh + 1; if (firsth[779] < 0) begin firsth[779] = h; $fwrite(fbits, "%0d,%0d\n", h, 779); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 779; $display("  first mismatch node n_779 (779) at half cycle %0d", h); end
        end
        if (nd_dbg[780] !== gold[97][4]) begin
          nerr[780] = nerr[780] + 1; eh = eh + 1; if (firsth[780] < 0) begin firsth[780] = h; $fwrite(fbits, "%0d,%0d\n", h, 780); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 780; $display("  first mismatch node #pchp0 (780) at half cycle %0d", h); end
        end
        if (nd_dbg[781] !== gold[97][5]) begin
          nerr[781] = nerr[781] + 1; eh = eh + 1; if (firsth[781] < 0) begin firsth[781] = h; $fwrite(fbits, "%0d,%0d\n", h, 781); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 781; $display("  first mismatch node  (781) at half cycle %0d", h); end
        end
        if (nd_dbg[782] !== gold[97][6]) begin
          nerr[782] = nerr[782] + 1; eh = eh + 1; if (firsth[782] < 0) begin firsth[782] = h; $fwrite(fbits, "%0d,%0d\n", h, 782); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 782; $display("  first mismatch node  (782) at half cycle %0d", h); end
        end
        if (nd_dbg[783] !== gold[97][7]) begin
          nerr[783] = nerr[783] + 1; eh = eh + 1; if (firsth[783] < 0) begin firsth[783] = h; $fwrite(fbits, "%0d,%0d\n", h, 783); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 783; $display("  first mismatch node  (783) at half cycle %0d", h); end
        end
        if (nd_dbg[784] !== gold[98][0]) begin
          nerr[784] = nerr[784] + 1; eh = eh + 1; if (firsth[784] < 0) begin firsth[784] = h; $fwrite(fbits, "%0d,%0d\n", h, 784); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 784; $display("  first mismatch node op-T5-rti (784) at half cycle %0d", h); end
        end
        if (nd_dbg[785] !== gold[98][1]) begin
          nerr[785] = nerr[785] + 1; eh = eh + 1; if (firsth[785] < 0) begin firsth[785] = h; $fwrite(fbits, "%0d,%0d\n", h, 785); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 785; $display("  first mismatch node n_785 (785) at half cycle %0d", h); end
        end
        if (nd_dbg[786] !== gold[98][2]) begin
          nerr[786] = nerr[786] + 1; eh = eh + 1; if (firsth[786] < 0) begin firsth[786] = h; $fwrite(fbits, "%0d,%0d\n", h, 786); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 786; $display("  first mismatch node op-T+-dex (786) at half cycle %0d", h); end
        end
        if (nd_dbg[787] !== gold[98][3]) begin
          nerr[787] = nerr[787] + 1; eh = eh + 1; if (firsth[787] < 0) begin firsth[787] = h; $fwrite(fbits, "%0d,%0d\n", h, 787); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 787; $display("  first mismatch node op-T0-sbc (787) at half cycle %0d", h); end
        end
        if (nd_dbg[788] !== gold[98][4]) begin
          nerr[788] = nerr[788] + 1; eh = eh + 1; if (firsth[788] < 0) begin firsth[788] = h; $fwrite(fbits, "%0d,%0d\n", h, 788); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 788; $display("  first mismatch node op-T2 (788) at half cycle %0d", h); end
        end
        if (nd_dbg[789] !== gold[98][5]) begin
          nerr[789] = nerr[789] + 1; eh = eh + 1; if (firsth[789] < 0) begin firsth[789] = h; $fwrite(fbits, "%0d,%0d\n", h, 789); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 789; $display("  first mismatch node n_789 (789) at half cycle %0d", h); end
        end
        if (nd_dbg[790] !== gold[98][6]) begin
          nerr[790] = nerr[790] + 1; eh = eh + 1; if (firsth[790] < 0) begin firsth[790] = h; $fwrite(fbits, "%0d,%0d\n", h, 790); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 790; $display("  first mismatch node n_790 (790) at half cycle %0d", h); end
        end
        if (nd_dbg[791] !== gold[98][7]) begin
          nerr[791] = nerr[791] + 1; eh = eh + 1; if (firsth[791] < 0) begin firsth[791] = h; $fwrite(fbits, "%0d,%0d\n", h, 791); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 791; $display("  first mismatch node op-push/pull (791) at half cycle %0d", h); end
        end
        if (nd_dbg[792] !== gold[99][0]) begin
          nerr[792] = nerr[792] + 1; eh = eh + 1; if (firsth[792] < 0) begin firsth[792] = h; $fwrite(fbits, "%0d,%0d\n", h, 792); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 792; $display("  first mismatch node #TWOCYCLE.phi1 (792) at half cycle %0d", h); end
        end
        if (nd_dbg[793] !== gold[99][1]) begin
          nerr[793] = nerr[793] + 1; eh = eh + 1; if (firsth[793] < 0) begin firsth[793] = h; $fwrite(fbits, "%0d,%0d\n", h, 793); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 793; $display("  first mismatch node n_793 (793) at half cycle %0d", h); end
        end
        if (nd_dbg[794] !== gold[99][2]) begin
          nerr[794] = nerr[794] + 1; eh = eh + 1; if (firsth[794] < 0) begin firsth[794] = h; $fwrite(fbits, "%0d,%0d\n", h, 794); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 794; $display("  first mismatch node n_794 (794) at half cycle %0d", h); end
        end
        if (nd_dbg[795] !== gold[99][3]) begin
          nerr[795] = nerr[795] + 1; eh = eh + 1; if (firsth[795] < 0) begin firsth[795] = h; $fwrite(fbits, "%0d,%0d\n", h, 795); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 795; $display("  first mismatch node  (795) at half cycle %0d", h); end
        end
        if (nd_dbg[796] !== gold[99][4]) begin
          nerr[796] = nerr[796] + 1; eh = eh + 1; if (firsth[796] < 0) begin firsth[796] = h; $fwrite(fbits, "%0d,%0d\n", h, 796); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 796; $display("  first mismatch node n_796 (796) at half cycle %0d", h); end
        end
        if (nd_dbg[797] !== gold[99][5]) begin
          nerr[797] = nerr[797] + 1; eh = eh + 1; if (firsth[797] < 0) begin firsth[797] = h; $fwrite(fbits, "%0d,%0d\n", h, 797); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 797; $display("  first mismatch node n_797 (797) at half cycle %0d", h); end
        end
        if (nd_dbg[798] !== gold[99][6]) begin
          nerr[798] = nerr[798] + 1; eh = eh + 1; if (firsth[798] < 0) begin firsth[798] = h; $fwrite(fbits, "%0d,%0d\n", h, 798); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 798; $display("  first mismatch node n_798 (798) at half cycle %0d", h); end
        end
        if (nd_dbg[799] !== gold[99][7]) begin
          nerr[799] = nerr[799] + 1; eh = eh + 1; if (firsth[799] < 0) begin firsth[799] = h; $fwrite(fbits, "%0d,%0d\n", h, 799); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 799; $display("  first mismatch node n_799 (799) at half cycle %0d", h); end
        end
        if (nd_dbg[800] !== gold[100][0]) begin
          nerr[800] = nerr[800] + 1; eh = eh + 1; if (firsth[800] < 0) begin firsth[800] = h; $fwrite(fbits, "%0d,%0d\n", h, 800); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 800; $display("  first mismatch node  (800) at half cycle %0d", h); end
        end
        if (nd_dbg[801] !== gold[100][1]) begin
          nerr[801] = nerr[801] + 1; eh = eh + 1; if (firsth[801] < 0) begin firsth[801] = h; $fwrite(fbits, "%0d,%0d\n", h, 801); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 801; $display("  first mismatch node dpc0_YSB (801) at half cycle %0d", h); end
        end
        if (nd_dbg[803] !== gold[100][3]) begin
          nerr[803] = nerr[803] + 1; eh = eh + 1; if (firsth[803] < 0) begin firsth[803] = h; $fwrite(fbits, "%0d,%0d\n", h, 803); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 803; $display("  first mismatch node A+B6 (803) at half cycle %0d", h); end
        end
        if (nd_dbg[804] !== gold[100][4]) begin
          nerr[804] = nerr[804] + 1; eh = eh + 1; if (firsth[804] < 0) begin firsth[804] = h; $fwrite(fbits, "%0d,%0d\n", h, 804); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 804; $display("  first mismatch node op-T4-brk/jsr (804) at half cycle %0d", h); end
        end
        if (nd_dbg[805] !== gold[100][5]) begin
          nerr[805] = nerr[805] + 1; eh = eh + 1; if (firsth[805] < 0) begin firsth[805] = h; $fwrite(fbits, "%0d,%0d\n", h, 805); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 805; $display("  first mismatch node n_805 (805) at half cycle %0d", h); end
        end
        if (nd_dbg[807] !== gold[100][7]) begin
          nerr[807] = nerr[807] + 1; eh = eh + 1; if (firsth[807] < 0) begin firsth[807] = h; $fwrite(fbits, "%0d,%0d\n", h, 807); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 807; $display("  first mismatch node n_807 (807) at half cycle %0d", h); end
        end
        if (nd_dbg[808] !== gold[101][0]) begin
          nerr[808] = nerr[808] + 1; eh = eh + 1; if (firsth[808] < 0) begin firsth[808] = h; $fwrite(fbits, "%0d,%0d\n", h, 808); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 808; $display("  first mismatch node C78 (808) at half cycle %0d", h); end
        end
        if (nd_dbg[809] !== gold[101][1]) begin
          nerr[809] = nerr[809] + 1; eh = eh + 1; if (firsth[809] < 0) begin firsth[809] = h; $fwrite(fbits, "%0d,%0d\n", h, 809); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 809; $display("  first mismatch node pd1.clearIR (809) at half cycle %0d", h); end
        end
        if (nd_dbg[810] !== gold[101][2]) begin
          nerr[810] = nerr[810] + 1; eh = eh + 1; if (firsth[810] < 0) begin firsth[810] = h; $fwrite(fbits, "%0d,%0d\n", h, 810); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 810; $display("  first mismatch node  (810) at half cycle %0d", h); end
        end
        if (nd_dbg[811] !== gold[101][3]) begin
          nerr[811] = nerr[811] + 1; eh = eh + 1; if (firsth[811] < 0) begin firsth[811] = h; $fwrite(fbits, "%0d,%0d\n", h, 811); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 811; $display("  first mismatch node n_811 (811) at half cycle %0d", h); end
        end
        if (nd_dbg[812] !== gold[101][4]) begin
          nerr[812] = nerr[812] + 1; eh = eh + 1; if (firsth[812] < 0) begin firsth[812] = h; $fwrite(fbits, "%0d,%0d\n", h, 812); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 812; $display("  first mismatch node  (812) at half cycle %0d", h); end
        end
        if (nd_dbg[813] !== gold[101][5]) begin
          nerr[813] = nerr[813] + 1; eh = eh + 1; if (firsth[813] < 0) begin firsth[813] = h; $fwrite(fbits, "%0d,%0d\n", h, 813); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 813; $display("  first mismatch node n_813 (813) at half cycle %0d", h); end
        end
        if (nd_dbg[815] !== gold[101][7]) begin
          nerr[815] = nerr[815] + 1; eh = eh + 1; if (firsth[815] < 0) begin firsth[815] = h; $fwrite(fbits, "%0d,%0d\n", h, 815); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 815; $display("  first mismatch node  (815) at half cycle %0d", h); end
        end
        if (nd_dbg[816] !== gold[102][0]) begin
          nerr[816] = nerr[816] + 1; eh = eh + 1; if (firsth[816] < 0) begin firsth[816] = h; $fwrite(fbits, "%0d,%0d\n", h, 816); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 816; $display("  first mismatch node n_816 (816) at half cycle %0d", h); end
        end
        if (nd_dbg[817] !== gold[102][1]) begin
          nerr[817] = nerr[817] + 1; eh = eh + 1; if (firsth[817] < 0) begin firsth[817] = h; $fwrite(fbits, "%0d,%0d\n", h, 817); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 817; $display("  first mismatch node #(AxB5).C45 (817) at half cycle %0d", h); end
        end
        if (nd_dbg[818] !== gold[102][2]) begin
          nerr[818] = nerr[818] + 1; eh = eh + 1; if (firsth[818] < 0) begin firsth[818] = h; $fwrite(fbits, "%0d,%0d\n", h, 818); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 818; $display("  first mismatch node n_818 (818) at half cycle %0d", h); end
        end
        if (nd_dbg[819] !== gold[102][3]) begin
          nerr[819] = nerr[819] + 1; eh = eh + 1; if (firsth[819] < 0) begin firsth[819] = h; $fwrite(fbits, "%0d,%0d\n", h, 819); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 819; $display("  first mismatch node  (819) at half cycle %0d", h); end
        end
        if (nd_dbg[821] !== gold[102][5]) begin
          nerr[821] = nerr[821] + 1; eh = eh + 1; if (firsth[821] < 0) begin firsth[821] = h; $fwrite(fbits, "%0d,%0d\n", h, 821); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 821; $display("  first mismatch node ADH/ABH (821) at half cycle %0d", h); end
        end
        if (nd_dbg[822] !== gold[102][6]) begin
          nerr[822] = nerr[822] + 1; eh = eh + 1; if (firsth[822] < 0) begin firsth[822] = h; $fwrite(fbits, "%0d,%0d\n", h, 822); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 822; $display("  first mismatch node op-T+-adc/sbc (822) at half cycle %0d", h); end
        end
        if (nd_dbg[823] !== gold[102][7]) begin
          nerr[823] = nerr[823] + 1; eh = eh + 1; if (firsth[823] < 0) begin firsth[823] = h; $fwrite(fbits, "%0d,%0d\n", h, 823); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 823; $display("  first mismatch node notdor3 (823) at half cycle %0d", h); end
        end
        if (nd_dbg[824] !== gold[103][0]) begin
          nerr[824] = nerr[824] + 1; eh = eh + 1; if (firsth[824] < 0) begin firsth[824] = h; $fwrite(fbits, "%0d,%0d\n", h, 824); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 824; $display("  first mismatch node n_824 (824) at half cycle %0d", h); end
        end
        if (nd_dbg[825] !== gold[103][1]) begin
          nerr[825] = nerr[825] + 1; eh = eh + 1; if (firsth[825] < 0) begin firsth[825] = h; $fwrite(fbits, "%0d,%0d\n", h, 825); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 825; $display("  first mismatch node #ABL3 (825) at half cycle %0d", h); end
        end
        if (nd_dbg[826] !== gold[103][2]) begin
          nerr[826] = nerr[826] + 1; eh = eh + 1; if (firsth[826] < 0) begin firsth[826] = h; $fwrite(fbits, "%0d,%0d\n", h, 826); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 826; $display("  first mismatch node n_826 (826) at half cycle %0d", h); end
        end
        if (nd_dbg[827] !== gold[103][3]) begin
          nerr[827] = nerr[827] + 1; eh = eh + 1; if (firsth[827] < 0) begin firsth[827] = h; $fwrite(fbits, "%0d,%0d\n", h, 827); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 827; $display("  first mismatch node D1x1 (827) at half cycle %0d", h); end
        end
        if (nd_dbg[830] !== gold[103][6]) begin
          nerr[830] = nerr[830] + 1; eh = eh + 1; if (firsth[830] < 0) begin firsth[830] = h; $fwrite(fbits, "%0d,%0d\n", h, 830); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 830; $display("  first mismatch node n_830 (830) at half cycle %0d", h); end
        end
        if (nd_dbg[831] !== gold[103][7]) begin
          nerr[831] = nerr[831] + 1; eh = eh + 1; if (firsth[831] < 0) begin firsth[831] = h; $fwrite(fbits, "%0d,%0d\n", h, 831); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 831; $display("  first mismatch node n_831 (831) at half cycle %0d", h); end
        end
        if (nd_dbg[833] !== gold[104][1]) begin
          nerr[833] = nerr[833] + 1; eh = eh + 1; if (firsth[833] < 0) begin firsth[833] = h; $fwrite(fbits, "%0d,%0d\n", h, 833); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 833; $display("  first mismatch node idb6 (833) at half cycle %0d", h); end
        end
        if (nd_dbg[834] !== gold[104][2]) begin
          nerr[834] = nerr[834] + 1; eh = eh + 1; if (firsth[834] < 0) begin firsth[834] = h; $fwrite(fbits, "%0d,%0d\n", h, 834); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 834; $display("  first mismatch node n_834 (834) at half cycle %0d", h); end
        end
        if (nd_dbg[835] !== gold[104][3]) begin
          nerr[835] = nerr[835] + 1; eh = eh + 1; if (firsth[835] < 0) begin firsth[835] = h; $fwrite(fbits, "%0d,%0d\n", h, 835); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 835; $display("  first mismatch node n_835 (835) at half cycle %0d", h); end
        end
        if (nd_dbg[836] !== gold[104][4]) begin
          nerr[836] = nerr[836] + 1; eh = eh + 1; if (firsth[836] < 0) begin firsth[836] = h; $fwrite(fbits, "%0d,%0d\n", h, 836); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 836; $display("  first mismatch node n_836 (836) at half cycle %0d", h); end
        end
        if (nd_dbg[837] !== gold[104][5]) begin
          nerr[837] = nerr[837] + 1; eh = eh + 1; if (firsth[837] < 0) begin firsth[837] = h; $fwrite(fbits, "%0d,%0d\n", h, 837); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 837; $display("  first mismatch node  (837) at half cycle %0d", h); end
        end
        if (nd_dbg[838] !== gold[104][6]) begin
          nerr[838] = nerr[838] + 1; eh = eh + 1; if (firsth[838] < 0) begin firsth[838] = h; $fwrite(fbits, "%0d,%0d\n", h, 838); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 838; $display("  first mismatch node  (838) at half cycle %0d", h); end
        end
        if (nd_dbg[839] !== gold[104][7]) begin
          nerr[839] = nerr[839] + 1; eh = eh + 1; if (firsth[839] < 0) begin firsth[839] = h; $fwrite(fbits, "%0d,%0d\n", h, 839); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 839; $display("  first mismatch node n_839 (839) at half cycle %0d", h); end
        end
        if (nd_dbg[840] !== gold[105][0]) begin
          nerr[840] = nerr[840] + 1; eh = eh + 1; if (firsth[840] < 0) begin firsth[840] = h; $fwrite(fbits, "%0d,%0d\n", h, 840); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 840; $display("  first mismatch node #op-branch-bit6 (840) at half cycle %0d", h); end
        end
        if (nd_dbg[841] !== gold[105][1]) begin
          nerr[841] = nerr[841] + 1; eh = eh + 1; if (firsth[841] < 0) begin firsth[841] = h; $fwrite(fbits, "%0d,%0d\n", h, 841); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 841; $display("  first mismatch node #A.B1 (841) at half cycle %0d", h); end
        end
        if (nd_dbg[842] !== gold[105][2]) begin
          nerr[842] = nerr[842] + 1; eh = eh + 1; if (firsth[842] < 0) begin firsth[842] = h; $fwrite(fbits, "%0d,%0d\n", h, 842); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 842; $display("  first mismatch node n_842 (842) at half cycle %0d", h); end
        end
        if (nd_dbg[844] !== gold[105][4]) begin
          nerr[844] = nerr[844] + 1; eh = eh + 1; if (firsth[844] < 0) begin firsth[844] = h; $fwrite(fbits, "%0d,%0d\n", h, 844); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 844; $display("  first mismatch node n_844 (844) at half cycle %0d", h); end
        end
        if (nd_dbg[845] !== gold[105][5]) begin
          nerr[845] = nerr[845] + 1; eh = eh + 1; if (firsth[845] < 0) begin firsth[845] = h; $fwrite(fbits, "%0d,%0d\n", h, 845); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 845; $display("  first mismatch node n_845 (845) at half cycle %0d", h); end
        end
        if (nd_dbg[846] !== gold[105][6]) begin
          nerr[846] = nerr[846] + 1; eh = eh + 1; if (firsth[846] < 0) begin firsth[846] = h; $fwrite(fbits, "%0d,%0d\n", h, 846); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 846; $display("  first mismatch node  (846) at half cycle %0d", h); end
        end
        if (nd_dbg[847] !== gold[105][7]) begin
          nerr[847] = nerr[847] + 1; eh = eh + 1; if (firsth[847] < 0) begin firsth[847] = h; $fwrite(fbits, "%0d,%0d\n", h, 847); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 847; $display("  first mismatch node  (847) at half cycle %0d", h); end
        end
        if (nd_dbg[848] !== gold[106][0]) begin
          nerr[848] = nerr[848] + 1; eh = eh + 1; if (firsth[848] < 0) begin firsth[848] = h; $fwrite(fbits, "%0d,%0d\n", h, 848); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 848; $display("  first mismatch node pipeUNK33 (848) at half cycle %0d", h); end
        end
        if (nd_dbg[849] !== gold[106][1]) begin
          nerr[849] = nerr[849] + 1; eh = eh + 1; if (firsth[849] < 0) begin firsth[849] = h; $fwrite(fbits, "%0d,%0d\n", h, 849); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 849; $display("  first mismatch node n_849 (849) at half cycle %0d", h); end
        end
        if (nd_dbg[850] !== gold[106][2]) begin
          nerr[850] = nerr[850] + 1; eh = eh + 1; if (firsth[850] < 0) begin firsth[850] = h; $fwrite(fbits, "%0d,%0d\n", h, 850); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 850; $display("  first mismatch node n_850 (850) at half cycle %0d", h); end
        end
        if (nd_dbg[851] !== gold[106][3]) begin
          nerr[851] = nerr[851] + 1; eh = eh + 1; if (firsth[851] < 0) begin firsth[851] = h; $fwrite(fbits, "%0d,%0d\n", h, 851); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 851; $display("  first mismatch node #TWOCYCLE (851) at half cycle %0d", h); end
        end
        if (nd_dbg[852] !== gold[106][4]) begin
          nerr[852] = nerr[852] + 1; eh = eh + 1; if (firsth[852] < 0) begin firsth[852] = h; $fwrite(fbits, "%0d,%0d\n", h, 852); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 852; $display("  first mismatch node  (852) at half cycle %0d", h); end
        end
        if (nd_dbg[853] !== gold[106][5]) begin
          nerr[853] = nerr[853] + 1; eh = eh + 1; if (firsth[853] < 0) begin firsth[853] = h; $fwrite(fbits, "%0d,%0d\n", h, 853); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 853; $display("  first mismatch node n_853 (853) at half cycle %0d", h); end
        end
        if (nd_dbg[854] !== gold[106][6]) begin
          nerr[854] = nerr[854] + 1; eh = eh + 1; if (firsth[854] < 0) begin firsth[854] = h; $fwrite(fbits, "%0d,%0d\n", h, 854); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 854; $display("  first mismatch node n_854 (854) at half cycle %0d", h); end
        end
        if (nd_dbg[855] !== gold[106][7]) begin
          nerr[855] = nerr[855] + 1; eh = eh + 1; if (firsth[855] < 0) begin firsth[855] = h; $fwrite(fbits, "%0d,%0d\n", h, 855); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 855; $display("  first mismatch node n_855 (855) at half cycle %0d", h); end
        end
        if (nd_dbg[856] !== gold[107][0]) begin
          nerr[856] = nerr[856] + 1; eh = eh + 1; if (firsth[856] < 0) begin firsth[856] = h; $fwrite(fbits, "%0d,%0d\n", h, 856); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 856; $display("  first mismatch node n_856 (856) at half cycle %0d", h); end
        end
        if (nd_dbg[857] !== gold[107][1]) begin
          nerr[857] = nerr[857] + 1; eh = eh + 1; if (firsth[857] < 0) begin firsth[857] = h; $fwrite(fbits, "%0d,%0d\n", h, 857); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 857; $display("  first mismatch node op-rti/rts (857) at half cycle %0d", h); end
        end
        if (nd_dbg[859] !== gold[107][3]) begin
          nerr[859] = nerr[859] + 1; eh = eh + 1; if (firsth[859] < 0) begin firsth[859] = h; $fwrite(fbits, "%0d,%0d\n", h, 859); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 859; $display("  first mismatch node dpc9_DBADD (859) at half cycle %0d", h); end
        end
        if (nd_dbg[860] !== gold[107][4]) begin
          nerr[860] = nerr[860] + 1; eh = eh + 1; if (firsth[860] < 0) begin firsth[860] = h; $fwrite(fbits, "%0d,%0d\n", h, 860); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 860; $display("  first mismatch node #(AxB3).C23 (860) at half cycle %0d", h); end
        end
        if (nd_dbg[861] !== gold[107][5]) begin
          nerr[861] = nerr[861] + 1; eh = eh + 1; if (firsth[861] < 0) begin firsth[861] = h; $fwrite(fbits, "%0d,%0d\n", h, 861); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 861; $display("  first mismatch node  (861) at half cycle %0d", h); end
        end
        if (nd_dbg[862] !== gold[107][6]) begin
          nerr[862] = nerr[862] + 1; eh = eh + 1; if (firsth[862] < 0) begin firsth[862] = h; $fwrite(fbits, "%0d,%0d\n", h, 862); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 862; $display("  first mismatch node n_862 (862) at half cycle %0d", h); end
        end
        if (nd_dbg[863] !== gold[107][7]) begin
          nerr[863] = nerr[863] + 1; eh = eh + 1; if (firsth[863] < 0) begin firsth[863] = h; $fwrite(fbits, "%0d,%0d\n", h, 863); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 863; $display("  first mismatch node dpc43_DL/DB (863) at half cycle %0d", h); end
        end
        if (nd_dbg[864] !== gold[108][0]) begin
          nerr[864] = nerr[864] + 1; eh = eh + 1; if (firsth[864] < 0) begin firsth[864] = h; $fwrite(fbits, "%0d,%0d\n", h, 864); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 864; $display("  first mismatch node n_864 (864) at half cycle %0d", h); end
        end
        if (nd_dbg[865] !== gold[108][1]) begin
          nerr[865] = nerr[865] + 1; eh = eh + 1; if (firsth[865] < 0) begin firsth[865] = h; $fwrite(fbits, "%0d,%0d\n", h, 865); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 865; $display("  first mismatch node n_865 (865) at half cycle %0d", h); end
        end
        if (nd_dbg[867] !== gold[108][3]) begin
          nerr[867] = nerr[867] + 1; eh = eh + 1; if (firsth[867] < 0) begin firsth[867] = h; $fwrite(fbits, "%0d,%0d\n", h, 867); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 867; $display("  first mismatch node  (867) at half cycle %0d", h); end
        end
        if (nd_dbg[869] !== gold[108][5]) begin
          nerr[869] = nerr[869] + 1; eh = eh + 1; if (firsth[869] < 0) begin firsth[869] = h; $fwrite(fbits, "%0d,%0d\n", h, 869); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 869; $display("  first mismatch node n_869 (869) at half cycle %0d", h); end
        end
        if (nd_dbg[870] !== gold[108][6]) begin
          nerr[870] = nerr[870] + 1; eh = eh + 1; if (firsth[870] < 0) begin firsth[870] = h; $fwrite(fbits, "%0d,%0d\n", h, 870); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 870; $display("  first mismatch node idl1 (870) at half cycle %0d", h); end
        end
        if (nd_dbg[871] !== gold[108][7]) begin
          nerr[871] = nerr[871] + 1; eh = eh + 1; if (firsth[871] < 0) begin firsth[871] = h; $fwrite(fbits, "%0d,%0d\n", h, 871); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 871; $display("  first mismatch node n_871 (871) at half cycle %0d", h); end
        end
        if (nd_dbg[872] !== gold[109][0]) begin
          nerr[872] = nerr[872] + 1; eh = eh + 1; if (firsth[872] < 0) begin firsth[872] = h; $fwrite(fbits, "%0d,%0d\n", h, 872); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 872; $display("  first mismatch node alu1 (872) at half cycle %0d", h); end
        end
        if (nd_dbg[873] !== gold[109][1]) begin
          nerr[873] = nerr[873] + 1; eh = eh + 1; if (firsth[873] < 0) begin firsth[873] = h; $fwrite(fbits, "%0d,%0d\n", h, 873); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 873; $display("  first mismatch node notdor4 (873) at half cycle %0d", h); end
        end
        if (nd_dbg[874] !== gold[109][2]) begin
          nerr[874] = nerr[874] + 1; eh = eh + 1; if (firsth[874] < 0) begin firsth[874] = h; $fwrite(fbits, "%0d,%0d\n", h, 874); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 874; $display("  first mismatch node dpc6_SBS (874) at half cycle %0d", h); end
        end
        if (nd_dbg[875] !== gold[109][3]) begin
          nerr[875] = nerr[875] + 1; eh = eh + 1; if (firsth[875] < 0) begin firsth[875] = h; $fwrite(fbits, "%0d,%0d\n", h, 875); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 875; $display("  first mismatch node n_875 (875) at half cycle %0d", h); end
        end
        if (nd_dbg[876] !== gold[109][4]) begin
          nerr[876] = nerr[876] + 1; eh = eh + 1; if (firsth[876] < 0) begin firsth[876] = h; $fwrite(fbits, "%0d,%0d\n", h, 876); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 876; $display("  first mismatch node n_876 (876) at half cycle %0d", h); end
        end
        if (nd_dbg[877] !== gold[109][5]) begin
          nerr[877] = nerr[877] + 1; eh = eh + 1; if (firsth[877] < 0) begin firsth[877] = h; $fwrite(fbits, "%0d,%0d\n", h, 877); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 877; $display("  first mismatch node n_877 (877) at half cycle %0d", h); end
        end
        if (nd_dbg[878] !== gold[109][6]) begin
          nerr[878] = nerr[878] + 1; eh = eh + 1; if (firsth[878] < 0) begin firsth[878] = h; $fwrite(fbits, "%0d,%0d\n", h, 878); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 878; $display("  first mismatch node n_878 (878) at half cycle %0d", h); end
        end
        if (nd_dbg[879] !== gold[109][7]) begin
          nerr[879] = nerr[879] + 1; eh = eh + 1; if (firsth[879] < 0) begin firsth[879] = h; $fwrite(fbits, "%0d,%0d\n", h, 879); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 879; $display("  first mismatch node fetch (879) at half cycle %0d", h); end
        end
        if (nd_dbg[880] !== gold[110][0]) begin
          nerr[880] = nerr[880] + 1; eh = eh + 1; if (firsth[880] < 0) begin firsth[880] = h; $fwrite(fbits, "%0d,%0d\n", h, 880); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 880; $display("  first mismatch node n_880 (880) at half cycle %0d", h); end
        end
        if (nd_dbg[881] !== gold[110][1]) begin
          nerr[881] = nerr[881] + 1; eh = eh + 1; if (firsth[881] < 0) begin firsth[881] = h; $fwrite(fbits, "%0d,%0d\n", h, 881); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 881; $display("  first mismatch node n_881 (881) at half cycle %0d", h); end
        end
        if (nd_dbg[882] !== gold[110][2]) begin
          nerr[882] = nerr[882] + 1; eh = eh + 1; if (firsth[882] < 0) begin firsth[882] = h; $fwrite(fbits, "%0d,%0d\n", h, 882); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 882; $display("  first mismatch node  (882) at half cycle %0d", h); end
        end
        if (nd_dbg[883] !== gold[110][3]) begin
          nerr[883] = nerr[883] + 1; eh = eh + 1; if (firsth[883] < 0) begin firsth[883] = h; $fwrite(fbits, "%0d,%0d\n", h, 883); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 883; $display("  first mismatch node n_883 (883) at half cycle %0d", h); end
        end
        if (nd_dbg[884] !== gold[110][4]) begin
          nerr[884] = nerr[884] + 1; eh = eh + 1; if (firsth[884] < 0) begin firsth[884] = h; $fwrite(fbits, "%0d,%0d\n", h, 884); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 884; $display("  first mismatch node #(AxB)3 (884) at half cycle %0d", h); end
        end
        if (nd_dbg[885] !== gold[110][5]) begin
          nerr[885] = nerr[885] + 1; eh = eh + 1; if (firsth[885] < 0) begin firsth[885] = h; $fwrite(fbits, "%0d,%0d\n", h, 885); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 885; $display("  first mismatch node  (885) at half cycle %0d", h); end
        end
        if (nd_dbg[886] !== gold[110][6]) begin
          nerr[886] = nerr[886] + 1; eh = eh + 1; if (firsth[886] < 0) begin firsth[886] = h; $fwrite(fbits, "%0d,%0d\n", h, 886); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 886; $display("  first mismatch node n_886 (886) at half cycle %0d", h); end
        end
        if (nd_dbg[887] !== gold[110][7]) begin
          nerr[887] = nerr[887] + 1; eh = eh + 1; if (firsth[887] < 0) begin firsth[887] = h; $fwrite(fbits, "%0d,%0d\n", h, 887); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 887; $display("  first mismatch node ab6 (887) at half cycle %0d", h); end
        end
        if (nd_dbg[888] !== gold[111][0]) begin
          nerr[888] = nerr[888] + 1; eh = eh + 1; if (firsth[888] < 0) begin firsth[888] = h; $fwrite(fbits, "%0d,%0d\n", h, 888); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 888; $display("  first mismatch node #IRQP (888) at half cycle %0d", h); end
        end
        if (nd_dbg[889] !== gold[111][1]) begin
          nerr[889] = nerr[889] + 1; eh = eh + 1; if (firsth[889] < 0) begin firsth[889] = h; $fwrite(fbits, "%0d,%0d\n", h, 889); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 889; $display("  first mismatch node n_889 (889) at half cycle %0d", h); end
        end
        if (nd_dbg[890] !== gold[111][2]) begin
          nerr[890] = nerr[890] + 1; eh = eh + 1; if (firsth[890] < 0) begin firsth[890] = h; $fwrite(fbits, "%0d,%0d\n", h, 890); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 890; $display("  first mismatch node notx2 (890) at half cycle %0d", h); end
        end
        if (nd_dbg[891] !== gold[111][3]) begin
          nerr[891] = nerr[891] + 1; eh = eh + 1; if (firsth[891] < 0) begin firsth[891] = h; $fwrite(fbits, "%0d,%0d\n", h, 891); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 891; $display("  first mismatch node n_891 (891) at half cycle %0d", h); end
        end
        if (nd_dbg[892] !== gold[111][4]) begin
          nerr[892] = nerr[892] + 1; eh = eh + 1; if (firsth[892] < 0) begin firsth[892] = h; $fwrite(fbits, "%0d,%0d\n", h, 892); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 892; $display("  first mismatch node idb4 (892) at half cycle %0d", h); end
        end
        if (nd_dbg[894] !== gold[111][6]) begin
          nerr[894] = nerr[894] + 1; eh = eh + 1; if (firsth[894] < 0) begin firsth[894] = h; $fwrite(fbits, "%0d,%0d\n", h, 894); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 894; $display("  first mismatch node pd3 (894) at half cycle %0d", h); end
        end
        if (nd_dbg[895] !== gold[111][7]) begin
          nerr[895] = nerr[895] + 1; eh = eh + 1; if (firsth[895] < 0) begin firsth[895] = h; $fwrite(fbits, "%0d,%0d\n", h, 895); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 895; $display("  first mismatch node notir6 (895) at half cycle %0d", h); end
        end
        if (nd_dbg[896] !== gold[112][0]) begin
          nerr[896] = nerr[896] + 1; eh = eh + 1; if (firsth[896] < 0) begin firsth[896] = h; $fwrite(fbits, "%0d,%0d\n", h, 896); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 896; $display("  first mismatch node n_896 (896) at half cycle %0d", h); end
        end
        if (nd_dbg[898] !== gold[112][2]) begin
          nerr[898] = nerr[898] + 1; eh = eh + 1; if (firsth[898] < 0) begin firsth[898] = h; $fwrite(fbits, "%0d,%0d\n", h, 898); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 898; $display("  first mismatch node dpc39_PCLPCL (898) at half cycle %0d", h); end
        end
        if (nd_dbg[899] !== gold[112][3]) begin
          nerr[899] = nerr[899] + 1; eh = eh + 1; if (firsth[899] < 0) begin firsth[899] = h; $fwrite(fbits, "%0d,%0d\n", h, 899); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 899; $display("  first mismatch node pipeUNK18 (899) at half cycle %0d", h); end
        end
        if (nd_dbg[900] !== gold[112][4]) begin
          nerr[900] = nerr[900] + 1; eh = eh + 1; if (firsth[900] < 0) begin firsth[900] = h; $fwrite(fbits, "%0d,%0d\n", h, 900); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 900; $display("  first mismatch node pcl4 (900) at half cycle %0d", h); end
        end
        if (nd_dbg[901] !== gold[112][5]) begin
          nerr[901] = nerr[901] + 1; eh = eh + 1; if (firsth[901] < 0) begin firsth[901] = h; $fwrite(fbits, "%0d,%0d\n", h, 901); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 901; $display("  first mismatch node #DA-ADD1 (901) at half cycle %0d", h); end
        end
        if (nd_dbg[902] !== gold[112][6]) begin
          nerr[902] = nerr[902] + 1; eh = eh + 1; if (firsth[902] < 0) begin firsth[902] = h; $fwrite(fbits, "%0d,%0d\n", h, 902); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 902; $display("  first mismatch node n_902 (902) at half cycle %0d", h); end
        end
        if (nd_dbg[903] !== gold[112][7]) begin
          nerr[903] = nerr[903] + 1; eh = eh + 1; if (firsth[903] < 0) begin firsth[903] = h; $fwrite(fbits, "%0d,%0d\n", h, 903); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 903; $display("  first mismatch node n_903 (903) at half cycle %0d", h); end
        end
        if (nd_dbg[904] !== gold[113][0]) begin
          nerr[904] = nerr[904] + 1; eh = eh + 1; if (firsth[904] < 0) begin firsth[904] = h; $fwrite(fbits, "%0d,%0d\n", h, 904); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 904; $display("  first mismatch node op-T3-mem-zp-idx (904) at half cycle %0d", h); end
        end
        if (nd_dbg[905] !== gold[113][1]) begin
          nerr[905] = nerr[905] + 1; eh = eh + 1; if (firsth[905] < 0) begin firsth[905] = h; $fwrite(fbits, "%0d,%0d\n", h, 905); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 905; $display("  first mismatch node  (905) at half cycle %0d", h); end
        end
        if (nd_dbg[906] !== gold[113][2]) begin
          nerr[906] = nerr[906] + 1; eh = eh + 1; if (firsth[906] < 0) begin firsth[906] = h; $fwrite(fbits, "%0d,%0d\n", h, 906); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 906; $display("  first mismatch node n_906 (906) at half cycle %0d", h); end
        end
        if (nd_dbg[907] !== gold[113][3]) begin
          nerr[907] = nerr[907] + 1; eh = eh + 1; if (firsth[907] < 0) begin firsth[907] = h; $fwrite(fbits, "%0d,%0d\n", h, 907); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 907; $display("  first mismatch node #ABH1 (907) at half cycle %0d", h); end
        end
        if (nd_dbg[908] !== gold[113][4]) begin
          nerr[908] = nerr[908] + 1; eh = eh + 1; if (firsth[908] < 0) begin firsth[908] = h; $fwrite(fbits, "%0d,%0d\n", h, 908); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 908; $display("  first mismatch node  (908) at half cycle %0d", h); end
        end
        if (nd_dbg[909] !== gold[113][5]) begin
          nerr[909] = nerr[909] + 1; eh = eh + 1; if (firsth[909] < 0) begin firsth[909] = h; $fwrite(fbits, "%0d,%0d\n", h, 909); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 909; $display("  first mismatch node t5 (909) at half cycle %0d", h); end
        end
        if (nd_dbg[910] !== gold[113][6]) begin
          nerr[910] = nerr[910] + 1; eh = eh + 1; if (firsth[910] < 0) begin firsth[910] = h; $fwrite(fbits, "%0d,%0d\n", h, 910); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 910; $display("  first mismatch node alucin (910) at half cycle %0d", h); end
        end
        if (nd_dbg[911] !== gold[113][7]) begin
          nerr[911] = nerr[911] + 1; eh = eh + 1; if (firsth[911] < 0) begin firsth[911] = h; $fwrite(fbits, "%0d,%0d\n", h, 911); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 911; $display("  first mismatch node n_911 (911) at half cycle %0d", h); end
        end
        if (nd_dbg[912] !== gold[114][0]) begin
          nerr[912] = nerr[912] + 1; eh = eh + 1; if (firsth[912] < 0) begin firsth[912] = h; $fwrite(fbits, "%0d,%0d\n", h, 912); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 912; $display("  first mismatch node n_912 (912) at half cycle %0d", h); end
        end
        if (nd_dbg[913] !== gold[114][1]) begin
          nerr[913] = nerr[913] + 1; eh = eh + 1; if (firsth[913] < 0) begin firsth[913] = h; $fwrite(fbits, "%0d,%0d\n", h, 913); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 913; $display("  first mismatch node n_913 (913) at half cycle %0d", h); end
        end
        if (nd_dbg[914] !== gold[114][2]) begin
          nerr[914] = nerr[914] + 1; eh = eh + 1; if (firsth[914] < 0) begin firsth[914] = h; $fwrite(fbits, "%0d,%0d\n", h, 914); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 914; $display("  first mismatch node n_914 (914) at half cycle %0d", h); end
        end
        if (nd_dbg[915] !== gold[114][3]) begin
          nerr[915] = nerr[915] + 1; eh = eh + 1; if (firsth[915] < 0) begin firsth[915] = h; $fwrite(fbits, "%0d,%0d\n", h, 915); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 915; $display("  first mismatch node  (915) at half cycle %0d", h); end
        end
        if (nd_dbg[916] !== gold[114][4]) begin
          nerr[916] = nerr[916] + 1; eh = eh + 1; if (firsth[916] < 0) begin firsth[916] = h; $fwrite(fbits, "%0d,%0d\n", h, 916); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 916; $display("  first mismatch node n_916 (916) at half cycle %0d", h); end
        end
        if (nd_dbg[917] !== gold[114][5]) begin
          nerr[917] = nerr[917] + 1; eh = eh + 1; if (firsth[917] < 0) begin firsth[917] = h; $fwrite(fbits, "%0d,%0d\n", h, 917); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 917; $display("  first mismatch node  (917) at half cycle %0d", h); end
        end
        if (nd_dbg[918] !== gold[114][6]) begin
          nerr[918] = nerr[918] + 1; eh = eh + 1; if (firsth[918] < 0) begin firsth[918] = h; $fwrite(fbits, "%0d,%0d\n", h, 918); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 918; $display("  first mismatch node A+B4 (918) at half cycle %0d", h); end
        end
        if (nd_dbg[919] !== gold[114][7]) begin
          nerr[919] = nerr[919] + 1; eh = eh + 1; if (firsth[919] < 0) begin firsth[919] = h; $fwrite(fbits, "%0d,%0d\n", h, 919); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 919; $display("  first mismatch node n_919 (919) at half cycle %0d", h); end
        end
        if (nd_dbg[920] !== gold[115][0]) begin
          nerr[920] = nerr[920] + 1; eh = eh + 1; if (firsth[920] < 0) begin firsth[920] = h; $fwrite(fbits, "%0d,%0d\n", h, 920); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 920; $display("  first mismatch node n_920 (920) at half cycle %0d", h); end
        end
        if (nd_dbg[921] !== gold[115][1]) begin
          nerr[921] = nerr[921] + 1; eh = eh + 1; if (firsth[921] < 0) begin firsth[921] = h; $fwrite(fbits, "%0d,%0d\n", h, 921); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 921; $display("  first mismatch node dpc17_SUMS (921) at half cycle %0d", h); end
        end
        if (nd_dbg[922] !== gold[115][2]) begin
          nerr[922] = nerr[922] + 1; eh = eh + 1; if (firsth[922] < 0) begin firsth[922] = h; $fwrite(fbits, "%0d,%0d\n", h, 922); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 922; $display("  first mismatch node n_922 (922) at half cycle %0d", h); end
        end
        if (nd_dbg[923] !== gold[115][3]) begin
          nerr[923] = nerr[923] + 1; eh = eh + 1; if (firsth[923] < 0) begin firsth[923] = h; $fwrite(fbits, "%0d,%0d\n", h, 923); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 923; $display("  first mismatch node n_923 (923) at half cycle %0d", h); end
        end
        if (nd_dbg[925] !== gold[115][5]) begin
          nerr[925] = nerr[925] + 1; eh = eh + 1; if (firsth[925] < 0) begin firsth[925] = h; $fwrite(fbits, "%0d,%0d\n", h, 925); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 925; $display("  first mismatch node #op-store (925) at half cycle %0d", h); end
        end
        if (nd_dbg[926] !== gold[115][6]) begin
          nerr[926] = nerr[926] + 1; eh = eh + 1; if (firsth[926] < 0) begin firsth[926] = h; $fwrite(fbits, "%0d,%0d\n", h, 926); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 926; $display("  first mismatch node C1x5Reset (926) at half cycle %0d", h); end
        end
        if (nd_dbg[928] !== gold[116][0]) begin
          nerr[928] = nerr[928] + 1; eh = eh + 1; if (firsth[928] < 0) begin firsth[928] = h; $fwrite(fbits, "%0d,%0d\n", h, 928); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 928; $display("  first mismatch node n_928 (928) at half cycle %0d", h); end
        end
        if (nd_dbg[929] !== gold[116][1]) begin
          nerr[929] = nerr[929] + 1; eh = eh + 1; if (firsth[929] < 0) begin firsth[929] = h; $fwrite(fbits, "%0d,%0d\n", h, 929); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 929; $display("  first mismatch node n_929 (929) at half cycle %0d", h); end
        end
        if (nd_dbg[930] !== gold[116][2]) begin
          nerr[930] = nerr[930] + 1; eh = eh + 1; if (firsth[930] < 0) begin firsth[930] = h; $fwrite(fbits, "%0d,%0d\n", h, 930); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 930; $display("  first mismatch node  (930) at half cycle %0d", h); end
        end
        if (nd_dbg[931] !== gold[116][3]) begin
          nerr[931] = nerr[931] + 1; eh = eh + 1; if (firsth[931] < 0) begin firsth[931] = h; $fwrite(fbits, "%0d,%0d\n", h, 931); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 931; $display("  first mismatch node n_931 (931) at half cycle %0d", h); end
        end
        if (nd_dbg[932] !== gold[116][4]) begin
          nerr[932] = nerr[932] + 1; eh = eh + 1; if (firsth[932] < 0) begin firsth[932] = h; $fwrite(fbits, "%0d,%0d\n", h, 932); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 932; $display("  first mismatch node op-T2-php/pha (932) at half cycle %0d", h); end
        end
        if (nd_dbg[933] !== gold[116][5]) begin
          nerr[933] = nerr[933] + 1; eh = eh + 1; if (firsth[933] < 0) begin firsth[933] = h; $fwrite(fbits, "%0d,%0d\n", h, 933); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 933; $display("  first mismatch node  (933) at half cycle %0d", h); end
        end
        if (nd_dbg[934] !== gold[116][6]) begin
          nerr[934] = nerr[934] + 1; eh = eh + 1; if (firsth[934] < 0) begin firsth[934] = h; $fwrite(fbits, "%0d,%0d\n", h, 934); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 934; $display("  first mismatch node op-SRS (934) at half cycle %0d", h); end
        end
        if (nd_dbg[935] !== gold[116][7]) begin
          nerr[935] = nerr[935] + 1; eh = eh + 1; if (firsth[935] < 0) begin firsth[935] = h; $fwrite(fbits, "%0d,%0d\n", h, 935); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 935; $display("  first mismatch node n_935 (935) at half cycle %0d", h); end
        end
        if (nd_dbg[936] !== gold[117][0]) begin
          nerr[936] = nerr[936] + 1; eh = eh + 1; if (firsth[936] < 0) begin firsth[936] = h; $fwrite(fbits, "%0d,%0d\n", h, 936); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 936; $display("  first mismatch node  (936) at half cycle %0d", h); end
        end
        if (nd_dbg[937] !== gold[117][1]) begin
          nerr[937] = nerr[937] + 1; eh = eh + 1; if (firsth[937] < 0) begin firsth[937] = h; $fwrite(fbits, "%0d,%0d\n", h, 937); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 937; $display("  first mismatch node n_937 (937) at half cycle %0d", h); end
        end
        if (nd_dbg[938] !== gold[117][2]) begin
          nerr[938] = nerr[938] + 1; eh = eh + 1; if (firsth[938] < 0) begin firsth[938] = h; $fwrite(fbits, "%0d,%0d\n", h, 938); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 938; $display("  first mismatch node aluvout (938) at half cycle %0d", h); end
        end
        if (nd_dbg[940] !== gold[117][4]) begin
          nerr[940] = nerr[940] + 1; eh = eh + 1; if (firsth[940] < 0) begin firsth[940] = h; $fwrite(fbits, "%0d,%0d\n", h, 940); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 940; $display("  first mismatch node pipeT5out (940) at half cycle %0d", h); end
        end
        if (nd_dbg[941] !== gold[117][5]) begin
          nerr[941] = nerr[941] + 1; eh = eh + 1; if (firsth[941] < 0) begin firsth[941] = h; $fwrite(fbits, "%0d,%0d\n", h, 941); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 941; $display("  first mismatch node  (941) at half cycle %0d", h); end
        end
        if (nd_dbg[943] !== gold[117][7]) begin
          nerr[943] = nerr[943] + 1; eh = eh + 1; if (firsth[943] < 0) begin firsth[943] = h; $fwrite(fbits, "%0d,%0d\n", h, 943); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 943; $display("  first mismatch node cclk (943) at half cycle %0d", h); end
        end
        if (nd_dbg[944] !== gold[118][0]) begin
          nerr[944] = nerr[944] + 1; eh = eh + 1; if (firsth[944] < 0) begin firsth[944] = h; $fwrite(fbits, "%0d,%0d\n", h, 944); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 944; $display("  first mismatch node n_944 (944) at half cycle %0d", h); end
        end
        if (nd_dbg[946] !== gold[118][2]) begin
          nerr[946] = nerr[946] + 1; eh = eh + 1; if (firsth[946] < 0) begin firsth[946] = h; $fwrite(fbits, "%0d,%0d\n", h, 946); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 946; $display("  first mismatch node n_946 (946) at half cycle %0d", h); end
        end
        if (nd_dbg[947] !== gold[118][3]) begin
          nerr[947] = nerr[947] + 1; eh = eh + 1; if (firsth[947] < 0) begin firsth[947] = h; $fwrite(fbits, "%0d,%0d\n", h, 947); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 947; $display("  first mismatch node  (947) at half cycle %0d", h); end
        end
        if (nd_dbg[948] !== gold[118][4]) begin
          nerr[948] = nerr[948] + 1; eh = eh + 1; if (firsth[948] < 0) begin firsth[948] = h; $fwrite(fbits, "%0d,%0d\n", h, 948); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 948; $display("  first mismatch node pch4 (948) at half cycle %0d", h); end
        end
        if (nd_dbg[949] !== gold[118][5]) begin
          nerr[949] = nerr[949] + 1; eh = eh + 1; if (firsth[949] < 0) begin firsth[949] = h; $fwrite(fbits, "%0d,%0d\n", h, 949); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 949; $display("  first mismatch node n_949 (949) at half cycle %0d", h); end
        end
        if (nd_dbg[950] !== gold[118][6]) begin
          nerr[950] = nerr[950] + 1; eh = eh + 1; if (firsth[950] < 0) begin firsth[950] = h; $fwrite(fbits, "%0d,%0d\n", h, 950); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 950; $display("  first mismatch node op-T+-cpx/cpy-abs (950) at half cycle %0d", h); end
        end
        if (nd_dbg[951] !== gold[118][7]) begin
          nerr[951] = nerr[951] + 1; eh = eh + 1; if (firsth[951] < 0) begin firsth[951] = h; $fwrite(fbits, "%0d,%0d\n", h, 951); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 951; $display("  first mismatch node n_951 (951) at half cycle %0d", h); end
        end
        if (nd_dbg[952] !== gold[119][0]) begin
          nerr[952] = nerr[952] + 1; eh = eh + 1; if (firsth[952] < 0) begin firsth[952] = h; $fwrite(fbits, "%0d,%0d\n", h, 952); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 952; $display("  first mismatch node  (952) at half cycle %0d", h); end
        end
        if (nd_dbg[953] !== gold[119][1]) begin
          nerr[953] = nerr[953] + 1; eh = eh + 1; if (firsth[953] < 0) begin firsth[953] = h; $fwrite(fbits, "%0d,%0d\n", h, 953); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 953; $display("  first mismatch node #(AxB)1 (953) at half cycle %0d", h); end
        end
        if (nd_dbg[954] !== gold[119][2]) begin
          nerr[954] = nerr[954] + 1; eh = eh + 1; if (firsth[954] < 0) begin firsth[954] = h; $fwrite(fbits, "%0d,%0d\n", h, 954); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 954; $display("  first mismatch node n_954 (954) at half cycle %0d", h); end
        end
        if (nd_dbg[956] !== gold[119][4]) begin
          nerr[956] = nerr[956] + 1; eh = eh + 1; if (firsth[956] < 0) begin firsth[956] = h; $fwrite(fbits, "%0d,%0d\n", h, 956); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 956; $display("  first mismatch node  (956) at half cycle %0d", h); end
        end
        if (nd_dbg[957] !== gold[119][5]) begin
          nerr[957] = nerr[957] + 1; eh = eh + 1; if (firsth[957] < 0) begin firsth[957] = h; $fwrite(fbits, "%0d,%0d\n", h, 957); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 957; $display("  first mismatch node #aluresult0 (957) at half cycle %0d", h); end
        end
        if (nd_dbg[958] !== gold[119][6]) begin
          nerr[958] = nerr[958] + 1; eh = eh + 1; if (firsth[958] < 0) begin firsth[958] = h; $fwrite(fbits, "%0d,%0d\n", h, 958); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 958; $display("  first mismatch node n_958 (958) at half cycle %0d", h); end
        end
        if (nd_dbg[959] !== gold[119][7]) begin
          nerr[959] = nerr[959] + 1; eh = eh + 1; if (firsth[959] < 0) begin firsth[959] = h; $fwrite(fbits, "%0d,%0d\n", h, 959); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 959; $display("  first mismatch node n_959 (959) at half cycle %0d", h); end
        end
        if (nd_dbg[960] !== gold[120][0]) begin
          nerr[960] = nerr[960] + 1; eh = eh + 1; if (firsth[960] < 0) begin firsth[960] = h; $fwrite(fbits, "%0d,%0d\n", h, 960); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 960; $display("  first mismatch node pipeUNK32 (960) at half cycle %0d", h); end
        end
        if (nd_dbg[961] !== gold[120][1]) begin
          nerr[961] = nerr[961] + 1; eh = eh + 1; if (firsth[961] < 0) begin firsth[961] = h; $fwrite(fbits, "%0d,%0d\n", h, 961); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 961; $display("  first mismatch node n_961 (961) at half cycle %0d", h); end
        end
        if (nd_dbg[962] !== gold[120][2]) begin
          nerr[962] = nerr[962] + 1; eh = eh + 1; if (firsth[962] < 0) begin firsth[962] = h; $fwrite(fbits, "%0d,%0d\n", h, 962); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 962; $display("  first mismatch node  (962) at half cycle %0d", h); end
        end
        if (nd_dbg[963] !== gold[120][3]) begin
          nerr[963] = nerr[963] + 1; eh = eh + 1; if (firsth[963] < 0) begin firsth[963] = h; $fwrite(fbits, "%0d,%0d\n", h, 963); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 963; $display("  first mismatch node n_963 (963) at half cycle %0d", h); end
        end
        if (nd_dbg[964] !== gold[120][4]) begin
          nerr[964] = nerr[964] + 1; eh = eh + 1; if (firsth[964] < 0) begin firsth[964] = h; $fwrite(fbits, "%0d,%0d\n", h, 964); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 964; $display("  first mismatch node n_964 (964) at half cycle %0d", h); end
        end
        if (nd_dbg[965] !== gold[120][5]) begin
          nerr[965] = nerr[965] + 1; eh = eh + 1; if (firsth[965] < 0) begin firsth[965] = h; $fwrite(fbits, "%0d,%0d\n", h, 965); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 965; $display("  first mismatch node #(AxBxC)1 (965) at half cycle %0d", h); end
        end
        if (nd_dbg[966] !== gold[120][6]) begin
          nerr[966] = nerr[966] + 1; eh = eh + 1; if (firsth[966] < 0) begin firsth[966] = h; $fwrite(fbits, "%0d,%0d\n", h, 966); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 966; $display("  first mismatch node n_966 (966) at half cycle %0d", h); end
        end
        if (nd_dbg[967] !== gold[120][7]) begin
          nerr[967] = nerr[967] + 1; eh = eh + 1; if (firsth[967] < 0) begin firsth[967] = h; $fwrite(fbits, "%0d,%0d\n", h, 967); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 967; $display("  first mismatch node nnT2BR (967) at half cycle %0d", h); end
        end
        if (nd_dbg[968] !== gold[121][0]) begin
          nerr[968] = nerr[968] + 1; eh = eh + 1; if (firsth[968] < 0) begin firsth[968] = h; $fwrite(fbits, "%0d,%0d\n", h, 968); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 968; $display("  first mismatch node n_968 (968) at half cycle %0d", h); end
        end
        if (nd_dbg[969] !== gold[121][1]) begin
          nerr[969] = nerr[969] + 1; eh = eh + 1; if (firsth[969] < 0) begin firsth[969] = h; $fwrite(fbits, "%0d,%0d\n", h, 969); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 969; $display("  first mismatch node  (969) at half cycle %0d", h); end
        end
        if (nd_dbg[971] !== gold[121][3]) begin
          nerr[971] = nerr[971] + 1; eh = eh + 1; if (firsth[971] < 0) begin firsth[971] = h; $fwrite(fbits, "%0d,%0d\n", h, 971); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 971; $display("  first mismatch node t2 (971) at half cycle %0d", h); end
        end
        if (nd_dbg[972] !== gold[121][4]) begin
          nerr[972] = nerr[972] + 1; eh = eh + 1; if (firsth[972] < 0) begin firsth[972] = h; $fwrite(fbits, "%0d,%0d\n", h, 972); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 972; $display("  first mismatch node n_972 (972) at half cycle %0d", h); end
        end
        if (nd_dbg[973] !== gold[121][5]) begin
          nerr[973] = nerr[973] + 1; eh = eh + 1; if (firsth[973] < 0) begin firsth[973] = h; $fwrite(fbits, "%0d,%0d\n", h, 973); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 973; $display("  first mismatch node  (973) at half cycle %0d", h); end
        end
        if (nd_dbg[974] !== gold[121][6]) begin
          nerr[974] = nerr[974] + 1; eh = eh + 1; if (firsth[974] < 0) begin firsth[974] = h; $fwrite(fbits, "%0d,%0d\n", h, 974); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 974; $display("  first mismatch node pipeUNK02 (974) at half cycle %0d", h); end
        end
        if (nd_dbg[975] !== gold[121][7]) begin
          nerr[975] = nerr[975] + 1; eh = eh + 1; if (firsth[975] < 0) begin firsth[975] = h; $fwrite(fbits, "%0d,%0d\n", h, 975); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 975; $display("  first mismatch node n_975 (975) at half cycle %0d", h); end
        end
        if (nd_dbg[976] !== gold[122][0]) begin
          nerr[976] = nerr[976] + 1; eh = eh + 1; if (firsth[976] < 0) begin firsth[976] = h; $fwrite(fbits, "%0d,%0d\n", h, 976); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 976; $display("  first mismatch node pclp1 (976) at half cycle %0d", h); end
        end
        if (nd_dbg[979] !== gold[122][3]) begin
          nerr[979] = nerr[979] + 1; eh = eh + 1; if (firsth[979] < 0) begin firsth[979] = h; $fwrite(fbits, "%0d,%0d\n", h, 979); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 979; $display("  first mismatch node  (979) at half cycle %0d", h); end
        end
        if (nd_dbg[980] !== gold[122][4]) begin
          nerr[980] = nerr[980] + 1; eh = eh + 1; if (firsth[980] < 0) begin firsth[980] = h; $fwrite(fbits, "%0d,%0d\n", h, 980); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 980; $display("  first mismatch node  (980) at half cycle %0d", h); end
        end
        if (nd_dbg[981] !== gold[122][5]) begin
          nerr[981] = nerr[981] + 1; eh = eh + 1; if (firsth[981] < 0) begin firsth[981] = h; $fwrite(fbits, "%0d,%0d\n", h, 981); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 981; $display("  first mismatch node noty5 (981) at half cycle %0d", h); end
        end
        if (nd_dbg[982] !== gold[122][6]) begin
          nerr[982] = nerr[982] + 1; eh = eh + 1; if (firsth[982] < 0) begin firsth[982] = h; $fwrite(fbits, "%0d,%0d\n", h, 982); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 982; $display("  first mismatch node n_982 (982) at half cycle %0d", h); end
        end
        if (nd_dbg[983] !== gold[122][7]) begin
          nerr[983] = nerr[983] + 1; eh = eh + 1; if (firsth[983] < 0) begin firsth[983] = h; $fwrite(fbits, "%0d,%0d\n", h, 983); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 983; $display("  first mismatch node  (983) at half cycle %0d", h); end
        end
        if (nd_dbg[984] !== gold[123][0]) begin
          nerr[984] = nerr[984] + 1; eh = eh + 1; if (firsth[984] < 0) begin firsth[984] = h; $fwrite(fbits, "%0d,%0d\n", h, 984); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 984; $display("  first mismatch node dpc12_0ADD (984) at half cycle %0d", h); end
        end
        if (nd_dbg[985] !== gold[123][1]) begin
          nerr[985] = nerr[985] + 1; eh = eh + 1; if (firsth[985] < 0) begin firsth[985] = h; $fwrite(fbits, "%0d,%0d\n", h, 985); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 985; $display("  first mismatch node op-T0-ldx/tax/tsx (985) at half cycle %0d", h); end
        end
        if (nd_dbg[986] !== gold[123][2]) begin
          nerr[986] = nerr[986] + 1; eh = eh + 1; if (firsth[986] < 0) begin firsth[986] = h; $fwrite(fbits, "%0d,%0d\n", h, 986); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 986; $display("  first mismatch node n_986 (986) at half cycle %0d", h); end
        end
        if (nd_dbg[987] !== gold[123][3]) begin
          nerr[987] = nerr[987] + 1; eh = eh + 1; if (firsth[987] < 0) begin firsth[987] = h; $fwrite(fbits, "%0d,%0d\n", h, 987); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 987; $display("  first mismatch node notx0 (987) at half cycle %0d", h); end
        end
        if (nd_dbg[988] !== gold[123][4]) begin
          nerr[988] = nerr[988] + 1; eh = eh + 1; if (firsth[988] < 0) begin firsth[988] = h; $fwrite(fbits, "%0d,%0d\n", h, 988); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 988; $display("  first mismatch node  (988) at half cycle %0d", h); end
        end
        if (nd_dbg[990] !== gold[123][6]) begin
          nerr[990] = nerr[990] + 1; eh = eh + 1; if (firsth[990] < 0) begin firsth[990] = h; $fwrite(fbits, "%0d,%0d\n", h, 990); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 990; $display("  first mismatch node n_990 (990) at half cycle %0d", h); end
        end
        if (nd_dbg[991] !== gold[123][7]) begin
          nerr[991] = nerr[991] + 1; eh = eh + 1; if (firsth[991] < 0) begin firsth[991] = h; $fwrite(fbits, "%0d,%0d\n", h, 991); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 991; $display("  first mismatch node idb1 (991) at half cycle %0d", h); end
        end
        if (nd_dbg[992] !== gold[124][0]) begin
          nerr[992] = nerr[992] + 1; eh = eh + 1; if (firsth[992] < 0) begin firsth[992] = h; $fwrite(fbits, "%0d,%0d\n", h, 992); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 992; $display("  first mismatch node  (992) at half cycle %0d", h); end
        end
        if (nd_dbg[994] !== gold[124][2]) begin
          nerr[994] = nerr[994] + 1; eh = eh + 1; if (firsth[994] < 0) begin firsth[994] = h; $fwrite(fbits, "%0d,%0d\n", h, 994); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 994; $display("  first mismatch node n_994 (994) at half cycle %0d", h); end
        end
        if (nd_dbg[995] !== gold[124][3]) begin
          nerr[995] = nerr[995] + 1; eh = eh + 1; if (firsth[995] < 0) begin firsth[995] = h; $fwrite(fbits, "%0d,%0d\n", h, 995); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 995; $display("  first mismatch node n_995 (995) at half cycle %0d", h); end
        end
        if (nd_dbg[996] !== gold[124][4]) begin
          nerr[996] = nerr[996] + 1; eh = eh + 1; if (firsth[996] < 0) begin firsth[996] = h; $fwrite(fbits, "%0d,%0d\n", h, 996); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 996; $display("  first mismatch node irline3 (996) at half cycle %0d", h); end
        end
        if (nd_dbg[997] !== gold[124][5]) begin
          nerr[997] = nerr[997] + 1; eh = eh + 1; if (firsth[997] < 0) begin firsth[997] = h; $fwrite(fbits, "%0d,%0d\n", h, 997); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 997; $display("  first mismatch node abh6 (997) at half cycle %0d", h); end
        end
        if (nd_dbg[998] !== gold[124][6]) begin
          nerr[998] = nerr[998] + 1; eh = eh + 1; if (firsth[998] < 0) begin firsth[998] = h; $fwrite(fbits, "%0d,%0d\n", h, 998); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 998; $display("  first mismatch node n_998 (998) at half cycle %0d", h); end
        end
        if (nd_dbg[999] !== gold[124][7]) begin
          nerr[999] = nerr[999] + 1; eh = eh + 1; if (firsth[999] < 0) begin firsth[999] = h; $fwrite(fbits, "%0d,%0d\n", h, 999); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 999; $display("  first mismatch node n_999 (999) at half cycle %0d", h); end
        end
        if (nd_dbg[1001] !== gold[125][1]) begin
          nerr[1001] = nerr[1001] + 1; eh = eh + 1; if (firsth[1001] < 0) begin firsth[1001] = h; $fwrite(fbits, "%0d,%0d\n", h, 1001); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1001; $display("  first mismatch node sb7 (1001) at half cycle %0d", h); end
        end
        if (nd_dbg[1002] !== gold[125][2]) begin
          nerr[1002] = nerr[1002] + 1; eh = eh + 1; if (firsth[1002] < 0) begin firsth[1002] = h; $fwrite(fbits, "%0d,%0d\n", h, 1002); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1002; $display("  first mismatch node  (1002) at half cycle %0d", h); end
        end
        if (nd_dbg[1003] !== gold[125][3]) begin
          nerr[1003] = nerr[1003] + 1; eh = eh + 1; if (firsth[1003] < 0) begin firsth[1003] = h; $fwrite(fbits, "%0d,%0d\n", h, 1003); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1003; $display("  first mismatch node #C23 (1003) at half cycle %0d", h); end
        end
        if (nd_dbg[1004] !== gold[125][4]) begin
          nerr[1004] = nerr[1004] + 1; eh = eh + 1; if (firsth[1004] < 0) begin firsth[1004] = h; $fwrite(fbits, "%0d,%0d\n", h, 1004); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1004; $display("  first mismatch node  (1004) at half cycle %0d", h); end
        end
        if (nd_dbg[1006] !== gold[125][6]) begin
          nerr[1006] = nerr[1006] + 1; eh = eh + 1; if (firsth[1006] < 0) begin firsth[1006] = h; $fwrite(fbits, "%0d,%0d\n", h, 1006); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1006; $display("  first mismatch node op-implied (1006) at half cycle %0d", h); end
        end
        if (nd_dbg[1007] !== gold[125][7]) begin
          nerr[1007] = nerr[1007] + 1; eh = eh + 1; if (firsth[1007] < 0) begin firsth[1007] = h; $fwrite(fbits, "%0d,%0d\n", h, 1007); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1007; $display("  first mismatch node  (1007) at half cycle %0d", h); end
        end
        if (nd_dbg[1008] !== gold[126][0]) begin
          nerr[1008] = nerr[1008] + 1; eh = eh + 1; if (firsth[1008] < 0) begin firsth[1008] = h; $fwrite(fbits, "%0d,%0d\n", h, 1008); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1008; $display("  first mismatch node pipeUNK29 (1008) at half cycle %0d", h); end
        end
        if (nd_dbg[1009] !== gold[126][1]) begin
          nerr[1009] = nerr[1009] + 1; eh = eh + 1; if (firsth[1009] < 0) begin firsth[1009] = h; $fwrite(fbits, "%0d,%0d\n", h, 1009); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1009; $display("  first mismatch node dasb1 (1009) at half cycle %0d", h); end
        end
        if (nd_dbg[1010] !== gold[126][2]) begin
          nerr[1010] = nerr[1010] + 1; eh = eh + 1; if (firsth[1010] < 0) begin firsth[1010] = h; $fwrite(fbits, "%0d,%0d\n", h, 1010); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1010; $display("  first mismatch node  (1010) at half cycle %0d", h); end
        end
        if (nd_dbg[1015] !== gold[126][7]) begin
          nerr[1015] = nerr[1015] + 1; eh = eh + 1; if (firsth[1015] < 0) begin firsth[1015] = h; $fwrite(fbits, "%0d,%0d\n", h, 1015); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1015; $display("  first mismatch node dpc21_ADDADL (1015) at half cycle %0d", h); end
        end
        if (nd_dbg[1016] !== gold[127][0]) begin
          nerr[1016] = nerr[1016] + 1; eh = eh + 1; if (firsth[1016] < 0) begin firsth[1016] = h; $fwrite(fbits, "%0d,%0d\n", h, 1016); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1016; $display("  first mismatch node n_1016 (1016) at half cycle %0d", h); end
        end
        if (nd_dbg[1017] !== gold[127][1]) begin
          nerr[1017] = nerr[1017] + 1; eh = eh + 1; if (firsth[1017] < 0) begin firsth[1017] = h; $fwrite(fbits, "%0d,%0d\n", h, 1017); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1017; $display("  first mismatch node notx5 (1017) at half cycle %0d", h); end
        end
        if (nd_dbg[1018] !== gold[127][2]) begin
          nerr[1018] = nerr[1018] + 1; eh = eh + 1; if (firsth[1018] < 0) begin firsth[1018] = h; $fwrite(fbits, "%0d,%0d\n", h, 1018); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1018; $display("  first mismatch node n_1018 (1018) at half cycle %0d", h); end
        end
        if (nd_dbg[1019] !== gold[127][3]) begin
          nerr[1019] = nerr[1019] + 1; eh = eh + 1; if (firsth[1019] < 0) begin firsth[1019] = h; $fwrite(fbits, "%0d,%0d\n", h, 1019); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1019; $display("  first mismatch node PD-xxxx10x0 (1019) at half cycle %0d", h); end
        end
        if (nd_dbg[1021] !== gold[127][5]) begin
          nerr[1021] = nerr[1021] + 1; eh = eh + 1; if (firsth[1021] < 0) begin firsth[1021] = h; $fwrite(fbits, "%0d,%0d\n", h, 1021); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1021; $display("  first mismatch node A+B1 (1021) at half cycle %0d", h); end
        end
        if (nd_dbg[1022] !== gold[127][6]) begin
          nerr[1022] = nerr[1022] + 1; eh = eh + 1; if (firsth[1022] < 0) begin firsth[1022] = h; $fwrite(fbits, "%0d,%0d\n", h, 1022); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1022; $display("  first mismatch node pcl1 (1022) at half cycle %0d", h); end
        end
        if (nd_dbg[1023] !== gold[127][7]) begin
          nerr[1023] = nerr[1023] + 1; eh = eh + 1; if (firsth[1023] < 0) begin firsth[1023] = h; $fwrite(fbits, "%0d,%0d\n", h, 1023); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1023; $display("  first mismatch node C23 (1023) at half cycle %0d", h); end
        end
        if (nd_dbg[1024] !== gold[128][0]) begin
          nerr[1024] = nerr[1024] + 1; eh = eh + 1; if (firsth[1024] < 0) begin firsth[1024] = h; $fwrite(fbits, "%0d,%0d\n", h, 1024); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1024; $display("  first mismatch node n_1024 (1024) at half cycle %0d", h); end
        end
        if (nd_dbg[1025] !== gold[128][1]) begin
          nerr[1025] = nerr[1025] + 1; eh = eh + 1; if (firsth[1025] < 0) begin firsth[1025] = h; $fwrite(fbits, "%0d,%0d\n", h, 1025); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1025; $display("  first mismatch node noty0 (1025) at half cycle %0d", h); end
        end
        if (nd_dbg[1026] !== gold[128][2]) begin
          nerr[1026] = nerr[1026] + 1; eh = eh + 1; if (firsth[1026] < 0) begin firsth[1026] = h; $fwrite(fbits, "%0d,%0d\n", h, 1026); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1026; $display("  first mismatch node n_1026 (1026) at half cycle %0d", h); end
        end
        if (nd_dbg[1028] !== gold[128][4]) begin
          nerr[1028] = nerr[1028] + 1; eh = eh + 1; if (firsth[1028] < 0) begin firsth[1028] = h; $fwrite(fbits, "%0d,%0d\n", h, 1028); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1028; $display("  first mismatch node n_1028 (1028) at half cycle %0d", h); end
        end
        if (nd_dbg[1030] !== gold[128][6]) begin
          nerr[1030] = nerr[1030] + 1; eh = eh + 1; if (firsth[1030] < 0) begin firsth[1030] = h; $fwrite(fbits, "%0d,%0d\n", h, 1030); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1030; $display("  first mismatch node n_1030 (1030) at half cycle %0d", h); end
        end
        if (nd_dbg[1031] !== gold[128][7]) begin
          nerr[1031] = nerr[1031] + 1; eh = eh + 1; if (firsth[1031] < 0) begin firsth[1031] = h; $fwrite(fbits, "%0d,%0d\n", h, 1031); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1031; $display("  first mismatch node op-T3-stack/bit/jmp (1031) at half cycle %0d", h); end
        end
        if (nd_dbg[1032] !== gold[129][0]) begin
          nerr[1032] = nerr[1032] + 1; eh = eh + 1; if (firsth[1032] < 0) begin firsth[1032] = h; $fwrite(fbits, "%0d,%0d\n", h, 1032); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1032; $display("  first mismatch node NMIP (1032) at half cycle %0d", h); end
        end
        if (nd_dbg[1033] !== gold[129][1]) begin
          nerr[1033] = nerr[1033] + 1; eh = eh + 1; if (firsth[1033] < 0) begin firsth[1033] = h; $fwrite(fbits, "%0d,%0d\n", h, 1033); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1033; $display("  first mismatch node n_1033 (1033) at half cycle %0d", h); end
        end
        if (nd_dbg[1034] !== gold[129][2]) begin
          nerr[1034] = nerr[1034] + 1; eh = eh + 1; if (firsth[1034] < 0) begin firsth[1034] = h; $fwrite(fbits, "%0d,%0d\n", h, 1034); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1034; $display("  first mismatch node n_1034 (1034) at half cycle %0d", h); end
        end
        if (nd_dbg[1035] !== gold[129][3]) begin
          nerr[1035] = nerr[1035] + 1; eh = eh + 1; if (firsth[1035] < 0) begin firsth[1035] = h; $fwrite(fbits, "%0d,%0d\n", h, 1035); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1035; $display("  first mismatch node #DBE (1035) at half cycle %0d", h); end
        end
        if (nd_dbg[1036] !== gold[129][4]) begin
          nerr[1036] = nerr[1036] + 1; eh = eh + 1; if (firsth[1036] < 0) begin firsth[1036] = h; $fwrite(fbits, "%0d,%0d\n", h, 1036); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1036; $display("  first mismatch node pipephi2Reset0x (1036) at half cycle %0d", h); end
        end
        if (nd_dbg[1037] !== gold[129][5]) begin
          nerr[1037] = nerr[1037] + 1; eh = eh + 1; if (firsth[1037] < 0) begin firsth[1037] = h; $fwrite(fbits, "%0d,%0d\n", h, 1037); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1037; $display("  first mismatch node n_1037 (1037) at half cycle %0d", h); end
        end
        if (nd_dbg[1038] !== gold[129][6]) begin
          nerr[1038] = nerr[1038] + 1; eh = eh + 1; if (firsth[1038] < 0) begin firsth[1038] = h; $fwrite(fbits, "%0d,%0d\n", h, 1038); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1038; $display("  first mismatch node  (1038) at half cycle %0d", h); end
        end
        if (nd_dbg[1039] !== gold[129][7]) begin
          nerr[1039] = nerr[1039] + 1; eh = eh + 1; if (firsth[1039] < 0) begin firsth[1039] = h; $fwrite(fbits, "%0d,%0d\n", h, 1039); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1039; $display("  first mismatch node n_1039 (1039) at half cycle %0d", h); end
        end
        if (nd_dbg[1040] !== gold[130][0]) begin
          nerr[1040] = nerr[1040] + 1; eh = eh + 1; if (firsth[1040] < 0) begin firsth[1040] = h; $fwrite(fbits, "%0d,%0d\n", h, 1040); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1040; $display("  first mismatch node  (1040) at half cycle %0d", h); end
        end
        if (nd_dbg[1041] !== gold[130][1]) begin
          nerr[1041] = nerr[1041] + 1; eh = eh + 1; if (firsth[1041] < 0) begin firsth[1041] = h; $fwrite(fbits, "%0d,%0d\n", h, 1041); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1041; $display("  first mismatch node n_1041 (1041) at half cycle %0d", h); end
        end
        if (nd_dbg[1042] !== gold[130][2]) begin
          nerr[1042] = nerr[1042] + 1; eh = eh + 1; if (firsth[1042] < 0) begin firsth[1042] = h; $fwrite(fbits, "%0d,%0d\n", h, 1042); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1042; $display("  first mismatch node H1x1 (1042) at half cycle %0d", h); end
        end
        if (nd_dbg[1043] !== gold[130][3]) begin
          nerr[1043] = nerr[1043] + 1; eh = eh + 1; if (firsth[1043] < 0) begin firsth[1043] = h; $fwrite(fbits, "%0d,%0d\n", h, 1043); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1043; $display("  first mismatch node  (1043) at half cycle %0d", h); end
        end
        if (nd_dbg[1044] !== gold[130][4]) begin
          nerr[1044] = nerr[1044] + 1; eh = eh + 1; if (firsth[1044] < 0) begin firsth[1044] = h; $fwrite(fbits, "%0d,%0d\n", h, 1044); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1044; $display("  first mismatch node  (1044) at half cycle %0d", h); end
        end
        if (nd_dbg[1045] !== gold[130][5]) begin
          nerr[1045] = nerr[1045] + 1; eh = eh + 1; if (firsth[1045] < 0) begin firsth[1045] = h; $fwrite(fbits, "%0d,%0d\n", h, 1045); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1045; $display("  first mismatch node  (1045) at half cycle %0d", h); end
        end
        if (nd_dbg[1046] !== gold[130][6]) begin
          nerr[1046] = nerr[1046] + 1; eh = eh + 1; if (firsth[1046] < 0) begin firsth[1046] = h; $fwrite(fbits, "%0d,%0d\n", h, 1046); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1046; $display("  first mismatch node n_1046 (1046) at half cycle %0d", h); end
        end
        if (nd_dbg[1047] !== gold[130][7]) begin
          nerr[1047] = nerr[1047] + 1; eh = eh + 1; if (firsth[1047] < 0) begin firsth[1047] = h; $fwrite(fbits, "%0d,%0d\n", h, 1047); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1047; $display("  first mismatch node  (1047) at half cycle %0d", h); end
        end
        if (nd_dbg[1048] !== gold[131][0]) begin
          nerr[1048] = nerr[1048] + 1; eh = eh + 1; if (firsth[1048] < 0) begin firsth[1048] = h; $fwrite(fbits, "%0d,%0d\n", h, 1048); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1048; $display("  first mismatch node #op-branch-done (1048) at half cycle %0d", h); end
        end
        if (nd_dbg[1049] !== gold[131][1]) begin
          nerr[1049] = nerr[1049] + 1; eh = eh + 1; if (firsth[1049] < 0) begin firsth[1049] = h; $fwrite(fbits, "%0d,%0d\n", h, 1049); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1049; $display("  first mismatch node n_1049 (1049) at half cycle %0d", h); end
        end
        if (nd_dbg[1050] !== gold[131][2]) begin
          nerr[1050] = nerr[1050] + 1; eh = eh + 1; if (firsth[1050] < 0) begin firsth[1050] = h; $fwrite(fbits, "%0d,%0d\n", h, 1050); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1050; $display("  first mismatch node x-op-push/pull (1050) at half cycle %0d", h); end
        end
        if (nd_dbg[1052] !== gold[131][4]) begin
          nerr[1052] = nerr[1052] + 1; eh = eh + 1; if (firsth[1052] < 0) begin firsth[1052] = h; $fwrite(fbits, "%0d,%0d\n", h, 1052); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1052; $display("  first mismatch node x-op-jmp (1052) at half cycle %0d", h); end
        end
        if (nd_dbg[1054] !== gold[131][6]) begin
          nerr[1054] = nerr[1054] + 1; eh = eh + 1; if (firsth[1054] < 0) begin firsth[1054] = h; $fwrite(fbits, "%0d,%0d\n", h, 1054); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1054; $display("  first mismatch node  (1054) at half cycle %0d", h); end
        end
        if (nd_dbg[1055] !== gold[131][7]) begin
          nerr[1055] = nerr[1055] + 1; eh = eh + 1; if (firsth[1055] < 0) begin firsth[1055] = h; $fwrite(fbits, "%0d,%0d\n", h, 1055); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1055; $display("  first mismatch node  (1055) at half cycle %0d", h); end
        end
        if (nd_dbg[1056] !== gold[132][0]) begin
          nerr[1056] = nerr[1056] + 1; eh = eh + 1; if (firsth[1056] < 0) begin firsth[1056] = h; $fwrite(fbits, "%0d,%0d\n", h, 1056); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1056; $display("  first mismatch node n_1056 (1056) at half cycle %0d", h); end
        end
        if (nd_dbg[1057] !== gold[132][1]) begin
          nerr[1057] = nerr[1057] + 1; eh = eh + 1; if (firsth[1057] < 0) begin firsth[1057] = h; $fwrite(fbits, "%0d,%0d\n", h, 1057); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1057; $display("  first mismatch node op-T2-abs (1057) at half cycle %0d", h); end
        end
        if (nd_dbg[1058] !== gold[132][2]) begin
          nerr[1058] = nerr[1058] + 1; eh = eh + 1; if (firsth[1058] < 0) begin firsth[1058] = h; $fwrite(fbits, "%0d,%0d\n", h, 1058); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1058; $display("  first mismatch node  (1058) at half cycle %0d", h); end
        end
        if (nd_dbg[1059] !== gold[132][3]) begin
          nerr[1059] = nerr[1059] + 1; eh = eh + 1; if (firsth[1059] < 0) begin firsth[1059] = h; $fwrite(fbits, "%0d,%0d\n", h, 1059); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1059; $display("  first mismatch node n_1059 (1059) at half cycle %0d", h); end
        end
        if (nd_dbg[1060] !== gold[132][4]) begin
          nerr[1060] = nerr[1060] + 1; eh = eh + 1; if (firsth[1060] < 0) begin firsth[1060] = h; $fwrite(fbits, "%0d,%0d\n", h, 1060); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1060; $display("  first mismatch node dpc25_SBDB (1060) at half cycle %0d", h); end
        end
        if (nd_dbg[1062] !== gold[132][6]) begin
          nerr[1062] = nerr[1062] + 1; eh = eh + 1; if (firsth[1062] < 0) begin firsth[1062] = h; $fwrite(fbits, "%0d,%0d\n", h, 1062); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1062; $display("  first mismatch node #ABH0 (1062) at half cycle %0d", h); end
        end
        if (nd_dbg[1063] !== gold[132][7]) begin
          nerr[1063] = nerr[1063] + 1; eh = eh + 1; if (firsth[1063] < 0) begin firsth[1063] = h; $fwrite(fbits, "%0d,%0d\n", h, 1063); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1063; $display("  first mismatch node #A.B4 (1063) at half cycle %0d", h); end
        end
        if (nd_dbg[1065] !== gold[133][1]) begin
          nerr[1065] = nerr[1065] + 1; eh = eh + 1; if (firsth[1065] < 0) begin firsth[1065] = h; $fwrite(fbits, "%0d,%0d\n", h, 1065); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1065; $display("  first mismatch node n_1065 (1065) at half cycle %0d", h); end
        end
        if (nd_dbg[1066] !== gold[133][2]) begin
          nerr[1066] = nerr[1066] + 1; eh = eh + 1; if (firsth[1066] < 0) begin firsth[1066] = h; $fwrite(fbits, "%0d,%0d\n", h, 1066); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1066; $display("  first mismatch node idl2 (1066) at half cycle %0d", h); end
        end
        if (nd_dbg[1067] !== gold[133][3]) begin
          nerr[1067] = nerr[1067] + 1; eh = eh + 1; if (firsth[1067] < 0) begin firsth[1067] = h; $fwrite(fbits, "%0d,%0d\n", h, 1067); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1067; $display("  first mismatch node n_1067 (1067) at half cycle %0d", h); end
        end
        if (nd_dbg[1068] !== gold[133][4]) begin
          nerr[1068] = nerr[1068] + 1; eh = eh + 1; if (firsth[1068] < 0) begin firsth[1068] = h; $fwrite(fbits, "%0d,%0d\n", h, 1068); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1068; $display("  first mismatch node dpc8_nDBADD (1068) at half cycle %0d", h); end
        end
        if (nd_dbg[1069] !== gold[133][5]) begin
          nerr[1069] = nerr[1069] + 1; eh = eh + 1; if (firsth[1069] < 0) begin firsth[1069] = h; $fwrite(fbits, "%0d,%0d\n", h, 1069); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1069; $display("  first mismatch node n_1069 (1069) at half cycle %0d", h); end
        end
        if (nd_dbg[1070] !== gold[133][6]) begin
          nerr[1070] = nerr[1070] + 1; eh = eh + 1; if (firsth[1070] < 0) begin firsth[1070] = h; $fwrite(fbits, "%0d,%0d\n", h, 1070); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1070; $display("  first mismatch node n_1070 (1070) at half cycle %0d", h); end
        end
        if (nd_dbg[1071] !== gold[133][7]) begin
          nerr[1071] = nerr[1071] + 1; eh = eh + 1; if (firsth[1071] < 0) begin firsth[1071] = h; $fwrite(fbits, "%0d,%0d\n", h, 1071); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1071; $display("  first mismatch node #aluresult3 (1071) at half cycle %0d", h); end
        end
        if (nd_dbg[1072] !== gold[134][0]) begin
          nerr[1072] = nerr[1072] + 1; eh = eh + 1; if (firsth[1072] < 0) begin firsth[1072] = h; $fwrite(fbits, "%0d,%0d\n", h, 1072); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1072; $display("  first mismatch node n_1072 (1072) at half cycle %0d", h); end
        end
        if (nd_dbg[1073] !== gold[134][1]) begin
          nerr[1073] = nerr[1073] + 1; eh = eh + 1; if (firsth[1073] < 0) begin firsth[1073] = h; $fwrite(fbits, "%0d,%0d\n", h, 1073); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1073; $display("  first mismatch node n_1073 (1073) at half cycle %0d", h); end
        end
        if (nd_dbg[1074] !== gold[134][2]) begin
          nerr[1074] = nerr[1074] + 1; eh = eh + 1; if (firsth[1074] < 0) begin firsth[1074] = h; $fwrite(fbits, "%0d,%0d\n", h, 1074); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1074; $display("  first mismatch node op-T0-shift-right-a (1074) at half cycle %0d", h); end
        end
        if (nd_dbg[1075] !== gold[134][3]) begin
          nerr[1075] = nerr[1075] + 1; eh = eh + 1; if (firsth[1075] < 0) begin firsth[1075] = h; $fwrite(fbits, "%0d,%0d\n", h, 1075); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1075; $display("  first mismatch node  (1075) at half cycle %0d", h); end
        end
        if (nd_dbg[1076] !== gold[134][4]) begin
          nerr[1076] = nerr[1076] + 1; eh = eh + 1; if (firsth[1076] < 0) begin firsth[1076] = h; $fwrite(fbits, "%0d,%0d\n", h, 1076); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1076; $display("  first mismatch node n_1076 (1076) at half cycle %0d", h); end
        end
        if (nd_dbg[1077] !== gold[134][5]) begin
          nerr[1077] = nerr[1077] + 1; eh = eh + 1; if (firsth[1077] < 0) begin firsth[1077] = h; $fwrite(fbits, "%0d,%0d\n", h, 1077); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1077; $display("  first mismatch node clearIR (1077) at half cycle %0d", h); end
        end
        if (nd_dbg[1079] !== gold[134][7]) begin
          nerr[1079] = nerr[1079] + 1; eh = eh + 1; if (firsth[1079] < 0) begin firsth[1079] = h; $fwrite(fbits, "%0d,%0d\n", h, 1079); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1079; $display("  first mismatch node #pclp2 (1079) at half cycle %0d", h); end
        end
        if (nd_dbg[1080] !== gold[135][0]) begin
          nerr[1080] = nerr[1080] + 1; eh = eh + 1; if (firsth[1080] < 0) begin firsth[1080] = h; $fwrite(fbits, "%0d,%0d\n", h, 1080); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1080; $display("  first mismatch node n_1080 (1080) at half cycle %0d", h); end
        end
        if (nd_dbg[1081] !== gold[135][1]) begin
          nerr[1081] = nerr[1081] + 1; eh = eh + 1; if (firsth[1081] < 0) begin firsth[1081] = h; $fwrite(fbits, "%0d,%0d\n", h, 1081); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1081; $display("  first mismatch node n_1081 (1081) at half cycle %0d", h); end
        end
        if (nd_dbg[1082] !== gold[135][2]) begin
          nerr[1082] = nerr[1082] + 1; eh = eh + 1; if (firsth[1082] < 0) begin firsth[1082] = h; $fwrite(fbits, "%0d,%0d\n", h, 1082); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1082; $display("  first mismatch node n_1082 (1082) at half cycle %0d", h); end
        end
        if (nd_dbg[1083] !== gold[135][3]) begin
          nerr[1083] = nerr[1083] + 1; eh = eh + 1; if (firsth[1083] < 0) begin firsth[1083] = h; $fwrite(fbits, "%0d,%0d\n", h, 1083); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1083; $display("  first mismatch node n_1083 (1083) at half cycle %0d", h); end
        end
        if (nd_dbg[1084] !== gold[135][4]) begin
          nerr[1084] = nerr[1084] + 1; eh = eh + 1; if (firsth[1084] < 0) begin firsth[1084] = h; $fwrite(fbits, "%0d,%0d\n", h, 1084); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1084; $display("  first mismatch node #(A+B)6 (1084) at half cycle %0d", h); end
        end
        if (nd_dbg[1085] !== gold[135][5]) begin
          nerr[1085] = nerr[1085] + 1; eh = eh + 1; if (firsth[1085] < 0) begin firsth[1085] = h; $fwrite(fbits, "%0d,%0d\n", h, 1085); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1085; $display("  first mismatch node n_1085 (1085) at half cycle %0d", h); end
        end
        if (nd_dbg[1086] !== gold[135][6]) begin
          nerr[1086] = nerr[1086] + 1; eh = eh + 1; if (firsth[1086] < 0) begin firsth[1086] = h; $fwrite(fbits, "%0d,%0d\n", h, 1086); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1086; $display("  first mismatch node op-T2-pha (1086) at half cycle %0d", h); end
        end
        if (nd_dbg[1087] !== gold[135][7]) begin
          nerr[1087] = nerr[1087] + 1; eh = eh + 1; if (firsth[1087] < 0) begin firsth[1087] = h; $fwrite(fbits, "%0d,%0d\n", h, 1087); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1087; $display("  first mismatch node n_1087 (1087) at half cycle %0d", h); end
        end
        if (nd_dbg[1088] !== gold[136][0]) begin
          nerr[1088] = nerr[1088] + 1; eh = eh + 1; if (firsth[1088] < 0) begin firsth[1088] = h; $fwrite(fbits, "%0d,%0d\n", h, 1088); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1088; $display("  first mismatch node dor4 (1088) at half cycle %0d", h); end
        end
        if (nd_dbg[1089] !== gold[136][1]) begin
          nerr[1089] = nerr[1089] + 1; eh = eh + 1; if (firsth[1089] < 0) begin firsth[1089] = h; $fwrite(fbits, "%0d,%0d\n", h, 1089); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1089; $display("  first mismatch node n_1089 (1089) at half cycle %0d", h); end
        end
        if (nd_dbg[1090] !== gold[136][2]) begin
          nerr[1090] = nerr[1090] + 1; eh = eh + 1; if (firsth[1090] < 0) begin firsth[1090] = h; $fwrite(fbits, "%0d,%0d\n", h, 1090); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1090; $display("  first mismatch node n_1090 (1090) at half cycle %0d", h); end
        end
        if (nd_dbg[1091] !== gold[136][3]) begin
          nerr[1091] = nerr[1091] + 1; eh = eh + 1; if (firsth[1091] < 0) begin firsth[1091] = h; $fwrite(fbits, "%0d,%0d\n", h, 1091); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1091; $display("  first mismatch node n_1091 (1091) at half cycle %0d", h); end
        end
        if (nd_dbg[1092] !== gold[136][4]) begin
          nerr[1092] = nerr[1092] + 1; eh = eh + 1; if (firsth[1092] < 0) begin firsth[1092] = h; $fwrite(fbits, "%0d,%0d\n", h, 1092); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1092; $display("  first mismatch node n_1092 (1092) at half cycle %0d", h); end
        end
        if (nd_dbg[1093] !== gold[136][5]) begin
          nerr[1093] = nerr[1093] + 1; eh = eh + 1; if (firsth[1093] < 0) begin firsth[1093] = h; $fwrite(fbits, "%0d,%0d\n", h, 1093); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1093; $display("  first mismatch node n_1093 (1093) at half cycle %0d", h); end
        end
        if (nd_dbg[1094] !== gold[136][6]) begin
          nerr[1094] = nerr[1094] + 1; eh = eh + 1; if (firsth[1094] < 0) begin firsth[1094] = h; $fwrite(fbits, "%0d,%0d\n", h, 1094); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1094; $display("  first mismatch node n_1094 (1094) at half cycle %0d", h); end
        end
        if (nd_dbg[1096] !== gold[137][0]) begin
          nerr[1096] = nerr[1096] + 1; eh = eh + 1; if (firsth[1096] < 0) begin firsth[1096] = h; $fwrite(fbits, "%0d,%0d\n", h, 1096); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1096; $display("  first mismatch node abl0 (1096) at half cycle %0d", h); end
        end
        if (nd_dbg[1097] !== gold[137][1]) begin
          nerr[1097] = nerr[1097] + 1; eh = eh + 1; if (firsth[1097] < 0) begin firsth[1097] = h; $fwrite(fbits, "%0d,%0d\n", h, 1097); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1097; $display("  first mismatch node  (1097) at half cycle %0d", h); end
        end
        if (nd_dbg[1098] !== gold[137][2]) begin
          nerr[1098] = nerr[1098] + 1; eh = eh + 1; if (firsth[1098] < 0) begin firsth[1098] = h; $fwrite(fbits, "%0d,%0d\n", h, 1098); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1098; $display("  first mismatch node s5 (1098) at half cycle %0d", h); end
        end
        if (nd_dbg[1099] !== gold[137][3]) begin
          nerr[1099] = nerr[1099] + 1; eh = eh + 1; if (firsth[1099] < 0) begin firsth[1099] = h; $fwrite(fbits, "%0d,%0d\n", h, 1099); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1099; $display("  first mismatch node n_1099 (1099) at half cycle %0d", h); end
        end
        if (nd_dbg[1100] !== gold[137][4]) begin
          nerr[1100] = nerr[1100] + 1; eh = eh + 1; if (firsth[1100] < 0) begin firsth[1100] = h; $fwrite(fbits, "%0d,%0d\n", h, 1100); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1100; $display("  first mismatch node n_1100 (1100) at half cycle %0d", h); end
        end
        if (nd_dbg[1101] !== gold[137][5]) begin
          nerr[1101] = nerr[1101] + 1; eh = eh + 1; if (firsth[1101] < 0) begin firsth[1101] = h; $fwrite(fbits, "%0d,%0d\n", h, 1101); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1101; $display("  first mismatch node n_1101 (1101) at half cycle %0d", h); end
        end
        if (nd_dbg[1103] !== gold[137][7]) begin
          nerr[1103] = nerr[1103] + 1; eh = eh + 1; if (firsth[1103] < 0) begin firsth[1103] = h; $fwrite(fbits, "%0d,%0d\n", h, 1103); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1103; $display("  first mismatch node n_1103 (1103) at half cycle %0d", h); end
        end
        if (nd_dbg[1104] !== gold[138][0]) begin
          nerr[1104] = nerr[1104] + 1; eh = eh + 1; if (firsth[1104] < 0) begin firsth[1104] = h; $fwrite(fbits, "%0d,%0d\n", h, 1104); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1104; $display("  first mismatch node pipeUNK42 (1104) at half cycle %0d", h); end
        end
        if (nd_dbg[1105] !== gold[138][1]) begin
          nerr[1105] = nerr[1105] + 1; eh = eh + 1; if (firsth[1105] < 0) begin firsth[1105] = h; $fwrite(fbits, "%0d,%0d\n", h, 1105); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1105; $display("  first mismatch node n_1105 (1105) at half cycle %0d", h); end
        end
        if (nd_dbg[1106] !== gold[138][2]) begin
          nerr[1106] = nerr[1106] + 1; eh = eh + 1; if (firsth[1106] < 0) begin firsth[1106] = h; $fwrite(fbits, "%0d,%0d\n", h, 1106); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1106; $display("  first mismatch node n_1106 (1106) at half cycle %0d", h); end
        end
        if (nd_dbg[1107] !== gold[138][3]) begin
          nerr[1107] = nerr[1107] + 1; eh = eh + 1; if (firsth[1107] < 0) begin firsth[1107] = h; $fwrite(fbits, "%0d,%0d\n", h, 1107); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1107; $display("  first mismatch node n_1107 (1107) at half cycle %0d", h); end
        end
        if (nd_dbg[1108] !== gold[138][4]) begin
          nerr[1108] = nerr[1108] + 1; eh = eh + 1; if (firsth[1108] < 0) begin firsth[1108] = h; $fwrite(fbits, "%0d,%0d\n", h, 1108); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1108; $display("  first mismatch node idb0 (1108) at half cycle %0d", h); end
        end
        if (nd_dbg[1109] !== gold[138][5]) begin
          nerr[1109] = nerr[1109] + 1; eh = eh + 1; if (firsth[1109] < 0) begin firsth[1109] = h; $fwrite(fbits, "%0d,%0d\n", h, 1109); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1109; $display("  first mismatch node  (1109) at half cycle %0d", h); end
        end
        if (nd_dbg[1110] !== gold[138][6]) begin
          nerr[1110] = nerr[1110] + 1; eh = eh + 1; if (firsth[1110] < 0) begin firsth[1110] = h; $fwrite(fbits, "%0d,%0d\n", h, 1110); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1110; $display("  first mismatch node branch-forward.phi1 (1110) at half cycle %0d", h); end
        end
        if (nd_dbg[1111] !== gold[138][7]) begin
          nerr[1111] = nerr[1111] + 1; eh = eh + 1; if (firsth[1111] < 0) begin firsth[1111] = h; $fwrite(fbits, "%0d,%0d\n", h, 1111); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1111; $display("  first mismatch node n_1111 (1111) at half cycle %0d", h); end
        end
        if (nd_dbg[1112] !== gold[139][0]) begin
          nerr[1112] = nerr[1112] + 1; eh = eh + 1; if (firsth[1112] < 0) begin firsth[1112] = h; $fwrite(fbits, "%0d,%0d\n", h, 1112); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1112; $display("  first mismatch node ir4 (1112) at half cycle %0d", h); end
        end
        if (nd_dbg[1113] !== gold[139][1]) begin
          nerr[1113] = nerr[1113] + 1; eh = eh + 1; if (firsth[1113] < 0) begin firsth[1113] = h; $fwrite(fbits, "%0d,%0d\n", h, 1113); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1113; $display("  first mismatch node n_1113 (1113) at half cycle %0d", h); end
        end
        if (nd_dbg[1114] !== gold[139][2]) begin
          nerr[1114] = nerr[1114] + 1; eh = eh + 1; if (firsth[1114] < 0) begin firsth[1114] = h; $fwrite(fbits, "%0d,%0d\n", h, 1114); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1114; $display("  first mismatch node op-T0-clc/sec (1114) at half cycle %0d", h); end
        end
        if (nd_dbg[1115] !== gold[139][3]) begin
          nerr[1115] = nerr[1115] + 1; eh = eh + 1; if (firsth[1115] < 0) begin firsth[1115] = h; $fwrite(fbits, "%0d,%0d\n", h, 1115); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1115; $display("  first mismatch node  (1115) at half cycle %0d", h); end
        end
        if (nd_dbg[1116] !== gold[139][4]) begin
          nerr[1116] = nerr[1116] + 1; eh = eh + 1; if (firsth[1116] < 0) begin firsth[1116] = h; $fwrite(fbits, "%0d,%0d\n", h, 1116); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1116; $display("  first mismatch node idl6 (1116) at half cycle %0d", h); end
        end
        if (nd_dbg[1117] !== gold[139][5]) begin
          nerr[1117] = nerr[1117] + 1; eh = eh + 1; if (firsth[1117] < 0) begin firsth[1117] = h; $fwrite(fbits, "%0d,%0d\n", h, 1117); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1117; $display("  first mismatch node n_1117 (1117) at half cycle %0d", h); end
        end
        if (nd_dbg[1118] !== gold[139][6]) begin
          nerr[1118] = nerr[1118] + 1; eh = eh + 1; if (firsth[1118] < 0) begin firsth[1118] = h; $fwrite(fbits, "%0d,%0d\n", h, 1118); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1118; $display("  first mismatch node n_1118 (1118) at half cycle %0d", h); end
        end
        if (nd_dbg[1119] !== gold[139][7]) begin
          nerr[1119] = nerr[1119] + 1; eh = eh + 1; if (firsth[1119] < 0) begin firsth[1119] = h; $fwrite(fbits, "%0d,%0d\n", h, 1119); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1119; $display("  first mismatch node p4 (1119) at half cycle %0d", h); end
        end
        if (nd_dbg[1120] !== gold[140][0]) begin
          nerr[1120] = nerr[1120] + 1; eh = eh + 1; if (firsth[1120] < 0) begin firsth[1120] = h; $fwrite(fbits, "%0d,%0d\n", h, 1120); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1120; $display("  first mismatch node n_1120 (1120) at half cycle %0d", h); end
        end
        if (nd_dbg[1121] !== gold[140][1]) begin
          nerr[1121] = nerr[1121] + 1; eh = eh + 1; if (firsth[1121] < 0) begin firsth[1121] = h; $fwrite(fbits, "%0d,%0d\n", h, 1121); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1121; $display("  first mismatch node n_1121 (1121) at half cycle %0d", h); end
        end
        if (nd_dbg[1122] !== gold[140][2]) begin
          nerr[1122] = nerr[1122] + 1; eh = eh + 1; if (firsth[1122] < 0) begin firsth[1122] = h; $fwrite(fbits, "%0d,%0d\n", h, 1122); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1122; $display("  first mismatch node #C12 (1122) at half cycle %0d", h); end
        end
        if (nd_dbg[1124] !== gold[140][4]) begin
          nerr[1124] = nerr[1124] + 1; eh = eh + 1; if (firsth[1124] < 0) begin firsth[1124] = h; $fwrite(fbits, "%0d,%0d\n", h, 1124); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1124; $display("  first mismatch node n_1124 (1124) at half cycle %0d", h); end
        end
        if (nd_dbg[1125] !== gold[140][5]) begin
          nerr[1125] = nerr[1125] + 1; eh = eh + 1; if (firsth[1125] < 0) begin firsth[1125] = h; $fwrite(fbits, "%0d,%0d\n", h, 1125); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1125; $display("  first mismatch node notir3 (1125) at half cycle %0d", h); end
        end
        if (nd_dbg[1126] !== gold[140][6]) begin
          nerr[1126] = nerr[1126] + 1; eh = eh + 1; if (firsth[1126] < 0) begin firsth[1126] = h; $fwrite(fbits, "%0d,%0d\n", h, 1126); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1126; $display("  first mismatch node n_1126 (1126) at half cycle %0d", h); end
        end
        if (nd_dbg[1127] !== gold[140][7]) begin
          nerr[1127] = nerr[1127] + 1; eh = eh + 1; if (firsth[1127] < 0) begin firsth[1127] = h; $fwrite(fbits, "%0d,%0d\n", h, 1127); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1127; $display("  first mismatch node  (1127) at half cycle %0d", h); end
        end
        if (nd_dbg[1128] !== gold[141][0]) begin
          nerr[1128] = nerr[1128] + 1; eh = eh + 1; if (firsth[1128] < 0) begin firsth[1128] = h; $fwrite(fbits, "%0d,%0d\n", h, 1128); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1128; $display("  first mismatch node #ABH5 (1128) at half cycle %0d", h); end
        end
        if (nd_dbg[1129] !== gold[141][1]) begin
          nerr[1129] = nerr[1129] + 1; eh = eh + 1; if (firsth[1129] < 0) begin firsth[1129] = h; $fwrite(fbits, "%0d,%0d\n", h, 1129); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1129; $display("  first mismatch node n_1129 (1129) at half cycle %0d", h); end
        end
        if (nd_dbg[1130] !== gold[141][2]) begin
          nerr[1130] = nerr[1130] + 1; eh = eh + 1; if (firsth[1130] < 0) begin firsth[1130] = h; $fwrite(fbits, "%0d,%0d\n", h, 1130); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1130; $display("  first mismatch node  (1130) at half cycle %0d", h); end
        end
        if (nd_dbg[1131] !== gold[141][3]) begin
          nerr[1131] = nerr[1131] + 1; eh = eh + 1; if (firsth[1131] < 0) begin firsth[1131] = h; $fwrite(fbits, "%0d,%0d\n", h, 1131); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1131; $display("  first mismatch node pipe#WR.phi2 (1131) at half cycle %0d", h); end
        end
        if (nd_dbg[1132] !== gold[141][4]) begin
          nerr[1132] = nerr[1132] + 1; eh = eh + 1; if (firsth[1132] < 0) begin firsth[1132] = h; $fwrite(fbits, "%0d,%0d\n", h, 1132); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1132; $display("  first mismatch node n_1132 (1132) at half cycle %0d", h); end
        end
        if (nd_dbg[1133] !== gold[141][5]) begin
          nerr[1133] = nerr[1133] + 1; eh = eh + 1; if (firsth[1133] < 0) begin firsth[1133] = h; $fwrite(fbits, "%0d,%0d\n", h, 1133); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1133; $display("  first mismatch node  (1133) at half cycle %0d", h); end
        end
        if (nd_dbg[1134] !== gold[141][6]) begin
          nerr[1134] = nerr[1134] + 1; eh = eh + 1; if (firsth[1134] < 0) begin firsth[1134] = h; $fwrite(fbits, "%0d,%0d\n", h, 1134); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1134; $display("  first mismatch node #VEC (1134) at half cycle %0d", h); end
        end
        if (nd_dbg[1135] !== gold[141][7]) begin
          nerr[1135] = nerr[1135] + 1; eh = eh + 1; if (firsth[1135] < 0) begin firsth[1135] = h; $fwrite(fbits, "%0d,%0d\n", h, 1135); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1135; $display("  first mismatch node  (1135) at half cycle %0d", h); end
        end
        if (nd_dbg[1137] !== gold[142][1]) begin
          nerr[1137] = nerr[1137] + 1; eh = eh + 1; if (firsth[1137] < 0) begin firsth[1137] = h; $fwrite(fbits, "%0d,%0d\n", h, 1137); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1137; $display("  first mismatch node n_1137 (1137) at half cycle %0d", h); end
        end
        if (nd_dbg[1138] !== gold[142][2]) begin
          nerr[1138] = nerr[1138] + 1; eh = eh + 1; if (firsth[1138] < 0) begin firsth[1138] = h; $fwrite(fbits, "%0d,%0d\n", h, 1138); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1138; $display("  first mismatch node noty1 (1138) at half cycle %0d", h); end
        end
        if (nd_dbg[1139] !== gold[142][3]) begin
          nerr[1139] = nerr[1139] + 1; eh = eh + 1; if (firsth[1139] < 0) begin firsth[1139] = h; $fwrite(fbits, "%0d,%0d\n", h, 1139); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1139; $display("  first mismatch node pcl0 (1139) at half cycle %0d", h); end
        end
        if (nd_dbg[1140] !== gold[142][4]) begin
          nerr[1140] = nerr[1140] + 1; eh = eh + 1; if (firsth[1140] < 0) begin firsth[1140] = h; $fwrite(fbits, "%0d,%0d\n", h, 1140); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1140; $display("  first mismatch node n_1140 (1140) at half cycle %0d", h); end
        end
        if (nd_dbg[1141] !== gold[142][5]) begin
          nerr[1141] = nerr[1141] + 1; eh = eh + 1; if (firsth[1141] < 0) begin firsth[1141] = h; $fwrite(fbits, "%0d,%0d\n", h, 1141); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1141; $display("  first mismatch node n_1141 (1141) at half cycle %0d", h); end
        end
        if (nd_dbg[1143] !== gold[142][7]) begin
          nerr[1143] = nerr[1143] + 1; eh = eh + 1; if (firsth[1143] < 0) begin firsth[1143] = h; $fwrite(fbits, "%0d,%0d\n", h, 1143); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1143; $display("  first mismatch node abh4 (1143) at half cycle %0d", h); end
        end
        if (nd_dbg[1144] !== gold[143][0]) begin
          nerr[1144] = nerr[1144] + 1; eh = eh + 1; if (firsth[1144] < 0) begin firsth[1144] = h; $fwrite(fbits, "%0d,%0d\n", h, 1144); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1144; $display("  first mismatch node DA-C45 (1144) at half cycle %0d", h); end
        end
        if (nd_dbg[1145] !== gold[143][1]) begin
          nerr[1145] = nerr[1145] + 1; eh = eh + 1; if (firsth[1145] < 0) begin firsth[1145] = h; $fwrite(fbits, "%0d,%0d\n", h, 1145); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1145; $display("  first mismatch node  (1145) at half cycle %0d", h); end
        end
        if (nd_dbg[1146] !== gold[143][2]) begin
          nerr[1146] = nerr[1146] + 1; eh = eh + 1; if (firsth[1146] < 0) begin firsth[1146] = h; $fwrite(fbits, "%0d,%0d\n", h, 1146); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1146; $display("  first mismatch node alucout (1146) at half cycle %0d", h); end
        end
        if (nd_dbg[1149] !== gold[143][5]) begin
          nerr[1149] = nerr[1149] + 1; eh = eh + 1; if (firsth[1149] < 0) begin firsth[1149] = h; $fwrite(fbits, "%0d,%0d\n", h, 1149); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1149; $display("  first mismatch node n_1149 (1149) at half cycle %0d", h); end
        end
        if (nd_dbg[1150] !== gold[143][6]) begin
          nerr[1150] = nerr[1150] + 1; eh = eh + 1; if (firsth[1150] < 0) begin firsth[1150] = h; $fwrite(fbits, "%0d,%0d\n", h, 1150); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1150; $display("  first mismatch node sb1 (1150) at half cycle %0d", h); end
        end
        if (nd_dbg[1151] !== gold[143][7]) begin
          nerr[1151] = nerr[1151] + 1; eh = eh + 1; if (firsth[1151] < 0) begin firsth[1151] = h; $fwrite(fbits, "%0d,%0d\n", h, 1151); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1151; $display("  first mismatch node n_1151 (1151) at half cycle %0d", h); end
        end
        if (nd_dbg[1152] !== gold[144][0]) begin
          nerr[1152] = nerr[1152] + 1; eh = eh + 1; if (firsth[1152] < 0) begin firsth[1152] = h; $fwrite(fbits, "%0d,%0d\n", h, 1152); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1152; $display("  first mismatch node n_1152 (1152) at half cycle %0d", h); end
        end
        if (nd_dbg[1153] !== gold[144][1]) begin
          nerr[1153] = nerr[1153] + 1; eh = eh + 1; if (firsth[1153] < 0) begin firsth[1153] = h; $fwrite(fbits, "%0d,%0d\n", h, 1153); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1153; $display("  first mismatch node n_1153 (1153) at half cycle %0d", h); end
        end
        if (nd_dbg[1154] !== gold[144][2]) begin
          nerr[1154] = nerr[1154] + 1; eh = eh + 1; if (firsth[1154] < 0) begin firsth[1154] = h; $fwrite(fbits, "%0d,%0d\n", h, 1154); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1154; $display("  first mismatch node  (1154) at half cycle %0d", h); end
        end
        if (nd_dbg[1155] !== gold[144][3]) begin
          nerr[1155] = nerr[1155] + 1; eh = eh + 1; if (firsth[1155] < 0) begin firsth[1155] = h; $fwrite(fbits, "%0d,%0d\n", h, 1155); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1155; $display("  first mismatch node x-op-T+-adc/sbc (1155) at half cycle %0d", h); end
        end
        if (nd_dbg[1156] !== gold[144][4]) begin
          nerr[1156] = nerr[1156] + 1; eh = eh + 1; if (firsth[1156] < 0) begin firsth[1156] = h; $fwrite(fbits, "%0d,%0d\n", h, 1156); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1156; $display("  first mismatch node rw (1156) at half cycle %0d", h); end
        end
        if (nd_dbg[1157] !== gold[144][5]) begin
          nerr[1157] = nerr[1157] + 1; eh = eh + 1; if (firsth[1157] < 0) begin firsth[1157] = h; $fwrite(fbits, "%0d,%0d\n", h, 1157); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1157; $display("  first mismatch node n_1157 (1157) at half cycle %0d", h); end
        end
        if (nd_dbg[1159] !== gold[144][7]) begin
          nerr[1159] = nerr[1159] + 1; eh = eh + 1; if (firsth[1159] < 0) begin firsth[1159] = h; $fwrite(fbits, "%0d,%0d\n", h, 1159); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1159; $display("  first mismatch node  (1159) at half cycle %0d", h); end
        end
        if (nd_dbg[1160] !== gold[145][0]) begin
          nerr[1160] = nerr[1160] + 1; eh = eh + 1; if (firsth[1160] < 0) begin firsth[1160] = h; $fwrite(fbits, "%0d,%0d\n", h, 1160); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1160; $display("  first mismatch node adh4 (1160) at half cycle %0d", h); end
        end
        if (nd_dbg[1161] !== gold[145][1]) begin
          nerr[1161] = nerr[1161] + 1; eh = eh + 1; if (firsth[1161] < 0) begin firsth[1161] = h; $fwrite(fbits, "%0d,%0d\n", h, 1161); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1161; $display("  first mismatch node n_1161 (1161) at half cycle %0d", h); end
        end
        if (nd_dbg[1163] !== gold[145][3]) begin
          nerr[1163] = nerr[1163] + 1; eh = eh + 1; if (firsth[1163] < 0) begin firsth[1163] = h; $fwrite(fbits, "%0d,%0d\n", h, 1163); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1163; $display("  first mismatch node clk1out (1163) at half cycle %0d", h); end
        end
        if (nd_dbg[1164] !== gold[145][4]) begin
          nerr[1164] = nerr[1164] + 1; eh = eh + 1; if (firsth[1164] < 0) begin firsth[1164] = h; $fwrite(fbits, "%0d,%0d\n", h, 1164); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1164; $display("  first mismatch node op-clv (1164) at half cycle %0d", h); end
        end
        if (nd_dbg[1165] !== gold[145][5]) begin
          nerr[1165] = nerr[1165] + 1; eh = eh + 1; if (firsth[1165] < 0) begin firsth[1165] = h; $fwrite(fbits, "%0d,%0d\n", h, 1165); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1165; $display("  first mismatch node notalucin (1165) at half cycle %0d", h); end
        end
        if (nd_dbg[1166] !== gold[145][6]) begin
          nerr[1166] = nerr[1166] + 1; eh = eh + 1; if (firsth[1166] < 0) begin firsth[1166] = h; $fwrite(fbits, "%0d,%0d\n", h, 1166); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1166; $display("  first mismatch node n_1166 (1166) at half cycle %0d", h); end
        end
        if (nd_dbg[1168] !== gold[146][0]) begin
          nerr[1168] = nerr[1168] + 1; eh = eh + 1; if (firsth[1168] < 0) begin firsth[1168] = h; $fwrite(fbits, "%0d,%0d\n", h, 1168); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1168; $display("  first mismatch node op-T5-ind-y (1168) at half cycle %0d", h); end
        end
        if (nd_dbg[1169] !== gold[146][1]) begin
          nerr[1169] = nerr[1169] + 1; eh = eh + 1; if (firsth[1169] < 0) begin firsth[1169] = h; $fwrite(fbits, "%0d,%0d\n", h, 1169); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1169; $display("  first mismatch node  (1169) at half cycle %0d", h); end
        end
        if (nd_dbg[1170] !== gold[146][2]) begin
          nerr[1170] = nerr[1170] + 1; eh = eh + 1; if (firsth[1170] < 0) begin firsth[1170] = h; $fwrite(fbits, "%0d,%0d\n", h, 1170); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1170; $display("  first mismatch node n_1170 (1170) at half cycle %0d", h); end
        end
        if (nd_dbg[1172] !== gold[146][4]) begin
          nerr[1172] = nerr[1172] + 1; eh = eh + 1; if (firsth[1172] < 0) begin firsth[1172] = h; $fwrite(fbits, "%0d,%0d\n", h, 1172); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1172; $display("  first mismatch node  (1172) at half cycle %0d", h); end
        end
        if (nd_dbg[1173] !== gold[146][5]) begin
          nerr[1173] = nerr[1173] + 1; eh = eh + 1; if (firsth[1173] < 0) begin firsth[1173] = h; $fwrite(fbits, "%0d,%0d\n", h, 1173); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1173; $display("  first mismatch node x-op-T0-tya (1173) at half cycle %0d", h); end
        end
        if (nd_dbg[1174] !== gold[146][6]) begin
          nerr[1174] = nerr[1174] + 1; eh = eh + 1; if (firsth[1174] < 0) begin firsth[1174] = h; $fwrite(fbits, "%0d,%0d\n", h, 1174); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1174; $display("  first mismatch node #op-branch-bit7 (1174) at half cycle %0d", h); end
        end
        if (nd_dbg[1175] !== gold[146][7]) begin
          nerr[1175] = nerr[1175] + 1; eh = eh + 1; if (firsth[1175] < 0) begin firsth[1175] = h; $fwrite(fbits, "%0d,%0d\n", h, 1175); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1175; $display("  first mismatch node  (1175) at half cycle %0d", h); end
        end
        if (nd_dbg[1177] !== gold[147][1]) begin
          nerr[1177] = nerr[1177] + 1; eh = eh + 1; if (firsth[1177] < 0) begin firsth[1177] = h; $fwrite(fbits, "%0d,%0d\n", h, 1177); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1177; $display("  first mismatch node n_1177 (1177) at half cycle %0d", h); end
        end
        if (nd_dbg[1178] !== gold[147][2]) begin
          nerr[1178] = nerr[1178] + 1; eh = eh + 1; if (firsth[1178] < 0) begin firsth[1178] = h; $fwrite(fbits, "%0d,%0d\n", h, 1178); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1178; $display("  first mismatch node n_1178 (1178) at half cycle %0d", h); end
        end
        if (nd_dbg[1179] !== gold[147][3]) begin
          nerr[1179] = nerr[1179] + 1; eh = eh + 1; if (firsth[1179] < 0) begin firsth[1179] = h; $fwrite(fbits, "%0d,%0d\n", h, 1179); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1179; $display("  first mismatch node n_1179 (1179) at half cycle %0d", h); end
        end
        if (nd_dbg[1180] !== gold[147][4]) begin
          nerr[1180] = nerr[1180] + 1; eh = eh + 1; if (firsth[1180] < 0) begin firsth[1180] = h; $fwrite(fbits, "%0d,%0d\n", h, 1180); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1180; $display("  first mismatch node n_1180 (1180) at half cycle %0d", h); end
        end
        if (nd_dbg[1181] !== gold[147][5]) begin
          nerr[1181] = nerr[1181] + 1; eh = eh + 1; if (firsth[1181] < 0) begin firsth[1181] = h; $fwrite(fbits, "%0d,%0d\n", h, 1181); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1181; $display("  first mismatch node n_1181 (1181) at half cycle %0d", h); end
        end
        if (nd_dbg[1182] !== gold[147][6]) begin
          nerr[1182] = nerr[1182] + 1; eh = eh + 1; if (firsth[1182] < 0) begin firsth[1182] = h; $fwrite(fbits, "%0d,%0d\n", h, 1182); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1182; $display("  first mismatch node notir2 (1182) at half cycle %0d", h); end
        end
        if (nd_dbg[1183] !== gold[147][7]) begin
          nerr[1183] = nerr[1183] + 1; eh = eh + 1; if (firsth[1183] < 0) begin firsth[1183] = h; $fwrite(fbits, "%0d,%0d\n", h, 1183); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1183; $display("  first mismatch node n_1183 (1183) at half cycle %0d", h); end
        end
        if (nd_dbg[1184] !== gold[148][0]) begin
          nerr[1184] = nerr[1184] + 1; eh = eh + 1; if (firsth[1184] < 0) begin firsth[1184] = h; $fwrite(fbits, "%0d,%0d\n", h, 1184); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1184; $display("  first mismatch node n_1184 (1184) at half cycle %0d", h); end
        end
        if (nd_dbg[1185] !== gold[148][1]) begin
          nerr[1185] = nerr[1185] + 1; eh = eh + 1; if (firsth[1185] < 0) begin firsth[1185] = h; $fwrite(fbits, "%0d,%0d\n", h, 1185); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1185; $display("  first mismatch node short-circuit-idx-add (1185) at half cycle %0d", h); end
        end
        if (nd_dbg[1186] !== gold[148][2]) begin
          nerr[1186] = nerr[1186] + 1; eh = eh + 1; if (firsth[1186] < 0) begin firsth[1186] = h; $fwrite(fbits, "%0d,%0d\n", h, 1186); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1186; $display("  first mismatch node dpc3_SBX (1186) at half cycle %0d", h); end
        end
        if (nd_dbg[1187] !== gold[148][3]) begin
          nerr[1187] = nerr[1187] + 1; eh = eh + 1; if (firsth[1187] < 0) begin firsth[1187] = h; $fwrite(fbits, "%0d,%0d\n", h, 1187); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1187; $display("  first mismatch node  (1187) at half cycle %0d", h); end
        end
        if (nd_dbg[1188] !== gold[148][4]) begin
          nerr[1188] = nerr[1188] + 1; eh = eh + 1; if (firsth[1188] < 0) begin firsth[1188] = h; $fwrite(fbits, "%0d,%0d\n", h, 1188); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1188; $display("  first mismatch node sb3 (1188) at half cycle %0d", h); end
        end
        if (nd_dbg[1189] !== gold[148][5]) begin
          nerr[1189] = nerr[1189] + 1; eh = eh + 1; if (firsth[1189] < 0) begin firsth[1189] = h; $fwrite(fbits, "%0d,%0d\n", h, 1189); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1189; $display("  first mismatch node n_1189 (1189) at half cycle %0d", h); end
        end
        if (nd_dbg[1190] !== gold[148][6]) begin
          nerr[1190] = nerr[1190] + 1; eh = eh + 1; if (firsth[1190] < 0) begin firsth[1190] = h; $fwrite(fbits, "%0d,%0d\n", h, 1190); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1190; $display("  first mismatch node  (1190) at half cycle %0d", h); end
        end
        if (nd_dbg[1191] !== gold[148][7]) begin
          nerr[1191] = nerr[1191] + 1; eh = eh + 1; if (firsth[1191] < 0) begin firsth[1191] = h; $fwrite(fbits, "%0d,%0d\n", h, 1191); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1191; $display("  first mismatch node n_1191 (1191) at half cycle %0d", h); end
        end
        if (nd_dbg[1192] !== gold[149][0]) begin
          nerr[1192] = nerr[1192] + 1; eh = eh + 1; if (firsth[1192] < 0) begin firsth[1192] = h; $fwrite(fbits, "%0d,%0d\n", h, 1192); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1192; $display("  first mismatch node  (1192) at half cycle %0d", h); end
        end
        if (nd_dbg[1193] !== gold[149][1]) begin
          nerr[1193] = nerr[1193] + 1; eh = eh + 1; if (firsth[1193] < 0) begin firsth[1193] = h; $fwrite(fbits, "%0d,%0d\n", h, 1193); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1193; $display("  first mismatch node 0/ADL2 (1193) at half cycle %0d", h); end
        end
        if (nd_dbg[1194] !== gold[149][2]) begin
          nerr[1194] = nerr[1194] + 1; eh = eh + 1; if (firsth[1194] < 0) begin firsth[1194] = h; $fwrite(fbits, "%0d,%0d\n", h, 1194); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1194; $display("  first mismatch node  (1194) at half cycle %0d", h); end
        end
        if (nd_dbg[1195] !== gold[149][3]) begin
          nerr[1195] = nerr[1195] + 1; eh = eh + 1; if (firsth[1195] < 0) begin firsth[1195] = h; $fwrite(fbits, "%0d,%0d\n", h, 1195); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1195; $display("  first mismatch node n_1195 (1195) at half cycle %0d", h); end
        end
        if (nd_dbg[1196] !== gold[149][4]) begin
          nerr[1196] = nerr[1196] + 1; eh = eh + 1; if (firsth[1196] < 0) begin firsth[1196] = h; $fwrite(fbits, "%0d,%0d\n", h, 1196); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1196; $display("  first mismatch node op-SUMS (1196) at half cycle %0d", h); end
        end
        if (nd_dbg[1197] !== gold[149][5]) begin
          nerr[1197] = nerr[1197] + 1; eh = eh + 1; if (firsth[1197] < 0) begin firsth[1197] = h; $fwrite(fbits, "%0d,%0d\n", h, 1197); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1197; $display("  first mismatch node #(AxBxC)6 (1197) at half cycle %0d", h); end
        end
        if (nd_dbg[1198] !== gold[149][6]) begin
          nerr[1198] = nerr[1198] + 1; eh = eh + 1; if (firsth[1198] < 0) begin firsth[1198] = h; $fwrite(fbits, "%0d,%0d\n", h, 1198); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1198; $display("  first mismatch node n_1198 (1198) at half cycle %0d", h); end
        end
        if (nd_dbg[1199] !== gold[149][7]) begin
          nerr[1199] = nerr[1199] + 1; eh = eh + 1; if (firsth[1199] < 0) begin firsth[1199] = h; $fwrite(fbits, "%0d,%0d\n", h, 1199); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1199; $display("  first mismatch node  (1199) at half cycle %0d", h); end
        end
        if (nd_dbg[1200] !== gold[150][0]) begin
          nerr[1200] = nerr[1200] + 1; eh = eh + 1; if (firsth[1200] < 0) begin firsth[1200] = h; $fwrite(fbits, "%0d,%0d\n", h, 1200); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1200; $display("  first mismatch node DBNeg (1200) at half cycle %0d", h); end
        end
        if (nd_dbg[1201] !== gold[150][1]) begin
          nerr[1201] = nerr[1201] + 1; eh = eh + 1; if (firsth[1201] < 0) begin firsth[1201] = h; $fwrite(fbits, "%0d,%0d\n", h, 1201); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1201; $display("  first mismatch node dpc18_#DAA (1201) at half cycle %0d", h); end
        end
        if (nd_dbg[1202] !== gold[150][2]) begin
          nerr[1202] = nerr[1202] + 1; eh = eh + 1; if (firsth[1202] < 0) begin firsth[1202] = h; $fwrite(fbits, "%0d,%0d\n", h, 1202); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1202; $display("  first mismatch node  (1202) at half cycle %0d", h); end
        end
        if (nd_dbg[1203] !== gold[150][3]) begin
          nerr[1203] = nerr[1203] + 1; eh = eh + 1; if (firsth[1203] < 0) begin firsth[1203] = h; $fwrite(fbits, "%0d,%0d\n", h, 1203); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1203; $display("  first mismatch node  (1203) at half cycle %0d", h); end
        end
        if (nd_dbg[1204] !== gold[150][4]) begin
          nerr[1204] = nerr[1204] + 1; eh = eh + 1; if (firsth[1204] < 0) begin firsth[1204] = h; $fwrite(fbits, "%0d,%0d\n", h, 1204); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1204; $display("  first mismatch node op-T2-ind-y (1204) at half cycle %0d", h); end
        end
        if (nd_dbg[1205] !== gold[150][5]) begin
          nerr[1205] = nerr[1205] + 1; eh = eh + 1; if (firsth[1205] < 0) begin firsth[1205] = h; $fwrite(fbits, "%0d,%0d\n", h, 1205); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1205; $display("  first mismatch node n_1205 (1205) at half cycle %0d", h); end
        end
        if (nd_dbg[1206] !== gold[150][6]) begin
          nerr[1206] = nerr[1206] + 1; eh = eh + 1; if (firsth[1206] < 0) begin firsth[1206] = h; $fwrite(fbits, "%0d,%0d\n", h, 1206); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1206; $display("  first mismatch node pchp7 (1206) at half cycle %0d", h); end
        end
        if (nd_dbg[1207] !== gold[150][7]) begin
          nerr[1207] = nerr[1207] + 1; eh = eh + 1; if (firsth[1207] < 0) begin firsth[1207] = h; $fwrite(fbits, "%0d,%0d\n", h, 1207); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1207; $display("  first mismatch node  (1207) at half cycle %0d", h); end
        end
        if (nd_dbg[1208] !== gold[151][0]) begin
          nerr[1208] = nerr[1208] + 1; eh = eh + 1; if (firsth[1208] < 0) begin firsth[1208] = h; $fwrite(fbits, "%0d,%0d\n", h, 1208); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1208; $display("  first mismatch node  (1208) at half cycle %0d", h); end
        end
        if (nd_dbg[1209] !== gold[151][1]) begin
          nerr[1209] = nerr[1209] + 1; eh = eh + 1; if (firsth[1209] < 0) begin firsth[1209] = h; $fwrite(fbits, "%0d,%0d\n", h, 1209); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1209; $display("  first mismatch node n_1209 (1209) at half cycle %0d", h); end
        end
        if (nd_dbg[1210] !== gold[151][2]) begin
          nerr[1210] = nerr[1210] + 1; eh = eh + 1; if (firsth[1210] < 0) begin firsth[1210] = h; $fwrite(fbits, "%0d,%0d\n", h, 1210); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1210; $display("  first mismatch node op-T5-ind-x (1210) at half cycle %0d", h); end
        end
        if (nd_dbg[1211] !== gold[151][3]) begin
          nerr[1211] = nerr[1211] + 1; eh = eh + 1; if (firsth[1211] < 0) begin firsth[1211] = h; $fwrite(fbits, "%0d,%0d\n", h, 1211); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1211; $display("  first mismatch node  (1211) at half cycle %0d", h); end
        end
        if (nd_dbg[1212] !== gold[151][4]) begin
          nerr[1212] = nerr[1212] + 1; eh = eh + 1; if (firsth[1212] < 0) begin firsth[1212] = h; $fwrite(fbits, "%0d,%0d\n", h, 1212); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1212; $display("  first mismatch node s6 (1212) at half cycle %0d", h); end
        end
        if (nd_dbg[1213] !== gold[151][5]) begin
          nerr[1213] = nerr[1213] + 1; eh = eh + 1; if (firsth[1213] < 0) begin firsth[1213] = h; $fwrite(fbits, "%0d,%0d\n", h, 1213); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1213; $display("  first mismatch node  (1213) at half cycle %0d", h); end
        end
        if (nd_dbg[1214] !== gold[151][6]) begin
          nerr[1214] = nerr[1214] + 1; eh = eh + 1; if (firsth[1214] < 0) begin firsth[1214] = h; $fwrite(fbits, "%0d,%0d\n", h, 1214); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1214; $display("  first mismatch node  (1214) at half cycle %0d", h); end
        end
        if (nd_dbg[1215] !== gold[151][7]) begin
          nerr[1215] = nerr[1215] + 1; eh = eh + 1; if (firsth[1215] < 0) begin firsth[1215] = h; $fwrite(fbits, "%0d,%0d\n", h, 1215); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1215; $display("  first mismatch node n_1215 (1215) at half cycle %0d", h); end
        end
        if (nd_dbg[1217] !== gold[152][1]) begin
          nerr[1217] = nerr[1217] + 1; eh = eh + 1; if (firsth[1217] < 0) begin firsth[1217] = h; $fwrite(fbits, "%0d,%0d\n", h, 1217); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1217; $display("  first mismatch node #(AxB7).C67 (1217) at half cycle %0d", h); end
        end
        if (nd_dbg[1218] !== gold[152][2]) begin
          nerr[1218] = nerr[1218] + 1; eh = eh + 1; if (firsth[1218] < 0) begin firsth[1218] = h; $fwrite(fbits, "%0d,%0d\n", h, 1218); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1218; $display("  first mismatch node  (1218) at half cycle %0d", h); end
        end
        if (nd_dbg[1219] !== gold[152][3]) begin
          nerr[1219] = nerr[1219] + 1; eh = eh + 1; if (firsth[1219] < 0) begin firsth[1219] = h; $fwrite(fbits, "%0d,%0d\n", h, 1219); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1219; $display("  first mismatch node  (1219) at half cycle %0d", h); end
        end
        if (nd_dbg[1220] !== gold[152][4]) begin
          nerr[1220] = nerr[1220] + 1; eh = eh + 1; if (firsth[1220] < 0) begin firsth[1220] = h; $fwrite(fbits, "%0d,%0d\n", h, 1220); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1220; $display("  first mismatch node AxB5 (1220) at half cycle %0d", h); end
        end
        if (nd_dbg[1222] !== gold[152][6]) begin
          nerr[1222] = nerr[1222] + 1; eh = eh + 1; if (firsth[1222] < 0) begin firsth[1222] = h; $fwrite(fbits, "%0d,%0d\n", h, 1222); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1222; $display("  first mismatch node  (1222) at half cycle %0d", h); end
        end
        if (nd_dbg[1223] !== gold[152][7]) begin
          nerr[1223] = nerr[1223] + 1; eh = eh + 1; if (firsth[1223] < 0) begin firsth[1223] = h; $fwrite(fbits, "%0d,%0d\n", h, 1223); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1223; $display("  first mismatch node n_1223 (1223) at half cycle %0d", h); end
        end
        if (nd_dbg[1224] !== gold[153][0]) begin
          nerr[1224] = nerr[1224] + 1; eh = eh + 1; if (firsth[1224] < 0) begin firsth[1224] = h; $fwrite(fbits, "%0d,%0d\n", h, 1224); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1224; $display("  first mismatch node  (1224) at half cycle %0d", h); end
        end
        if (nd_dbg[1225] !== gold[153][1]) begin
          nerr[1225] = nerr[1225] + 1; eh = eh + 1; if (firsth[1225] < 0) begin firsth[1225] = h; $fwrite(fbits, "%0d,%0d\n", h, 1225); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1225; $display("  first mismatch node n_1225 (1225) at half cycle %0d", h); end
        end
        if (nd_dbg[1226] !== gold[153][2]) begin
          nerr[1226] = nerr[1226] + 1; eh = eh + 1; if (firsth[1226] < 0) begin firsth[1226] = h; $fwrite(fbits, "%0d,%0d\n", h, 1226); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1226; $display("  first mismatch node op-T0-plp (1226) at half cycle %0d", h); end
        end
        if (nd_dbg[1227] !== gold[153][3]) begin
          nerr[1227] = nerr[1227] + 1; eh = eh + 1; if (firsth[1227] < 0) begin firsth[1227] = h; $fwrite(fbits, "%0d,%0d\n", h, 1227); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1227; $display("  first mismatch node #pclp0 (1227) at half cycle %0d", h); end
        end
        if (nd_dbg[1228] !== gold[153][4]) begin
          nerr[1228] = nerr[1228] + 1; eh = eh + 1; if (firsth[1228] < 0) begin firsth[1228] = h; $fwrite(fbits, "%0d,%0d\n", h, 1228); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1228; $display("  first mismatch node op-ANDS (1228) at half cycle %0d", h); end
        end
        if (nd_dbg[1229] !== gold[153][5]) begin
          nerr[1229] = nerr[1229] + 1; eh = eh + 1; if (firsth[1229] < 0) begin firsth[1229] = h; $fwrite(fbits, "%0d,%0d\n", h, 1229); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1229; $display("  first mismatch node n_1229 (1229) at half cycle %0d", h); end
        end
        if (nd_dbg[1230] !== gold[153][6]) begin
          nerr[1230] = nerr[1230] + 1; eh = eh + 1; if (firsth[1230] < 0) begin firsth[1230] = h; $fwrite(fbits, "%0d,%0d\n", h, 1230); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1230; $display("  first mismatch node n_1230 (1230) at half cycle %0d", h); end
        end
        if (nd_dbg[1231] !== gold[153][7]) begin
          nerr[1231] = nerr[1231] + 1; eh = eh + 1; if (firsth[1231] < 0) begin firsth[1231] = h; $fwrite(fbits, "%0d,%0d\n", h, 1231); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1231; $display("  first mismatch node  (1231) at half cycle %0d", h); end
        end
        if (nd_dbg[1232] !== gold[154][0]) begin
          nerr[1232] = nerr[1232] + 1; eh = eh + 1; if (firsth[1232] < 0) begin firsth[1232] = h; $fwrite(fbits, "%0d,%0d\n", h, 1232); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1232; $display("  first mismatch node abl4 (1232) at half cycle %0d", h); end
        end
        if (nd_dbg[1233] !== gold[154][1]) begin
          nerr[1233] = nerr[1233] + 1; eh = eh + 1; if (firsth[1233] < 0) begin firsth[1233] = h; $fwrite(fbits, "%0d,%0d\n", h, 1233); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1233; $display("  first mismatch node op-T0-cpy/iny (1233) at half cycle %0d", h); end
        end
        if (nd_dbg[1235] !== gold[154][3]) begin
          nerr[1235] = nerr[1235] + 1; eh = eh + 1; if (firsth[1235] < 0) begin firsth[1235] = h; $fwrite(fbits, "%0d,%0d\n", h, 1235); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1235; $display("  first mismatch node dpc32_PCHADH (1235) at half cycle %0d", h); end
        end
        if (nd_dbg[1236] !== gold[154][4]) begin
          nerr[1236] = nerr[1236] + 1; eh = eh + 1; if (firsth[1236] < 0) begin firsth[1236] = h; $fwrite(fbits, "%0d,%0d\n", h, 1236); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1236; $display("  first mismatch node A+B5 (1236) at half cycle %0d", h); end
        end
        if (nd_dbg[1237] !== gold[154][5]) begin
          nerr[1237] = nerr[1237] + 1; eh = eh + 1; if (firsth[1237] < 0) begin firsth[1237] = h; $fwrite(fbits, "%0d,%0d\n", h, 1237); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1237; $display("  first mismatch node ab12 (1237) at half cycle %0d", h); end
        end
        if (nd_dbg[1238] !== gold[154][6]) begin
          nerr[1238] = nerr[1238] + 1; eh = eh + 1; if (firsth[1238] < 0) begin firsth[1238] = h; $fwrite(fbits, "%0d,%0d\n", h, 1238); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1238; $display("  first mismatch node n_1238 (1238) at half cycle %0d", h); end
        end
        if (nd_dbg[1239] !== gold[154][7]) begin
          nerr[1239] = nerr[1239] + 1; eh = eh + 1; if (firsth[1239] < 0) begin firsth[1239] = h; $fwrite(fbits, "%0d,%0d\n", h, 1239); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1239; $display("  first mismatch node op-T2-branch (1239) at half cycle %0d", h); end
        end
        if (nd_dbg[1240] !== gold[155][0]) begin
          nerr[1240] = nerr[1240] + 1; eh = eh + 1; if (firsth[1240] < 0) begin firsth[1240] = h; $fwrite(fbits, "%0d,%0d\n", h, 1240); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1240; $display("  first mismatch node n_1240 (1240) at half cycle %0d", h); end
        end
        if (nd_dbg[1241] !== gold[155][1]) begin
          nerr[1241] = nerr[1241] + 1; eh = eh + 1; if (firsth[1241] < 0) begin firsth[1241] = h; $fwrite(fbits, "%0d,%0d\n", h, 1241); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1241; $display("  first mismatch node AxB7 (1241) at half cycle %0d", h); end
        end
        if (nd_dbg[1242] !== gold[155][2]) begin
          nerr[1242] = nerr[1242] + 1; eh = eh + 1; if (firsth[1242] < 0) begin firsth[1242] = h; $fwrite(fbits, "%0d,%0d\n", h, 1242); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1242; $display("  first mismatch node adl2 (1242) at half cycle %0d", h); end
        end
        if (nd_dbg[1243] !== gold[155][3]) begin
          nerr[1243] = nerr[1243] + 1; eh = eh + 1; if (firsth[1243] < 0) begin firsth[1243] = h; $fwrite(fbits, "%0d,%0d\n", h, 1243); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1243; $display("  first mismatch node op-T+-ora/and/eor/adc (1243) at half cycle %0d", h); end
        end
        if (nd_dbg[1244] !== gold[155][4]) begin
          nerr[1244] = nerr[1244] + 1; eh = eh + 1; if (firsth[1244] < 0) begin firsth[1244] = h; $fwrite(fbits, "%0d,%0d\n", h, 1244); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1244; $display("  first mismatch node n_1244 (1244) at half cycle %0d", h); end
        end
        if (nd_dbg[1245] !== gold[155][5]) begin
          nerr[1245] = nerr[1245] + 1; eh = eh + 1; if (firsth[1245] < 0) begin firsth[1245] = h; $fwrite(fbits, "%0d,%0d\n", h, 1245); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1245; $display("  first mismatch node n_1245 (1245) at half cycle %0d", h); end
        end
        if (nd_dbg[1246] !== gold[155][6]) begin
          nerr[1246] = nerr[1246] + 1; eh = eh + 1; if (firsth[1246] < 0) begin firsth[1246] = h; $fwrite(fbits, "%0d,%0d\n", h, 1246); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1246; $display("  first mismatch node op-shift-right (1246) at half cycle %0d", h); end
        end
        if (nd_dbg[1247] !== gold[155][7]) begin
          nerr[1247] = nerr[1247] + 1; eh = eh + 1; if (firsth[1247] < 0) begin firsth[1247] = h; $fwrite(fbits, "%0d,%0d\n", h, 1247); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1247; $display("  first mismatch node n_1247 (1247) at half cycle %0d", h); end
        end
        if (nd_dbg[1248] !== gold[156][0]) begin
          nerr[1248] = nerr[1248] + 1; eh = eh + 1; if (firsth[1248] < 0) begin firsth[1248] = h; $fwrite(fbits, "%0d,%0d\n", h, 1248); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1248; $display("  first mismatch node alua1 (1248) at half cycle %0d", h); end
        end
        if (nd_dbg[1249] !== gold[156][1]) begin
          nerr[1249] = nerr[1249] + 1; eh = eh + 1; if (firsth[1249] < 0) begin firsth[1249] = h; $fwrite(fbits, "%0d,%0d\n", h, 1249); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1249; $display("  first mismatch node n_1249 (1249) at half cycle %0d", h); end
        end
        if (nd_dbg[1250] !== gold[156][2]) begin
          nerr[1250] = nerr[1250] + 1; eh = eh + 1; if (firsth[1250] < 0) begin firsth[1250] = h; $fwrite(fbits, "%0d,%0d\n", h, 1250); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1250; $display("  first mismatch node abl3 (1250) at half cycle %0d", h); end
        end
        if (nd_dbg[1251] !== gold[156][3]) begin
          nerr[1251] = nerr[1251] + 1; eh = eh + 1; if (firsth[1251] < 0) begin firsth[1251] = h; $fwrite(fbits, "%0d,%0d\n", h, 1251); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1251; $display("  first mismatch node n_1251 (1251) at half cycle %0d", h); end
        end
        if (nd_dbg[1252] !== gold[156][4]) begin
          nerr[1252] = nerr[1252] + 1; eh = eh + 1; if (firsth[1252] < 0) begin firsth[1252] = h; $fwrite(fbits, "%0d,%0d\n", h, 1252); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1252; $display("  first mismatch node n_1252 (1252) at half cycle %0d", h); end
        end
        if (nd_dbg[1253] !== gold[156][5]) begin
          nerr[1253] = nerr[1253] + 1; eh = eh + 1; if (firsth[1253] < 0) begin firsth[1253] = h; $fwrite(fbits, "%0d,%0d\n", h, 1253); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1253; $display("  first mismatch node n_1253 (1253) at half cycle %0d", h); end
        end
        if (nd_dbg[1254] !== gold[156][6]) begin
          nerr[1254] = nerr[1254] + 1; eh = eh + 1; if (firsth[1254] < 0) begin firsth[1254] = h; $fwrite(fbits, "%0d,%0d\n", h, 1254); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1254; $display("  first mismatch node n_1254 (1254) at half cycle %0d", h); end
        end
        if (nd_dbg[1255] !== gold[156][7]) begin
          nerr[1255] = nerr[1255] + 1; eh = eh + 1; if (firsth[1255] < 0) begin firsth[1255] = h; $fwrite(fbits, "%0d,%0d\n", h, 1255); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1255; $display("  first mismatch node n_1255 (1255) at half cycle %0d", h); end
        end
        if (nd_dbg[1256] !== gold[157][0]) begin
          nerr[1256] = nerr[1256] + 1; eh = eh + 1; if (firsth[1256] < 0) begin firsth[1256] = h; $fwrite(fbits, "%0d,%0d\n", h, 1256); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1256; $display("  first mismatch node n_1256 (1256) at half cycle %0d", h); end
        end
        if (nd_dbg[1257] !== gold[157][1]) begin
          nerr[1257] = nerr[1257] + 1; eh = eh + 1; if (firsth[1257] < 0) begin firsth[1257] = h; $fwrite(fbits, "%0d,%0d\n", h, 1257); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1257; $display("  first mismatch node n_1257 (1257) at half cycle %0d", h); end
        end
        if (nd_dbg[1258] !== gold[157][2]) begin
          nerr[1258] = nerr[1258] + 1; eh = eh + 1; if (firsth[1258] < 0) begin firsth[1258] = h; $fwrite(fbits, "%0d,%0d\n", h, 1258); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1258; $display("  first mismatch node  (1258) at half cycle %0d", h); end
        end
        if (nd_dbg[1259] !== gold[157][3]) begin
          nerr[1259] = nerr[1259] + 1; eh = eh + 1; if (firsth[1259] < 0) begin firsth[1259] = h; $fwrite(fbits, "%0d,%0d\n", h, 1259); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1259; $display("  first mismatch node op-T4-ind-x (1259) at half cycle %0d", h); end
        end
        if (nd_dbg[1260] !== gold[157][4]) begin
          nerr[1260] = nerr[1260] + 1; eh = eh + 1; if (firsth[1260] < 0) begin firsth[1260] = h; $fwrite(fbits, "%0d,%0d\n", h, 1260); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1260; $display("  first mismatch node n_1260 (1260) at half cycle %0d", h); end
        end
        if (nd_dbg[1261] !== gold[157][5]) begin
          nerr[1261] = nerr[1261] + 1; eh = eh + 1; if (firsth[1261] < 0) begin firsth[1261] = h; $fwrite(fbits, "%0d,%0d\n", h, 1261); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1261; $display("  first mismatch node  (1261) at half cycle %0d", h); end
        end
        if (nd_dbg[1262] !== gold[157][6]) begin
          nerr[1262] = nerr[1262] + 1; eh = eh + 1; if (firsth[1262] < 0) begin firsth[1262] = h; $fwrite(fbits, "%0d,%0d\n", h, 1262); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1262; $display("  first mismatch node n_1262 (1262) at half cycle %0d", h); end
        end
        if (nd_dbg[1263] !== gold[157][7]) begin
          nerr[1263] = nerr[1263] + 1; eh = eh + 1; if (firsth[1263] < 0) begin firsth[1263] = h; $fwrite(fbits, "%0d,%0d\n", h, 1263); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1263; $display("  first mismatch node dpc2_XSB (1263) at half cycle %0d", h); end
        end
        if (nd_dbg[1264] !== gold[158][0]) begin
          nerr[1264] = nerr[1264] + 1; eh = eh + 1; if (firsth[1264] < 0) begin firsth[1264] = h; $fwrite(fbits, "%0d,%0d\n", h, 1264); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1264; $display("  first mismatch node n_1264 (1264) at half cycle %0d", h); end
        end
        if (nd_dbg[1265] !== gold[158][1]) begin
          nerr[1265] = nerr[1265] + 1; eh = eh + 1; if (firsth[1265] < 0) begin firsth[1265] = h; $fwrite(fbits, "%0d,%0d\n", h, 1265); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1265; $display("  first mismatch node  (1265) at half cycle %0d", h); end
        end
        if (nd_dbg[1266] !== gold[158][2]) begin
          nerr[1266] = nerr[1266] + 1; eh = eh + 1; if (firsth[1266] < 0) begin firsth[1266] = h; $fwrite(fbits, "%0d,%0d\n", h, 1266); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1266; $display("  first mismatch node notdor5 (1266) at half cycle %0d", h); end
        end
        if (nd_dbg[1267] !== gold[158][3]) begin
          nerr[1267] = nerr[1267] + 1; eh = eh + 1; if (firsth[1267] < 0) begin firsth[1267] = h; $fwrite(fbits, "%0d,%0d\n", h, 1267); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1267; $display("  first mismatch node n_1267 (1267) at half cycle %0d", h); end
        end
        if (nd_dbg[1268] !== gold[158][4]) begin
          nerr[1268] = nerr[1268] + 1; eh = eh + 1; if (firsth[1268] < 0) begin firsth[1268] = h; $fwrite(fbits, "%0d,%0d\n", h, 1268); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1268; $display("  first mismatch node #DBZ (1268) at half cycle %0d", h); end
        end
        if (nd_dbg[1269] !== gold[158][5]) begin
          nerr[1269] = nerr[1269] + 1; eh = eh + 1; if (firsth[1269] < 0) begin firsth[1269] = h; $fwrite(fbits, "%0d,%0d\n", h, 1269); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1269; $display("  first mismatch node n_1269 (1269) at half cycle %0d", h); end
        end
        if (nd_dbg[1270] !== gold[158][6]) begin
          nerr[1270] = nerr[1270] + 1; eh = eh + 1; if (firsth[1270] < 0) begin firsth[1270] = h; $fwrite(fbits, "%0d,%0d\n", h, 1270); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1270; $display("  first mismatch node n_1270 (1270) at half cycle %0d", h); end
        end
        if (nd_dbg[1271] !== gold[158][7]) begin
          nerr[1271] = nerr[1271] + 1; eh = eh + 1; if (firsth[1271] < 0) begin firsth[1271] = h; $fwrite(fbits, "%0d,%0d\n", h, 1271); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1271; $display("  first mismatch node n_1271 (1271) at half cycle %0d", h); end
        end
        if (nd_dbg[1272] !== gold[159][0]) begin
          nerr[1272] = nerr[1272] + 1; eh = eh + 1; if (firsth[1272] < 0) begin firsth[1272] = h; $fwrite(fbits, "%0d,%0d\n", h, 1272); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1272; $display("  first mismatch node notRdy0.phi1 (1272) at half cycle %0d", h); end
        end
        if (nd_dbg[1273] !== gold[159][1]) begin
          nerr[1273] = nerr[1273] + 1; eh = eh + 1; if (firsth[1273] < 0) begin firsth[1273] = h; $fwrite(fbits, "%0d,%0d\n", h, 1273); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1273; $display("  first mismatch node op-T0 (1273) at half cycle %0d", h); end
        end
        if (nd_dbg[1274] !== gold[159][2]) begin
          nerr[1274] = nerr[1274] + 1; eh = eh + 1; if (firsth[1274] < 0) begin firsth[1274] = h; $fwrite(fbits, "%0d,%0d\n", h, 1274); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1274; $display("  first mismatch node n_1274 (1274) at half cycle %0d", h); end
        end
        if (nd_dbg[1275] !== gold[159][3]) begin
          nerr[1275] = nerr[1275] + 1; eh = eh + 1; if (firsth[1275] < 0) begin firsth[1275] = h; $fwrite(fbits, "%0d,%0d\n", h, 1275); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1275; $display("  first mismatch node n_1275 (1275) at half cycle %0d", h); end
        end
        if (nd_dbg[1276] !== gold[159][4]) begin
          nerr[1276] = nerr[1276] + 1; eh = eh + 1; if (firsth[1276] < 0) begin firsth[1276] = h; $fwrite(fbits, "%0d,%0d\n", h, 1276); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1276; $display("  first mismatch node n_1276 (1276) at half cycle %0d", h); end
        end
        if (nd_dbg[1277] !== gold[159][5]) begin
          nerr[1277] = nerr[1277] + 1; eh = eh + 1; if (firsth[1277] < 0) begin firsth[1277] = h; $fwrite(fbits, "%0d,%0d\n", h, 1277); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1277; $display("  first mismatch node n_1277 (1277) at half cycle %0d", h); end
        end
        if (nd_dbg[1278] !== gold[159][6]) begin
          nerr[1278] = nerr[1278] + 1; eh = eh + 1; if (firsth[1278] < 0) begin firsth[1278] = h; $fwrite(fbits, "%0d,%0d\n", h, 1278); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1278; $display("  first mismatch node n_1278 (1278) at half cycle %0d", h); end
        end
        if (nd_dbg[1279] !== gold[159][7]) begin
          nerr[1279] = nerr[1279] + 1; eh = eh + 1; if (firsth[1279] < 0) begin firsth[1279] = h; $fwrite(fbits, "%0d,%0d\n", h, 1279); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1279; $display("  first mismatch node n_1279 (1279) at half cycle %0d", h); end
        end
        if (nd_dbg[1281] !== gold[160][1]) begin
          nerr[1281] = nerr[1281] + 1; eh = eh + 1; if (firsth[1281] < 0) begin firsth[1281] = h; $fwrite(fbits, "%0d,%0d\n", h, 1281); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1281; $display("  first mismatch node n_1281 (1281) at half cycle %0d", h); end
        end
        if (nd_dbg[1282] !== gold[160][2]) begin
          nerr[1282] = nerr[1282] + 1; eh = eh + 1; if (firsth[1282] < 0) begin firsth[1282] = h; $fwrite(fbits, "%0d,%0d\n", h, 1282); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1282; $display("  first mismatch node adl1 (1282) at half cycle %0d", h); end
        end
        if (nd_dbg[1283] !== gold[160][3]) begin
          nerr[1283] = nerr[1283] + 1; eh = eh + 1; if (firsth[1283] < 0) begin firsth[1283] = h; $fwrite(fbits, "%0d,%0d\n", h, 1283); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1283; $display("  first mismatch node pipeUNK12 (1283) at half cycle %0d", h); end
        end
        if (nd_dbg[1284] !== gold[160][4]) begin
          nerr[1284] = nerr[1284] + 1; eh = eh + 1; if (firsth[1284] < 0) begin firsth[1284] = h; $fwrite(fbits, "%0d,%0d\n", h, 1284); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1284; $display("  first mismatch node notidl3 (1284) at half cycle %0d", h); end
        end
        if (nd_dbg[1285] !== gold[160][5]) begin
          nerr[1285] = nerr[1285] + 1; eh = eh + 1; if (firsth[1285] < 0) begin firsth[1285] = h; $fwrite(fbits, "%0d,%0d\n", h, 1285); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1285; $display("  first mismatch node C01 (1285) at half cycle %0d", h); end
        end
        if (nd_dbg[1286] !== gold[160][6]) begin
          nerr[1286] = nerr[1286] + 1; eh = eh + 1; if (firsth[1286] < 0) begin firsth[1286] = h; $fwrite(fbits, "%0d,%0d\n", h, 1286); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1286; $display("  first mismatch node  (1286) at half cycle %0d", h); end
        end
        if (nd_dbg[1287] !== gold[160][7]) begin
          nerr[1287] = nerr[1287] + 1; eh = eh + 1; if (firsth[1287] < 0) begin firsth[1287] = h; $fwrite(fbits, "%0d,%0d\n", h, 1287); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1287; $display("  first mismatch node sb2 (1287) at half cycle %0d", h); end
        end
        if (nd_dbg[1288] !== gold[161][0]) begin
          nerr[1288] = nerr[1288] + 1; eh = eh + 1; if (firsth[1288] < 0) begin firsth[1288] = h; $fwrite(fbits, "%0d,%0d\n", h, 1288); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1288; $display("  first mismatch node notdor2 (1288) at half cycle %0d", h); end
        end
        if (nd_dbg[1289] !== gold[161][1]) begin
          nerr[1289] = nerr[1289] + 1; eh = eh + 1; if (firsth[1289] < 0) begin firsth[1289] = h; $fwrite(fbits, "%0d,%0d\n", h, 1289); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1289; $display("  first mismatch node  (1289) at half cycle %0d", h); end
        end
        if (nd_dbg[1290] !== gold[161][2]) begin
          nerr[1290] = nerr[1290] + 1; eh = eh + 1; if (firsth[1290] < 0) begin firsth[1290] = h; $fwrite(fbits, "%0d,%0d\n", h, 1290); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1290; $display("  first mismatch node n_1290 (1290) at half cycle %0d", h); end
        end
        if (nd_dbg[1291] !== gold[161][3]) begin
          nerr[1291] = nerr[1291] + 1; eh = eh + 1; if (firsth[1291] < 0) begin firsth[1291] = h; $fwrite(fbits, "%0d,%0d\n", h, 1291); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1291; $display("  first mismatch node n_1291 (1291) at half cycle %0d", h); end
        end
        if (nd_dbg[1292] !== gold[161][4]) begin
          nerr[1292] = nerr[1292] + 1; eh = eh + 1; if (firsth[1292] < 0) begin firsth[1292] = h; $fwrite(fbits, "%0d,%0d\n", h, 1292); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1292; $display("  first mismatch node op-T0-cli/sei (1292) at half cycle %0d", h); end
        end
        if (nd_dbg[1293] !== gold[161][5]) begin
          nerr[1293] = nerr[1293] + 1; eh = eh + 1; if (firsth[1293] < 0) begin firsth[1293] = h; $fwrite(fbits, "%0d,%0d\n", h, 1293); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1293; $display("  first mismatch node  (1293) at half cycle %0d", h); end
        end
        if (nd_dbg[1294] !== gold[161][6]) begin
          nerr[1294] = nerr[1294] + 1; eh = eh + 1; if (firsth[1294] < 0) begin firsth[1294] = h; $fwrite(fbits, "%0d,%0d\n", h, 1294); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1294; $display("  first mismatch node PD-1xx000x0 (1294) at half cycle %0d", h); end
        end
        if (nd_dbg[1295] !== gold[161][7]) begin
          nerr[1295] = nerr[1295] + 1; eh = eh + 1; if (firsth[1295] < 0) begin firsth[1295] = h; $fwrite(fbits, "%0d,%0d\n", h, 1295); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1295; $display("  first mismatch node n_1295 (1295) at half cycle %0d", h); end
        end
        if (nd_dbg[1296] !== gold[162][0]) begin
          nerr[1296] = nerr[1296] + 1; eh = eh + 1; if (firsth[1296] < 0) begin firsth[1296] = h; $fwrite(fbits, "%0d,%0d\n", h, 1296); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1296; $display("  first mismatch node n_1296 (1296) at half cycle %0d", h); end
        end
        if (nd_dbg[1298] !== gold[162][2]) begin
          nerr[1298] = nerr[1298] + 1; eh = eh + 1; if (firsth[1298] < 0) begin firsth[1298] = h; $fwrite(fbits, "%0d,%0d\n", h, 1298); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1298; $display("  first mismatch node n_1298 (1298) at half cycle %0d", h); end
        end
        if (nd_dbg[1299] !== gold[162][3]) begin
          nerr[1299] = nerr[1299] + 1; eh = eh + 1; if (firsth[1299] < 0) begin firsth[1299] = h; $fwrite(fbits, "%0d,%0d\n", h, 1299); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1299; $display("  first mismatch node adl7 (1299) at half cycle %0d", h); end
        end
        if (nd_dbg[1301] !== gold[162][5]) begin
          nerr[1301] = nerr[1301] + 1; eh = eh + 1; if (firsth[1301] < 0) begin firsth[1301] = h; $fwrite(fbits, "%0d,%0d\n", h, 1301); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1301; $display("  first mismatch node pchp5 (1301) at half cycle %0d", h); end
        end
        if (nd_dbg[1302] !== gold[162][6]) begin
          nerr[1302] = nerr[1302] + 1; eh = eh + 1; if (firsth[1302] < 0) begin firsth[1302] = h; $fwrite(fbits, "%0d,%0d\n", h, 1302); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1302; $display("  first mismatch node idb3 (1302) at half cycle %0d", h); end
        end
        if (nd_dbg[1303] !== gold[162][7]) begin
          nerr[1303] = nerr[1303] + 1; eh = eh + 1; if (firsth[1303] < 0) begin firsth[1303] = h; $fwrite(fbits, "%0d,%0d\n", h, 1303); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1303; $display("  first mismatch node  (1303) at half cycle %0d", h); end
        end
        if (nd_dbg[1304] !== gold[163][0]) begin
          nerr[1304] = nerr[1304] + 1; eh = eh + 1; if (firsth[1304] < 0) begin firsth[1304] = h; $fwrite(fbits, "%0d,%0d\n", h, 1304); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1304; $display("  first mismatch node  (1304) at half cycle %0d", h); end
        end
        if (nd_dbg[1305] !== gold[163][1]) begin
          nerr[1305] = nerr[1305] + 1; eh = eh + 1; if (firsth[1305] < 0) begin firsth[1305] = h; $fwrite(fbits, "%0d,%0d\n", h, 1305); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1305; $display("  first mismatch node n_1305 (1305) at half cycle %0d", h); end
        end
        if (nd_dbg[1306] !== gold[163][2]) begin
          nerr[1306] = nerr[1306] + 1; eh = eh + 1; if (firsth[1306] < 0) begin firsth[1306] = h; $fwrite(fbits, "%0d,%0d\n", h, 1306); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1306; $display("  first mismatch node idl4 (1306) at half cycle %0d", h); end
        end
        if (nd_dbg[1307] !== gold[163][3]) begin
          nerr[1307] = nerr[1307] + 1; eh = eh + 1; if (firsth[1307] < 0) begin firsth[1307] = h; $fwrite(fbits, "%0d,%0d\n", h, 1307); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1307; $display("  first mismatch node #ABL6 (1307) at half cycle %0d", h); end
        end
        if (nd_dbg[1308] !== gold[163][4]) begin
          nerr[1308] = nerr[1308] + 1; eh = eh + 1; if (firsth[1308] < 0) begin firsth[1308] = h; $fwrite(fbits, "%0d,%0d\n", h, 1308); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1308; $display("  first mismatch node notaluvout (1308) at half cycle %0d", h); end
        end
        if (nd_dbg[1309] !== gold[163][5]) begin
          nerr[1309] = nerr[1309] + 1; eh = eh + 1; if (firsth[1309] < 0) begin firsth[1309] = h; $fwrite(fbits, "%0d,%0d\n", h, 1309); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1309; $display("  first mismatch node n_1309 (1309) at half cycle %0d", h); end
        end
        if (nd_dbg[1311] !== gold[163][7]) begin
          nerr[1311] = nerr[1311] + 1; eh = eh + 1; if (firsth[1311] < 0) begin firsth[1311] = h; $fwrite(fbits, "%0d,%0d\n", h, 1311); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1311; $display("  first mismatch node op-T4-rti (1311) at half cycle %0d", h); end
        end
        if (nd_dbg[1312] !== gold[164][0]) begin
          nerr[1312] = nerr[1312] + 1; eh = eh + 1; if (firsth[1312] < 0) begin firsth[1312] = h; $fwrite(fbits, "%0d,%0d\n", h, 1312); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1312; $display("  first mismatch node  (1312) at half cycle %0d", h); end
        end
        if (nd_dbg[1313] !== gold[164][1]) begin
          nerr[1313] = nerr[1313] + 1; eh = eh + 1; if (firsth[1313] < 0) begin firsth[1313] = h; $fwrite(fbits, "%0d,%0d\n", h, 1313); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1313; $display("  first mismatch node A+B3 (1313) at half cycle %0d", h); end
        end
        if (nd_dbg[1314] !== gold[164][2]) begin
          nerr[1314] = nerr[1314] + 1; eh = eh + 1; if (firsth[1314] < 0) begin firsth[1314] = h; $fwrite(fbits, "%0d,%0d\n", h, 1314); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1314; $display("  first mismatch node C67 (1314) at half cycle %0d", h); end
        end
        if (nd_dbg[1315] !== gold[164][3]) begin
          nerr[1315] = nerr[1315] + 1; eh = eh + 1; if (firsth[1315] < 0) begin firsth[1315] = h; $fwrite(fbits, "%0d,%0d\n", h, 1315); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1315; $display("  first mismatch node n_1315 (1315) at half cycle %0d", h); end
        end
        if (nd_dbg[1316] !== gold[164][4]) begin
          nerr[1316] = nerr[1316] + 1; eh = eh + 1; if (firsth[1316] < 0) begin firsth[1316] = h; $fwrite(fbits, "%0d,%0d\n", h, 1316); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1316; $display("  first mismatch node n_1316 (1316) at half cycle %0d", h); end
        end
        if (nd_dbg[1317] !== gold[164][5]) begin
          nerr[1317] = nerr[1317] + 1; eh = eh + 1; if (firsth[1317] < 0) begin firsth[1317] = h; $fwrite(fbits, "%0d,%0d\n", h, 1317); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1317; $display("  first mismatch node  (1317) at half cycle %0d", h); end
        end
        if (nd_dbg[1318] !== gold[164][6]) begin
          nerr[1318] = nerr[1318] + 1; eh = eh + 1; if (firsth[1318] < 0) begin firsth[1318] = h; $fwrite(fbits, "%0d,%0d\n", h, 1318); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1318; $display("  first mismatch node #A.B7 (1318) at half cycle %0d", h); end
        end
        if (nd_dbg[1319] !== gold[164][7]) begin
          nerr[1319] = nerr[1319] + 1; eh = eh + 1; if (firsth[1319] < 0) begin firsth[1319] = h; $fwrite(fbits, "%0d,%0d\n", h, 1319); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1319; $display("  first mismatch node  (1319) at half cycle %0d", h); end
        end
        if (nd_dbg[1320] !== gold[165][0]) begin
          nerr[1320] = nerr[1320] + 1; eh = eh + 1; if (firsth[1320] < 0) begin firsth[1320] = h; $fwrite(fbits, "%0d,%0d\n", h, 1320); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1320; $display("  first mismatch node notir7 (1320) at half cycle %0d", h); end
        end
        if (nd_dbg[1322] !== gold[165][2]) begin
          nerr[1322] = nerr[1322] + 1; eh = eh + 1; if (firsth[1322] < 0) begin firsth[1322] = h; $fwrite(fbits, "%0d,%0d\n", h, 1322); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1322; $display("  first mismatch node  (1322) at half cycle %0d", h); end
        end
        if (nd_dbg[1323] !== gold[165][3]) begin
          nerr[1323] = nerr[1323] + 1; eh = eh + 1; if (firsth[1323] < 0) begin firsth[1323] = h; $fwrite(fbits, "%0d,%0d\n", h, 1323); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1323; $display("  first mismatch node n_1323 (1323) at half cycle %0d", h); end
        end
        if (nd_dbg[1324] !== gold[165][4]) begin
          nerr[1324] = nerr[1324] + 1; eh = eh + 1; if (firsth[1324] < 0) begin firsth[1324] = h; $fwrite(fbits, "%0d,%0d\n", h, 1324); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1324; $display("  first mismatch node op-T+-shift-a (1324) at half cycle %0d", h); end
        end
        if (nd_dbg[1325] !== gold[165][5]) begin
          nerr[1325] = nerr[1325] + 1; eh = eh + 1; if (firsth[1325] < 0) begin firsth[1325] = h; $fwrite(fbits, "%0d,%0d\n", h, 1325); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1325; $display("  first mismatch node n_1325 (1325) at half cycle %0d", h); end
        end
        if (nd_dbg[1327] !== gold[165][7]) begin
          nerr[1327] = nerr[1327] + 1; eh = eh + 1; if (firsth[1327] < 0) begin firsth[1327] = h; $fwrite(fbits, "%0d,%0d\n", h, 1327); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1327; $display("  first mismatch node #C78 (1327) at half cycle %0d", h); end
        end
        if (nd_dbg[1328] !== gold[166][0]) begin
          nerr[1328] = nerr[1328] + 1; eh = eh + 1; if (firsth[1328] < 0) begin firsth[1328] = h; $fwrite(fbits, "%0d,%0d\n", h, 1328); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1328; $display("  first mismatch node ir7 (1328) at half cycle %0d", h); end
        end
        if (nd_dbg[1329] !== gold[166][1]) begin
          nerr[1329] = nerr[1329] + 1; eh = eh + 1; if (firsth[1329] < 0) begin firsth[1329] = h; $fwrite(fbits, "%0d,%0d\n", h, 1329); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1329; $display("  first mismatch node ir5 (1329) at half cycle %0d", h); end
        end
        if (nd_dbg[1331] !== gold[166][3]) begin
          nerr[1331] = nerr[1331] + 1; eh = eh + 1; if (firsth[1331] < 0) begin firsth[1331] = h; $fwrite(fbits, "%0d,%0d\n", h, 1331); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1331; $display("  first mismatch node dpc26_ACDB (1331) at half cycle %0d", h); end
        end
        if (nd_dbg[1334] !== gold[166][6]) begin
          nerr[1334] = nerr[1334] + 1; eh = eh + 1; if (firsth[1334] < 0) begin firsth[1334] = h; $fwrite(fbits, "%0d,%0d\n", h, 1334); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1334; $display("  first mismatch node dpc35_PCHC (1334) at half cycle %0d", h); end
        end
        if (nd_dbg[1335] !== gold[166][7]) begin
          nerr[1335] = nerr[1335] + 1; eh = eh + 1; if (firsth[1335] < 0) begin firsth[1335] = h; $fwrite(fbits, "%0d,%0d\n", h, 1335); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1335; $display("  first mismatch node n_1335 (1335) at half cycle %0d", h); end
        end
        if (nd_dbg[1336] !== gold[167][0]) begin
          nerr[1336] = nerr[1336] + 1; eh = eh + 1; if (firsth[1336] < 0) begin firsth[1336] = h; $fwrite(fbits, "%0d,%0d\n", h, 1336); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1336; $display("  first mismatch node sb6 (1336) at half cycle %0d", h); end
        end
        if (nd_dbg[1337] !== gold[167][1]) begin
          nerr[1337] = nerr[1337] + 1; eh = eh + 1; if (firsth[1337] < 0) begin firsth[1337] = h; $fwrite(fbits, "%0d,%0d\n", h, 1337); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1337; $display("  first mismatch node op-T0-cpx/cpy/inx/iny (1337) at half cycle %0d", h); end
        end
        if (nd_dbg[1338] !== gold[167][2]) begin
          nerr[1338] = nerr[1338] + 1; eh = eh + 1; if (firsth[1338] < 0) begin firsth[1338] = h; $fwrite(fbits, "%0d,%0d\n", h, 1338); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1338; $display("  first mismatch node n_1338 (1338) at half cycle %0d", h); end
        end
        if (nd_dbg[1339] !== gold[167][3]) begin
          nerr[1339] = nerr[1339] + 1; eh = eh + 1; if (firsth[1339] < 0) begin firsth[1339] = h; $fwrite(fbits, "%0d,%0d\n", h, 1339); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1339; $display("  first mismatch node n_1339 (1339) at half cycle %0d", h); end
        end
        if (nd_dbg[1340] !== gold[167][4]) begin
          nerr[1340] = nerr[1340] + 1; eh = eh + 1; if (firsth[1340] < 0) begin firsth[1340] = h; $fwrite(fbits, "%0d,%0d\n", h, 1340); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1340; $display("  first mismatch node ab2 (1340) at half cycle %0d", h); end
        end
        if (nd_dbg[1341] !== gold[167][5]) begin
          nerr[1341] = nerr[1341] + 1; eh = eh + 1; if (firsth[1341] < 0) begin firsth[1341] = h; $fwrite(fbits, "%0d,%0d\n", h, 1341); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1341; $display("  first mismatch node n_1341 (1341) at half cycle %0d", h); end
        end
        if (nd_dbg[1342] !== gold[167][6]) begin
          nerr[1342] = nerr[1342] + 1; eh = eh + 1; if (firsth[1342] < 0) begin firsth[1342] = h; $fwrite(fbits, "%0d,%0d\n", h, 1342); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1342; $display("  first mismatch node op-T0-acc (1342) at half cycle %0d", h); end
        end
        if (nd_dbg[1343] !== gold[167][7]) begin
          nerr[1343] = nerr[1343] + 1; eh = eh + 1; if (firsth[1343] < 0) begin firsth[1343] = h; $fwrite(fbits, "%0d,%0d\n", h, 1343); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1343; $display("  first mismatch node n_1343 (1343) at half cycle %0d", h); end
        end
        if (nd_dbg[1344] !== gold[168][0]) begin
          nerr[1344] = nerr[1344] + 1; eh = eh + 1; if (firsth[1344] < 0) begin firsth[1344] = h; $fwrite(fbits, "%0d,%0d\n", h, 1344); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1344; $display("  first mismatch node n_1344 (1344) at half cycle %0d", h); end
        end
        if (nd_dbg[1345] !== gold[168][1]) begin
          nerr[1345] = nerr[1345] + 1; eh = eh + 1; if (firsth[1345] < 0) begin firsth[1345] = h; $fwrite(fbits, "%0d,%0d\n", h, 1345); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1345; $display("  first mismatch node n_1345 (1345) at half cycle %0d", h); end
        end
        if (nd_dbg[1346] !== gold[168][2]) begin
          nerr[1346] = nerr[1346] + 1; eh = eh + 1; if (firsth[1346] < 0) begin firsth[1346] = h; $fwrite(fbits, "%0d,%0d\n", h, 1346); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1346; $display("  first mismatch node n_1346 (1346) at half cycle %0d", h); end
        end
        if (nd_dbg[1347] !== gold[168][3]) begin
          nerr[1347] = nerr[1347] + 1; eh = eh + 1; if (firsth[1347] < 0) begin firsth[1347] = h; $fwrite(fbits, "%0d,%0d\n", h, 1347); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1347; $display("  first mismatch node  (1347) at half cycle %0d", h); end
        end
        if (nd_dbg[1348] !== gold[168][4]) begin
          nerr[1348] = nerr[1348] + 1; eh = eh + 1; if (firsth[1348] < 0) begin firsth[1348] = h; $fwrite(fbits, "%0d,%0d\n", h, 1348); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1348; $display("  first mismatch node  (1348) at half cycle %0d", h); end
        end
        if (nd_dbg[1350] !== gold[168][6]) begin
          nerr[1350] = nerr[1350] + 1; eh = eh + 1; if (firsth[1350] < 0) begin firsth[1350] = h; $fwrite(fbits, "%0d,%0d\n", h, 1350); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1350; $display("  first mismatch node INTG (1350) at half cycle %0d", h); end
        end
        if (nd_dbg[1352] !== gold[169][0]) begin
          nerr[1352] = nerr[1352] + 1; eh = eh + 1; if (firsth[1352] < 0) begin firsth[1352] = h; $fwrite(fbits, "%0d,%0d\n", h, 1352); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1352; $display("  first mismatch node #WR (1352) at half cycle %0d", h); end
        end
        if (nd_dbg[1353] !== gold[169][1]) begin
          nerr[1353] = nerr[1353] + 1; eh = eh + 1; if (firsth[1353] < 0) begin firsth[1353] = h; $fwrite(fbits, "%0d,%0d\n", h, 1353); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1353; $display("  first mismatch node n_1353 (1353) at half cycle %0d", h); end
        end
        if (nd_dbg[1355] !== gold[169][3]) begin
          nerr[1355] = nerr[1355] + 1; eh = eh + 1; if (firsth[1355] < 0) begin firsth[1355] = h; $fwrite(fbits, "%0d,%0d\n", h, 1355); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1355; $display("  first mismatch node op-T0-cmp (1355) at half cycle %0d", h); end
        end
        if (nd_dbg[1356] !== gold[169][4]) begin
          nerr[1356] = nerr[1356] + 1; eh = eh + 1; if (firsth[1356] < 0) begin firsth[1356] = h; $fwrite(fbits, "%0d,%0d\n", h, 1356); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1356; $display("  first mismatch node  (1356) at half cycle %0d", h); end
        end
        if (nd_dbg[1357] !== gold[169][5]) begin
          nerr[1357] = nerr[1357] + 1; eh = eh + 1; if (firsth[1357] < 0) begin firsth[1357] = h; $fwrite(fbits, "%0d,%0d\n", h, 1357); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1357; $display("  first mismatch node  (1357) at half cycle %0d", h); end
        end
        if (nd_dbg[1358] !== gold[169][6]) begin
          nerr[1358] = nerr[1358] + 1; eh = eh + 1; if (firsth[1358] < 0) begin firsth[1358] = h; $fwrite(fbits, "%0d,%0d\n", h, 1358); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1358; $display("  first mismatch node n_1358 (1358) at half cycle %0d", h); end
        end
        if (nd_dbg[1359] !== gold[169][7]) begin
          nerr[1359] = nerr[1359] + 1; eh = eh + 1; if (firsth[1359] < 0) begin firsth[1359] = h; $fwrite(fbits, "%0d,%0d\n", h, 1359); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1359; $display("  first mismatch node pcl3 (1359) at half cycle %0d", h); end
        end
        if (nd_dbg[1360] !== gold[170][0]) begin
          nerr[1360] = nerr[1360] + 1; eh = eh + 1; if (firsth[1360] < 0) begin firsth[1360] = h; $fwrite(fbits, "%0d,%0d\n", h, 1360); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1360; $display("  first mismatch node n_1360 (1360) at half cycle %0d", h); end
        end
        if (nd_dbg[1361] !== gold[170][1]) begin
          nerr[1361] = nerr[1361] + 1; eh = eh + 1; if (firsth[1361] < 0) begin firsth[1361] = h; $fwrite(fbits, "%0d,%0d\n", h, 1361); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1361; $display("  first mismatch node  (1361) at half cycle %0d", h); end
        end
        if (nd_dbg[1362] !== gold[170][2]) begin
          nerr[1362] = nerr[1362] + 1; eh = eh + 1; if (firsth[1362] < 0) begin firsth[1362] = h; $fwrite(fbits, "%0d,%0d\n", h, 1362); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1362; $display("  first mismatch node n_1362 (1362) at half cycle %0d", h); end
        end
        if (nd_dbg[1363] !== gold[170][3]) begin
          nerr[1363] = nerr[1363] + 1; eh = eh + 1; if (firsth[1363] < 0) begin firsth[1363] = h; $fwrite(fbits, "%0d,%0d\n", h, 1363); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1363; $display("  first mismatch node  (1363) at half cycle %0d", h); end
        end
        if (nd_dbg[1364] !== gold[170][4]) begin
          nerr[1364] = nerr[1364] + 1; eh = eh + 1; if (firsth[1364] < 0) begin firsth[1364] = h; $fwrite(fbits, "%0d,%0d\n", h, 1364); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1364; $display("  first mismatch node n_1364 (1364) at half cycle %0d", h); end
        end
        if (nd_dbg[1365] !== gold[170][5]) begin
          nerr[1365] = nerr[1365] + 1; eh = eh + 1; if (firsth[1365] < 0) begin firsth[1365] = h; $fwrite(fbits, "%0d,%0d\n", h, 1365); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1365; $display("  first mismatch node n_1365 (1365) at half cycle %0d", h); end
        end
        if (nd_dbg[1366] !== gold[170][6]) begin
          nerr[1366] = nerr[1366] + 1; eh = eh + 1; if (firsth[1366] < 0) begin firsth[1366] = h; $fwrite(fbits, "%0d,%0d\n", h, 1366); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1366; $display("  first mismatch node  (1366) at half cycle %0d", h); end
        end
        if (nd_dbg[1367] !== gold[170][7]) begin
          nerr[1367] = nerr[1367] + 1; eh = eh + 1; if (firsth[1367] < 0) begin firsth[1367] = h; $fwrite(fbits, "%0d,%0d\n", h, 1367); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1367; $display("  first mismatch node  (1367) at half cycle %0d", h); end
        end
        if (nd_dbg[1368] !== gold[171][0]) begin
          nerr[1368] = nerr[1368] + 1; eh = eh + 1; if (firsth[1368] < 0) begin firsth[1368] = h; $fwrite(fbits, "%0d,%0d\n", h, 1368); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1368; $display("  first mismatch node n_1368 (1368) at half cycle %0d", h); end
        end
        if (nd_dbg[1369] !== gold[171][1]) begin
          nerr[1369] = nerr[1369] + 1; eh = eh + 1; if (firsth[1369] < 0) begin firsth[1369] = h; $fwrite(fbits, "%0d,%0d\n", h, 1369); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1369; $display("  first mismatch node n_1369 (1369) at half cycle %0d", h); end
        end
        if (nd_dbg[1370] !== gold[171][2]) begin
          nerr[1370] = nerr[1370] + 1; eh = eh + 1; if (firsth[1370] < 0) begin firsth[1370] = h; $fwrite(fbits, "%0d,%0d\n", h, 1370); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1370; $display("  first mismatch node Pout7 (1370) at half cycle %0d", h); end
        end
        if (nd_dbg[1371] !== gold[171][3]) begin
          nerr[1371] = nerr[1371] + 1; eh = eh + 1; if (firsth[1371] < 0) begin firsth[1371] = h; $fwrite(fbits, "%0d,%0d\n", h, 1371); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1371; $display("  first mismatch node  (1371) at half cycle %0d", h); end
        end
        if (nd_dbg[1372] !== gold[171][4]) begin
          nerr[1372] = nerr[1372] + 1; eh = eh + 1; if (firsth[1372] < 0) begin firsth[1372] = h; $fwrite(fbits, "%0d,%0d\n", h, 1372); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1372; $display("  first mismatch node DC34 (1372) at half cycle %0d", h); end
        end
        if (nd_dbg[1373] !== gold[171][5]) begin
          nerr[1373] = nerr[1373] + 1; eh = eh + 1; if (firsth[1373] < 0) begin firsth[1373] = h; $fwrite(fbits, "%0d,%0d\n", h, 1373); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1373; $display("  first mismatch node pipeT4out (1373) at half cycle %0d", h); end
        end
        if (nd_dbg[1374] !== gold[171][6]) begin
          nerr[1374] = nerr[1374] + 1; eh = eh + 1; if (firsth[1374] < 0) begin firsth[1374] = h; $fwrite(fbits, "%0d,%0d\n", h, 1374); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1374; $display("  first mismatch node NMIL (1374) at half cycle %0d", h); end
        end
        if (nd_dbg[1375] !== gold[171][7]) begin
          nerr[1375] = nerr[1375] + 1; eh = eh + 1; if (firsth[1375] < 0) begin firsth[1375] = h; $fwrite(fbits, "%0d,%0d\n", h, 1375); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1375; $display("  first mismatch node n_1375 (1375) at half cycle %0d", h); end
        end
        if (nd_dbg[1376] !== gold[172][0]) begin
          nerr[1376] = nerr[1376] + 1; eh = eh + 1; if (firsth[1376] < 0) begin firsth[1376] = h; $fwrite(fbits, "%0d,%0d\n", h, 1376); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1376; $display("  first mismatch node n_1376 (1376) at half cycle %0d", h); end
        end
        if (nd_dbg[1377] !== gold[172][1]) begin
          nerr[1377] = nerr[1377] + 1; eh = eh + 1; if (firsth[1377] < 0) begin firsth[1377] = h; $fwrite(fbits, "%0d,%0d\n", h, 1377); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1377; $display("  first mismatch node  (1377) at half cycle %0d", h); end
        end
        if (nd_dbg[1378] !== gold[172][2]) begin
          nerr[1378] = nerr[1378] + 1; eh = eh + 1; if (firsth[1378] < 0) begin firsth[1378] = h; $fwrite(fbits, "%0d,%0d\n", h, 1378); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1378; $display("  first mismatch node n_1378 (1378) at half cycle %0d", h); end
        end
        if (nd_dbg[1379] !== gold[172][3]) begin
          nerr[1379] = nerr[1379] + 1; eh = eh + 1; if (firsth[1379] < 0) begin firsth[1379] = h; $fwrite(fbits, "%0d,%0d\n", h, 1379); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1379; $display("  first mismatch node n_1379 (1379) at half cycle %0d", h); end
        end
        if (nd_dbg[1380] !== gold[172][4]) begin
          nerr[1380] = nerr[1380] + 1; eh = eh + 1; if (firsth[1380] < 0) begin firsth[1380] = h; $fwrite(fbits, "%0d,%0d\n", h, 1380); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1380; $display("  first mismatch node n_1380 (1380) at half cycle %0d", h); end
        end
        if (nd_dbg[1381] !== gold[172][5]) begin
          nerr[1381] = nerr[1381] + 1; eh = eh + 1; if (firsth[1381] < 0) begin firsth[1381] = h; $fwrite(fbits, "%0d,%0d\n", h, 1381); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1381; $display("  first mismatch node op-T3-jmp (1381) at half cycle %0d", h); end
        end
        if (nd_dbg[1382] !== gold[172][6]) begin
          nerr[1382] = nerr[1382] + 1; eh = eh + 1; if (firsth[1382] < 0) begin firsth[1382] = h; $fwrite(fbits, "%0d,%0d\n", h, 1382); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1382; $display("  first mismatch node brk-done (1382) at half cycle %0d", h); end
        end
        if (nd_dbg[1383] !== gold[172][7]) begin
          nerr[1383] = nerr[1383] + 1; eh = eh + 1; if (firsth[1383] < 0) begin firsth[1383] = h; $fwrite(fbits, "%0d,%0d\n", h, 1383); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1383; $display("  first mismatch node  (1383) at half cycle %0d", h); end
        end
        if (nd_dbg[1384] !== gold[173][0]) begin
          nerr[1384] = nerr[1384] + 1; eh = eh + 1; if (firsth[1384] < 0) begin firsth[1384] = h; $fwrite(fbits, "%0d,%0d\n", h, 1384); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1384; $display("  first mismatch node ir2 (1384) at half cycle %0d", h); end
        end
        if (nd_dbg[1385] !== gold[173][1]) begin
          nerr[1385] = nerr[1385] + 1; eh = eh + 1; if (firsth[1385] < 0) begin firsth[1385] = h; $fwrite(fbits, "%0d,%0d\n", h, 1385); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1385; $display("  first mismatch node op-T5-mem-ind-idx (1385) at half cycle %0d", h); end
        end
        if (nd_dbg[1386] !== gold[173][2]) begin
          nerr[1386] = nerr[1386] + 1; eh = eh + 1; if (firsth[1386] < 0) begin firsth[1386] = h; $fwrite(fbits, "%0d,%0d\n", h, 1386); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1386; $display("  first mismatch node n_1386 (1386) at half cycle %0d", h); end
        end
        if (nd_dbg[1389] !== gold[173][5]) begin
          nerr[1389] = nerr[1389] + 1; eh = eh + 1; if (firsth[1389] < 0) begin firsth[1389] = h; $fwrite(fbits, "%0d,%0d\n", h, 1389); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1389; $display("  first mismatch node n_1389 (1389) at half cycle %0d", h); end
        end
        if (nd_dbg[1391] !== gold[173][7]) begin
          nerr[1391] = nerr[1391] + 1; eh = eh + 1; if (firsth[1391] < 0) begin firsth[1391] = h; $fwrite(fbits, "%0d,%0d\n", h, 1391); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1391; $display("  first mismatch node n_1391 (1391) at half cycle %0d", h); end
        end
        if (nd_dbg[1392] !== gold[174][0]) begin
          nerr[1392] = nerr[1392] + 1; eh = eh + 1; if (firsth[1392] < 0) begin firsth[1392] = h; $fwrite(fbits, "%0d,%0d\n", h, 1392); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1392; $display("  first mismatch node n_1392 (1392) at half cycle %0d", h); end
        end
        if (nd_dbg[1394] !== gold[174][2]) begin
          nerr[1394] = nerr[1394] + 1; eh = eh + 1; if (firsth[1394] < 0) begin firsth[1394] = h; $fwrite(fbits, "%0d,%0d\n", h, 1394); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1394; $display("  first mismatch node notir5 (1394) at half cycle %0d", h); end
        end
        if (nd_dbg[1395] !== gold[174][3]) begin
          nerr[1395] = nerr[1395] + 1; eh = eh + 1; if (firsth[1395] < 0) begin firsth[1395] = h; $fwrite(fbits, "%0d,%0d\n", h, 1395); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1395; $display("  first mismatch node n_1395 (1395) at half cycle %0d", h); end
        end
        if (nd_dbg[1396] !== gold[174][4]) begin
          nerr[1396] = nerr[1396] + 1; eh = eh + 1; if (firsth[1396] < 0) begin firsth[1396] = h; $fwrite(fbits, "%0d,%0d\n", h, 1396); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1396; $display("  first mismatch node op-T0-shift-a (1396) at half cycle %0d", h); end
        end
        if (nd_dbg[1398] !== gold[174][6]) begin
          nerr[1398] = nerr[1398] + 1; eh = eh + 1; if (firsth[1398] < 0) begin firsth[1398] = h; $fwrite(fbits, "%0d,%0d\n", h, 1398); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1398; $display("  first mismatch node #(A+B)7 (1398) at half cycle %0d", h); end
        end
        if (nd_dbg[1399] !== gold[174][7]) begin
          nerr[1399] = nerr[1399] + 1; eh = eh + 1; if (firsth[1399] < 0) begin firsth[1399] = h; $fwrite(fbits, "%0d,%0d\n", h, 1399); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1399; $display("  first mismatch node n_1399 (1399) at half cycle %0d", h); end
        end
        if (nd_dbg[1400] !== gold[175][0]) begin
          nerr[1400] = nerr[1400] + 1; eh = eh + 1; if (firsth[1400] < 0) begin firsth[1400] = h; $fwrite(fbits, "%0d,%0d\n", h, 1400); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1400; $display("  first mismatch node  (1400) at half cycle %0d", h); end
        end
        if (nd_dbg[1401] !== gold[175][1]) begin
          nerr[1401] = nerr[1401] + 1; eh = eh + 1; if (firsth[1401] < 0) begin firsth[1401] = h; $fwrite(fbits, "%0d,%0d\n", h, 1401); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1401; $display("  first mismatch node n_1401 (1401) at half cycle %0d", h); end
        end
        if (nd_dbg[1402] !== gold[175][2]) begin
          nerr[1402] = nerr[1402] + 1; eh = eh + 1; if (firsth[1402] < 0) begin firsth[1402] = h; $fwrite(fbits, "%0d,%0d\n", h, 1402); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1402; $display("  first mismatch node  (1402) at half cycle %0d", h); end
        end
        if (nd_dbg[1404] !== gold[175][4]) begin
          nerr[1404] = nerr[1404] + 1; eh = eh + 1; if (firsth[1404] < 0) begin firsth[1404] = h; $fwrite(fbits, "%0d,%0d\n", h, 1404); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1404; $display("  first mismatch node n_1404 (1404) at half cycle %0d", h); end
        end
        if (nd_dbg[1405] !== gold[175][5]) begin
          nerr[1405] = nerr[1405] + 1; eh = eh + 1; if (firsth[1405] < 0) begin firsth[1405] = h; $fwrite(fbits, "%0d,%0d\n", h, 1405); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1405; $display("  first mismatch node sb4 (1405) at half cycle %0d", h); end
        end
        if (nd_dbg[1406] !== gold[175][6]) begin
          nerr[1406] = nerr[1406] + 1; eh = eh + 1; if (firsth[1406] < 0) begin firsth[1406] = h; $fwrite(fbits, "%0d,%0d\n", h, 1406); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1406; $display("  first mismatch node n_1406 (1406) at half cycle %0d", h); end
        end
        if (nd_dbg[1407] !== gold[175][7]) begin
          nerr[1407] = nerr[1407] + 1; eh = eh + 1; if (firsth[1407] < 0) begin firsth[1407] = h; $fwrite(fbits, "%0d,%0d\n", h, 1407); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1407; $display("  first mismatch node  (1407) at half cycle %0d", h); end
        end
        if (nd_dbg[1408] !== gold[176][0]) begin
          nerr[1408] = nerr[1408] + 1; eh = eh + 1; if (firsth[1408] < 0) begin firsth[1408] = h; $fwrite(fbits, "%0d,%0d\n", h, 1408); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1408; $display("  first mismatch node  (1408) at half cycle %0d", h); end
        end
        if (nd_dbg[1409] !== gold[176][1]) begin
          nerr[1409] = nerr[1409] + 1; eh = eh + 1; if (firsth[1409] < 0) begin firsth[1409] = h; $fwrite(fbits, "%0d,%0d\n", h, 1409); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1409; $display("  first mismatch node n_1409 (1409) at half cycle %0d", h); end
        end
        if (nd_dbg[1410] !== gold[176][2]) begin
          nerr[1410] = nerr[1410] + 1; eh = eh + 1; if (firsth[1410] < 0) begin firsth[1410] = h; $fwrite(fbits, "%0d,%0d\n", h, 1410); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1410; $display("  first mismatch node pd7.clearIR (1410) at half cycle %0d", h); end
        end
        if (nd_dbg[1412] !== gold[176][4]) begin
          nerr[1412] = nerr[1412] + 1; eh = eh + 1; if (firsth[1412] < 0) begin firsth[1412] = h; $fwrite(fbits, "%0d,%0d\n", h, 1412); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1412; $display("  first mismatch node  (1412) at half cycle %0d", h); end
        end
        if (nd_dbg[1413] !== gold[176][5]) begin
          nerr[1413] = nerr[1413] + 1; eh = eh + 1; if (firsth[1413] < 0) begin firsth[1413] = h; $fwrite(fbits, "%0d,%0d\n", h, 1413); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1413; $display("  first mismatch node n_1413 (1413) at half cycle %0d", h); end
        end
        if (nd_dbg[1414] !== gold[176][6]) begin
          nerr[1414] = nerr[1414] + 1; eh = eh + 1; if (firsth[1414] < 0) begin firsth[1414] = h; $fwrite(fbits, "%0d,%0d\n", h, 1414); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1414; $display("  first mismatch node alu3 (1414) at half cycle %0d", h); end
        end
        if (nd_dbg[1415] !== gold[176][7]) begin
          nerr[1415] = nerr[1415] + 1; eh = eh + 1; if (firsth[1415] < 0) begin firsth[1415] = h; $fwrite(fbits, "%0d,%0d\n", h, 1415); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1415; $display("  first mismatch node dor6 (1415) at half cycle %0d", h); end
        end
        if (nd_dbg[1416] !== gold[177][0]) begin
          nerr[1416] = nerr[1416] + 1; eh = eh + 1; if (firsth[1416] < 0) begin firsth[1416] = h; $fwrite(fbits, "%0d,%0d\n", h, 1416); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1416; $display("  first mismatch node n_1416 (1416) at half cycle %0d", h); end
        end
        if (nd_dbg[1417] !== gold[177][1]) begin
          nerr[1417] = nerr[1417] + 1; eh = eh + 1; if (firsth[1417] < 0) begin firsth[1417] = h; $fwrite(fbits, "%0d,%0d\n", h, 1417); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1417; $display("  first mismatch node n_1417 (1417) at half cycle %0d", h); end
        end
        if (nd_dbg[1418] !== gold[177][2]) begin
          nerr[1418] = nerr[1418] + 1; eh = eh + 1; if (firsth[1418] < 0) begin firsth[1418] = h; $fwrite(fbits, "%0d,%0d\n", h, 1418); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1418; $display("  first mismatch node notdor6 (1418) at half cycle %0d", h); end
        end
        if (nd_dbg[1419] !== gold[177][3]) begin
          nerr[1419] = nerr[1419] + 1; eh = eh + 1; if (firsth[1419] < 0) begin firsth[1419] = h; $fwrite(fbits, "%0d,%0d\n", h, 1419); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1419; $display("  first mismatch node op-T0-cld/sed (1419) at half cycle %0d", h); end
        end
        if (nd_dbg[1420] !== gold[177][4]) begin
          nerr[1420] = nerr[1420] + 1; eh = eh + 1; if (firsth[1420] < 0) begin firsth[1420] = h; $fwrite(fbits, "%0d,%0d\n", h, 1420); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1420; $display("  first mismatch node op-T0-lda (1420) at half cycle %0d", h); end
        end
        if (nd_dbg[1421] !== gold[177][5]) begin
          nerr[1421] = nerr[1421] + 1; eh = eh + 1; if (firsth[1421] < 0) begin firsth[1421] = h; $fwrite(fbits, "%0d,%0d\n", h, 1421); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1421; $display("  first mismatch node Pout2 (1421) at half cycle %0d", h); end
        end
        if (nd_dbg[1422] !== gold[177][6]) begin
          nerr[1422] = nerr[1422] + 1; eh = eh + 1; if (firsth[1422] < 0) begin firsth[1422] = h; $fwrite(fbits, "%0d,%0d\n", h, 1422); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1422; $display("  first mismatch node  (1422) at half cycle %0d", h); end
        end
        if (nd_dbg[1423] !== gold[177][7]) begin
          nerr[1423] = nerr[1423] + 1; eh = eh + 1; if (firsth[1423] < 0) begin firsth[1423] = h; $fwrite(fbits, "%0d,%0d\n", h, 1423); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1423; $display("  first mismatch node n_1423 (1423) at half cycle %0d", h); end
        end
        if (nd_dbg[1425] !== gold[178][1]) begin
          nerr[1425] = nerr[1425] + 1; eh = eh + 1; if (firsth[1425] < 0) begin firsth[1425] = h; $fwrite(fbits, "%0d,%0d\n", h, 1425); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1425; $display("  first mismatch node #C34 (1425) at half cycle %0d", h); end
        end
        if (nd_dbg[1426] !== gold[178][2]) begin
          nerr[1426] = nerr[1426] + 1; eh = eh + 1; if (firsth[1426] < 0) begin firsth[1426] = h; $fwrite(fbits, "%0d,%0d\n", h, 1426); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1426; $display("  first mismatch node n_1426 (1426) at half cycle %0d", h); end
        end
        if (nd_dbg[1427] !== gold[178][3]) begin
          nerr[1427] = nerr[1427] + 1; eh = eh + 1; if (firsth[1427] < 0) begin firsth[1427] = h; $fwrite(fbits, "%0d,%0d\n", h, 1427); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1427; $display("  first mismatch node  (1427) at half cycle %0d", h); end
        end
        if (nd_dbg[1428] !== gold[178][4]) begin
          nerr[1428] = nerr[1428] + 1; eh = eh + 1; if (firsth[1428] < 0) begin firsth[1428] = h; $fwrite(fbits, "%0d,%0d\n", h, 1428); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1428; $display("  first mismatch node op-T3-ind-x (1428) at half cycle %0d", h); end
        end
        if (nd_dbg[1429] !== gold[178][5]) begin
          nerr[1429] = nerr[1429] + 1; eh = eh + 1; if (firsth[1429] < 0) begin firsth[1429] = h; $fwrite(fbits, "%0d,%0d\n", h, 1429); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1429; $display("  first mismatch node abh0 (1429) at half cycle %0d", h); end
        end
        if (nd_dbg[1430] !== gold[178][6]) begin
          nerr[1430] = nerr[1430] + 1; eh = eh + 1; if (firsth[1430] < 0) begin firsth[1430] = h; $fwrite(fbits, "%0d,%0d\n", h, 1430); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1430; $display("  first mismatch node x-op-T3-plp/pla (1430) at half cycle %0d", h); end
        end
        if (nd_dbg[1431] !== gold[178][7]) begin
          nerr[1431] = nerr[1431] + 1; eh = eh + 1; if (firsth[1431] < 0) begin firsth[1431] = h; $fwrite(fbits, "%0d,%0d\n", h, 1431); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1431; $display("  first mismatch node pipe#VEC (1431) at half cycle %0d", h); end
        end
        if (nd_dbg[1433] !== gold[179][1]) begin
          nerr[1433] = nerr[1433] + 1; eh = eh + 1; if (firsth[1433] < 0) begin firsth[1433] = h; $fwrite(fbits, "%0d,%0d\n", h, 1433); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1433; $display("  first mismatch node  (1433) at half cycle %0d", h); end
        end
        if (nd_dbg[1434] !== gold[179][2]) begin
          nerr[1434] = nerr[1434] + 1; eh = eh + 1; if (firsth[1434] < 0) begin firsth[1434] = h; $fwrite(fbits, "%0d,%0d\n", h, 1434); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1434; $display("  first mismatch node notx1 (1434) at half cycle %0d", h); end
        end
        if (nd_dbg[1435] !== gold[179][3]) begin
          nerr[1435] = nerr[1435] + 1; eh = eh + 1; if (firsth[1435] < 0) begin firsth[1435] = h; $fwrite(fbits, "%0d,%0d\n", h, 1435); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1435; $display("  first mismatch node s7 (1435) at half cycle %0d", h); end
        end
        if (nd_dbg[1436] !== gold[179][4]) begin
          nerr[1436] = nerr[1436] + 1; eh = eh + 1; if (firsth[1436] < 0) begin firsth[1436] = h; $fwrite(fbits, "%0d,%0d\n", h, 1436); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1436; $display("  first mismatch node pipeUNK03 (1436) at half cycle %0d", h); end
        end
        if (nd_dbg[1437] !== gold[179][5]) begin
          nerr[1437] = nerr[1437] + 1; eh = eh + 1; if (firsth[1437] < 0) begin firsth[1437] = h; $fwrite(fbits, "%0d,%0d\n", h, 1437); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1437; $display("  first mismatch node adl4 (1437) at half cycle %0d", h); end
        end
        if (nd_dbg[1438] !== gold[179][6]) begin
          nerr[1438] = nerr[1438] + 1; eh = eh + 1; if (firsth[1438] < 0) begin firsth[1438] = h; $fwrite(fbits, "%0d,%0d\n", h, 1438); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1438; $display("  first mismatch node pipeUNK41 (1438) at half cycle %0d", h); end
        end
        if (nd_dbg[1439] !== gold[179][7]) begin
          nerr[1439] = nerr[1439] + 1; eh = eh + 1; if (firsth[1439] < 0) begin firsth[1439] = h; $fwrite(fbits, "%0d,%0d\n", h, 1439); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1439; $display("  first mismatch node noty6 (1439) at half cycle %0d", h); end
        end
        if (nd_dbg[1440] !== gold[180][0]) begin
          nerr[1440] = nerr[1440] + 1; eh = eh + 1; if (firsth[1440] < 0) begin firsth[1440] = h; $fwrite(fbits, "%0d,%0d\n", h, 1440); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1440; $display("  first mismatch node  (1440) at half cycle %0d", h); end
        end
        if (nd_dbg[1441] !== gold[180][1]) begin
          nerr[1441] = nerr[1441] + 1; eh = eh + 1; if (firsth[1441] < 0) begin firsth[1441] = h; $fwrite(fbits, "%0d,%0d\n", h, 1441); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1441; $display("  first mismatch node n_1441 (1441) at half cycle %0d", h); end
        end
        if (nd_dbg[1443] !== gold[180][3]) begin
          nerr[1443] = nerr[1443] + 1; eh = eh + 1; if (firsth[1443] < 0) begin firsth[1443] = h; $fwrite(fbits, "%0d,%0d\n", h, 1443); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1443; $display("  first mismatch node ab10 (1443) at half cycle %0d", h); end
        end
        if (nd_dbg[1444] !== gold[180][4]) begin
          nerr[1444] = nerr[1444] + 1; eh = eh + 1; if (firsth[1444] < 0) begin firsth[1444] = h; $fwrite(fbits, "%0d,%0d\n", h, 1444); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1444; $display("  first mismatch node Pout1 (1444) at half cycle %0d", h); end
        end
        if (nd_dbg[1445] !== gold[180][5]) begin
          nerr[1445] = nerr[1445] + 1; eh = eh + 1; if (firsth[1445] < 0) begin firsth[1445] = h; $fwrite(fbits, "%0d,%0d\n", h, 1445); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1445; $display("  first mismatch node n_1445 (1445) at half cycle %0d", h); end
        end
        if (nd_dbg[1446] !== gold[180][6]) begin
          nerr[1446] = nerr[1446] + 1; eh = eh + 1; if (firsth[1446] < 0) begin firsth[1446] = h; $fwrite(fbits, "%0d,%0d\n", h, 1446); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1446; $display("  first mismatch node n_1446 (1446) at half cycle %0d", h); end
        end
        if (nd_dbg[1447] !== gold[180][7]) begin
          nerr[1447] = nerr[1447] + 1; eh = eh + 1; if (firsth[1447] < 0) begin firsth[1447] = h; $fwrite(fbits, "%0d,%0d\n", h, 1447); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1447; $display("  first mismatch node n_1447 (1447) at half cycle %0d", h); end
        end
        if (nd_dbg[1448] !== gold[181][0]) begin
          nerr[1448] = nerr[1448] + 1; eh = eh + 1; if (firsth[1448] < 0) begin firsth[1448] = h; $fwrite(fbits, "%0d,%0d\n", h, 1448); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1448; $display("  first mismatch node  (1448) at half cycle %0d", h); end
        end
        if (nd_dbg[1449] !== gold[181][1]) begin
          nerr[1449] = nerr[1449] + 1; eh = eh + 1; if (firsth[1449] < 0) begin firsth[1449] = h; $fwrite(fbits, "%0d,%0d\n", h, 1449); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1449; $display("  first mismatch node  (1449) at half cycle %0d", h); end
        end
        if (nd_dbg[1450] !== gold[181][2]) begin
          nerr[1450] = nerr[1450] + 1; eh = eh + 1; if (firsth[1450] < 0) begin firsth[1450] = h; $fwrite(fbits, "%0d,%0d\n", h, 1450); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1450; $display("  first mismatch node n_1450 (1450) at half cycle %0d", h); end
        end
        if (nd_dbg[1451] !== gold[181][3]) begin
          nerr[1451] = nerr[1451] + 1; eh = eh + 1; if (firsth[1451] < 0) begin firsth[1451] = h; $fwrite(fbits, "%0d,%0d\n", h, 1451); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1451; $display("  first mismatch node n_1451 (1451) at half cycle %0d", h); end
        end
        if (nd_dbg[1452] !== gold[181][4]) begin
          nerr[1452] = nerr[1452] + 1; eh = eh + 1; if (firsth[1452] < 0) begin firsth[1452] = h; $fwrite(fbits, "%0d,%0d\n", h, 1452); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1452; $display("  first mismatch node n_1452 (1452) at half cycle %0d", h); end
        end
        if (nd_dbg[1453] !== gold[181][5]) begin
          nerr[1453] = nerr[1453] + 1; eh = eh + 1; if (firsth[1453] < 0) begin firsth[1453] = h; $fwrite(fbits, "%0d,%0d\n", h, 1453); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1453; $display("  first mismatch node dor5 (1453) at half cycle %0d", h); end
        end
        if (nd_dbg[1454] !== gold[181][6]) begin
          nerr[1454] = nerr[1454] + 1; eh = eh + 1; if (firsth[1454] < 0) begin firsth[1454] = h; $fwrite(fbits, "%0d,%0d\n", h, 1454); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1454; $display("  first mismatch node  (1454) at half cycle %0d", h); end
        end
        if (nd_dbg[1455] !== gold[181][7]) begin
          nerr[1455] = nerr[1455] + 1; eh = eh + 1; if (firsth[1455] < 0) begin firsth[1455] = h; $fwrite(fbits, "%0d,%0d\n", h, 1455); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1455; $display("  first mismatch node n_1455 (1455) at half cycle %0d", h); end
        end
        if (nd_dbg[1456] !== gold[182][0]) begin
          nerr[1456] = nerr[1456] + 1; eh = eh + 1; if (firsth[1456] < 0) begin firsth[1456] = h; $fwrite(fbits, "%0d,%0d\n", h, 1456); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1456; $display("  first mismatch node n_1456 (1456) at half cycle %0d", h); end
        end
        if (nd_dbg[1457] !== gold[182][1]) begin
          nerr[1457] = nerr[1457] + 1; eh = eh + 1; if (firsth[1457] < 0) begin firsth[1457] = h; $fwrite(fbits, "%0d,%0d\n", h, 1457); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1457; $display("  first mismatch node n_1457 (1457) at half cycle %0d", h); end
        end
        if (nd_dbg[1458] !== gold[182][2]) begin
          nerr[1458] = nerr[1458] + 1; eh = eh + 1; if (firsth[1458] < 0) begin firsth[1458] = h; $fwrite(fbits, "%0d,%0d\n", h, 1458); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1458; $display("  first mismatch node pclp6 (1458) at half cycle %0d", h); end
        end
        if (nd_dbg[1459] !== gold[182][3]) begin
          nerr[1459] = nerr[1459] + 1; eh = eh + 1; if (firsth[1459] < 0) begin firsth[1459] = h; $fwrite(fbits, "%0d,%0d\n", h, 1459); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1459; $display("  first mismatch node #(AxB)6 (1459) at half cycle %0d", h); end
        end
        if (nd_dbg[1460] !== gold[182][4]) begin
          nerr[1460] = nerr[1460] + 1; eh = eh + 1; if (firsth[1460] < 0) begin firsth[1460] = h; $fwrite(fbits, "%0d,%0d\n", h, 1460); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1460; $display("  first mismatch node pd6.clearIR (1460) at half cycle %0d", h); end
        end
        if (nd_dbg[1461] !== gold[182][5]) begin
          nerr[1461] = nerr[1461] + 1; eh = eh + 1; if (firsth[1461] < 0) begin firsth[1461] = h; $fwrite(fbits, "%0d,%0d\n", h, 1461); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1461; $display("  first mismatch node  (1461) at half cycle %0d", h); end
        end
        if (nd_dbg[1462] !== gold[182][6]) begin
          nerr[1462] = nerr[1462] + 1; eh = eh + 1; if (firsth[1462] < 0) begin firsth[1462] = h; $fwrite(fbits, "%0d,%0d\n", h, 1462); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1462; $display("  first mismatch node n_1462 (1462) at half cycle %0d", h); end
        end
        if (nd_dbg[1463] !== gold[182][7]) begin
          nerr[1463] = nerr[1463] + 1; eh = eh + 1; if (firsth[1463] < 0) begin firsth[1463] = h; $fwrite(fbits, "%0d,%0d\n", h, 1463); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1463; $display("  first mismatch node n_1463 (1463) at half cycle %0d", h); end
        end
        if (nd_dbg[1464] !== gold[183][0]) begin
          nerr[1464] = nerr[1464] + 1; eh = eh + 1; if (firsth[1464] < 0) begin firsth[1464] = h; $fwrite(fbits, "%0d,%0d\n", h, 1464); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1464; $display("  first mismatch node  (1464) at half cycle %0d", h); end
        end
        if (nd_dbg[1465] !== gold[183][1]) begin
          nerr[1465] = nerr[1465] + 1; eh = eh + 1; if (firsth[1465] < 0) begin firsth[1465] = h; $fwrite(fbits, "%0d,%0d\n", h, 1465); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1465; $display("  first mismatch node VEC0 (1465) at half cycle %0d", h); end
        end
        if (nd_dbg[1466] !== gold[183][2]) begin
          nerr[1466] = nerr[1466] + 1; eh = eh + 1; if (firsth[1466] < 0) begin firsth[1466] = h; $fwrite(fbits, "%0d,%0d\n", h, 1466); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1466; $display("  first mismatch node op-rol/ror (1466) at half cycle %0d", h); end
        end
        if (nd_dbg[1467] !== gold[183][3]) begin
          nerr[1467] = nerr[1467] + 1; eh = eh + 1; if (firsth[1467] < 0) begin firsth[1467] = h; $fwrite(fbits, "%0d,%0d\n", h, 1467); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1467; $display("  first mismatch node n_1467 (1467) at half cycle %0d", h); end
        end
        if (nd_dbg[1468] !== gold[183][4]) begin
          nerr[1468] = nerr[1468] + 1; eh = eh + 1; if (firsth[1468] < 0) begin firsth[1468] = h; $fwrite(fbits, "%0d,%0d\n", h, 1468); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1468; $display("  first mismatch node dpc5_SADL (1468) at half cycle %0d", h); end
        end
        if (nd_dbg[1469] !== gold[183][5]) begin
          nerr[1469] = nerr[1469] + 1; eh = eh + 1; if (firsth[1469] < 0) begin firsth[1469] = h; $fwrite(fbits, "%0d,%0d\n", h, 1469); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1469; $display("  first mismatch node #(AxB)5 (1469) at half cycle %0d", h); end
        end
        if (nd_dbg[1470] !== gold[183][6]) begin
          nerr[1470] = nerr[1470] + 1; eh = eh + 1; if (firsth[1470] < 0) begin firsth[1470] = h; $fwrite(fbits, "%0d,%0d\n", h, 1470); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1470; $display("  first mismatch node n_1470 (1470) at half cycle %0d", h); end
        end
        if (nd_dbg[1471] !== gold[183][7]) begin
          nerr[1471] = nerr[1471] + 1; eh = eh + 1; if (firsth[1471] < 0) begin firsth[1471] = h; $fwrite(fbits, "%0d,%0d\n", h, 1471); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1471; $display("  first mismatch node  (1471) at half cycle %0d", h); end
        end
        if (nd_dbg[1472] !== gold[184][0]) begin
          nerr[1472] = nerr[1472] + 1; eh = eh + 1; if (firsth[1472] < 0) begin firsth[1472] = h; $fwrite(fbits, "%0d,%0d\n", h, 1472); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1472; $display("  first mismatch node n_1472 (1472) at half cycle %0d", h); end
        end
        if (nd_dbg[1473] !== gold[184][1]) begin
          nerr[1473] = nerr[1473] + 1; eh = eh + 1; if (firsth[1473] < 0) begin firsth[1473] = h; $fwrite(fbits, "%0d,%0d\n", h, 1473); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1473; $display("  first mismatch node idb2 (1473) at half cycle %0d", h); end
        end
        if (nd_dbg[1474] !== gold[184][2]) begin
          nerr[1474] = nerr[1474] + 1; eh = eh + 1; if (firsth[1474] < 0) begin firsth[1474] = h; $fwrite(fbits, "%0d,%0d\n", h, 1474); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1474; $display("  first mismatch node n_1474 (1474) at half cycle %0d", h); end
        end
        if (nd_dbg[1475] !== gold[184][3]) begin
          nerr[1475] = nerr[1475] + 1; eh = eh + 1; if (firsth[1475] < 0) begin firsth[1475] = h; $fwrite(fbits, "%0d,%0d\n", h, 1475); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1475; $display("  first mismatch node dasb3 (1475) at half cycle %0d", h); end
        end
        if (nd_dbg[1476] !== gold[184][4]) begin
          nerr[1476] = nerr[1476] + 1; eh = eh + 1; if (firsth[1476] < 0) begin firsth[1476] = h; $fwrite(fbits, "%0d,%0d\n", h, 1476); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1476; $display("  first mismatch node x-op-T0-bit (1476) at half cycle %0d", h); end
        end
        if (nd_dbg[1477] !== gold[184][5]) begin
          nerr[1477] = nerr[1477] + 1; eh = eh + 1; if (firsth[1477] < 0) begin firsth[1477] = h; $fwrite(fbits, "%0d,%0d\n", h, 1477); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1477; $display("  first mismatch node n_1477 (1477) at half cycle %0d", h); end
        end
        if (nd_dbg[1478] !== gold[184][6]) begin
          nerr[1478] = nerr[1478] + 1; eh = eh + 1; if (firsth[1478] < 0) begin firsth[1478] = h; $fwrite(fbits, "%0d,%0d\n", h, 1478); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1478; $display("  first mismatch node op-T0-brk/rti (1478) at half cycle %0d", h); end
        end
        if (nd_dbg[1479] !== gold[184][7]) begin
          nerr[1479] = nerr[1479] + 1; eh = eh + 1; if (firsth[1479] < 0) begin firsth[1479] = h; $fwrite(fbits, "%0d,%0d\n", h, 1479); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1479; $display("  first mismatch node n_1479 (1479) at half cycle %0d", h); end
        end
        if (nd_dbg[1480] !== gold[185][0]) begin
          nerr[1480] = nerr[1480] + 1; eh = eh + 1; if (firsth[1480] < 0) begin firsth[1480] = h; $fwrite(fbits, "%0d,%0d\n", h, 1480); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1480; $display("  first mismatch node n_1480 (1480) at half cycle %0d", h); end
        end
        if (nd_dbg[1481] !== gold[185][1]) begin
          nerr[1481] = nerr[1481] + 1; eh = eh + 1; if (firsth[1481] < 0) begin firsth[1481] = h; $fwrite(fbits, "%0d,%0d\n", h, 1481); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1481; $display("  first mismatch node VEC1 (1481) at half cycle %0d", h); end
        end
        if (nd_dbg[1482] !== gold[185][2]) begin
          nerr[1482] = nerr[1482] + 1; eh = eh + 1; if (firsth[1482] < 0) begin firsth[1482] = h; $fwrite(fbits, "%0d,%0d\n", h, 1482); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1482; $display("  first mismatch node op-T+-iny/dey (1482) at half cycle %0d", h); end
        end
        if (nd_dbg[1483] !== gold[185][3]) begin
          nerr[1483] = nerr[1483] + 1; eh = eh + 1; if (firsth[1483] < 0) begin firsth[1483] = h; $fwrite(fbits, "%0d,%0d\n", h, 1483); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1483; $display("  first mismatch node n_1483 (1483) at half cycle %0d", h); end
        end
        if (nd_dbg[1484] !== gold[185][4]) begin
          nerr[1484] = nerr[1484] + 1; eh = eh + 1; if (firsth[1484] < 0) begin firsth[1484] = h; $fwrite(fbits, "%0d,%0d\n", h, 1484); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1484; $display("  first mismatch node noty2 (1484) at half cycle %0d", h); end
        end
        if (nd_dbg[1486] !== gold[185][6]) begin
          nerr[1486] = nerr[1486] + 1; eh = eh + 1; if (firsth[1486] < 0) begin firsth[1486] = h; $fwrite(fbits, "%0d,%0d\n", h, 1486); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1486; $display("  first mismatch node n_1486 (1486) at half cycle %0d", h); end
        end
        if (nd_dbg[1487] !== gold[185][7]) begin
          nerr[1487] = nerr[1487] + 1; eh = eh + 1; if (firsth[1487] < 0) begin firsth[1487] = h; $fwrite(fbits, "%0d,%0d\n", h, 1487); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1487; $display("  first mismatch node op-T3-plp/pla (1487) at half cycle %0d", h); end
        end
        if (nd_dbg[1488] !== gold[186][0]) begin
          nerr[1488] = nerr[1488] + 1; eh = eh + 1; if (firsth[1488] < 0) begin firsth[1488] = h; $fwrite(fbits, "%0d,%0d\n", h, 1488); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1488; $display("  first mismatch node n_1488 (1488) at half cycle %0d", h); end
        end
        if (nd_dbg[1491] !== gold[186][3]) begin
          nerr[1491] = nerr[1491] + 1; eh = eh + 1; if (firsth[1491] < 0) begin firsth[1491] = h; $fwrite(fbits, "%0d,%0d\n", h, 1491); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1491; $display("  first mismatch node n_1491 (1491) at half cycle %0d", h); end
        end
        if (nd_dbg[1492] !== gold[186][4]) begin
          nerr[1492] = nerr[1492] + 1; eh = eh + 1; if (firsth[1492] < 0) begin firsth[1492] = h; $fwrite(fbits, "%0d,%0d\n", h, 1492); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1492; $display("  first mismatch node n_1492 (1492) at half cycle %0d", h); end
        end
        if (nd_dbg[1493] !== gold[186][5]) begin
          nerr[1493] = nerr[1493] + 1; eh = eh + 1; if (firsth[1493] < 0) begin firsth[1493] = h; $fwrite(fbits, "%0d,%0d\n", h, 1493); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1493; $display("  first mismatch node ab7 (1493) at half cycle %0d", h); end
        end
        if (nd_dbg[1494] !== gold[186][6]) begin
          nerr[1494] = nerr[1494] + 1; eh = eh + 1; if (firsth[1494] < 0) begin firsth[1494] = h; $fwrite(fbits, "%0d,%0d\n", h, 1494); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1494; $display("  first mismatch node dasb7 (1494) at half cycle %0d", h); end
        end
        if (nd_dbg[1495] !== gold[186][7]) begin
          nerr[1495] = nerr[1495] + 1; eh = eh + 1; if (firsth[1495] < 0) begin firsth[1495] = h; $fwrite(fbits, "%0d,%0d\n", h, 1495); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1495; $display("  first mismatch node n_1495 (1495) at half cycle %0d", h); end
        end
        if (nd_dbg[1496] !== gold[187][0]) begin
          nerr[1496] = nerr[1496] + 1; eh = eh + 1; if (firsth[1496] < 0) begin firsth[1496] = h; $fwrite(fbits, "%0d,%0d\n", h, 1496); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1496; $display("  first mismatch node pchp2 (1496) at half cycle %0d", h); end
        end
        if (nd_dbg[1497] !== gold[187][1]) begin
          nerr[1497] = nerr[1497] + 1; eh = eh + 1; if (firsth[1497] < 0) begin firsth[1497] = h; $fwrite(fbits, "%0d,%0d\n", h, 1497); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1497; $display("  first mismatch node n_1497 (1497) at half cycle %0d", h); end
        end
        if (nd_dbg[1499] !== gold[187][3]) begin
          nerr[1499] = nerr[1499] + 1; eh = eh + 1; if (firsth[1499] < 0) begin firsth[1499] = h; $fwrite(fbits, "%0d,%0d\n", h, 1499); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1499; $display("  first mismatch node n_1499 (1499) at half cycle %0d", h); end
        end
        if (nd_dbg[1500] !== gold[187][4]) begin
          nerr[1500] = nerr[1500] + 1; eh = eh + 1; if (firsth[1500] < 0) begin firsth[1500] = h; $fwrite(fbits, "%0d,%0d\n", h, 1500); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1500; $display("  first mismatch node n_1500 (1500) at half cycle %0d", h); end
        end
        if (nd_dbg[1501] !== gold[187][5]) begin
          nerr[1501] = nerr[1501] + 1; eh = eh + 1; if (firsth[1501] < 0) begin firsth[1501] = h; $fwrite(fbits, "%0d,%0d\n", h, 1501); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1501; $display("  first mismatch node n_1501 (1501) at half cycle %0d", h); end
        end
        if (nd_dbg[1502] !== gold[187][6]) begin
          nerr[1502] = nerr[1502] + 1; eh = eh + 1; if (firsth[1502] < 0) begin firsth[1502] = h; $fwrite(fbits, "%0d,%0d\n", h, 1502); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1502; $display("  first mismatch node abl2 (1502) at half cycle %0d", h); end
        end
        if (nd_dbg[1503] !== gold[187][7]) begin
          nerr[1503] = nerr[1503] + 1; eh = eh + 1; if (firsth[1503] < 0) begin firsth[1503] = h; $fwrite(fbits, "%0d,%0d\n", h, 1503); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1503; $display("  first mismatch node idb5 (1503) at half cycle %0d", h); end
        end
        if (nd_dbg[1504] !== gold[188][0]) begin
          nerr[1504] = nerr[1504] + 1; eh = eh + 1; if (firsth[1504] < 0) begin firsth[1504] = h; $fwrite(fbits, "%0d,%0d\n", h, 1504); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1504; $display("  first mismatch node op-T0-and (1504) at half cycle %0d", h); end
        end
        if (nd_dbg[1505] !== gold[188][1]) begin
          nerr[1505] = nerr[1505] + 1; eh = eh + 1; if (firsth[1505] < 0) begin firsth[1505] = h; $fwrite(fbits, "%0d,%0d\n", h, 1505); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1505; $display("  first mismatch node n_1505 (1505) at half cycle %0d", h); end
        end
        if (nd_dbg[1506] !== gold[188][2]) begin
          nerr[1506] = nerr[1506] + 1; eh = eh + 1; if (firsth[1506] < 0) begin firsth[1506] = h; $fwrite(fbits, "%0d,%0d\n", h, 1506); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1506; $display("  first mismatch node #C01 (1506) at half cycle %0d", h); end
        end
        if (nd_dbg[1507] !== gold[188][3]) begin
          nerr[1507] = nerr[1507] + 1; eh = eh + 1; if (firsth[1507] < 0) begin firsth[1507] = h; $fwrite(fbits, "%0d,%0d\n", h, 1507); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1507; $display("  first mismatch node n_1507 (1507) at half cycle %0d", h); end
        end
        if (nd_dbg[1508] !== gold[188][4]) begin
          nerr[1508] = nerr[1508] + 1; eh = eh + 1; if (firsth[1508] < 0) begin firsth[1508] = h; $fwrite(fbits, "%0d,%0d\n", h, 1508); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1508; $display("  first mismatch node n_1508 (1508) at half cycle %0d", h); end
        end
        if (nd_dbg[1510] !== gold[188][6]) begin
          nerr[1510] = nerr[1510] + 1; eh = eh + 1; if (firsth[1510] < 0) begin firsth[1510] = h; $fwrite(fbits, "%0d,%0d\n", h, 1510); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1510; $display("  first mismatch node n_1510 (1510) at half cycle %0d", h); end
        end
        if (nd_dbg[1511] !== gold[188][7]) begin
          nerr[1511] = nerr[1511] + 1; eh = eh + 1; if (firsth[1511] < 0) begin firsth[1511] = h; $fwrite(fbits, "%0d,%0d\n", h, 1511); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1511; $display("  first mismatch node n_1511 (1511) at half cycle %0d", h); end
        end
        if (nd_dbg[1512] !== gold[189][0]) begin
          nerr[1512] = nerr[1512] + 1; eh = eh + 1; if (firsth[1512] < 0) begin firsth[1512] = h; $fwrite(fbits, "%0d,%0d\n", h, 1512); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1512; $display("  first mismatch node op-T2-abs-y (1512) at half cycle %0d", h); end
        end
        if (nd_dbg[1513] !== gold[189][1]) begin
          nerr[1513] = nerr[1513] + 1; eh = eh + 1; if (firsth[1513] < 0) begin firsth[1513] = h; $fwrite(fbits, "%0d,%0d\n", h, 1513); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1513; $display("  first mismatch node #ABL5 (1513) at half cycle %0d", h); end
        end
        if (nd_dbg[1514] !== gold[189][2]) begin
          nerr[1514] = nerr[1514] + 1; eh = eh + 1; if (firsth[1514] < 0) begin firsth[1514] = h; $fwrite(fbits, "%0d,%0d\n", h, 1514); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1514; $display("  first mismatch node n_1514 (1514) at half cycle %0d", h); end
        end
        if (nd_dbg[1517] !== gold[189][5]) begin
          nerr[1517] = nerr[1517] + 1; eh = eh + 1; if (firsth[1517] < 0) begin firsth[1517] = h; $fwrite(fbits, "%0d,%0d\n", h, 1517); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1517; $display("  first mismatch node  (1517) at half cycle %0d", h); end
        end
        if (nd_dbg[1518] !== gold[189][6]) begin
          nerr[1518] = nerr[1518] + 1; eh = eh + 1; if (firsth[1518] < 0) begin firsth[1518] = h; $fwrite(fbits, "%0d,%0d\n", h, 1518); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1518; $display("  first mismatch node n_1518 (1518) at half cycle %0d", h); end
        end
        if (nd_dbg[1519] !== gold[189][7]) begin
          nerr[1519] = nerr[1519] + 1; eh = eh + 1; if (firsth[1519] < 0) begin firsth[1519] = h; $fwrite(fbits, "%0d,%0d\n", h, 1519); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1519; $display("  first mismatch node n_1519 (1519) at half cycle %0d", h); end
        end
        if (nd_dbg[1520] !== gold[190][0]) begin
          nerr[1520] = nerr[1520] + 1; eh = eh + 1; if (firsth[1520] < 0) begin firsth[1520] = h; $fwrite(fbits, "%0d,%0d\n", h, 1520); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1520; $display("  first mismatch node op-plp/pla (1520) at half cycle %0d", h); end
        end
        if (nd_dbg[1521] !== gold[190][1]) begin
          nerr[1521] = nerr[1521] + 1; eh = eh + 1; if (firsth[1521] < 0) begin firsth[1521] = h; $fwrite(fbits, "%0d,%0d\n", h, 1521); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1521; $display("  first mismatch node notx3 (1521) at half cycle %0d", h); end
        end
        if (nd_dbg[1522] !== gold[190][2]) begin
          nerr[1522] = nerr[1522] + 1; eh = eh + 1; if (firsth[1522] < 0) begin firsth[1522] = h; $fwrite(fbits, "%0d,%0d\n", h, 1522); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1522; $display("  first mismatch node alua7 (1522) at half cycle %0d", h); end
        end
        if (nd_dbg[1523] !== gold[190][3]) begin
          nerr[1523] = nerr[1523] + 1; eh = eh + 1; if (firsth[1523] < 0) begin firsth[1523] = h; $fwrite(fbits, "%0d,%0d\n", h, 1523); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1523; $display("  first mismatch node n_1523 (1523) at half cycle %0d", h); end
        end
        if (nd_dbg[1524] !== gold[190][4]) begin
          nerr[1524] = nerr[1524] + 1; eh = eh + 1; if (firsth[1524] < 0) begin firsth[1524] = h; $fwrite(fbits, "%0d,%0d\n", h, 1524); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1524; $display("  first mismatch node op-T2-ind (1524) at half cycle %0d", h); end
        end
        if (nd_dbg[1525] !== gold[190][5]) begin
          nerr[1525] = nerr[1525] + 1; eh = eh + 1; if (firsth[1525] < 0) begin firsth[1525] = h; $fwrite(fbits, "%0d,%0d\n", h, 1525); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1525; $display("  first mismatch node #(AxB)0 (1525) at half cycle %0d", h); end
        end
        if (nd_dbg[1526] !== gold[190][6]) begin
          nerr[1526] = nerr[1526] + 1; eh = eh + 1; if (firsth[1526] < 0) begin firsth[1526] = h; $fwrite(fbits, "%0d,%0d\n", h, 1526); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1526; $display("  first mismatch node n_1526 (1526) at half cycle %0d", h); end
        end
        if (nd_dbg[1528] !== gold[191][0]) begin
          nerr[1528] = nerr[1528] + 1; eh = eh + 1; if (firsth[1528] < 0) begin firsth[1528] = h; $fwrite(fbits, "%0d,%0d\n", h, 1528); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1528; $display("  first mismatch node n_1528 (1528) at half cycle %0d", h); end
        end
        if (nd_dbg[1529] !== gold[191][1]) begin
          nerr[1529] = nerr[1529] + 1; eh = eh + 1; if (firsth[1529] < 0) begin firsth[1529] = h; $fwrite(fbits, "%0d,%0d\n", h, 1529); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1529; $display("  first mismatch node n_1529 (1529) at half cycle %0d", h); end
        end
        if (nd_dbg[1530] !== gold[191][2]) begin
          nerr[1530] = nerr[1530] + 1; eh = eh + 1; if (firsth[1530] < 0) begin firsth[1530] = h; $fwrite(fbits, "%0d,%0d\n", h, 1530); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1530; $display("  first mismatch node pipeUNK01 (1530) at half cycle %0d", h); end
        end
        if (nd_dbg[1531] !== gold[191][3]) begin
          nerr[1531] = nerr[1531] + 1; eh = eh + 1; if (firsth[1531] < 0) begin firsth[1531] = h; $fwrite(fbits, "%0d,%0d\n", h, 1531); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1531; $display("  first mismatch node n_1531 (1531) at half cycle %0d", h); end
        end
        if (nd_dbg[1532] !== gold[191][4]) begin
          nerr[1532] = nerr[1532] + 1; eh = eh + 1; if (firsth[1532] < 0) begin firsth[1532] = h; $fwrite(fbits, "%0d,%0d\n", h, 1532); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1532; $display("  first mismatch node s3 (1532) at half cycle %0d", h); end
        end
        if (nd_dbg[1533] !== gold[191][5]) begin
          nerr[1533] = nerr[1533] + 1; eh = eh + 1; if (firsth[1533] < 0) begin firsth[1533] = h; $fwrite(fbits, "%0d,%0d\n", h, 1533); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1533; $display("  first mismatch node n_1533 (1533) at half cycle %0d", h); end
        end
        if (nd_dbg[1534] !== gold[191][6]) begin
          nerr[1534] = nerr[1534] + 1; eh = eh + 1; if (firsth[1534] < 0) begin firsth[1534] = h; $fwrite(fbits, "%0d,%0d\n", h, 1534); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1534; $display("  first mismatch node n_1534 (1534) at half cycle %0d", h); end
        end
        if (nd_dbg[1536] !== gold[192][0]) begin
          nerr[1536] = nerr[1536] + 1; eh = eh + 1; if (firsth[1536] < 0) begin firsth[1536] = h; $fwrite(fbits, "%0d,%0d\n", h, 1536); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1536; $display("  first mismatch node clock1 (1536) at half cycle %0d", h); end
        end
        if (nd_dbg[1538] !== gold[192][2]) begin
          nerr[1538] = nerr[1538] + 1; eh = eh + 1; if (firsth[1538] < 0) begin firsth[1538] = h; $fwrite(fbits, "%0d,%0d\n", h, 1538); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1538; $display("  first mismatch node n_1538 (1538) at half cycle %0d", h); end
        end
        if (nd_dbg[1539] !== gold[192][3]) begin
          nerr[1539] = nerr[1539] + 1; eh = eh + 1; if (firsth[1539] < 0) begin firsth[1539] = h; $fwrite(fbits, "%0d,%0d\n", h, 1539); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1539; $display("  first mismatch node adh7 (1539) at half cycle %0d", h); end
        end
        if (nd_dbg[1540] !== gold[192][4]) begin
          nerr[1540] = nerr[1540] + 1; eh = eh + 1; if (firsth[1540] < 0) begin firsth[1540] = h; $fwrite(fbits, "%0d,%0d\n", h, 1540); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1540; $display("  first mismatch node op-from-x (1540) at half cycle %0d", h); end
        end
        if (nd_dbg[1541] !== gold[192][5]) begin
          nerr[1541] = nerr[1541] + 1; eh = eh + 1; if (firsth[1541] < 0) begin firsth[1541] = h; $fwrite(fbits, "%0d,%0d\n", h, 1541); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1541; $display("  first mismatch node n_1541 (1541) at half cycle %0d", h); end
        end
        if (nd_dbg[1542] !== gold[192][6]) begin
          nerr[1542] = nerr[1542] + 1; eh = eh + 1; if (firsth[1542] < 0) begin firsth[1542] = h; $fwrite(fbits, "%0d,%0d\n", h, 1542); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1542; $display("  first mismatch node n_1542 (1542) at half cycle %0d", h); end
        end
        if (nd_dbg[1543] !== gold[192][7]) begin
          nerr[1543] = nerr[1543] + 1; eh = eh + 1; if (firsth[1543] < 0) begin firsth[1543] = h; $fwrite(fbits, "%0d,%0d\n", h, 1543); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1543; $display("  first mismatch node x-op-T0-txa (1543) at half cycle %0d", h); end
        end
        if (nd_dbg[1544] !== gold[193][0]) begin
          nerr[1544] = nerr[1544] + 1; eh = eh + 1; if (firsth[1544] < 0) begin firsth[1544] = h; $fwrite(fbits, "%0d,%0d\n", h, 1544); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1544; $display("  first mismatch node #BRtaken (1544) at half cycle %0d", h); end
        end
        if (nd_dbg[1545] !== gold[193][1]) begin
          nerr[1545] = nerr[1545] + 1; eh = eh + 1; if (firsth[1545] < 0) begin firsth[1545] = h; $fwrite(fbits, "%0d,%0d\n", h, 1545); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1545; $display("  first mismatch node n_1545 (1545) at half cycle %0d", h); end
        end
        if (nd_dbg[1547] !== gold[193][3]) begin
          nerr[1547] = nerr[1547] + 1; eh = eh + 1; if (firsth[1547] < 0) begin firsth[1547] = h; $fwrite(fbits, "%0d,%0d\n", h, 1547); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1547; $display("  first mismatch node  (1547) at half cycle %0d", h); end
        end
        if (nd_dbg[1548] !== gold[193][4]) begin
          nerr[1548] = nerr[1548] + 1; eh = eh + 1; if (firsth[1548] < 0) begin firsth[1548] = h; $fwrite(fbits, "%0d,%0d\n", h, 1548); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1548; $display("  first mismatch node n_1548 (1548) at half cycle %0d", h); end
        end
        if (nd_dbg[1549] !== gold[193][5]) begin
          nerr[1549] = nerr[1549] + 1; eh = eh + 1; if (firsth[1549] < 0) begin firsth[1549] = h; $fwrite(fbits, "%0d,%0d\n", h, 1549); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1549; $display("  first mismatch node  (1549) at half cycle %0d", h); end
        end
        if (nd_dbg[1551] !== gold[193][7]) begin
          nerr[1551] = nerr[1551] + 1; eh = eh + 1; if (firsth[1551] < 0) begin firsth[1551] = h; $fwrite(fbits, "%0d,%0d\n", h, 1551); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1551; $display("  first mismatch node pch6 (1551) at half cycle %0d", h); end
        end
        if (nd_dbg[1552] !== gold[194][0]) begin
          nerr[1552] = nerr[1552] + 1; eh = eh + 1; if (firsth[1552] < 0) begin firsth[1552] = h; $fwrite(fbits, "%0d,%0d\n", h, 1552); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1552; $display("  first mismatch node n_1552 (1552) at half cycle %0d", h); end
        end
        if (nd_dbg[1553] !== gold[194][1]) begin
          nerr[1553] = nerr[1553] + 1; eh = eh + 1; if (firsth[1553] < 0) begin firsth[1553] = h; $fwrite(fbits, "%0d,%0d\n", h, 1553); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1553; $display("  first mismatch node p2 (1553) at half cycle %0d", h); end
        end
        if (nd_dbg[1554] !== gold[194][2]) begin
          nerr[1554] = nerr[1554] + 1; eh = eh + 1; if (firsth[1554] < 0) begin firsth[1554] = h; $fwrite(fbits, "%0d,%0d\n", h, 1554); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1554; $display("  first mismatch node  (1554) at half cycle %0d", h); end
        end
        if (nd_dbg[1555] !== gold[194][3]) begin
          nerr[1555] = nerr[1555] + 1; eh = eh + 1; if (firsth[1555] < 0) begin firsth[1555] = h; $fwrite(fbits, "%0d,%0d\n", h, 1555); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1555; $display("  first mismatch node n_1555 (1555) at half cycle %0d", h); end
        end
        if (nd_dbg[1557] !== gold[194][5]) begin
          nerr[1557] = nerr[1557] + 1; eh = eh + 1; if (firsth[1557] < 0) begin firsth[1557] = h; $fwrite(fbits, "%0d,%0d\n", h, 1557); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1557; $display("  first mismatch node op-brk/rti (1557) at half cycle %0d", h); end
        end
        if (nd_dbg[1558] !== gold[194][6]) begin
          nerr[1558] = nerr[1558] + 1; eh = eh + 1; if (firsth[1558] < 0) begin firsth[1558] = h; $fwrite(fbits, "%0d,%0d\n", h, 1558); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1558; $display("  first mismatch node  (1558) at half cycle %0d", h); end
        end
        if (nd_dbg[1559] !== gold[194][7]) begin
          nerr[1559] = nerr[1559] + 1; eh = eh + 1; if (firsth[1559] < 0) begin firsth[1559] = h; $fwrite(fbits, "%0d,%0d\n", h, 1559); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1559; $display("  first mismatch node n_1559 (1559) at half cycle %0d", h); end
        end
        if (nd_dbg[1560] !== gold[195][0]) begin
          nerr[1560] = nerr[1560] + 1; eh = eh + 1; if (firsth[1560] < 0) begin firsth[1560] = h; $fwrite(fbits, "%0d,%0d\n", h, 1560); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1560; $display("  first mismatch node  (1560) at half cycle %0d", h); end
        end
        if (nd_dbg[1561] !== gold[195][1]) begin
          nerr[1561] = nerr[1561] + 1; eh = eh + 1; if (firsth[1561] < 0) begin firsth[1561] = h; $fwrite(fbits, "%0d,%0d\n", h, 1561); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1561; $display("  first mismatch node notx7 (1561) at half cycle %0d", h); end
        end
        if (nd_dbg[1562] !== gold[195][2]) begin
          nerr[1562] = nerr[1562] + 1; eh = eh + 1; if (firsth[1562] < 0) begin firsth[1562] = h; $fwrite(fbits, "%0d,%0d\n", h, 1562); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1562; $display("  first mismatch node op-xy (1562) at half cycle %0d", h); end
        end
        if (nd_dbg[1563] !== gold[195][3]) begin
          nerr[1563] = nerr[1563] + 1; eh = eh + 1; if (firsth[1563] < 0) begin firsth[1563] = h; $fwrite(fbits, "%0d,%0d\n", h, 1563); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1563; $display("  first mismatch node n_1563 (1563) at half cycle %0d", h); end
        end
        if (nd_dbg[1564] !== gold[195][4]) begin
          nerr[1564] = nerr[1564] + 1; eh = eh + 1; if (firsth[1564] < 0) begin firsth[1564] = h; $fwrite(fbits, "%0d,%0d\n", h, 1564); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1564; $display("  first mismatch node dpc41_DL/ADL (1564) at half cycle %0d", h); end
        end
        if (nd_dbg[1565] !== gold[195][5]) begin
          nerr[1565] = nerr[1565] + 1; eh = eh + 1; if (firsth[1565] < 0) begin firsth[1565] = h; $fwrite(fbits, "%0d,%0d\n", h, 1565); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1565; $display("  first mismatch node n_1565 (1565) at half cycle %0d", h); end
        end
        if (nd_dbg[1566] !== gold[195][6]) begin
          nerr[1566] = nerr[1566] + 1; eh = eh + 1; if (firsth[1566] < 0) begin firsth[1566] = h; $fwrite(fbits, "%0d,%0d\n", h, 1566); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1566; $display("  first mismatch node n_1566 (1566) at half cycle %0d", h); end
        end
        if (nd_dbg[1567] !== gold[195][7]) begin
          nerr[1567] = nerr[1567] + 1; eh = eh + 1; if (firsth[1567] < 0) begin firsth[1567] = h; $fwrite(fbits, "%0d,%0d\n", h, 1567); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1567; $display("  first mismatch node t3 (1567) at half cycle %0d", h); end
        end
        if (nd_dbg[1568] !== gold[196][0]) begin
          nerr[1568] = nerr[1568] + 1; eh = eh + 1; if (firsth[1568] < 0) begin firsth[1568] = h; $fwrite(fbits, "%0d,%0d\n", h, 1568); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1568; $display("  first mismatch node n_1568 (1568) at half cycle %0d", h); end
        end
        if (nd_dbg[1569] !== gold[196][1]) begin
          nerr[1569] = nerr[1569] + 1; eh = eh + 1; if (firsth[1569] < 0) begin firsth[1569] = h; $fwrite(fbits, "%0d,%0d\n", h, 1569); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1569; $display("  first mismatch node x-op-T4-rti (1569) at half cycle %0d", h); end
        end
        if (nd_dbg[1570] !== gold[196][2]) begin
          nerr[1570] = nerr[1570] + 1; eh = eh + 1; if (firsth[1570] < 0) begin firsth[1570] = h; $fwrite(fbits, "%0d,%0d\n", h, 1570); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1570; $display("  first mismatch node n_1570 (1570) at half cycle %0d", h); end
        end
        if (nd_dbg[1571] !== gold[196][3]) begin
          nerr[1571] = nerr[1571] + 1; eh = eh + 1; if (firsth[1571] < 0) begin firsth[1571] = h; $fwrite(fbits, "%0d,%0d\n", h, 1571); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1571; $display("  first mismatch node #C45 (1571) at half cycle %0d", h); end
        end
        if (nd_dbg[1573] !== gold[196][5]) begin
          nerr[1573] = nerr[1573] + 1; eh = eh + 1; if (firsth[1573] < 0) begin firsth[1573] = h; $fwrite(fbits, "%0d,%0d\n", h, 1573); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1573; $display("  first mismatch node  (1573) at half cycle %0d", h); end
        end
        if (nd_dbg[1574] !== gold[196][6]) begin
          nerr[1574] = nerr[1574] + 1; eh = eh + 1; if (firsth[1574] < 0) begin firsth[1574] = h; $fwrite(fbits, "%0d,%0d\n", h, 1574); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1574; $display("  first mismatch node n_1574 (1574) at half cycle %0d", h); end
        end
        if (nd_dbg[1575] !== gold[196][7]) begin
          nerr[1575] = nerr[1575] + 1; eh = eh + 1; if (firsth[1575] < 0) begin firsth[1575] = h; $fwrite(fbits, "%0d,%0d\n", h, 1575); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1575; $display("  first mismatch node  (1575) at half cycle %0d", h); end
        end
        if (nd_dbg[1576] !== gold[197][0]) begin
          nerr[1576] = nerr[1576] + 1; eh = eh + 1; if (firsth[1576] < 0) begin firsth[1576] = h; $fwrite(fbits, "%0d,%0d\n", h, 1576); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1576; $display("  first mismatch node ir3 (1576) at half cycle %0d", h); end
        end
        if (nd_dbg[1577] !== gold[197][1]) begin
          nerr[1577] = nerr[1577] + 1; eh = eh + 1; if (firsth[1577] < 0) begin firsth[1577] = h; $fwrite(fbits, "%0d,%0d\n", h, 1577); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1577; $display("  first mismatch node pipeUNK15 (1577) at half cycle %0d", h); end
        end
        if (nd_dbg[1578] !== gold[197][2]) begin
          nerr[1578] = nerr[1578] + 1; eh = eh + 1; if (firsth[1578] < 0) begin firsth[1578] = h; $fwrite(fbits, "%0d,%0d\n", h, 1578); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1578; $display("  first mismatch node  (1578) at half cycle %0d", h); end
        end
        if (nd_dbg[1579] !== gold[197][3]) begin
          nerr[1579] = nerr[1579] + 1; eh = eh + 1; if (firsth[1579] < 0) begin firsth[1579] = h; $fwrite(fbits, "%0d,%0d\n", h, 1579); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1579; $display("  first mismatch node n_1579 (1579) at half cycle %0d", h); end
        end
        if (nd_dbg[1580] !== gold[197][4]) begin
          nerr[1580] = nerr[1580] + 1; eh = eh + 1; if (firsth[1580] < 0) begin firsth[1580] = h; $fwrite(fbits, "%0d,%0d\n", h, 1580); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1580; $display("  first mismatch node  (1580) at half cycle %0d", h); end
        end
        if (nd_dbg[1581] !== gold[197][5]) begin
          nerr[1581] = nerr[1581] + 1; eh = eh + 1; if (firsth[1581] < 0) begin firsth[1581] = h; $fwrite(fbits, "%0d,%0d\n", h, 1581); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1581; $display("  first mismatch node n_1581 (1581) at half cycle %0d", h); end
        end
        if (nd_dbg[1582] !== gold[197][6]) begin
          nerr[1582] = nerr[1582] + 1; eh = eh + 1; if (firsth[1582] < 0) begin firsth[1582] = h; $fwrite(fbits, "%0d,%0d\n", h, 1582); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1582; $display("  first mismatch node op-T2-stack (1582) at half cycle %0d", h); end
        end
        if (nd_dbg[1583] !== gold[197][7]) begin
          nerr[1583] = nerr[1583] + 1; eh = eh + 1; if (firsth[1583] < 0) begin firsth[1583] = h; $fwrite(fbits, "%0d,%0d\n", h, 1583); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1583; $display("  first mismatch node  (1583) at half cycle %0d", h); end
        end
        if (nd_dbg[1584] !== gold[198][0]) begin
          nerr[1584] = nerr[1584] + 1; eh = eh + 1; if (firsth[1584] < 0) begin firsth[1584] = h; $fwrite(fbits, "%0d,%0d\n", h, 1584); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1584; $display("  first mismatch node n_1584 (1584) at half cycle %0d", h); end
        end
        if (nd_dbg[1585] !== gold[198][1]) begin
          nerr[1585] = nerr[1585] + 1; eh = eh + 1; if (firsth[1585] < 0) begin firsth[1585] = h; $fwrite(fbits, "%0d,%0d\n", h, 1585); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1585; $display("  first mismatch node  (1585) at half cycle %0d", h); end
        end
        if (nd_dbg[1586] !== gold[198][2]) begin
          nerr[1586] = nerr[1586] + 1; eh = eh + 1; if (firsth[1586] < 0) begin firsth[1586] = h; $fwrite(fbits, "%0d,%0d\n", h, 1586); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1586; $display("  first mismatch node n_1586 (1586) at half cycle %0d", h); end
        end
        if (nd_dbg[1587] !== gold[198][3]) begin
          nerr[1587] = nerr[1587] + 1; eh = eh + 1; if (firsth[1587] < 0) begin firsth[1587] = h; $fwrite(fbits, "%0d,%0d\n", h, 1587); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1587; $display("  first mismatch node pd3.clearIR (1587) at half cycle %0d", h); end
        end
        if (nd_dbg[1588] !== gold[198][4]) begin
          nerr[1588] = nerr[1588] + 1; eh = eh + 1; if (firsth[1588] < 0) begin firsth[1588] = h; $fwrite(fbits, "%0d,%0d\n", h, 1588); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1588; $display("  first mismatch node  (1588) at half cycle %0d", h); end
        end
        if (nd_dbg[1589] !== gold[198][5]) begin
          nerr[1589] = nerr[1589] + 1; eh = eh + 1; if (firsth[1589] < 0) begin firsth[1589] = h; $fwrite(fbits, "%0d,%0d\n", h, 1589); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1589; $display("  first mismatch node op-T4-jmp (1589) at half cycle %0d", h); end
        end
        if (nd_dbg[1590] !== gold[198][6]) begin
          nerr[1590] = nerr[1590] + 1; eh = eh + 1; if (firsth[1590] < 0) begin firsth[1590] = h; $fwrite(fbits, "%0d,%0d\n", h, 1590); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1590; $display("  first mismatch node n_1590 (1590) at half cycle %0d", h); end
        end
        if (nd_dbg[1592] !== gold[199][0]) begin
          nerr[1592] = nerr[1592] + 1; eh = eh + 1; if (firsth[1592] < 0) begin firsth[1592] = h; $fwrite(fbits, "%0d,%0d\n", h, 1592); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1592; $display("  first mismatch node n_1592 (1592) at half cycle %0d", h); end
        end
        if (nd_dbg[1593] !== gold[199][1]) begin
          nerr[1593] = nerr[1593] + 1; eh = eh + 1; if (firsth[1593] < 0) begin firsth[1593] = h; $fwrite(fbits, "%0d,%0d\n", h, 1593); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1593; $display("  first mismatch node n_1593 (1593) at half cycle %0d", h); end
        end
        if (nd_dbg[1594] !== gold[199][2]) begin
          nerr[1594] = nerr[1594] + 1; eh = eh + 1; if (firsth[1594] < 0) begin firsth[1594] = h; $fwrite(fbits, "%0d,%0d\n", h, 1594); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1594; $display("  first mismatch node n_1594 (1594) at half cycle %0d", h); end
        end
        if (nd_dbg[1595] !== gold[199][3]) begin
          nerr[1595] = nerr[1595] + 1; eh = eh + 1; if (firsth[1595] < 0) begin firsth[1595] = h; $fwrite(fbits, "%0d,%0d\n", h, 1595); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1595; $display("  first mismatch node n_1595 (1595) at half cycle %0d", h); end
        end
        if (nd_dbg[1596] !== gold[199][4]) begin
          nerr[1596] = nerr[1596] + 1; eh = eh + 1; if (firsth[1596] < 0) begin firsth[1596] = h; $fwrite(fbits, "%0d,%0d\n", h, 1596); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1596; $display("  first mismatch node n_1596 (1596) at half cycle %0d", h); end
        end
        if (nd_dbg[1597] !== gold[199][5]) begin
          nerr[1597] = nerr[1597] + 1; eh = eh + 1; if (firsth[1597] < 0) begin firsth[1597] = h; $fwrite(fbits, "%0d,%0d\n", h, 1597); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1597; $display("  first mismatch node idl0 (1597) at half cycle %0d", h); end
        end
        if (nd_dbg[1598] !== gold[199][6]) begin
          nerr[1598] = nerr[1598] + 1; eh = eh + 1; if (firsth[1598] < 0) begin firsth[1598] = h; $fwrite(fbits, "%0d,%0d\n", h, 1598); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1598; $display("  first mismatch node n_1598 (1598) at half cycle %0d", h); end
        end
        if (nd_dbg[1599] !== gold[199][7]) begin
          nerr[1599] = nerr[1599] + 1; eh = eh + 1; if (firsth[1599] < 0) begin firsth[1599] = h; $fwrite(fbits, "%0d,%0d\n", h, 1599); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1599; $display("  first mismatch node n_1599 (1599) at half cycle %0d", h); end
        end
        if (nd_dbg[1600] !== gold[200][0]) begin
          nerr[1600] = nerr[1600] + 1; eh = eh + 1; if (firsth[1600] < 0) begin firsth[1600] = h; $fwrite(fbits, "%0d,%0d\n", h, 1600); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1600; $display("  first mismatch node  (1600) at half cycle %0d", h); end
        end
        if (nd_dbg[1601] !== gold[200][1]) begin
          nerr[1601] = nerr[1601] + 1; eh = eh + 1; if (firsth[1601] < 0) begin firsth[1601] = h; $fwrite(fbits, "%0d,%0d\n", h, 1601); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1601; $display("  first mismatch node op-sty/cpy-mem (1601) at half cycle %0d", h); end
        end
        if (nd_dbg[1602] !== gold[200][2]) begin
          nerr[1602] = nerr[1602] + 1; eh = eh + 1; if (firsth[1602] < 0) begin firsth[1602] = h; $fwrite(fbits, "%0d,%0d\n", h, 1602); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1602; $display("  first mismatch node n_1602 (1602) at half cycle %0d", h); end
        end
        if (nd_dbg[1605] !== gold[200][5]) begin
          nerr[1605] = nerr[1605] + 1; eh = eh + 1; if (firsth[1605] < 0) begin firsth[1605] = h; $fwrite(fbits, "%0d,%0d\n", h, 1605); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1605; $display("  first mismatch node n_1605 (1605) at half cycle %0d", h); end
        end
        if (nd_dbg[1606] !== gold[200][6]) begin
          nerr[1606] = nerr[1606] + 1; eh = eh + 1; if (firsth[1606] < 0) begin firsth[1606] = h; $fwrite(fbits, "%0d,%0d\n", h, 1606); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1606; $display("  first mismatch node n_1606 (1606) at half cycle %0d", h); end
        end
        if (nd_dbg[1608] !== gold[201][0]) begin
          nerr[1608] = nerr[1608] + 1; eh = eh + 1; if (firsth[1608] < 0) begin firsth[1608] = h; $fwrite(fbits, "%0d,%0d\n", h, 1608); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1608; $display("  first mismatch node n_1608 (1608) at half cycle %0d", h); end
        end
        if (nd_dbg[1610] !== gold[201][2]) begin
          nerr[1610] = nerr[1610] + 1; eh = eh + 1; if (firsth[1610] < 0) begin firsth[1610] = h; $fwrite(fbits, "%0d,%0d\n", h, 1610); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1610; $display("  first mismatch node n_1610 (1610) at half cycle %0d", h); end
        end
        if (nd_dbg[1611] !== gold[201][3]) begin
          nerr[1611] = nerr[1611] + 1; eh = eh + 1; if (firsth[1611] < 0) begin firsth[1611] = h; $fwrite(fbits, "%0d,%0d\n", h, 1611); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1611; $display("  first mismatch node pcl7 (1611) at half cycle %0d", h); end
        end
        if (nd_dbg[1612] !== gold[201][4]) begin
          nerr[1612] = nerr[1612] + 1; eh = eh + 1; if (firsth[1612] < 0) begin firsth[1612] = h; $fwrite(fbits, "%0d,%0d\n", h, 1612); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1612; $display("  first mismatch node op-T4-rts (1612) at half cycle %0d", h); end
        end
        if (nd_dbg[1613] !== gold[201][5]) begin
          nerr[1613] = nerr[1613] + 1; eh = eh + 1; if (firsth[1613] < 0) begin firsth[1613] = h; $fwrite(fbits, "%0d,%0d\n", h, 1613); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1613; $display("  first mismatch node n_1613 (1613) at half cycle %0d", h); end
        end
        if (nd_dbg[1614] !== gold[201][6]) begin
          nerr[1614] = nerr[1614] + 1; eh = eh + 1; if (firsth[1614] < 0) begin firsth[1614] = h; $fwrite(fbits, "%0d,%0d\n", h, 1614); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1614; $display("  first mismatch node n_1614 (1614) at half cycle %0d", h); end
        end
        if (nd_dbg[1615] !== gold[201][7]) begin
          nerr[1615] = nerr[1615] + 1; eh = eh + 1; if (firsth[1615] < 0) begin firsth[1615] = h; $fwrite(fbits, "%0d,%0d\n", h, 1615); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1615; $display("  first mismatch node n_1615 (1615) at half cycle %0d", h); end
        end
        if (nd_dbg[1616] !== gold[202][0]) begin
          nerr[1616] = nerr[1616] + 1; eh = eh + 1; if (firsth[1616] < 0) begin firsth[1616] = h; $fwrite(fbits, "%0d,%0d\n", h, 1616); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1616; $display("  first mismatch node n_1616 (1616) at half cycle %0d", h); end
        end
        if (nd_dbg[1618] !== gold[202][2]) begin
          nerr[1618] = nerr[1618] + 1; eh = eh + 1; if (firsth[1618] < 0) begin firsth[1618] = h; $fwrite(fbits, "%0d,%0d\n", h, 1618); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1618; $display("  first mismatch node n_1618 (1618) at half cycle %0d", h); end
        end
        if (nd_dbg[1619] !== gold[202][3]) begin
          nerr[1619] = nerr[1619] + 1; eh = eh + 1; if (firsth[1619] < 0) begin firsth[1619] = h; $fwrite(fbits, "%0d,%0d\n", h, 1619); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1619; $display("  first mismatch node  (1619) at half cycle %0d", h); end
        end
        if (nd_dbg[1621] !== gold[202][5]) begin
          nerr[1621] = nerr[1621] + 1; eh = eh + 1; if (firsth[1621] < 0) begin firsth[1621] = h; $fwrite(fbits, "%0d,%0d\n", h, 1621); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1621; $display("  first mismatch node  (1621) at half cycle %0d", h); end
        end
        if (nd_dbg[1622] !== gold[202][6]) begin
          nerr[1622] = nerr[1622] + 1; eh = eh + 1; if (firsth[1622] < 0) begin firsth[1622] = h; $fwrite(fbits, "%0d,%0d\n", h, 1622); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1622; $display("  first mismatch node pd0.clearIR (1622) at half cycle %0d", h); end
        end
        if (nd_dbg[1623] !== gold[202][7]) begin
          nerr[1623] = nerr[1623] + 1; eh = eh + 1; if (firsth[1623] < 0) begin firsth[1623] = h; $fwrite(fbits, "%0d,%0d\n", h, 1623); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1623; $display("  first mismatch node op-T0-eor (1623) at half cycle %0d", h); end
        end
        if (nd_dbg[1624] !== gold[203][0]) begin
          nerr[1624] = nerr[1624] + 1; eh = eh + 1; if (firsth[1624] < 0) begin firsth[1624] = h; $fwrite(fbits, "%0d,%0d\n", h, 1624); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1624; $display("  first mismatch node n_1624 (1624) at half cycle %0d", h); end
        end
        if (nd_dbg[1625] !== gold[203][1]) begin
          nerr[1625] = nerr[1625] + 1; eh = eh + 1; if (firsth[1625] < 0) begin firsth[1625] = h; $fwrite(fbits, "%0d,%0d\n", h, 1625); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1625; $display("  first mismatch node p6 (1625) at half cycle %0d", h); end
        end
        if (nd_dbg[1626] !== gold[203][2]) begin
          nerr[1626] = nerr[1626] + 1; eh = eh + 1; if (firsth[1626] < 0) begin firsth[1626] = h; $fwrite(fbits, "%0d,%0d\n", h, 1626); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1626; $display("  first mismatch node ir1 (1626) at half cycle %0d", h); end
        end
        if (nd_dbg[1628] !== gold[203][4]) begin
          nerr[1628] = nerr[1628] + 1; eh = eh + 1; if (firsth[1628] < 0) begin firsth[1628] = h; $fwrite(fbits, "%0d,%0d\n", h, 1628); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1628; $display("  first mismatch node #A.B0 (1628) at half cycle %0d", h); end
        end
        if (nd_dbg[1629] !== gold[203][5]) begin
          nerr[1629] = nerr[1629] + 1; eh = eh + 1; if (firsth[1629] < 0) begin firsth[1629] = h; $fwrite(fbits, "%0d,%0d\n", h, 1629); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1629; $display("  first mismatch node  (1629) at half cycle %0d", h); end
        end
        if (nd_dbg[1630] !== gold[203][6]) begin
          nerr[1630] = nerr[1630] + 1; eh = eh + 1; if (firsth[1630] < 0) begin firsth[1630] = h; $fwrite(fbits, "%0d,%0d\n", h, 1630); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1630; $display("  first mismatch node adl5 (1630) at half cycle %0d", h); end
        end
        if (nd_dbg[1631] !== gold[203][7]) begin
          nerr[1631] = nerr[1631] + 1; eh = eh + 1; if (firsth[1631] < 0) begin firsth[1631] = h; $fwrite(fbits, "%0d,%0d\n", h, 1631); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1631; $display("  first mismatch node n_1631 (1631) at half cycle %0d", h); end
        end
        if (nd_dbg[1632] !== gold[204][0]) begin
          nerr[1632] = nerr[1632] + 1; eh = eh + 1; if (firsth[1632] < 0) begin firsth[1632] = h; $fwrite(fbits, "%0d,%0d\n", h, 1632); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1632; $display("  first mismatch node #(A+B)5 (1632) at half cycle %0d", h); end
        end
        if (nd_dbg[1633] !== gold[204][1]) begin
          nerr[1633] = nerr[1633] + 1; eh = eh + 1; if (firsth[1633] < 0) begin firsth[1633] = h; $fwrite(fbits, "%0d,%0d\n", h, 1633); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1633; $display("  first mismatch node n_1633 (1633) at half cycle %0d", h); end
        end
        if (nd_dbg[1634] !== gold[204][2]) begin
          nerr[1634] = nerr[1634] + 1; eh = eh + 1; if (firsth[1634] < 0) begin firsth[1634] = h; $fwrite(fbits, "%0d,%0d\n", h, 1634); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1634; $display("  first mismatch node dor2 (1634) at half cycle %0d", h); end
        end
        if (nd_dbg[1635] !== gold[204][3]) begin
          nerr[1635] = nerr[1635] + 1; eh = eh + 1; if (firsth[1635] < 0) begin firsth[1635] = h; $fwrite(fbits, "%0d,%0d\n", h, 1635); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1635; $display("  first mismatch node n_1635 (1635) at half cycle %0d", h); end
        end
        if (nd_dbg[1636] !== gold[204][4]) begin
          nerr[1636] = nerr[1636] + 1; eh = eh + 1; if (firsth[1636] < 0) begin firsth[1636] = h; $fwrite(fbits, "%0d,%0d\n", h, 1636); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1636; $display("  first mismatch node n_1636 (1636) at half cycle %0d", h); end
        end
        if (nd_dbg[1637] !== gold[204][5]) begin
          nerr[1637] = nerr[1637] + 1; eh = eh + 1; if (firsth[1637] < 0) begin firsth[1637] = h; $fwrite(fbits, "%0d,%0d\n", h, 1637); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1637; $display("  first mismatch node alu2 (1637) at half cycle %0d", h); end
        end
        if (nd_dbg[1638] !== gold[204][6]) begin
          nerr[1638] = nerr[1638] + 1; eh = eh + 1; if (firsth[1638] < 0) begin firsth[1638] = h; $fwrite(fbits, "%0d,%0d\n", h, 1638); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1638; $display("  first mismatch node  (1638) at half cycle %0d", h); end
        end
        if (nd_dbg[1639] !== gold[204][7]) begin
          nerr[1639] = nerr[1639] + 1; eh = eh + 1; if (firsth[1639] < 0) begin firsth[1639] = h; $fwrite(fbits, "%0d,%0d\n", h, 1639); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1639; $display("  first mismatch node n_1639 (1639) at half cycle %0d", h); end
        end
        if (nd_dbg[1640] !== gold[205][0]) begin
          nerr[1640] = nerr[1640] + 1; eh = eh + 1; if (firsth[1640] < 0) begin firsth[1640] = h; $fwrite(fbits, "%0d,%0d\n", h, 1640); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1640; $display("  first mismatch node noty7 (1640) at half cycle %0d", h); end
        end
        if (nd_dbg[1641] !== gold[205][1]) begin
          nerr[1641] = nerr[1641] + 1; eh = eh + 1; if (firsth[1641] < 0) begin firsth[1641] = h; $fwrite(fbits, "%0d,%0d\n", h, 1641); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1641; $display("  first mismatch node n_1641 (1641) at half cycle %0d", h); end
        end
        if (nd_dbg[1642] !== gold[205][2]) begin
          nerr[1642] = nerr[1642] + 1; eh = eh + 1; if (firsth[1642] < 0) begin firsth[1642] = h; $fwrite(fbits, "%0d,%0d\n", h, 1642); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1642; $display("  first mismatch node n_1642 (1642) at half cycle %0d", h); end
        end
        if (nd_dbg[1643] !== gold[205][3]) begin
          nerr[1643] = nerr[1643] + 1; eh = eh + 1; if (firsth[1643] < 0) begin firsth[1643] = h; $fwrite(fbits, "%0d,%0d\n", h, 1643); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1643; $display("  first mismatch node n_1643 (1643) at half cycle %0d", h); end
        end
        if (nd_dbg[1644] !== gold[205][4]) begin
          nerr[1644] = nerr[1644] + 1; eh = eh + 1; if (firsth[1644] < 0) begin firsth[1644] = h; $fwrite(fbits, "%0d,%0d\n", h, 1644); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1644; $display("  first mismatch node n_1644 (1644) at half cycle %0d", h); end
        end
        if (nd_dbg[1646] !== gold[205][6]) begin
          nerr[1646] = nerr[1646] + 1; eh = eh + 1; if (firsth[1646] < 0) begin firsth[1646] = h; $fwrite(fbits, "%0d,%0d\n", h, 1646); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1646; $display("  first mismatch node op-T+-bit (1646) at half cycle %0d", h); end
        end
        if (nd_dbg[1647] !== gold[205][7]) begin
          nerr[1647] = nerr[1647] + 1; eh = eh + 1; if (firsth[1647] < 0) begin firsth[1647] = h; $fwrite(fbits, "%0d,%0d\n", h, 1647); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1647; $display("  first mismatch node pclp7 (1647) at half cycle %0d", h); end
        end
        if (nd_dbg[1649] !== gold[206][1]) begin
          nerr[1649] = nerr[1649] + 1; eh = eh + 1; if (firsth[1649] < 0) begin firsth[1649] = h; $fwrite(fbits, "%0d,%0d\n", h, 1649); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1649; $display("  first mismatch node  (1649) at half cycle %0d", h); end
        end
        if (nd_dbg[1650] !== gold[206][2]) begin
          nerr[1650] = nerr[1650] + 1; eh = eh + 1; if (firsth[1650] < 0) begin firsth[1650] = h; $fwrite(fbits, "%0d,%0d\n", h, 1650); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1650; $display("  first mismatch node n_1650 (1650) at half cycle %0d", h); end
        end
        if (nd_dbg[1651] !== gold[206][3]) begin
          nerr[1651] = nerr[1651] + 1; eh = eh + 1; if (firsth[1651] < 0) begin firsth[1651] = h; $fwrite(fbits, "%0d,%0d\n", h, 1651); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1651; $display("  first mismatch node adh2 (1651) at half cycle %0d", h); end
        end
        if (nd_dbg[1652] !== gold[206][4]) begin
          nerr[1652] = nerr[1652] + 1; eh = eh + 1; if (firsth[1652] < 0) begin firsth[1652] = h; $fwrite(fbits, "%0d,%0d\n", h, 1652); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1652; $display("  first mismatch node pipeUNK30 (1652) at half cycle %0d", h); end
        end
        if (nd_dbg[1654] !== gold[206][6]) begin
          nerr[1654] = nerr[1654] + 1; eh = eh + 1; if (firsth[1654] < 0) begin firsth[1654] = h; $fwrite(fbits, "%0d,%0d\n", h, 1654); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1654; $display("  first mismatch node n_1654 (1654) at half cycle %0d", h); end
        end
        if (nd_dbg[1655] !== gold[206][7]) begin
          nerr[1655] = nerr[1655] + 1; eh = eh + 1; if (firsth[1655] < 0) begin firsth[1655] = h; $fwrite(fbits, "%0d,%0d\n", h, 1655); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1655; $display("  first mismatch node  (1655) at half cycle %0d", h); end
        end
        if (nd_dbg[1656] !== gold[207][0]) begin
          nerr[1656] = nerr[1656] + 1; eh = eh + 1; if (firsth[1656] < 0) begin firsth[1656] = h; $fwrite(fbits, "%0d,%0d\n", h, 1656); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1656; $display("  first mismatch node  (1656) at half cycle %0d", h); end
        end
        if (nd_dbg[1657] !== gold[207][1]) begin
          nerr[1657] = nerr[1657] + 1; eh = eh + 1; if (firsth[1657] < 0) begin firsth[1657] = h; $fwrite(fbits, "%0d,%0d\n", h, 1657); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1657; $display("  first mismatch node n_1657 (1657) at half cycle %0d", h); end
        end
        if (nd_dbg[1658] !== gold[207][2]) begin
          nerr[1658] = nerr[1658] + 1; eh = eh + 1; if (firsth[1658] < 0) begin firsth[1658] = h; $fwrite(fbits, "%0d,%0d\n", h, 1658); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1658; $display("  first mismatch node op-T0-cpx/inx (1658) at half cycle %0d", h); end
        end
        if (nd_dbg[1659] !== gold[207][3]) begin
          nerr[1659] = nerr[1659] + 1; eh = eh + 1; if (firsth[1659] < 0) begin firsth[1659] = h; $fwrite(fbits, "%0d,%0d\n", h, 1659); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1659; $display("  first mismatch node n_1659 (1659) at half cycle %0d", h); end
        end
        if (nd_dbg[1660] !== gold[207][4]) begin
          nerr[1660] = nerr[1660] + 1; eh = eh + 1; if (firsth[1660] < 0) begin firsth[1660] = h; $fwrite(fbits, "%0d,%0d\n", h, 1660); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1660; $display("  first mismatch node n_1660 (1660) at half cycle %0d", h); end
        end
        if (nd_dbg[1662] !== gold[207][6]) begin
          nerr[1662] = nerr[1662] + 1; eh = eh + 1; if (firsth[1662] < 0) begin firsth[1662] = h; $fwrite(fbits, "%0d,%0d\n", h, 1662); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1662; $display("  first mismatch node n_1662 (1662) at half cycle %0d", h); end
        end
        if (nd_dbg[1663] !== gold[207][7]) begin
          nerr[1663] = nerr[1663] + 1; eh = eh + 1; if (firsth[1663] < 0) begin firsth[1663] = h; $fwrite(fbits, "%0d,%0d\n", h, 1663); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1663; $display("  first mismatch node  (1663) at half cycle %0d", h); end
        end
        if (nd_dbg[1664] !== gold[208][0]) begin
          nerr[1664] = nerr[1664] + 1; eh = eh + 1; if (firsth[1664] < 0) begin firsth[1664] = h; $fwrite(fbits, "%0d,%0d\n", h, 1664); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1664; $display("  first mismatch node op-T+-inx (1664) at half cycle %0d", h); end
        end
        if (nd_dbg[1665] !== gold[208][1]) begin
          nerr[1665] = nerr[1665] + 1; eh = eh + 1; if (firsth[1665] < 0) begin firsth[1665] = h; $fwrite(fbits, "%0d,%0d\n", h, 1665); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1665; $display("  first mismatch node op-T+-asl/rol-a (1665) at half cycle %0d", h); end
        end
        if (nd_dbg[1666] !== gold[208][2]) begin
          nerr[1666] = nerr[1666] + 1; eh = eh + 1; if (firsth[1666] < 0) begin firsth[1666] = h; $fwrite(fbits, "%0d,%0d\n", h, 1666); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1666; $display("  first mismatch node dpc16_EORS (1666) at half cycle %0d", h); end
        end
        if (nd_dbg[1667] !== gold[208][3]) begin
          nerr[1667] = nerr[1667] + 1; eh = eh + 1; if (firsth[1667] < 0) begin firsth[1667] = h; $fwrite(fbits, "%0d,%0d\n", h, 1667); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1667; $display("  first mismatch node n_1667 (1667) at half cycle %0d", h); end
        end
        if (nd_dbg[1668] !== gold[208][4]) begin
          nerr[1668] = nerr[1668] + 1; eh = eh + 1; if (firsth[1668] < 0) begin firsth[1668] = h; $fwrite(fbits, "%0d,%0d\n", h, 1668); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1668; $display("  first mismatch node n_1668 (1668) at half cycle %0d", h); end
        end
        if (nd_dbg[1670] !== gold[208][6]) begin
          nerr[1670] = nerr[1670] + 1; eh = eh + 1; if (firsth[1670] < 0) begin firsth[1670] = h; $fwrite(fbits, "%0d,%0d\n", h, 1670); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1670; $display("  first mismatch node pch0 (1670) at half cycle %0d", h); end
        end
        if (nd_dbg[1671] !== gold[208][7]) begin
          nerr[1671] = nerr[1671] + 1; eh = eh + 1; if (firsth[1671] < 0) begin firsth[1671] = h; $fwrite(fbits, "%0d,%0d\n", h, 1671); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1671; $display("  first mismatch node pd2.clearIR (1671) at half cycle %0d", h); end
        end
        if (nd_dbg[1673] !== gold[209][1]) begin
          nerr[1673] = nerr[1673] + 1; eh = eh + 1; if (firsth[1673] < 0) begin firsth[1673] = h; $fwrite(fbits, "%0d,%0d\n", h, 1673); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1673; $display("  first mismatch node n_1673 (1673) at half cycle %0d", h); end
        end
        if (nd_dbg[1674] !== gold[209][2]) begin
          nerr[1674] = nerr[1674] + 1; eh = eh + 1; if (firsth[1674] < 0) begin firsth[1674] = h; $fwrite(fbits, "%0d,%0d\n", h, 1674); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1674; $display("  first mismatch node n_1674 (1674) at half cycle %0d", h); end
        end
        if (nd_dbg[1676] !== gold[209][4]) begin
          nerr[1676] = nerr[1676] + 1; eh = eh + 1; if (firsth[1676] < 0) begin firsth[1676] = h; $fwrite(fbits, "%0d,%0d\n", h, 1676); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1676; $display("  first mismatch node n_1676 (1676) at half cycle %0d", h); end
        end
        if (nd_dbg[1677] !== gold[209][5]) begin
          nerr[1677] = nerr[1677] + 1; eh = eh + 1; if (firsth[1677] < 0) begin firsth[1677] = h; $fwrite(fbits, "%0d,%0d\n", h, 1677); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1677; $display("  first mismatch node n_1677 (1677) at half cycle %0d", h); end
        end
        if (nd_dbg[1679] !== gold[209][7]) begin
          nerr[1679] = nerr[1679] + 1; eh = eh + 1; if (firsth[1679] < 0) begin firsth[1679] = h; $fwrite(fbits, "%0d,%0d\n", h, 1679); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1679; $display("  first mismatch node n_1679 (1679) at half cycle %0d", h); end
        end
        if (nd_dbg[1680] !== gold[210][0]) begin
          nerr[1680] = nerr[1680] + 1; eh = eh + 1; if (firsth[1680] < 0) begin firsth[1680] = h; $fwrite(fbits, "%0d,%0d\n", h, 1680); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1680; $display("  first mismatch node alua3 (1680) at half cycle %0d", h); end
        end
        if (nd_dbg[1682] !== gold[210][2]) begin
          nerr[1682] = nerr[1682] + 1; eh = eh + 1; if (firsth[1682] < 0) begin firsth[1682] = h; $fwrite(fbits, "%0d,%0d\n", h, 1682); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1682; $display("  first mismatch node n_1682 (1682) at half cycle %0d", h); end
        end
        if (nd_dbg[1683] !== gold[210][3]) begin
          nerr[1683] = nerr[1683] + 1; eh = eh + 1; if (firsth[1683] < 0) begin firsth[1683] = h; $fwrite(fbits, "%0d,%0d\n", h, 1683); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1683; $display("  first mismatch node n_1683 (1683) at half cycle %0d", h); end
        end
        if (nd_dbg[1684] !== gold[210][4]) begin
          nerr[1684] = nerr[1684] + 1; eh = eh + 1; if (firsth[1684] < 0) begin firsth[1684] = h; $fwrite(fbits, "%0d,%0d\n", h, 1684); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1684; $display("  first mismatch node n_1684 (1684) at half cycle %0d", h); end
        end
        if (nd_dbg[1686] !== gold[210][6]) begin
          nerr[1686] = nerr[1686] + 1; eh = eh + 1; if (firsth[1686] < 0) begin firsth[1686] = h; $fwrite(fbits, "%0d,%0d\n", h, 1686); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1686; $display("  first mismatch node  (1686) at half cycle %0d", h); end
        end
        if (nd_dbg[1687] !== gold[210][7]) begin
          nerr[1687] = nerr[1687] + 1; eh = eh + 1; if (firsth[1687] < 0) begin firsth[1687] = h; $fwrite(fbits, "%0d,%0d\n", h, 1687); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1687; $display("  first mismatch node n_1687 (1687) at half cycle %0d", h); end
        end
        if (nd_dbg[1688] !== gold[211][0]) begin
          nerr[1688] = nerr[1688] + 1; eh = eh + 1; if (firsth[1688] < 0) begin firsth[1688] = h; $fwrite(fbits, "%0d,%0d\n", h, 1688); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1688; $display("  first mismatch node n_1688 (1688) at half cycle %0d", h); end
        end
        if (nd_dbg[1689] !== gold[211][1]) begin
          nerr[1689] = nerr[1689] + 1; eh = eh + 1; if (firsth[1689] < 0) begin firsth[1689] = h; $fwrite(fbits, "%0d,%0d\n", h, 1689); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1689; $display("  first mismatch node op-EORS (1689) at half cycle %0d", h); end
        end
        if (nd_dbg[1691] !== gold[211][3]) begin
          nerr[1691] = nerr[1691] + 1; eh = eh + 1; if (firsth[1691] < 0) begin firsth[1691] = h; $fwrite(fbits, "%0d,%0d\n", h, 1691); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1691; $display("  first mismatch node #(A+B)2 (1691) at half cycle %0d", h); end
        end
        if (nd_dbg[1692] !== gold[211][4]) begin
          nerr[1692] = nerr[1692] + 1; eh = eh + 1; if (firsth[1692] < 0) begin firsth[1692] = h; $fwrite(fbits, "%0d,%0d\n", h, 1692); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1692; $display("  first mismatch node n_1692 (1692) at half cycle %0d", h); end
        end
        if (nd_dbg[1693] !== gold[211][5]) begin
          nerr[1693] = nerr[1693] + 1; eh = eh + 1; if (firsth[1693] < 0) begin firsth[1693] = h; $fwrite(fbits, "%0d,%0d\n", h, 1693); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1693; $display("  first mismatch node n_1693 (1693) at half cycle %0d", h); end
        end
        if (nd_dbg[1694] !== gold[211][6]) begin
          nerr[1694] = nerr[1694] + 1; eh = eh + 1; if (firsth[1694] < 0) begin firsth[1694] = h; $fwrite(fbits, "%0d,%0d\n", h, 1694); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1694; $display("  first mismatch node n_1694 (1694) at half cycle %0d", h); end
        end
        if (nd_dbg[1696] !== gold[212][0]) begin
          nerr[1696] = nerr[1696] + 1; eh = eh + 1; if (firsth[1696] < 0) begin firsth[1696] = h; $fwrite(fbits, "%0d,%0d\n", h, 1696); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1696; $display("  first mismatch node n_1696 (1696) at half cycle %0d", h); end
        end
        if (nd_dbg[1697] !== gold[212][1]) begin
          nerr[1697] = nerr[1697] + 1; eh = eh + 1; if (firsth[1697] < 0) begin firsth[1697] = h; $fwrite(fbits, "%0d,%0d\n", h, 1697); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1697; $display("  first mismatch node  (1697) at half cycle %0d", h); end
        end
        if (nd_dbg[1698] !== gold[212][2]) begin
          nerr[1698] = nerr[1698] + 1; eh = eh + 1; if (firsth[1698] < 0) begin firsth[1698] = h; $fwrite(fbits, "%0d,%0d\n", h, 1698); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1698; $display("  first mismatch node dpc24_ACSB (1698) at half cycle %0d", h); end
        end
        if (nd_dbg[1699] !== gold[212][3]) begin
          nerr[1699] = nerr[1699] + 1; eh = eh + 1; if (firsth[1699] < 0) begin firsth[1699] = h; $fwrite(fbits, "%0d,%0d\n", h, 1699); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1699; $display("  first mismatch node n_1699 (1699) at half cycle %0d", h); end
        end
        if (nd_dbg[1700] !== gold[212][4]) begin
          nerr[1700] = nerr[1700] + 1; eh = eh + 1; if (firsth[1700] < 0) begin firsth[1700] = h; $fwrite(fbits, "%0d,%0d\n", h, 1700); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1700; $display("  first mismatch node dpc4_SSB (1700) at half cycle %0d", h); end
        end
        if (nd_dbg[1701] !== gold[212][5]) begin
          nerr[1701] = nerr[1701] + 1; eh = eh + 1; if (firsth[1701] < 0) begin firsth[1701] = h; $fwrite(fbits, "%0d,%0d\n", h, 1701); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1701; $display("  first mismatch node  (1701) at half cycle %0d", h); end
        end
        if (nd_dbg[1703] !== gold[212][7]) begin
          nerr[1703] = nerr[1703] + 1; eh = eh + 1; if (firsth[1703] < 0) begin firsth[1703] = h; $fwrite(fbits, "%0d,%0d\n", h, 1703); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1703; $display("  first mismatch node  (1703) at half cycle %0d", h); end
        end
        if (nd_dbg[1704] !== gold[213][0]) begin
          nerr[1704] = nerr[1704] + 1; eh = eh + 1; if (firsth[1704] < 0) begin firsth[1704] = h; $fwrite(fbits, "%0d,%0d\n", h, 1704); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1704; $display("  first mismatch node dpc34_PCLC (1704) at half cycle %0d", h); end
        end
        if (nd_dbg[1705] !== gold[213][1]) begin
          nerr[1705] = nerr[1705] + 1; eh = eh + 1; if (firsth[1705] < 0) begin firsth[1705] = h; $fwrite(fbits, "%0d,%0d\n", h, 1705); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1705; $display("  first mismatch node  (1705) at half cycle %0d", h); end
        end
        if (nd_dbg[1706] !== gold[213][2]) begin
          nerr[1706] = nerr[1706] + 1; eh = eh + 1; if (firsth[1706] < 0) begin firsth[1706] = h; $fwrite(fbits, "%0d,%0d\n", h, 1706); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1706; $display("  first mismatch node n_1706 (1706) at half cycle %0d", h); end
        end
        if (nd_dbg[1708] !== gold[213][4]) begin
          nerr[1708] = nerr[1708] + 1; eh = eh + 1; if (firsth[1708] < 0) begin firsth[1708] = h; $fwrite(fbits, "%0d,%0d\n", h, 1708); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1708; $display("  first mismatch node #op-T3-branch (1708) at half cycle %0d", h); end
        end
        if (nd_dbg[1709] !== gold[213][5]) begin
          nerr[1709] = nerr[1709] + 1; eh = eh + 1; if (firsth[1709] < 0) begin firsth[1709] = h; $fwrite(fbits, "%0d,%0d\n", h, 1709); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1709; $display("  first mismatch node n_1709 (1709) at half cycle %0d", h); end
        end
        if (nd_dbg[1710] !== gold[213][6]) begin
          nerr[1710] = nerr[1710] + 1; eh = eh + 1; if (firsth[1710] < 0) begin firsth[1710] = h; $fwrite(fbits, "%0d,%0d\n", h, 1710); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1710; $display("  first mismatch node op-T+-cpx/cpy-imm/zp (1710) at half cycle %0d", h); end
        end
        if (nd_dbg[1711] !== gold[213][7]) begin
          nerr[1711] = nerr[1711] + 1; eh = eh + 1; if (firsth[1711] < 0) begin firsth[1711] = h; $fwrite(fbits, "%0d,%0d\n", h, 1711); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1711; $display("  first mismatch node  (1711) at half cycle %0d", h); end
        end
        if (nd_dbg[1712] !== gold[214][0]) begin
          nerr[1712] = nerr[1712] + 1; eh = eh + 1; if (firsth[1712] < 0) begin firsth[1712] = h; $fwrite(fbits, "%0d,%0d\n", h, 1712); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1712; $display("  first mismatch node n_1712 (1712) at half cycle %0d", h); end
        end
        if (nd_dbg[1714] !== gold[214][2]) begin
          nerr[1714] = nerr[1714] + 1; eh = eh + 1; if (firsth[1714] < 0) begin firsth[1714] = h; $fwrite(fbits, "%0d,%0d\n", h, 1714); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1714; $display("  first mismatch node n_1714 (1714) at half cycle %0d", h); end
        end
        if (nd_dbg[1715] !== gold[214][3]) begin
          nerr[1715] = nerr[1715] + 1; eh = eh + 1; if (firsth[1715] < 0) begin firsth[1715] = h; $fwrite(fbits, "%0d,%0d\n", h, 1715); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1715; $display("  first mismatch node n_1715 (1715) at half cycle %0d", h); end
        end
        if (nd_dbg[1716] !== gold[214][4]) begin
          nerr[1716] = nerr[1716] + 1; eh = eh + 1; if (firsth[1716] < 0) begin firsth[1716] = h; $fwrite(fbits, "%0d,%0d\n", h, 1716); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1716; $display("  first mismatch node  (1716) at half cycle %0d", h); end
        end
        if (nd_dbg[1717] !== gold[214][5]) begin
          nerr[1717] = nerr[1717] + 1; eh = eh + 1; if (firsth[1717] < 0) begin firsth[1717] = h; $fwrite(fbits, "%0d,%0d\n", h, 1717); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1717; $display("  first mismatch node n_1717 (1717) at half cycle %0d", h); end
        end
        if (nd_dbg[1718] !== gold[214][6]) begin
          nerr[1718] = nerr[1718] + 1; eh = eh + 1; if (firsth[1718] < 0) begin firsth[1718] = h; $fwrite(fbits, "%0d,%0d\n", h, 1718); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1718; $display("  first mismatch node n_1718 (1718) at half cycle %0d", h); end
        end
        if (nd_dbg[1719] !== gold[214][7]) begin
          nerr[1719] = nerr[1719] + 1; eh = eh + 1; if (firsth[1719] < 0) begin firsth[1719] = h; $fwrite(fbits, "%0d,%0d\n", h, 1719); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1719; $display("  first mismatch node  (1719) at half cycle %0d", h); end
        end
        if (nd_dbg[1720] !== gold[215][0]) begin
          nerr[1720] = nerr[1720] + 1; eh = eh + 1; if (firsth[1720] < 0) begin firsth[1720] = h; $fwrite(fbits, "%0d,%0d\n", h, 1720); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1720; $display("  first mismatch node n_1720 (1720) at half cycle %0d", h); end
        end
        if (nd_dbg[1721] !== gold[215][1]) begin
          nerr[1721] = nerr[1721] + 1; eh = eh + 1; if (firsth[1721] < 0) begin firsth[1721] = h; $fwrite(fbits, "%0d,%0d\n", h, 1721); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1721; $display("  first mismatch node op-branch-done (1721) at half cycle %0d", h); end
        end
        if (nd_dbg[1722] !== gold[215][2]) begin
          nerr[1722] = nerr[1722] + 1; eh = eh + 1; if (firsth[1722] < 0) begin firsth[1722] = h; $fwrite(fbits, "%0d,%0d\n", h, 1722); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1722; $display("  first mismatch node pchp0 (1722) at half cycle %0d", h); end
        end
        if (nd_dbg[1723] !== gold[215][3]) begin
          nerr[1723] = nerr[1723] + 1; eh = eh + 1; if (firsth[1723] < 0) begin firsth[1723] = h; $fwrite(fbits, "%0d,%0d\n", h, 1723); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1723; $display("  first mismatch node n_1723 (1723) at half cycle %0d", h); end
        end
        if (nd_dbg[1724] !== gold[215][4]) begin
          nerr[1724] = nerr[1724] + 1; eh = eh + 1; if (firsth[1724] < 0) begin firsth[1724] = h; $fwrite(fbits, "%0d,%0d\n", h, 1724); end;
          errors = errors + 1; if (badnode < 0) begin badnode = 1724; $display("  first mismatch node n_1724 (1724) at half cycle %0d", h); end
        end
        $fwrite(fhalf, "%0d,%0d\n", h, eh);
        $fwrite(fval, "%h\n", nd_dbg);
      end
    end
    $fclose(fhalf); $fclose(fbits); $fclose(fval);
    for (kx = 0; kx < 1725; kx = kx + 1) $fwrite(fnode, "%0d,%0d,%0d\n", kx, nerr[kx], firsth[kx]);
    $fclose(fnode);
    $display("cosim: half_cycles=%0d errors=%0d first_bad_node=%0d", h, errors, badnode);
    nb = 0;
    for (kk = 0; kk < 1725; kk = kk + 1) if (nerr[kk] != 0) nb = nb + 1;
    $display("cosim: nodes_with_errors=%0d of 1725", nb);
    np = 0;
    for (kk = 0; kk < 1725; kk = kk + 1)
      if (nerr[kk] != 0 && np < 25) begin np = np + 1; $display("  node %0d errs=%0d", kk, nerr[kk]); end
    $finish;
  end
endmodule
