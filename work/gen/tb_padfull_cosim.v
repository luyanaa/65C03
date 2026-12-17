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
  reg [7:0] rec [0:884735];
  integer fda, nrec, al, rs, valid;
  reg [255*8:1] fname;
  reg [255*8:1] mname;
  reg [255*8:1] rname;
  integer fd, fdr, b, c, h, errors, badnode, maxrec, done;
  integer e0, ep, ep0, phi2, phase_err, phase_err_p, nphi2, nclean;
  integer fe, fe0, fp, fp0, fullerr, fullphi;
  integer perr[0:25];
  integer perr_all[0:25];
  integer kk, np;
  wire [1724:0] nd_dbg;
  reg load = 0;
  reg [409:0] q_init;
  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),
                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),
                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));
  initial begin
    if (!$value$plusargs("dump=%s", fname)) fname = "out/m2.nodes";
    if (!$value$plusargs("mem=%s", mname)) mname = "gen/pad_mem.hex";
    if (!$value$plusargs("max=%d", maxrec)) maxrec = 0;
    if (!$value$plusargs("align=%d", al)) al = 0;
    if (!$value$plusargs("rtl=%s", rname)) rname = "";
    $readmemh(mname, mem);
    fda = $fopen(fname, "rb");
    nrec = 0; rs = 0;
    while (!rs && nrec < 884736) begin
      c = $fgetc(fda);
      if (c < 0) rs = 1; else begin rec[nrec] = c[7:0]; nrec = nrec + 1; end
    end
    $fclose(fda);
    if (nrec >= 884736) begin
      $display("pad: fatal, dump longer than 4096 records, %0s", fname);
      $finish;
    end
    nrec = nrec / 216;
    fd = $fopen(fname, "rb");
    if (rname != "") fdr = $fopen(rname, "w");
    for (b = 0; b < 216; b = b + 1) begin c = $fgetc(fd); gold[b] = c[7:0]; end
    errors = 0; badnode = -1; h = 0; ep = 0; nphi2 = 0; nclean = 0;
    phase_err = 0; phase_err_p = 0; fullerr = 0; fullphi = 0;
    for (kk = 0; kk < 26; kk = kk + 1) begin perr[kk] = 0; perr_all[kk] = 0; end
    q_init = {gold[215][3], gold[213][2], gold[212][3], gold[211][5], gold[211][4], gold[210][3], gold[210][0], gold[209][7], gold[209][2], gold[209][1], gold[208][6], gold[208][3], gold[207][3], gold[206][4], gold[206][3], gold[205][4], gold[204][7], gold[204][4], gold[204][1], gold[203][6], gold[203][1], gold[203][0], gold[202][0], gold[201][7], gold[201][3], gold[201][0], gold[200][6], gold[200][2], gold[199][6], gold[198][6], gold[198][0], gold[197][5], gold[197][3], gold[197][1], gold[196][6], gold[196][2], gold[196][0], gold[195][5], gold[195][3], gold[194][7], gold[194][3], gold[194][1], gold[193][7], gold[193][1], gold[192][3], gold[192][2], gold[191][5], gold[191][4], gold[191][2], gold[191][1], gold[191][0], gold[190][2], gold[189][2], gold[189][1], gold[188][6], gold[188][4], gold[188][1], gold[187][7], gold[187][5], gold[186][5], gold[185][3], gold[185][0], gold[184][5], gold[184][1], gold[184][0], gold[183][6], gold[183][3], gold[182][0], gold[181][4], gold[181][3], gold[181][2], gold[180][7], gold[180][5], gold[179][6], gold[179][5], gold[179][4], gold[179][3], gold[178][7], gold[178][2], gold[177][2], gold[177][1], gold[176][1], gold[175][6], gold[175][5], gold[175][4], gold[174][3], gold[172][2], gold[171][5], gold[170][5], gold[170][2], gold[170][0], gold[169][7], gold[169][1], gold[167][5], gold[167][2], gold[167][0], gold[165][5], gold[163][3], gold[162][6], gold[162][3], gold[162][2], gold[162][0], gold[161][3], gold[161][0], gold[160][7], gold[160][4], gold[160][3], gold[160][2], gold[159][7], gold[159][6], gold[159][4], gold[159][2], gold[159][0], gold[158][5], gold[158][2], gold[158][0], gold[156][6], gold[156][4], gold[156][1], gold[156][0], gold[155][7], gold[155][2], gold[154][5], gold[154][3], gold[151][4], gold[149][6], gold[148][7], gold[148][5], gold[148][4], gold[147][7], gold[147][1], gold[145][1], gold[145][0], gold[143][7], gold[143][6], gold[143][5], gold[142][3], gold[141][4], gold[141][3], gold[141][0], gold[140][6], gold[140][4], gold[140][1], gold[139][6], gold[139][1], gold[138][4], gold[138][1], gold[138][0], gold[137][7], gold[137][4], gold[137][2], gold[136][4], gold[135][0], gold[134][4], gold[133][7], gold[132][6], gold[132][3], gold[131][1], gold[130][1], gold[129][4], gold[129][0], gold[128][6], gold[127][6], gold[126][0], gold[125][1], gold[124][7], gold[124][2], gold[123][7], gold[122][6], gold[121][7], gold[121][6], gold[121][4], gold[121][0], gold[120][3], gold[120][0], gold[119][5], gold[118][5], gold[118][4], gold[117][4], gold[115][2], gold[114][2], gold[114][0], gold[113][7], gold[113][3], gold[112][7], gold[112][6], gold[112][4], gold[112][3], gold[111][6], gold[111][4], gold[111][3], gold[110][7], gold[110][6], gold[110][1], gold[109][6], gold[109][1], gold[108][5], gold[108][1], gold[108][0], gold[107][7], gold[107][0], gold[106][7], gold[106][6], gold[106][0], gold[104][4], gold[104][3], gold[104][1], gold[103][2], gold[103][1], gold[102][7], gold[102][0], gold[100][7], gold[100][5], gold[99][7], gold[99][6], gold[99][4], gold[99][1], gold[99][0], gold[98][1], gold[97][4], gold[96][0], gold[95][6], gold[95][0], gold[94][7], gold[94][6], gold[94][4], gold[92][6], gold[92][4], gold[92][2], gold[91][1], gold[90][4], gold[90][2], gold[89][4], gold[88][7], gold[88][3], gold[88][2], gold[88][1], gold[87][7], gold[87][2], gold[86][0], gold[85][4], gold[85][3], gold[85][0], gold[84][3], gold[84][0], gold[83][7], gold[83][4], gold[83][2], gold[82][5], gold[82][3], gold[82][0], gold[81][7], gold[81][5], gold[80][4], gold[80][3], gold[80][2], gold[79][3], gold[79][2], gold[79][1], gold[78][3], gold[77][6], gold[77][5], gold[77][3], gold[76][6], gold[76][4], gold[74][7], gold[74][5], gold[73][6], gold[73][1], gold[73][0], gold[72][5], gold[72][4], gold[72][1], gold[71][1], gold[70][2], gold[70][1], gold[69][7], gold[69][5], gold[68][1], gold[67][3], gold[66][2], gold[65][7], gold[65][4], gold[65][1], gold[65][0], gold[64][2], gold[63][7], gold[62][6], gold[61][5], gold[60][3], gold[59][3], gold[57][7], gold[57][4], gold[57][3], gold[57][0], gold[56][7], gold[56][6], gold[56][4], gold[56][1], gold[55][3], gold[53][7], gold[53][6], gold[53][5], gold[53][2], gold[52][0], gold[51][7], gold[51][5], gold[51][0], gold[50][7], gold[50][2], gold[49][7], gold[49][6], gold[49][3], gold[49][2], gold[49][1], gold[48][3], gold[47][5], gold[47][4], gold[47][1], gold[46][5], gold[45][7], gold[45][4], gold[45][2], gold[44][7], gold[44][5], gold[44][4], gold[44][1], gold[43][5], gold[43][4], gold[43][2], gold[42][7], gold[42][3], gold[42][2], gold[41][2], gold[40][3], gold[40][2], gold[39][4], gold[39][3], gold[38][6], gold[38][0], gold[37][2], gold[37][1], gold[36][6], gold[36][4], gold[36][1], gold[33][2], gold[31][2], gold[30][6], gold[29][5], gold[28][6], gold[28][2], gold[27][7], gold[27][6], gold[26][7], gold[26][6], gold[26][2], gold[25][5], gold[25][3], gold[25][2], gold[24][7], gold[24][5], gold[23][6], gold[22][7], gold[21][3], gold[21][2], gold[20][6], gold[20][4], gold[19][6], gold[19][1], gold[18][7], gold[18][6], gold[18][3], gold[17][4], gold[17][2], gold[17][1], gold[16][7], gold[15][1], gold[14][4], gold[13][3], gold[13][2], gold[12][5], gold[12][4], gold[11][7], gold[11][6], gold[11][4], gold[11][0], gold[10][6], gold[9][2], gold[9][1], gold[8][5], gold[8][2], gold[7][0], gold[6][7], gold[6][4], gold[6][2], gold[6][1], gold[5][7], gold[5][5], gold[5][3], gold[5][2], gold[4][5], gold[4][0], gold[3][4], gold[3][0], gold[2][2], gold[1][5], gold[1][4], gold[1][1], gold[0][7], gold[0][2]};
    load = 1; clk = 1; #1 clk = 0; #1; load = 0;
    rst = 0; din = 8'h00;
    if (rname != "") $fwrite(fdr, "# pad_cosim v1 phi2=421 phi1=710 full=1 align=%0d cols=h phi2 cp1 nerr_all nerr_phi2 nerr_full_all nerr_full_phi2 bits=ab0..ab15,db0..db7,rw,sync\n", al);
    $display("pad_cosim: dump=%0s mem=%0s contract=26 phi2node=421 align=%0d", fname, mname, al);
    done = 0;
    while (!done && (maxrec == 0 || h < maxrec) && (h + al < nrec)) begin
      for (b = 0; b < 216; b = b + 1)
        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end
      if (!done) begin
        h = h + 1;
        if (we) din = mem[ab]; else mem[ab] = dout;
        resid_in = {bytes[214][1], bytes[213][3], bytes[212][6], bytes[211][7], bytes[211][2], bytes[210][5], bytes[210][1], bytes[209][6], bytes[209][3], bytes[208][5], bytes[207][5], bytes[206][5], bytes[206][0], bytes[205][5], bytes[203][3], bytes[202][4], bytes[202][1], bytes[201][1], bytes[200][7], bytes[200][4], bytes[200][3], bytes[196][4], bytes[194][4], bytes[193][6], bytes[193][2], bytes[192][1], bytes[191][7], bytes[190][7], bytes[189][4], bytes[189][3], bytes[188][5], bytes[187][2], bytes[186][2], bytes[186][1], bytes[185][5], bytes[180][2], bytes[179][0], bytes[178][0], bytes[176][3], bytes[175][3], bytes[174][5], bytes[173][6], bytes[173][4], bytes[173][3], bytes[169][2], bytes[168][7], bytes[166][5], bytes[166][4], bytes[166][2], bytes[165][6], bytes[165][1], bytes[163][6], bytes[162][4], bytes[160][0], bytes[154][2], bytes[152][5], bytes[152][0], bytes[147][0], bytes[145][7], bytes[145][2], bytes[144][6], bytes[143][4], bytes[143][3], bytes[142][6], bytes[142][0], bytes[140][3], bytes[137][6], bytes[136][7], bytes[134][6], bytes[133][0], bytes[132][5], bytes[131][5], bytes[131][3], bytes[128][5], bytes[128][3], bytes[127][4], bytes[126][6], bytes[126][5], bytes[126][4], bytes[126][3], bytes[125][0], bytes[124][1], bytes[123][5], bytes[122][2], bytes[122][1], bytes[121][2], bytes[119][3], bytes[117][6], bytes[117][3], bytes[115][7], bytes[115][4], bytes[112][1], bytes[111][5], bytes[108][4], bytes[108][2], bytes[107][2], bytes[105][3], bytes[104][0], bytes[103][5], bytes[103][4], bytes[102][4], bytes[101][6], bytes[100][6], bytes[100][2], bytes[97][1], bytes[94][0], bytes[93][7], bytes[93][1], bytes[92][1], bytes[91][6], bytes[90][7], bytes[89][7], bytes[88][0], bytes[87][1], bytes[85][5], bytes[82][7], bytes[81][0], bytes[76][7], bytes[76][2], bytes[75][1], bytes[74][6], bytes[74][4], bytes[73][7], bytes[73][5], bytes[72][0], bytes[71][5], bytes[70][0], bytes[69][2], bytes[68][3], bytes[67][5], bytes[67][1], bytes[67][0], bytes[66][1], bytes[65][6], bytes[64][0], bytes[63][5], bytes[63][4], bytes[62][2], bytes[61][7], bytes[59][5], bytes[58][5], bytes[56][0], bytes[54][1], bytes[52][2], bytes[50][6], bytes[50][5], bytes[46][7], bytes[46][1], bytes[45][1], bytes[45][0], bytes[39][1], bytes[38][1], bytes[37][0], bytes[34][5], bytes[34][4], bytes[33][1], bytes[29][3], bytes[23][5], bytes[23][2], bytes[23][1], bytes[22][5], bytes[20][5], bytes[20][2], bytes[17][0], bytes[15][6], bytes[14][7], bytes[14][3], bytes[14][2], bytes[14][0], bytes[12][3], bytes[12][2], bytes[12][0], bytes[10][7], bytes[10][5], bytes[10][1], bytes[8][4], bytes[8][0], bytes[6][6], bytes[6][3], bytes[5][4], bytes[5][0], bytes[1][7], bytes[0][1]};
        clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;
        valid = (h + al >= 0) && (h + al < nrec);
        if (valid) begin
          for (b = 0; b < 216; b = b + 1) gold[b] = rec[(h + al)*216 + b];
        phi2 = nd_dbg[421];
        e0 = errors; ep0 = ep;
        fe0 = fullerr; fp0 = fullphi;
        if (nd_dbg[268] !== gold[33][4]) begin
          errors = errors + 1; perr_all[0] = perr_all[0] + 1;
          if (phi2) begin ep = ep + 1; perr[0] = perr[0] + 1; end
          if (badnode < 0 && phi2) begin badnode = 0;
            $display("  first contract mismatch: ab0 (node 268) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[268], gold[33][4], nd_dbg[1156]);
          end
        end
        if (nd_dbg[451] !== gold[56][3]) begin
          errors = errors + 1; perr_all[1] = perr_all[1] + 1;
          if (phi2) begin ep = ep + 1; perr[1] = perr[1] + 1; end
          if (badnode < 0 && phi2) begin badnode = 1;
            $display("  first contract mismatch: ab1 (node 451) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[451], gold[56][3], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1340] !== gold[167][4]) begin
          errors = errors + 1; perr_all[2] = perr_all[2] + 1;
          if (phi2) begin ep = ep + 1; perr[2] = perr[2] + 1; end
          if (badnode < 0 && phi2) begin badnode = 2;
            $display("  first contract mismatch: ab2 (node 1340) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1340], gold[167][4], nd_dbg[1156]);
          end
        end
        if (nd_dbg[211] !== gold[26][3]) begin
          errors = errors + 1; perr_all[3] = perr_all[3] + 1;
          if (phi2) begin ep = ep + 1; perr[3] = perr[3] + 1; end
          if (badnode < 0 && phi2) begin badnode = 3;
            $display("  first contract mismatch: ab3 (node 211) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[211], gold[26][3], nd_dbg[1156]);
          end
        end
        if (nd_dbg[435] !== gold[54][3]) begin
          errors = errors + 1; perr_all[4] = perr_all[4] + 1;
          if (phi2) begin ep = ep + 1; perr[4] = perr[4] + 1; end
          if (badnode < 0 && phi2) begin badnode = 4;
            $display("  first contract mismatch: ab4 (node 435) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[435], gold[54][3], nd_dbg[1156]);
          end
        end
        if (nd_dbg[736] !== gold[92][0]) begin
          errors = errors + 1; perr_all[5] = perr_all[5] + 1;
          if (phi2) begin ep = ep + 1; perr[5] = perr[5] + 1; end
          if (badnode < 0 && phi2) begin badnode = 5;
            $display("  first contract mismatch: ab5 (node 736) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[736], gold[92][0], nd_dbg[1156]);
          end
        end
        if (nd_dbg[887] !== gold[110][7]) begin
          errors = errors + 1; perr_all[6] = perr_all[6] + 1;
          if (phi2) begin ep = ep + 1; perr[6] = perr[6] + 1; end
          if (badnode < 0 && phi2) begin badnode = 6;
            $display("  first contract mismatch: ab6 (node 887) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[887], gold[110][7], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1493] !== gold[186][5]) begin
          errors = errors + 1; perr_all[7] = perr_all[7] + 1;
          if (phi2) begin ep = ep + 1; perr[7] = perr[7] + 1; end
          if (badnode < 0 && phi2) begin badnode = 7;
            $display("  first contract mismatch: ab7 (node 1493) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1493], gold[186][5], nd_dbg[1156]);
          end
        end
        if (nd_dbg[230] !== gold[28][6]) begin
          errors = errors + 1; perr_all[8] = perr_all[8] + 1;
          if (phi2) begin ep = ep + 1; perr[8] = perr[8] + 1; end
          if (badnode < 0 && phi2) begin badnode = 8;
            $display("  first contract mismatch: ab8 (node 230) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[230], gold[28][6], nd_dbg[1156]);
          end
        end
        if (nd_dbg[148] !== gold[18][4]) begin
          errors = errors + 1; perr_all[9] = perr_all[9] + 1;
          if (phi2) begin ep = ep + 1; perr[9] = perr[9] + 1; end
          if (badnode < 0 && phi2) begin badnode = 9;
            $display("  first contract mismatch: ab9 (node 148) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[148], gold[18][4], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1443] !== gold[180][3]) begin
          errors = errors + 1; perr_all[10] = perr_all[10] + 1;
          if (phi2) begin ep = ep + 1; perr[10] = perr[10] + 1; end
          if (badnode < 0 && phi2) begin badnode = 10;
            $display("  first contract mismatch: ab10 (node 1443) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1443], gold[180][3], nd_dbg[1156]);
          end
        end
        if (nd_dbg[399] !== gold[49][7]) begin
          errors = errors + 1; perr_all[11] = perr_all[11] + 1;
          if (phi2) begin ep = ep + 1; perr[11] = perr[11] + 1; end
          if (badnode < 0 && phi2) begin badnode = 11;
            $display("  first contract mismatch: ab11 (node 399) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[399], gold[49][7], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1237] !== gold[154][5]) begin
          errors = errors + 1; perr_all[12] = perr_all[12] + 1;
          if (phi2) begin ep = ep + 1; perr[12] = perr[12] + 1; end
          if (badnode < 0 && phi2) begin badnode = 12;
            $display("  first contract mismatch: ab12 (node 1237) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1237], gold[154][5], nd_dbg[1156]);
          end
        end
        if (nd_dbg[349] !== gold[43][5]) begin
          errors = errors + 1; perr_all[13] = perr_all[13] + 1;
          if (phi2) begin ep = ep + 1; perr[13] = perr[13] + 1; end
          if (badnode < 0 && phi2) begin badnode = 13;
            $display("  first contract mismatch: ab13 (node 349) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[349], gold[43][5], nd_dbg[1156]);
          end
        end
        if (nd_dbg[672] !== gold[84][0]) begin
          errors = errors + 1; perr_all[14] = perr_all[14] + 1;
          if (phi2) begin ep = ep + 1; perr[14] = perr[14] + 1; end
          if (badnode < 0 && phi2) begin badnode = 14;
            $display("  first contract mismatch: ab14 (node 672) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[672], gold[84][0], nd_dbg[1156]);
          end
        end
        if (nd_dbg[195] !== gold[24][3]) begin
          errors = errors + 1; perr_all[15] = perr_all[15] + 1;
          if (phi2) begin ep = ep + 1; perr[15] = perr[15] + 1; end
          if (badnode < 0 && phi2) begin badnode = 15;
            $display("  first contract mismatch: ab15 (node 195) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[195], gold[24][3], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1005] !== gold[125][5]) begin
          errors = errors + 1; perr_all[16] = perr_all[16] + 1;
          if (phi2) begin ep = ep + 1; perr[16] = perr[16] + 1; end
          if (badnode < 0 && phi2) begin badnode = 16;
            $display("  first contract mismatch: db0 (node 1005) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1005], gold[125][5], nd_dbg[1156]);
          end
        end
        if (nd_dbg[82] !== gold[10][2]) begin
          errors = errors + 1; perr_all[17] = perr_all[17] + 1;
          if (phi2) begin ep = ep + 1; perr[17] = perr[17] + 1; end
          if (badnode < 0 && phi2) begin badnode = 17;
            $display("  first contract mismatch: db1 (node 82) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[82], gold[10][2], nd_dbg[1156]);
          end
        end
        if (nd_dbg[945] !== gold[118][1]) begin
          errors = errors + 1; perr_all[18] = perr_all[18] + 1;
          if (phi2) begin ep = ep + 1; perr[18] = perr[18] + 1; end
          if (badnode < 0 && phi2) begin badnode = 18;
            $display("  first contract mismatch: db2 (node 945) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[945], gold[118][1], nd_dbg[1156]);
          end
        end
        if (nd_dbg[650] !== gold[81][2]) begin
          errors = errors + 1; perr_all[19] = perr_all[19] + 1;
          if (phi2) begin ep = ep + 1; perr[19] = perr[19] + 1; end
          if (badnode < 0 && phi2) begin badnode = 19;
            $display("  first contract mismatch: db3 (node 650) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[650], gold[81][2], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1393] !== gold[174][1]) begin
          errors = errors + 1; perr_all[20] = perr_all[20] + 1;
          if (phi2) begin ep = ep + 1; perr[20] = perr[20] + 1; end
          if (badnode < 0 && phi2) begin badnode = 20;
            $display("  first contract mismatch: db4 (node 1393) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1393], gold[174][1], nd_dbg[1156]);
          end
        end
        if (nd_dbg[175] !== gold[21][7]) begin
          errors = errors + 1; perr_all[21] = perr_all[21] + 1;
          if (phi2) begin ep = ep + 1; perr[21] = perr[21] + 1; end
          if (badnode < 0 && phi2) begin badnode = 21;
            $display("  first contract mismatch: db5 (node 175) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[175], gold[21][7], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1591] !== gold[198][7]) begin
          errors = errors + 1; perr_all[22] = perr_all[22] + 1;
          if (phi2) begin ep = ep + 1; perr[22] = perr[22] + 1; end
          if (badnode < 0 && phi2) begin badnode = 22;
            $display("  first contract mismatch: db6 (node 1591) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1591], gold[198][7], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1349] !== gold[168][5]) begin
          errors = errors + 1; perr_all[23] = perr_all[23] + 1;
          if (phi2) begin ep = ep + 1; perr[23] = perr[23] + 1; end
          if (badnode < 0 && phi2) begin badnode = 23;
            $display("  first contract mismatch: db7 (node 1349) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1349], gold[168][5], nd_dbg[1156]);
          end
        end
        if (nd_dbg[1156] !== gold[144][4]) begin
          errors = errors + 1; perr_all[24] = perr_all[24] + 1;
          if (phi2) begin ep = ep + 1; perr[24] = perr[24] + 1; end
          if (badnode < 0 && phi2) begin badnode = 24;
            $display("  first contract mismatch: rw (node 1156) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[1156], gold[144][4], nd_dbg[1156]);
          end
        end
        if (nd_dbg[539] !== gold[67][3]) begin
          errors = errors + 1; perr_all[25] = perr_all[25] + 1;
          if (phi2) begin ep = ep + 1; perr[25] = perr[25] + 1; end
          if (badnode < 0 && phi2) begin badnode = 25;
            $display("  first contract mismatch: sync (node 539) half=%0d model=%b trace=%b rw=%b", h, nd_dbg[539], gold[67][3], nd_dbg[1156]);
          end
        end
        if (nd_dbg[421] !== gold[52][5]) begin
          phase_err = phase_err + 1; if (phi2) phase_err_p = phase_err_p + 1;
        end
        if (phi2) begin nphi2 = nphi2 + 1; if (ep == ep0) nclean = nclean + 1; end
        if (nd_dbg[0] !== gold[0][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[2] !== gold[0][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[3] !== gold[0][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[4] !== gold[0][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[5] !== gold[0][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[6] !== gold[0][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[7] !== gold[0][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[8] !== gold[1][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[9] !== gold[1][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[10] !== gold[1][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[11] !== gold[1][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[12] !== gold[1][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[13] !== gold[1][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[14] !== gold[1][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[16] !== gold[2][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[17] !== gold[2][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[18] !== gold[2][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[19] !== gold[2][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[20] !== gold[2][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[21] !== gold[2][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[22] !== gold[2][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[23] !== gold[2][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[24] !== gold[3][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[25] !== gold[3][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[26] !== gold[3][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[27] !== gold[3][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[28] !== gold[3][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[29] !== gold[3][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[30] !== gold[3][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[31] !== gold[3][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[32] !== gold[4][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[33] !== gold[4][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[34] !== gold[4][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[35] !== gold[4][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[36] !== gold[4][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[37] !== gold[4][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[38] !== gold[4][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[39] !== gold[4][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[41] !== gold[5][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[42] !== gold[5][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[43] !== gold[5][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[45] !== gold[5][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[46] !== gold[5][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[47] !== gold[5][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[48] !== gold[6][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[49] !== gold[6][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[50] !== gold[6][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[52] !== gold[6][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[53] !== gold[6][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[55] !== gold[6][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[56] !== gold[7][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[57] !== gold[7][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[58] !== gold[7][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[59] !== gold[7][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[60] !== gold[7][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[61] !== gold[7][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[62] !== gold[7][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[63] !== gold[7][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[65] !== gold[8][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[66] !== gold[8][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[67] !== gold[8][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[69] !== gold[8][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[70] !== gold[8][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[71] !== gold[8][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[72] !== gold[9][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[73] !== gold[9][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[74] !== gold[9][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[75] !== gold[9][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[76] !== gold[9][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[77] !== gold[9][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[78] !== gold[9][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[79] !== gold[9][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[80] !== gold[10][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[83] !== gold[10][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[84] !== gold[10][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[86] !== gold[10][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[88] !== gold[11][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[89] !== gold[11][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[90] !== gold[11][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[91] !== gold[11][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[92] !== gold[11][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[93] !== gold[11][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[94] !== gold[11][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[95] !== gold[11][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[97] !== gold[12][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[100] !== gold[12][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[101] !== gold[12][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[102] !== gold[12][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[104] !== gold[13][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[105] !== gold[13][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[106] !== gold[13][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[107] !== gold[13][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[108] !== gold[13][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[109] !== gold[13][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[110] !== gold[13][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[111] !== gold[13][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[113] !== gold[14][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[116] !== gold[14][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[117] !== gold[14][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[118] !== gold[14][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[120] !== gold[15][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[121] !== gold[15][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[122] !== gold[15][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[123] !== gold[15][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[124] !== gold[15][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[125] !== gold[15][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[127] !== gold[15][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[128] !== gold[16][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[129] !== gold[16][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[130] !== gold[16][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[131] !== gold[16][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[132] !== gold[16][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[133] !== gold[16][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[134] !== gold[16][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[135] !== gold[16][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[137] !== gold[17][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[138] !== gold[17][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[139] !== gold[17][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[140] !== gold[17][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[141] !== gold[17][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[142] !== gold[17][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[143] !== gold[17][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[144] !== gold[18][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[145] !== gold[18][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[146] !== gold[18][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[147] !== gold[18][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[148] !== gold[18][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[149] !== gold[18][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[150] !== gold[18][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[151] !== gold[18][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[152] !== gold[19][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[153] !== gold[19][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[154] !== gold[19][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[155] !== gold[19][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[156] !== gold[19][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[157] !== gold[19][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[158] !== gold[19][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[160] !== gold[20][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[161] !== gold[20][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[163] !== gold[20][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[164] !== gold[20][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[166] !== gold[20][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[167] !== gold[20][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[168] !== gold[21][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[169] !== gold[21][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[170] !== gold[21][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[171] !== gold[21][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[172] !== gold[21][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[173] !== gold[21][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[174] !== gold[21][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[176] !== gold[22][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[177] !== gold[22][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[178] !== gold[22][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[179] !== gold[22][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[180] !== gold[22][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[182] !== gold[22][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[183] !== gold[22][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[184] !== gold[23][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[187] !== gold[23][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[188] !== gold[23][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[190] !== gold[23][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[191] !== gold[23][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[192] !== gold[24][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[193] !== gold[24][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[194] !== gold[24][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[195] !== gold[24][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[196] !== gold[24][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[197] !== gold[24][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[198] !== gold[24][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[199] !== gold[24][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[200] !== gold[25][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[201] !== gold[25][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[202] !== gold[25][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[203] !== gold[25][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[204] !== gold[25][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[205] !== gold[25][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[206] !== gold[25][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[207] !== gold[25][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[208] !== gold[26][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[209] !== gold[26][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[210] !== gold[26][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[211] !== gold[26][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[212] !== gold[26][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[213] !== gold[26][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[214] !== gold[26][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[215] !== gold[26][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[216] !== gold[27][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[217] !== gold[27][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[218] !== gold[27][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[219] !== gold[27][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[220] !== gold[27][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[221] !== gold[27][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[222] !== gold[27][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[223] !== gold[27][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[224] !== gold[28][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[225] !== gold[28][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[226] !== gold[28][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[227] !== gold[28][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[228] !== gold[28][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[229] !== gold[28][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[230] !== gold[28][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[231] !== gold[28][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[232] !== gold[29][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[233] !== gold[29][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[234] !== gold[29][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[236] !== gold[29][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[237] !== gold[29][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[238] !== gold[29][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[239] !== gold[29][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[240] !== gold[30][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[241] !== gold[30][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[242] !== gold[30][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[243] !== gold[30][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[244] !== gold[30][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[245] !== gold[30][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[246] !== gold[30][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[247] !== gold[30][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[248] !== gold[31][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[249] !== gold[31][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[250] !== gold[31][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[251] !== gold[31][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[252] !== gold[31][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[253] !== gold[31][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[254] !== gold[31][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[255] !== gold[31][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[256] !== gold[32][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[257] !== gold[32][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[258] !== gold[32][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[259] !== gold[32][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[260] !== gold[32][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[261] !== gold[32][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[262] !== gold[32][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[263] !== gold[32][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[264] !== gold[33][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[266] !== gold[33][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[267] !== gold[33][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[268] !== gold[33][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[269] !== gold[33][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[270] !== gold[33][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[271] !== gold[33][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[272] !== gold[34][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[273] !== gold[34][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[274] !== gold[34][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[275] !== gold[34][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[278] !== gold[34][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[279] !== gold[34][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[280] !== gold[35][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[281] !== gold[35][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[282] !== gold[35][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[283] !== gold[35][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[284] !== gold[35][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[285] !== gold[35][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[286] !== gold[35][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[287] !== gold[35][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[288] !== gold[36][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[289] !== gold[36][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[290] !== gold[36][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[291] !== gold[36][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[292] !== gold[36][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[293] !== gold[36][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[294] !== gold[36][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[295] !== gold[36][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[297] !== gold[37][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[298] !== gold[37][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[299] !== gold[37][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[300] !== gold[37][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[301] !== gold[37][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[302] !== gold[37][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[303] !== gold[37][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[304] !== gold[38][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[306] !== gold[38][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[307] !== gold[38][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[308] !== gold[38][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[309] !== gold[38][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[310] !== gold[38][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[311] !== gold[38][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[312] !== gold[39][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[314] !== gold[39][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[315] !== gold[39][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[316] !== gold[39][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[317] !== gold[39][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[318] !== gold[39][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[319] !== gold[39][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[320] !== gold[40][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[321] !== gold[40][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[322] !== gold[40][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[323] !== gold[40][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[324] !== gold[40][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[325] !== gold[40][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[326] !== gold[40][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[327] !== gold[40][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[328] !== gold[41][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[329] !== gold[41][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[330] !== gold[41][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[331] !== gold[41][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[332] !== gold[41][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[333] !== gold[41][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[334] !== gold[41][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[335] !== gold[41][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[336] !== gold[42][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[337] !== gold[42][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[338] !== gold[42][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[339] !== gold[42][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[340] !== gold[42][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[341] !== gold[42][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[342] !== gold[42][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[343] !== gold[42][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[344] !== gold[43][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[345] !== gold[43][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[346] !== gold[43][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[347] !== gold[43][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[348] !== gold[43][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[349] !== gold[43][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[350] !== gold[43][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[351] !== gold[43][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[352] !== gold[44][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[353] !== gold[44][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[354] !== gold[44][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[355] !== gold[44][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[356] !== gold[44][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[357] !== gold[44][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[358] !== gold[44][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[359] !== gold[44][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[362] !== gold[45][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[363] !== gold[45][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[364] !== gold[45][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[365] !== gold[45][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[366] !== gold[45][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[367] !== gold[45][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[368] !== gold[46][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[370] !== gold[46][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[371] !== gold[46][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[372] !== gold[46][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[373] !== gold[46][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[374] !== gold[46][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[376] !== gold[47][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[377] !== gold[47][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[378] !== gold[47][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[379] !== gold[47][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[380] !== gold[47][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[381] !== gold[47][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[382] !== gold[47][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[383] !== gold[47][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[384] !== gold[48][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[385] !== gold[48][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[386] !== gold[48][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[387] !== gold[48][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[388] !== gold[48][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[389] !== gold[48][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[390] !== gold[48][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[391] !== gold[48][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[392] !== gold[49][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[393] !== gold[49][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[394] !== gold[49][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[395] !== gold[49][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[396] !== gold[49][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[397] !== gold[49][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[398] !== gold[49][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[399] !== gold[49][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[400] !== gold[50][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[401] !== gold[50][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[402] !== gold[50][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[403] !== gold[50][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[404] !== gold[50][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[407] !== gold[50][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[408] !== gold[51][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[409] !== gold[51][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[410] !== gold[51][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[411] !== gold[51][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[412] !== gold[51][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[413] !== gold[51][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[414] !== gold[51][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[415] !== gold[51][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[416] !== gold[52][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[417] !== gold[52][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[419] !== gold[52][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[420] !== gold[52][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[421] !== gold[52][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[422] !== gold[52][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[423] !== gold[52][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[424] !== gold[53][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[425] !== gold[53][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[426] !== gold[53][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[427] !== gold[53][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[428] !== gold[53][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[429] !== gold[53][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[430] !== gold[53][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[431] !== gold[53][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[432] !== gold[54][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[434] !== gold[54][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[435] !== gold[54][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[436] !== gold[54][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[437] !== gold[54][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[438] !== gold[54][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[439] !== gold[54][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[440] !== gold[55][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[441] !== gold[55][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[442] !== gold[55][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[443] !== gold[55][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[444] !== gold[55][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[445] !== gold[55][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[446] !== gold[55][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[447] !== gold[55][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[449] !== gold[56][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[450] !== gold[56][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[451] !== gold[56][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[452] !== gold[56][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[453] !== gold[56][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[454] !== gold[56][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[455] !== gold[56][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[456] !== gold[57][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[457] !== gold[57][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[458] !== gold[57][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[459] !== gold[57][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[460] !== gold[57][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[461] !== gold[57][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[462] !== gold[57][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[463] !== gold[57][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[464] !== gold[58][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[465] !== gold[58][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[466] !== gold[58][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[467] !== gold[58][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[468] !== gold[58][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[470] !== gold[58][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[471] !== gold[58][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[472] !== gold[59][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[473] !== gold[59][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[474] !== gold[59][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[475] !== gold[59][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[476] !== gold[59][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[478] !== gold[59][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[479] !== gold[59][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[480] !== gold[60][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[481] !== gold[60][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[482] !== gold[60][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[483] !== gold[60][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[484] !== gold[60][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[485] !== gold[60][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[486] !== gold[60][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[487] !== gold[60][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[488] !== gold[61][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[489] !== gold[61][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[490] !== gold[61][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[491] !== gold[61][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[492] !== gold[61][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[493] !== gold[61][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[494] !== gold[61][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[496] !== gold[62][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[497] !== gold[62][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[499] !== gold[62][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[500] !== gold[62][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[501] !== gold[62][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[502] !== gold[62][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[503] !== gold[62][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[504] !== gold[63][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[505] !== gold[63][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[506] !== gold[63][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[507] !== gold[63][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[510] !== gold[63][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[511] !== gold[63][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[513] !== gold[64][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[514] !== gold[64][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[515] !== gold[64][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[516] !== gold[64][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[517] !== gold[64][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[518] !== gold[64][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[519] !== gold[64][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[520] !== gold[65][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[521] !== gold[65][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[522] !== gold[65][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[523] !== gold[65][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[524] !== gold[65][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[525] !== gold[65][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[527] !== gold[65][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[528] !== gold[66][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[530] !== gold[66][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[531] !== gold[66][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[532] !== gold[66][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[533] !== gold[66][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[534] !== gold[66][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[535] !== gold[66][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[538] !== gold[67][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[539] !== gold[67][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[540] !== gold[67][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[542] !== gold[67][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[543] !== gold[67][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[544] !== gold[68][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[545] !== gold[68][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[546] !== gold[68][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[548] !== gold[68][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[549] !== gold[68][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[550] !== gold[68][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[551] !== gold[68][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[552] !== gold[69][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[553] !== gold[69][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[555] !== gold[69][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[556] !== gold[69][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[557] !== gold[69][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[559] !== gold[69][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[561] !== gold[70][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[562] !== gold[70][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[563] !== gold[70][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[564] !== gold[70][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[565] !== gold[70][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[566] !== gold[70][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[567] !== gold[70][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[568] !== gold[71][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[569] !== gold[71][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[570] !== gold[71][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[571] !== gold[71][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[572] !== gold[71][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[574] !== gold[71][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[575] !== gold[71][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[577] !== gold[72][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[578] !== gold[72][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[579] !== gold[72][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[580] !== gold[72][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[581] !== gold[72][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[582] !== gold[72][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[583] !== gold[72][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[584] !== gold[73][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[585] !== gold[73][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[586] !== gold[73][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[587] !== gold[73][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[588] !== gold[73][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[590] !== gold[73][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[592] !== gold[74][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[593] !== gold[74][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[594] !== gold[74][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[595] !== gold[74][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[597] !== gold[74][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[599] !== gold[74][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[600] !== gold[75][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[602] !== gold[75][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[603] !== gold[75][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[604] !== gold[75][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[605] !== gold[75][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[606] !== gold[75][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[607] !== gold[75][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[608] !== gold[76][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[609] !== gold[76][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[611] !== gold[76][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[612] !== gold[76][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[613] !== gold[76][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[614] !== gold[76][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[616] !== gold[77][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[617] !== gold[77][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[618] !== gold[77][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[619] !== gold[77][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[620] !== gold[77][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[621] !== gold[77][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[622] !== gold[77][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[623] !== gold[77][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[624] !== gold[78][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[625] !== gold[78][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[626] !== gold[78][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[627] !== gold[78][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[628] !== gold[78][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[629] !== gold[78][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[630] !== gold[78][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[631] !== gold[78][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[632] !== gold[79][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[633] !== gold[79][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[634] !== gold[79][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[635] !== gold[79][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[636] !== gold[79][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[637] !== gold[79][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[638] !== gold[79][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[639] !== gold[79][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[640] !== gold[80][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[641] !== gold[80][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[642] !== gold[80][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[643] !== gold[80][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[644] !== gold[80][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[645] !== gold[80][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[646] !== gold[80][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[647] !== gold[80][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[649] !== gold[81][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[651] !== gold[81][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[652] !== gold[81][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[653] !== gold[81][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[654] !== gold[81][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[655] !== gold[81][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[656] !== gold[82][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[658] !== gold[82][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[659] !== gold[82][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[660] !== gold[82][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[661] !== gold[82][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[662] !== gold[82][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[664] !== gold[83][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[665] !== gold[83][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[666] !== gold[83][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[667] !== gold[83][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[668] !== gold[83][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[669] !== gold[83][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[670] !== gold[83][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[671] !== gold[83][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[672] !== gold[84][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[673] !== gold[84][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[674] !== gold[84][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[675] !== gold[84][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[676] !== gold[84][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[677] !== gold[84][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[678] !== gold[84][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[679] !== gold[84][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[680] !== gold[85][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[681] !== gold[85][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[682] !== gold[85][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[683] !== gold[85][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[684] !== gold[85][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[686] !== gold[85][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[687] !== gold[85][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[688] !== gold[86][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[689] !== gold[86][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[690] !== gold[86][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[691] !== gold[86][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[692] !== gold[86][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[693] !== gold[86][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[694] !== gold[86][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[695] !== gold[86][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[696] !== gold[87][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[698] !== gold[87][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[699] !== gold[87][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[700] !== gold[87][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[701] !== gold[87][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[702] !== gold[87][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[703] !== gold[87][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[705] !== gold[88][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[706] !== gold[88][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[707] !== gold[88][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[708] !== gold[88][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[709] !== gold[88][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[710] !== gold[88][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[711] !== gold[88][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[712] !== gold[89][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[713] !== gold[89][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[714] !== gold[89][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[715] !== gold[89][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[716] !== gold[89][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[717] !== gold[89][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[718] !== gold[89][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[720] !== gold[90][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[721] !== gold[90][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[722] !== gold[90][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[723] !== gold[90][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[724] !== gold[90][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[725] !== gold[90][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[726] !== gold[90][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[728] !== gold[91][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[729] !== gold[91][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[730] !== gold[91][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[731] !== gold[91][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[732] !== gold[91][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[733] !== gold[91][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[735] !== gold[91][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[736] !== gold[92][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[738] !== gold[92][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[739] !== gold[92][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[740] !== gold[92][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[741] !== gold[92][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[742] !== gold[92][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[743] !== gold[92][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[744] !== gold[93][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[746] !== gold[93][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[747] !== gold[93][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[748] !== gold[93][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[749] !== gold[93][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[750] !== gold[93][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[753] !== gold[94][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[754] !== gold[94][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[755] !== gold[94][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[756] !== gold[94][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[757] !== gold[94][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[758] !== gold[94][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[759] !== gold[94][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[760] !== gold[95][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[761] !== gold[95][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[762] !== gold[95][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[763] !== gold[95][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[764] !== gold[95][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[765] !== gold[95][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[766] !== gold[95][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[767] !== gold[95][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[768] !== gold[96][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[769] !== gold[96][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[770] !== gold[96][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[771] !== gold[96][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[772] !== gold[96][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[773] !== gold[96][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[774] !== gold[96][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[775] !== gold[96][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[776] !== gold[97][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[778] !== gold[97][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[779] !== gold[97][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[780] !== gold[97][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[781] !== gold[97][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[782] !== gold[97][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[783] !== gold[97][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[784] !== gold[98][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[785] !== gold[98][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[786] !== gold[98][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[787] !== gold[98][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[788] !== gold[98][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[789] !== gold[98][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[790] !== gold[98][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[791] !== gold[98][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[792] !== gold[99][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[793] !== gold[99][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[794] !== gold[99][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[795] !== gold[99][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[796] !== gold[99][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[797] !== gold[99][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[798] !== gold[99][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[799] !== gold[99][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[800] !== gold[100][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[801] !== gold[100][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[803] !== gold[100][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[804] !== gold[100][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[805] !== gold[100][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[807] !== gold[100][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[808] !== gold[101][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[809] !== gold[101][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[810] !== gold[101][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[811] !== gold[101][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[812] !== gold[101][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[813] !== gold[101][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[815] !== gold[101][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[816] !== gold[102][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[817] !== gold[102][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[818] !== gold[102][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[819] !== gold[102][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[821] !== gold[102][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[822] !== gold[102][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[823] !== gold[102][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[824] !== gold[103][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[825] !== gold[103][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[826] !== gold[103][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[827] !== gold[103][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[830] !== gold[103][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[831] !== gold[103][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[833] !== gold[104][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[834] !== gold[104][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[835] !== gold[104][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[836] !== gold[104][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[837] !== gold[104][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[838] !== gold[104][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[839] !== gold[104][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[840] !== gold[105][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[841] !== gold[105][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[842] !== gold[105][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[844] !== gold[105][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[845] !== gold[105][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[846] !== gold[105][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[847] !== gold[105][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[848] !== gold[106][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[849] !== gold[106][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[850] !== gold[106][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[851] !== gold[106][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[852] !== gold[106][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[853] !== gold[106][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[854] !== gold[106][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[855] !== gold[106][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[856] !== gold[107][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[857] !== gold[107][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[859] !== gold[107][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[860] !== gold[107][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[861] !== gold[107][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[862] !== gold[107][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[863] !== gold[107][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[864] !== gold[108][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[865] !== gold[108][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[867] !== gold[108][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[869] !== gold[108][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[870] !== gold[108][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[871] !== gold[108][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[872] !== gold[109][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[873] !== gold[109][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[874] !== gold[109][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[875] !== gold[109][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[876] !== gold[109][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[877] !== gold[109][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[878] !== gold[109][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[879] !== gold[109][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[880] !== gold[110][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[881] !== gold[110][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[882] !== gold[110][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[883] !== gold[110][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[884] !== gold[110][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[885] !== gold[110][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[886] !== gold[110][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[887] !== gold[110][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[888] !== gold[111][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[889] !== gold[111][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[890] !== gold[111][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[891] !== gold[111][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[892] !== gold[111][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[894] !== gold[111][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[895] !== gold[111][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[896] !== gold[112][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[898] !== gold[112][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[899] !== gold[112][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[900] !== gold[112][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[901] !== gold[112][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[902] !== gold[112][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[903] !== gold[112][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[904] !== gold[113][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[905] !== gold[113][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[906] !== gold[113][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[907] !== gold[113][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[908] !== gold[113][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[909] !== gold[113][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[910] !== gold[113][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[911] !== gold[113][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[912] !== gold[114][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[913] !== gold[114][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[914] !== gold[114][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[915] !== gold[114][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[916] !== gold[114][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[917] !== gold[114][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[918] !== gold[114][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[919] !== gold[114][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[920] !== gold[115][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[921] !== gold[115][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[922] !== gold[115][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[923] !== gold[115][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[925] !== gold[115][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[926] !== gold[115][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[928] !== gold[116][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[929] !== gold[116][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[930] !== gold[116][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[931] !== gold[116][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[932] !== gold[116][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[933] !== gold[116][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[934] !== gold[116][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[935] !== gold[116][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[936] !== gold[117][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[937] !== gold[117][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[938] !== gold[117][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[940] !== gold[117][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[941] !== gold[117][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[943] !== gold[117][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[944] !== gold[118][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[946] !== gold[118][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[947] !== gold[118][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[948] !== gold[118][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[949] !== gold[118][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[950] !== gold[118][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[951] !== gold[118][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[952] !== gold[119][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[953] !== gold[119][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[954] !== gold[119][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[956] !== gold[119][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[957] !== gold[119][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[958] !== gold[119][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[959] !== gold[119][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[960] !== gold[120][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[961] !== gold[120][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[962] !== gold[120][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[963] !== gold[120][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[964] !== gold[120][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[965] !== gold[120][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[966] !== gold[120][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[967] !== gold[120][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[968] !== gold[121][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[969] !== gold[121][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[971] !== gold[121][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[972] !== gold[121][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[973] !== gold[121][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[974] !== gold[121][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[975] !== gold[121][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[976] !== gold[122][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[979] !== gold[122][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[980] !== gold[122][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[981] !== gold[122][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[982] !== gold[122][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[983] !== gold[122][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[984] !== gold[123][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[985] !== gold[123][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[986] !== gold[123][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[987] !== gold[123][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[988] !== gold[123][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[990] !== gold[123][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[991] !== gold[123][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[992] !== gold[124][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[994] !== gold[124][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[995] !== gold[124][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[996] !== gold[124][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[997] !== gold[124][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[998] !== gold[124][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[999] !== gold[124][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1001] !== gold[125][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1002] !== gold[125][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1003] !== gold[125][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1004] !== gold[125][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1006] !== gold[125][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1007] !== gold[125][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1008] !== gold[126][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1009] !== gold[126][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1010] !== gold[126][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1015] !== gold[126][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1016] !== gold[127][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1017] !== gold[127][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1018] !== gold[127][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1019] !== gold[127][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1021] !== gold[127][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1022] !== gold[127][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1023] !== gold[127][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1024] !== gold[128][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1025] !== gold[128][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1026] !== gold[128][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1028] !== gold[128][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1030] !== gold[128][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1031] !== gold[128][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1032] !== gold[129][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1033] !== gold[129][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1034] !== gold[129][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1035] !== gold[129][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1036] !== gold[129][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1037] !== gold[129][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1038] !== gold[129][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1039] !== gold[129][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1040] !== gold[130][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1041] !== gold[130][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1042] !== gold[130][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1043] !== gold[130][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1044] !== gold[130][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1045] !== gold[130][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1046] !== gold[130][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1047] !== gold[130][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1048] !== gold[131][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1049] !== gold[131][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1050] !== gold[131][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1052] !== gold[131][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1054] !== gold[131][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1055] !== gold[131][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1056] !== gold[132][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1057] !== gold[132][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1058] !== gold[132][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1059] !== gold[132][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1060] !== gold[132][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1062] !== gold[132][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1063] !== gold[132][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1065] !== gold[133][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1066] !== gold[133][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1067] !== gold[133][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1068] !== gold[133][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1069] !== gold[133][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1070] !== gold[133][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1071] !== gold[133][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1072] !== gold[134][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1073] !== gold[134][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1074] !== gold[134][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1075] !== gold[134][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1076] !== gold[134][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1077] !== gold[134][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1079] !== gold[134][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1080] !== gold[135][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1081] !== gold[135][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1082] !== gold[135][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1083] !== gold[135][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1084] !== gold[135][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1085] !== gold[135][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1086] !== gold[135][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1087] !== gold[135][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1088] !== gold[136][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1089] !== gold[136][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1090] !== gold[136][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1091] !== gold[136][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1092] !== gold[136][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1093] !== gold[136][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1094] !== gold[136][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1096] !== gold[137][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1097] !== gold[137][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1098] !== gold[137][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1099] !== gold[137][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1100] !== gold[137][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1101] !== gold[137][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1103] !== gold[137][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1104] !== gold[138][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1105] !== gold[138][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1106] !== gold[138][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1107] !== gold[138][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1108] !== gold[138][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1109] !== gold[138][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1110] !== gold[138][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1111] !== gold[138][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1112] !== gold[139][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1113] !== gold[139][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1114] !== gold[139][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1115] !== gold[139][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1116] !== gold[139][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1117] !== gold[139][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1118] !== gold[139][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1119] !== gold[139][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1120] !== gold[140][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1121] !== gold[140][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1122] !== gold[140][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1124] !== gold[140][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1125] !== gold[140][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1126] !== gold[140][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1127] !== gold[140][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1128] !== gold[141][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1129] !== gold[141][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1130] !== gold[141][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1131] !== gold[141][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1132] !== gold[141][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1133] !== gold[141][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1134] !== gold[141][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1135] !== gold[141][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1137] !== gold[142][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1138] !== gold[142][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1139] !== gold[142][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1140] !== gold[142][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1141] !== gold[142][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1143] !== gold[142][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1144] !== gold[143][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1145] !== gold[143][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1146] !== gold[143][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1149] !== gold[143][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1150] !== gold[143][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1151] !== gold[143][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1152] !== gold[144][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1153] !== gold[144][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1154] !== gold[144][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1155] !== gold[144][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1156] !== gold[144][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1157] !== gold[144][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1159] !== gold[144][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1160] !== gold[145][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1161] !== gold[145][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1163] !== gold[145][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1164] !== gold[145][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1165] !== gold[145][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1166] !== gold[145][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1168] !== gold[146][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1169] !== gold[146][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1170] !== gold[146][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1172] !== gold[146][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1173] !== gold[146][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1174] !== gold[146][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1175] !== gold[146][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1177] !== gold[147][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1178] !== gold[147][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1179] !== gold[147][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1180] !== gold[147][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1181] !== gold[147][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1182] !== gold[147][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1183] !== gold[147][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1184] !== gold[148][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1185] !== gold[148][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1186] !== gold[148][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1187] !== gold[148][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1188] !== gold[148][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1189] !== gold[148][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1190] !== gold[148][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1191] !== gold[148][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1192] !== gold[149][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1193] !== gold[149][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1194] !== gold[149][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1195] !== gold[149][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1196] !== gold[149][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1197] !== gold[149][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1198] !== gold[149][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1199] !== gold[149][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1200] !== gold[150][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1201] !== gold[150][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1202] !== gold[150][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1203] !== gold[150][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1204] !== gold[150][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1205] !== gold[150][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1206] !== gold[150][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1207] !== gold[150][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1208] !== gold[151][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1209] !== gold[151][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1210] !== gold[151][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1211] !== gold[151][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1212] !== gold[151][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1213] !== gold[151][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1214] !== gold[151][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1215] !== gold[151][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1217] !== gold[152][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1218] !== gold[152][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1219] !== gold[152][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1220] !== gold[152][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1222] !== gold[152][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1223] !== gold[152][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1224] !== gold[153][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1225] !== gold[153][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1226] !== gold[153][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1227] !== gold[153][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1228] !== gold[153][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1229] !== gold[153][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1230] !== gold[153][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1231] !== gold[153][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1232] !== gold[154][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1233] !== gold[154][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1235] !== gold[154][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1236] !== gold[154][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1237] !== gold[154][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1238] !== gold[154][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1239] !== gold[154][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1240] !== gold[155][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1241] !== gold[155][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1242] !== gold[155][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1243] !== gold[155][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1244] !== gold[155][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1245] !== gold[155][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1246] !== gold[155][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1247] !== gold[155][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1248] !== gold[156][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1249] !== gold[156][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1250] !== gold[156][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1251] !== gold[156][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1252] !== gold[156][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1253] !== gold[156][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1254] !== gold[156][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1255] !== gold[156][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1256] !== gold[157][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1257] !== gold[157][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1258] !== gold[157][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1259] !== gold[157][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1260] !== gold[157][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1261] !== gold[157][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1262] !== gold[157][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1263] !== gold[157][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1264] !== gold[158][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1265] !== gold[158][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1266] !== gold[158][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1267] !== gold[158][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1268] !== gold[158][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1269] !== gold[158][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1270] !== gold[158][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1271] !== gold[158][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1272] !== gold[159][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1273] !== gold[159][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1274] !== gold[159][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1275] !== gold[159][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1276] !== gold[159][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1277] !== gold[159][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1278] !== gold[159][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1279] !== gold[159][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1281] !== gold[160][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1282] !== gold[160][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1283] !== gold[160][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1284] !== gold[160][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1285] !== gold[160][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1286] !== gold[160][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1287] !== gold[160][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1288] !== gold[161][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1289] !== gold[161][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1290] !== gold[161][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1291] !== gold[161][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1292] !== gold[161][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1293] !== gold[161][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1294] !== gold[161][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1295] !== gold[161][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1296] !== gold[162][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1298] !== gold[162][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1299] !== gold[162][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1301] !== gold[162][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1302] !== gold[162][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1303] !== gold[162][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1304] !== gold[163][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1305] !== gold[163][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1306] !== gold[163][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1307] !== gold[163][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1308] !== gold[163][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1309] !== gold[163][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1311] !== gold[163][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1312] !== gold[164][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1313] !== gold[164][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1314] !== gold[164][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1315] !== gold[164][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1316] !== gold[164][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1317] !== gold[164][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1318] !== gold[164][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1319] !== gold[164][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1320] !== gold[165][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1322] !== gold[165][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1323] !== gold[165][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1324] !== gold[165][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1325] !== gold[165][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1327] !== gold[165][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1328] !== gold[166][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1329] !== gold[166][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1331] !== gold[166][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1334] !== gold[166][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1335] !== gold[166][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1336] !== gold[167][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1337] !== gold[167][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1338] !== gold[167][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1339] !== gold[167][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1340] !== gold[167][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1341] !== gold[167][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1342] !== gold[167][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1343] !== gold[167][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1344] !== gold[168][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1345] !== gold[168][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1346] !== gold[168][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1347] !== gold[168][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1348] !== gold[168][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1350] !== gold[168][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1352] !== gold[169][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1353] !== gold[169][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1355] !== gold[169][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1356] !== gold[169][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1357] !== gold[169][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1358] !== gold[169][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1359] !== gold[169][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1360] !== gold[170][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1361] !== gold[170][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1362] !== gold[170][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1363] !== gold[170][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1364] !== gold[170][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1365] !== gold[170][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1366] !== gold[170][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1367] !== gold[170][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1368] !== gold[171][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1369] !== gold[171][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1370] !== gold[171][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1371] !== gold[171][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1372] !== gold[171][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1373] !== gold[171][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1374] !== gold[171][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1375] !== gold[171][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1376] !== gold[172][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1377] !== gold[172][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1378] !== gold[172][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1379] !== gold[172][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1380] !== gold[172][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1381] !== gold[172][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1382] !== gold[172][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1383] !== gold[172][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1384] !== gold[173][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1385] !== gold[173][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1386] !== gold[173][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1389] !== gold[173][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1391] !== gold[173][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1392] !== gold[174][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1394] !== gold[174][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1395] !== gold[174][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1396] !== gold[174][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1398] !== gold[174][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1399] !== gold[174][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1400] !== gold[175][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1401] !== gold[175][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1402] !== gold[175][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1404] !== gold[175][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1405] !== gold[175][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1406] !== gold[175][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1407] !== gold[175][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1408] !== gold[176][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1409] !== gold[176][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1410] !== gold[176][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1412] !== gold[176][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1413] !== gold[176][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1414] !== gold[176][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1415] !== gold[176][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1416] !== gold[177][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1417] !== gold[177][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1418] !== gold[177][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1419] !== gold[177][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1420] !== gold[177][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1421] !== gold[177][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1422] !== gold[177][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1423] !== gold[177][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1425] !== gold[178][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1426] !== gold[178][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1427] !== gold[178][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1428] !== gold[178][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1429] !== gold[178][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1430] !== gold[178][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1431] !== gold[178][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1433] !== gold[179][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1434] !== gold[179][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1435] !== gold[179][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1436] !== gold[179][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1437] !== gold[179][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1438] !== gold[179][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1439] !== gold[179][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1440] !== gold[180][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1441] !== gold[180][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1443] !== gold[180][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1444] !== gold[180][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1445] !== gold[180][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1446] !== gold[180][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1447] !== gold[180][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1448] !== gold[181][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1449] !== gold[181][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1450] !== gold[181][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1451] !== gold[181][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1452] !== gold[181][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1453] !== gold[181][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1454] !== gold[181][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1455] !== gold[181][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1456] !== gold[182][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1457] !== gold[182][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1458] !== gold[182][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1459] !== gold[182][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1460] !== gold[182][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1461] !== gold[182][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1462] !== gold[182][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1463] !== gold[182][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1464] !== gold[183][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1465] !== gold[183][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1466] !== gold[183][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1467] !== gold[183][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1468] !== gold[183][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1469] !== gold[183][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1470] !== gold[183][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1471] !== gold[183][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1472] !== gold[184][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1473] !== gold[184][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1474] !== gold[184][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1475] !== gold[184][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1476] !== gold[184][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1477] !== gold[184][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1478] !== gold[184][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1479] !== gold[184][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1480] !== gold[185][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1481] !== gold[185][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1482] !== gold[185][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1483] !== gold[185][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1484] !== gold[185][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1486] !== gold[185][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1487] !== gold[185][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1488] !== gold[186][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1491] !== gold[186][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1492] !== gold[186][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1493] !== gold[186][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1494] !== gold[186][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1495] !== gold[186][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1496] !== gold[187][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1497] !== gold[187][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1499] !== gold[187][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1500] !== gold[187][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1501] !== gold[187][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1502] !== gold[187][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1503] !== gold[187][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1504] !== gold[188][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1505] !== gold[188][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1506] !== gold[188][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1507] !== gold[188][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1508] !== gold[188][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1510] !== gold[188][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1511] !== gold[188][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1512] !== gold[189][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1513] !== gold[189][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1514] !== gold[189][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1517] !== gold[189][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1518] !== gold[189][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1519] !== gold[189][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1520] !== gold[190][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1521] !== gold[190][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1522] !== gold[190][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1523] !== gold[190][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1524] !== gold[190][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1525] !== gold[190][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1526] !== gold[190][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1528] !== gold[191][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1529] !== gold[191][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1530] !== gold[191][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1531] !== gold[191][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1532] !== gold[191][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1533] !== gold[191][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1534] !== gold[191][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1536] !== gold[192][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1538] !== gold[192][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1539] !== gold[192][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1540] !== gold[192][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1541] !== gold[192][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1542] !== gold[192][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1543] !== gold[192][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1544] !== gold[193][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1545] !== gold[193][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1547] !== gold[193][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1548] !== gold[193][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1549] !== gold[193][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1551] !== gold[193][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1552] !== gold[194][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1553] !== gold[194][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1554] !== gold[194][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1555] !== gold[194][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1557] !== gold[194][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1558] !== gold[194][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1559] !== gold[194][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1560] !== gold[195][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1561] !== gold[195][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1562] !== gold[195][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1563] !== gold[195][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1564] !== gold[195][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1565] !== gold[195][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1566] !== gold[195][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1567] !== gold[195][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1568] !== gold[196][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1569] !== gold[196][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1570] !== gold[196][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1571] !== gold[196][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1573] !== gold[196][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1574] !== gold[196][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1575] !== gold[196][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1576] !== gold[197][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1577] !== gold[197][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1578] !== gold[197][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1579] !== gold[197][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1580] !== gold[197][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1581] !== gold[197][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1582] !== gold[197][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1583] !== gold[197][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1584] !== gold[198][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1585] !== gold[198][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1586] !== gold[198][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1587] !== gold[198][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1588] !== gold[198][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1589] !== gold[198][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1590] !== gold[198][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1592] !== gold[199][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1593] !== gold[199][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1594] !== gold[199][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1595] !== gold[199][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1596] !== gold[199][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1597] !== gold[199][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1598] !== gold[199][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1599] !== gold[199][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1600] !== gold[200][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1601] !== gold[200][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1602] !== gold[200][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1605] !== gold[200][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1606] !== gold[200][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1608] !== gold[201][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1610] !== gold[201][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1611] !== gold[201][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1612] !== gold[201][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1613] !== gold[201][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1614] !== gold[201][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1615] !== gold[201][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1616] !== gold[202][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1618] !== gold[202][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1619] !== gold[202][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1621] !== gold[202][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1622] !== gold[202][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1623] !== gold[202][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1624] !== gold[203][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1625] !== gold[203][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1626] !== gold[203][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1628] !== gold[203][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1629] !== gold[203][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1630] !== gold[203][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1631] !== gold[203][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1632] !== gold[204][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1633] !== gold[204][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1634] !== gold[204][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1635] !== gold[204][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1636] !== gold[204][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1637] !== gold[204][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1638] !== gold[204][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1639] !== gold[204][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1640] !== gold[205][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1641] !== gold[205][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1642] !== gold[205][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1643] !== gold[205][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1644] !== gold[205][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1646] !== gold[205][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1647] !== gold[205][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1649] !== gold[206][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1650] !== gold[206][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1651] !== gold[206][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1652] !== gold[206][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1654] !== gold[206][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1655] !== gold[206][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1656] !== gold[207][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1657] !== gold[207][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1658] !== gold[207][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1659] !== gold[207][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1660] !== gold[207][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1662] !== gold[207][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1663] !== gold[207][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1664] !== gold[208][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1665] !== gold[208][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1666] !== gold[208][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1667] !== gold[208][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1668] !== gold[208][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1670] !== gold[208][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1671] !== gold[208][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1673] !== gold[209][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1674] !== gold[209][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1676] !== gold[209][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1677] !== gold[209][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1679] !== gold[209][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1680] !== gold[210][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1682] !== gold[210][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1683] !== gold[210][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1684] !== gold[210][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1686] !== gold[210][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1687] !== gold[210][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1688] !== gold[211][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1689] !== gold[211][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1691] !== gold[211][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1692] !== gold[211][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1693] !== gold[211][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1694] !== gold[211][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1696] !== gold[212][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1697] !== gold[212][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1698] !== gold[212][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1699] !== gold[212][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1700] !== gold[212][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1701] !== gold[212][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1703] !== gold[212][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1704] !== gold[213][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1705] !== gold[213][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1706] !== gold[213][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1708] !== gold[213][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1709] !== gold[213][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1710] !== gold[213][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1711] !== gold[213][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1712] !== gold[214][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1714] !== gold[214][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1715] !== gold[214][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1716] !== gold[214][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1717] !== gold[214][5]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1718] !== gold[214][6]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1719] !== gold[214][7]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1720] !== gold[215][0]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1721] !== gold[215][1]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1722] !== gold[215][2]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1723] !== gold[215][3]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (nd_dbg[1724] !== gold[215][4]) begin
          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;
        end
        if (rname != "") begin
          $fwrite(fdr, "%0d %0d %0d %0d %0d ", h, phi2, nd_dbg[710], errors-e0, ep-ep0);
          $fwrite(fdr, "%0d %0d ", fullerr-fe0, fullphi-fp0);
          $fwrite(fdr, "%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b ", nd_dbg[268], nd_dbg[451], nd_dbg[1340], nd_dbg[211], nd_dbg[435], nd_dbg[736], nd_dbg[887], nd_dbg[1493], nd_dbg[230], nd_dbg[148], nd_dbg[1443], nd_dbg[399], nd_dbg[1237], nd_dbg[349], nd_dbg[672], nd_dbg[195], nd_dbg[1005], nd_dbg[82], nd_dbg[945], nd_dbg[650], nd_dbg[1393], nd_dbg[175], nd_dbg[1591], nd_dbg[1349], nd_dbg[1156], nd_dbg[539]);
          $fwrite(fdr, "\n");
        end
        end
      end
    end
    $display("pad: half_cycles=%0d phi2_halves=%0d contract_signals=26 contract_samples=%0d contract_mismatch_phi2=%0d contract_mismatch_all=%0d clean_phi2_halves=%0d phase_err=%0d phase_err_phi2=%0d",
      h, nphi2, nphi2*26, ep, errors, nclean, phase_err, phase_err_p);
    $display("padfull: nodes=1527 half_cycles=%0d full_mismatch_all=%0d full_mismatch_phi2=%0d", h, fullerr, fullphi);
    $display("cosim: half_cycles=%0d errors=%0d", h, fullerr);
    $display("pad: first_contract_mismatch_signal=%0d", badnode);
    if (perr[0] != 0 || perr_all[0] != 0)
      $display("  sig ab0 node 268 phi2_err=%0d all_err=%0d", perr[0], perr_all[0]);
    if (perr[1] != 0 || perr_all[1] != 0)
      $display("  sig ab1 node 451 phi2_err=%0d all_err=%0d", perr[1], perr_all[1]);
    if (perr[2] != 0 || perr_all[2] != 0)
      $display("  sig ab2 node 1340 phi2_err=%0d all_err=%0d", perr[2], perr_all[2]);
    if (perr[3] != 0 || perr_all[3] != 0)
      $display("  sig ab3 node 211 phi2_err=%0d all_err=%0d", perr[3], perr_all[3]);
    if (perr[4] != 0 || perr_all[4] != 0)
      $display("  sig ab4 node 435 phi2_err=%0d all_err=%0d", perr[4], perr_all[4]);
    if (perr[5] != 0 || perr_all[5] != 0)
      $display("  sig ab5 node 736 phi2_err=%0d all_err=%0d", perr[5], perr_all[5]);
    if (perr[6] != 0 || perr_all[6] != 0)
      $display("  sig ab6 node 887 phi2_err=%0d all_err=%0d", perr[6], perr_all[6]);
    if (perr[7] != 0 || perr_all[7] != 0)
      $display("  sig ab7 node 1493 phi2_err=%0d all_err=%0d", perr[7], perr_all[7]);
    if (perr[8] != 0 || perr_all[8] != 0)
      $display("  sig ab8 node 230 phi2_err=%0d all_err=%0d", perr[8], perr_all[8]);
    if (perr[9] != 0 || perr_all[9] != 0)
      $display("  sig ab9 node 148 phi2_err=%0d all_err=%0d", perr[9], perr_all[9]);
    if (perr[10] != 0 || perr_all[10] != 0)
      $display("  sig ab10 node 1443 phi2_err=%0d all_err=%0d", perr[10], perr_all[10]);
    if (perr[11] != 0 || perr_all[11] != 0)
      $display("  sig ab11 node 399 phi2_err=%0d all_err=%0d", perr[11], perr_all[11]);
    if (perr[12] != 0 || perr_all[12] != 0)
      $display("  sig ab12 node 1237 phi2_err=%0d all_err=%0d", perr[12], perr_all[12]);
    if (perr[13] != 0 || perr_all[13] != 0)
      $display("  sig ab13 node 349 phi2_err=%0d all_err=%0d", perr[13], perr_all[13]);
    if (perr[14] != 0 || perr_all[14] != 0)
      $display("  sig ab14 node 672 phi2_err=%0d all_err=%0d", perr[14], perr_all[14]);
    if (perr[15] != 0 || perr_all[15] != 0)
      $display("  sig ab15 node 195 phi2_err=%0d all_err=%0d", perr[15], perr_all[15]);
    if (perr[16] != 0 || perr_all[16] != 0)
      $display("  sig db0 node 1005 phi2_err=%0d all_err=%0d", perr[16], perr_all[16]);
    if (perr[17] != 0 || perr_all[17] != 0)
      $display("  sig db1 node 82 phi2_err=%0d all_err=%0d", perr[17], perr_all[17]);
    if (perr[18] != 0 || perr_all[18] != 0)
      $display("  sig db2 node 945 phi2_err=%0d all_err=%0d", perr[18], perr_all[18]);
    if (perr[19] != 0 || perr_all[19] != 0)
      $display("  sig db3 node 650 phi2_err=%0d all_err=%0d", perr[19], perr_all[19]);
    if (perr[20] != 0 || perr_all[20] != 0)
      $display("  sig db4 node 1393 phi2_err=%0d all_err=%0d", perr[20], perr_all[20]);
    if (perr[21] != 0 || perr_all[21] != 0)
      $display("  sig db5 node 175 phi2_err=%0d all_err=%0d", perr[21], perr_all[21]);
    if (perr[22] != 0 || perr_all[22] != 0)
      $display("  sig db6 node 1591 phi2_err=%0d all_err=%0d", perr[22], perr_all[22]);
    if (perr[23] != 0 || perr_all[23] != 0)
      $display("  sig db7 node 1349 phi2_err=%0d all_err=%0d", perr[23], perr_all[23]);
    if (perr[24] != 0 || perr_all[24] != 0)
      $display("  sig rw node 1156 phi2_err=%0d all_err=%0d", perr[24], perr_all[24]);
    if (perr[25] != 0 || perr_all[25] != 0)
      $display("  sig sync node 539 phi2_err=%0d all_err=%0d", perr[25], perr_all[25]);
    if (rname != "") $fclose(fdr);
    $finish;
  end
endmodule
