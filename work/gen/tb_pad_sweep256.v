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
    if (!$value$plusargs("mem=%s", mname)) mname = "gen/pad_mem_sweep256.hex";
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
    if (rname != "") $fwrite(fdr, "# pad_cosim v1 phi2=421 phi1=710 full=0 align=%0d cols=h phi2 cp1 nerr_all nerr_phi2 bits=ab0..ab15,db0..db7,rw,sync\n", al);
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
        if (rname != "") begin
          $fwrite(fdr, "%0d %0d %0d %0d %0d ", h, phi2, nd_dbg[710], errors-e0, ep-ep0);
          $fwrite(fdr, "%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b%b ", nd_dbg[268], nd_dbg[451], nd_dbg[1340], nd_dbg[211], nd_dbg[435], nd_dbg[736], nd_dbg[887], nd_dbg[1493], nd_dbg[230], nd_dbg[148], nd_dbg[1443], nd_dbg[399], nd_dbg[1237], nd_dbg[349], nd_dbg[672], nd_dbg[195], nd_dbg[1005], nd_dbg[82], nd_dbg[945], nd_dbg[650], nd_dbg[1393], nd_dbg[175], nd_dbg[1591], nd_dbg[1349], nd_dbg[1156], nd_dbg[539]);
          $fwrite(fdr, "\n");
        end
        end
      end
    end
    $display("pad: half_cycles=%0d phi2_halves=%0d contract_signals=26 contract_samples=%0d contract_mismatch_phi2=%0d contract_mismatch_all=%0d clean_phi2_halves=%0d phase_err=%0d phase_err_phi2=%0d",
      h, nphi2, nphi2*26, ep, errors, nclean, phase_err, phase_err_p);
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
