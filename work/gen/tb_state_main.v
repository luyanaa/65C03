`timescale 1ns/1ps
module tb_state_main;
  reg [313:0] gin;
  reg [252:0] q;
  wire [252:0] nx;
  integer errs [0:252];
  reg [7:0] bytes [0:215];
  reg [255*8:1] fname;
  integer fd, i, b, c, samples, bad, nodes_bad, nbad, done;
  nl_state_main dut(.gin(gin), .q(q), .nx(nx));
  initial begin
    if (!$value$plusargs("dump=%s", fname)) fname = "out/opvec.nodes";
    samples = 0; bad = 0; done = 0;
    for (i = 0; i < 253; i = i + 1) errs[i] = 0;
    fd = $fopen(fname, "rb");
    while (!done) begin
      for (b = 0; b < 216; b = b + 1)
        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else prev[b] = c[7:0]; end
      if (!done) begin
        samples = samples + 1;
        for (b = 0; b < 216; b = b + 1)
          if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end
        if (!done) begin
          gin = {bytes[214][6], bytes[214][5], bytes[214][2], bytes[214][0], bytes[213][0], bytes[211][3], bytes[211][1], bytes[211][0], bytes[210][7], bytes[210][4], bytes[210][2], bytes[209][5], bytes[209][4], bytes[207][6], bytes[207][4], bytes[206][2], bytes[205][6], bytes[205][3], bytes[205][2], bytes[204][3], bytes[203][7], bytes[201][2], bytes[199][7], bytes[199][4], bytes[199][2], bytes[199][1], bytes[198][2], bytes[195][6], bytes[194][0], bytes[193][0], bytes[190][6], bytes[190][3], bytes[189][1], bytes[187][6], bytes[187][4], bytes[187][1], bytes[186][7], bytes[186][4], bytes[185][6], bytes[185][1], bytes[184][2], bytes[183][1], bytes[182][3], bytes[181][7], bytes[178][5], bytes[177][7], bytes[177][0], bytes[176][5], bytes[174][0], bytes[173][7], bytes[173][2], bytes[172][6], bytes[172][4], bytes[172][3], bytes[172][0], bytes[171][7], bytes[171][6], bytes[171][4], bytes[171][0], bytes[169][6], bytes[169][0], bytes[168][6], bytes[168][2], bytes[167][6], bytes[167][3], bytes[167][0], bytes[164][4], bytes[164][3], bytes[163][4], bytes[163][3], bytes[161][2], bytes[160][5], bytes[160][1], bytes[159][3], bytes[158][7], bytes[158][4], bytes[157][4], bytes[157][1], bytes[156][5], bytes[156][2], bytes[155][4], bytes[155][0], bytes[154][0], bytes[153][5], bytes[153][4], bytes[153][1], bytes[151][7], bytes[150][5], bytes[150][0], bytes[149][4], bytes[149][3], bytes[148][0], bytes[147][5], bytes[147][4], bytes[147][3], bytes[147][2], bytes[144][3], bytes[144][1], bytes[142][7], bytes[142][5], bytes[142][1], bytes[141][6], bytes[141][1], bytes[141][0], bytes[140][2], bytes[139][5], bytes[138][7], bytes[138][6], bytes[138][3], bytes[138][2], bytes[137][5], bytes[137][0], bytes[136][5], bytes[136][3], bytes[136][2], bytes[136][1], bytes[135][7], bytes[135][5], bytes[135][2], bytes[135][1], bytes[134][5], bytes[134][1], bytes[133][6], bytes[133][5], bytes[133][1], bytes[132][6], bytes[132][0], bytes[131][3], bytes[129][7], bytes[129][5], bytes[129][2], bytes[128][4], bytes[128][2], bytes[128][0], bytes[127][5], bytes[127][2], bytes[124][5], bytes[124][3], bytes[123][6], bytes[123][2], bytes[120][7], bytes[120][6], bytes[120][1], bytes[119][7], bytes[119][6], bytes[119][2], bytes[118][7], bytes[118][2], bytes[118][0], bytes[117][7], bytes[117][1], bytes[116][6], bytes[116][3], bytes[115][5], bytes[115][0], bytes[114][7], bytes[114][4], bytes[114][1], bytes[113][2], bytes[112][5], bytes[112][0], bytes[111][3], bytes[111][1], bytes[110][6], bytes[110][1], bytes[109][7], bytes[109][4], bytes[109][2], bytes[107][6], bytes[106][3], bytes[105][5], bytes[105][4], bytes[105][2], bytes[104][7], bytes[103][3], bytes[103][1], bytes[103][0], bytes[101][5], bytes[101][3], bytes[99][5], bytes[98][6], bytes[98][5], bytes[97][3], bytes[96][7], bytes[96][6], bytes[96][0], bytes[95][1], bytes[94][5], bytes[94][3], bytes[92][3], bytes[91][0], bytes[90][0], bytes[89][6], bytes[89][3], bytes[89][2], bytes[88][6], bytes[88][3], bytes[87][5], bytes[87][4], bytes[86][7], bytes[85][1], bytes[84][6], bytes[83][4], bytes[81][6], bytes[80][6], bytes[80][5], bytes[79][6], bytes[79][0], bytes[78][5], bytes[78][2], bytes[77][4], bytes[77][2], bytes[77][0], bytes[76][5], bytes[76][0], bytes[75][4], bytes[75][0], bytes[71][2], bytes[70][7], bytes[70][6], bytes[67][2], bytes[66][5], bytes[65][2], bytes[64][7], bytes[64][1], bytes[63][2], bytes[63][0], bytes[61][1], bytes[60][4], bytes[60][0], bytes[59][2], bytes[59][1], bytes[59][0], bytes[58][4], bytes[57][6], bytes[57][1], bytes[55][5], bytes[55][0], bytes[53][6], bytes[53][5], bytes[53][4], bytes[53][0], bytes[52][6], bytes[52][4], bytes[52][1], bytes[51][2], bytes[49][5], bytes[49][4], bytes[49][0], bytes[48][5], bytes[48][4], bytes[48][1], bytes[47][3], bytes[47][2], bytes[47][0], bytes[45][4], bytes[44][6], bytes[43][1], bytes[43][0], bytes[42][4], bytes[41][5], bytes[40][7], bytes[40][4], bytes[39][7], bytes[39][0], bytes[38][7], bytes[38][2], bytes[37][3], bytes[36][1], bytes[35][7], bytes[35][4], bytes[34][7], bytes[33][6], bytes[33][5], bytes[33][0], bytes[32][6], bytes[32][5], bytes[32][2], bytes[31][5], bytes[31][4], bytes[31][3], bytes[31][0], bytes[29][2], bytes[29][1], bytes[29][0], bytes[25][6], bytes[25][4], bytes[24][6], bytes[23][7], bytes[23][4], bytes[23][3], bytes[22][2], bytes[21][4], bytes[21][1], bytes[20][3], bytes[20][0], bytes[19][1], bytes[15][7], bytes[13][6], bytes[13][5], bytes[13][3], bytes[11][5], bytes[11][4], bytes[9][6], bytes[8][3], bytes[5][6], bytes[5][0], bytes[3][5], bytes[3][4], bytes[2][4], bytes[2][3], bytes[1][6], bytes[1][3], bytes[1][0]};
          q = {prev[213][2], prev[212][3], prev[211][5], prev[211][4], prev[210][3], prev[209][7], prev[209][2], prev[209][1], prev[206][4], prev[204][7], prev[204][1], prev[203][1], prev[203][0], prev[201][7], prev[201][0], prev[200][6], prev[200][2], prev[198][0], prev[197][5], prev[197][3], prev[197][1], prev[196][6], prev[196][2], prev[195][5], prev[195][3], prev[194][3], prev[194][1], prev[193][1], prev[192][2], prev[191][5], prev[191][2], prev[191][1], prev[191][0], prev[188][6], prev[188][4], prev[188][1], prev[185][0], prev[184][5], prev[184][0], prev[183][6], prev[183][3], prev[182][0], prev[181][4], prev[181][2], prev[180][7], prev[180][5], prev[179][6], prev[179][4], prev[178][7], prev[178][2], prev[177][2], prev[176][1], prev[175][4], prev[174][3], prev[171][5], prev[170][5], prev[170][2], prev[170][0], prev[167][5], prev[167][2], prev[162][0], prev[161][3], prev[161][0], prev[160][4], prev[160][3], prev[159][7], prev[159][6], prev[159][4], prev[159][2], prev[159][0], prev[158][5], prev[158][2], prev[156][6], prev[156][4], prev[156][1], prev[154][3], prev[151][4], prev[148][7], prev[148][5], prev[147][1], prev[145][1], prev[143][5], prev[141][4], prev[141][3], prev[140][6], prev[140][4], prev[140][1], prev[139][6], prev[139][1], prev[138][0], prev[137][7], prev[137][4], prev[135][0], prev[132][3], prev[131][1], prev[130][1], prev[129][4], prev[129][0], prev[128][6], prev[126][0], prev[124][7], prev[124][2], prev[122][6], prev[121][7], prev[121][6], prev[121][4], prev[121][0], prev[120][3], prev[120][0], prev[117][4], prev[115][2], prev[114][2], prev[114][0], prev[112][7], prev[112][6], prev[112][3], prev[111][6], prev[109][6], prev[109][1], prev[108][5], prev[108][1], prev[107][7], prev[107][0], prev[106][7], prev[106][6], prev[106][0], prev[103][2], prev[102][7], prev[102][0], prev[100][7], prev[100][5], prev[99][7], prev[99][4], prev[99][0], prev[98][1], prev[97][4], prev[95][6], prev[95][0], prev[94][7], prev[94][6], prev[94][4], prev[92][6], prev[91][1], prev[89][4], prev[88][7], prev[88][2], prev[87][2], prev[86][0], prev[85][3], prev[85][0], prev[84][3], prev[83][7], prev[83][2], prev[82][3], prev[82][0], prev[81][5], prev[80][4], prev[80][2], prev[79][3], prev[79][2], prev[79][1], prev[78][3], prev[77][5], prev[77][3], prev[76][6], prev[74][7], prev[74][5], prev[73][6], prev[73][1], prev[72][5], prev[72][4], prev[71][1], prev[70][2], prev[70][1], prev[69][7], prev[69][5], prev[67][3], prev[65][7], prev[65][1], prev[59][3], prev[57][4], prev[57][3], prev[57][0], prev[56][7], prev[56][6], prev[56][1], prev[55][3], prev[53][7], prev[53][2], prev[51][7], prev[51][0], prev[50][2], prev[49][6], prev[49][3], prev[49][1], prev[47][5], prev[47][4], prev[45][7], prev[45][2], prev[44][7], prev[44][5], prev[44][1], prev[43][4], prev[43][2], prev[42][3], prev[42][2], prev[41][2], prev[40][3], prev[40][2], prev[37][1], prev[36][6], prev[33][2], prev[28][2], prev[27][7], prev[27][6], prev[26][7], prev[26][6], prev[26][2], prev[25][3], prev[25][2], prev[24][7], prev[24][5], prev[23][6], prev[21][3], prev[21][2], prev[20][4], prev[19][6], prev[18][7], prev[18][6], prev[17][4], prev[17][2], prev[16][7], prev[14][4], prev[12][5], prev[12][4], prev[11][7], prev[11][6], prev[11][0], prev[10][6], prev[9][1], prev[8][5], prev[8][2], prev[7][0], prev[6][7], prev[6][2], prev[5][7], prev[5][5], prev[5][3], prev[4][0], prev[3][0], prev[2][2], prev[1][4], prev[0][2]};
          #1;
          if (nx[0] !== (bytes[0] >> 2 & 1)) begin errs[0] = errs[0] + 1; bad = bad + 1; if (errs[0] <= 2) $display("  mismatch n_2 (node 2) at sample %0d", samples); end
          if (nx[1] !== (bytes[1] >> 4 & 1)) begin errs[1] = errs[1] + 1; bad = bad + 1; if (errs[1] <= 2) $display("  mismatch n_12 (node 12) at sample %0d", samples); end
          if (nx[2] !== (bytes[2] >> 2 & 1)) begin errs[2] = errs[2] + 1; bad = bad + 1; if (errs[2] <= 2) $display("  mismatch n_18 (node 18) at sample %0d", samples); end
          if (nx[3] !== (bytes[3] >> 0 & 1)) begin errs[3] = errs[3] + 1; bad = bad + 1; if (errs[3] <= 2) $display("  mismatch n_24 (node 24) at sample %0d", samples); end
          if (nx[4] !== (bytes[4] >> 0 & 1)) begin errs[4] = errs[4] + 1; bad = bad + 1; if (errs[4] <= 2) $display("  mismatch p0 (node 32) at sample %0d", samples); end
          if (nx[5] !== (bytes[5] >> 3 & 1)) begin errs[5] = errs[5] + 1; bad = bad + 1; if (errs[5] <= 2) $display("  mismatch n_43 (node 43) at sample %0d", samples); end
          if (nx[6] !== (bytes[5] >> 5 & 1)) begin errs[6] = errs[6] + 1; bad = bad + 1; if (errs[6] <= 2) $display("  mismatch pipeVectorA2 (node 45) at sample %0d", samples); end
          if (nx[7] !== (bytes[5] >> 7 & 1)) begin errs[7] = errs[7] + 1; bad = bad + 1; if (errs[7] <= 2) $display("  mismatch n_47 (node 47) at sample %0d", samples); end
          if (nx[8] !== (bytes[6] >> 2 & 1)) begin errs[8] = errs[8] + 1; bad = bad + 1; if (errs[8] <= 2) $display("  mismatch n_50 (node 50) at sample %0d", samples); end
          if (nx[9] !== (bytes[6] >> 7 & 1)) begin errs[9] = errs[9] + 1; bad = bad + 1; if (errs[9] <= 2) $display("  mismatch n_55 (node 55) at sample %0d", samples); end
          if (nx[10] !== (bytes[7] >> 0 & 1)) begin errs[10] = errs[10] + 1; bad = bad + 1; if (errs[10] <= 2) $display("  mismatch pipeUNK34 (node 56) at sample %0d", samples); end
          if (nx[11] !== (bytes[8] >> 2 & 1)) begin errs[11] = errs[11] + 1; bad = bad + 1; if (errs[11] <= 2) $display("  mismatch n_66 (node 66) at sample %0d", samples); end
          if (nx[12] !== (bytes[8] >> 5 & 1)) begin errs[12] = errs[12] + 1; bad = bad + 1; if (errs[12] <= 2) $display("  mismatch p7 (node 69) at sample %0d", samples); end
          if (nx[13] !== (bytes[9] >> 1 & 1)) begin errs[13] = errs[13] + 1; bad = bad + 1; if (errs[13] <= 2) $display("  mismatch pipeUNK27 (node 73) at sample %0d", samples); end
          if (nx[14] !== (bytes[10] >> 6 & 1)) begin errs[14] = errs[14] + 1; bad = bad + 1; if (errs[14] <= 2) $display("  mismatch n_86 (node 86) at sample %0d", samples); end
          if (nx[15] !== (bytes[11] >> 0 & 1)) begin errs[15] = errs[15] + 1; bad = bad + 1; if (errs[15] <= 2) $display("  mismatch n_88 (node 88) at sample %0d", samples); end
          if (nx[16] !== (bytes[11] >> 6 & 1)) begin errs[16] = errs[16] + 1; bad = bad + 1; if (errs[16] <= 2) $display("  mismatch n_94 (node 94) at sample %0d", samples); end
          if (nx[17] !== (bytes[11] >> 7 & 1)) begin errs[17] = errs[17] + 1; bad = bad + 1; if (errs[17] <= 2) $display("  mismatch n_95 (node 95) at sample %0d", samples); end
          if (nx[18] !== (bytes[12] >> 4 & 1)) begin errs[18] = errs[18] + 1; bad = bad + 1; if (errs[18] <= 2) $display("  mismatch n_100 (node 100) at sample %0d", samples); end
          if (nx[19] !== (bytes[12] >> 5 & 1)) begin errs[19] = errs[19] + 1; bad = bad + 1; if (errs[19] <= 2) $display("  mismatch n_101 (node 101) at sample %0d", samples); end
          if (nx[20] !== (bytes[14] >> 4 & 1)) begin errs[20] = errs[20] + 1; bad = bad + 1; if (errs[20] <= 2) $display("  mismatch notidl0 (node 116) at sample %0d", samples); end
          if (nx[21] !== (bytes[16] >> 7 & 1)) begin errs[21] = errs[21] + 1; bad = bad + 1; if (errs[21] <= 2) $display("  mismatch n_135 (node 135) at sample %0d", samples); end
          if (nx[22] !== (bytes[17] >> 2 & 1)) begin errs[22] = errs[22] + 1; bad = bad + 1; if (errs[22] <= 2) $display("  mismatch n_138 (node 138) at sample %0d", samples); end
          if (nx[23] !== (bytes[17] >> 4 & 1)) begin errs[23] = errs[23] + 1; bad = bad + 1; if (errs[23] <= 2) $display("  mismatch dpc27_SBADH (node 140) at sample %0d", samples); end
          if (nx[24] !== (bytes[18] >> 6 & 1)) begin errs[24] = errs[24] + 1; bad = bad + 1; if (errs[24] <= 2) $display("  mismatch n_150 (node 150) at sample %0d", samples); end
          if (nx[25] !== (bytes[18] >> 7 & 1)) begin errs[25] = errs[25] + 1; bad = bad + 1; if (errs[25] <= 2) $display("  mismatch pipeUNK39 (node 151) at sample %0d", samples); end
          if (nx[26] !== (bytes[19] >> 6 & 1)) begin errs[26] = errs[26] + 1; bad = bad + 1; if (errs[26] <= 2) $display("  mismatch notdor7 (node 158) at sample %0d", samples); end
          if (nx[27] !== (bytes[20] >> 4 & 1)) begin errs[27] = errs[27] + 1; bad = bad + 1; if (errs[27] <= 2) $display("  mismatch DC78.phi2 (node 164) at sample %0d", samples); end
          if (nx[28] !== (bytes[21] >> 2 & 1)) begin errs[28] = errs[28] + 1; bad = bad + 1; if (errs[28] <= 2) $display("  mismatch pipeVectorA1 (node 170) at sample %0d", samples); end
          if (nx[29] !== (bytes[21] >> 3 & 1)) begin errs[29] = errs[29] + 1; bad = bad + 1; if (errs[29] <= 2) $display("  mismatch n_171 (node 171) at sample %0d", samples); end
          if (nx[30] !== (bytes[23] >> 6 & 1)) begin errs[30] = errs[30] + 1; bad = bad + 1; if (errs[30] <= 2) $display("  mismatch n_190 (node 190) at sample %0d", samples); end
          if (nx[31] !== (bytes[24] >> 5 & 1)) begin errs[31] = errs[31] + 1; bad = bad + 1; if (errs[31] <= 2) $display("  mismatch pipeUNK37 (node 197) at sample %0d", samples); end
          if (nx[32] !== (bytes[24] >> 7 & 1)) begin errs[32] = errs[32] + 1; bad = bad + 1; if (errs[32] <= 2) $display("  mismatch pipeUNK09 (node 199) at sample %0d", samples); end
          if (nx[33] !== (bytes[25] >> 2 & 1)) begin errs[33] = errs[33] + 1; bad = bad + 1; if (errs[33] <= 2) $display("  mismatch n_202 (node 202) at sample %0d", samples); end
          if (nx[34] !== (bytes[25] >> 3 & 1)) begin errs[34] = errs[34] + 1; bad = bad + 1; if (errs[34] <= 2) $display("  mismatch dpc29_0ADH17 (node 203) at sample %0d", samples); end
          if (nx[35] !== (bytes[26] >> 2 & 1)) begin errs[35] = errs[35] + 1; bad = bad + 1; if (errs[35] <= 2) $display("  mismatch n_210 (node 210) at sample %0d", samples); end
          if (nx[36] !== (bytes[26] >> 6 & 1)) begin errs[36] = errs[36] + 1; bad = bad + 1; if (errs[36] <= 2) $display("  mismatch dpc19_ADDSB7 (node 214) at sample %0d", samples); end
          if (nx[37] !== (bytes[26] >> 7 & 1)) begin errs[37] = errs[37] + 1; bad = bad + 1; if (errs[37] <= 2) $display("  mismatch pipeUNK07 (node 215) at sample %0d", samples); end
          if (nx[38] !== (bytes[27] >> 6 & 1)) begin errs[38] = errs[38] + 1; bad = bad + 1; if (errs[38] <= 2) $display("  mismatch notdor0 (node 222) at sample %0d", samples); end
          if (nx[39] !== (bytes[27] >> 7 & 1)) begin errs[39] = errs[39] + 1; bad = bad + 1; if (errs[39] <= 2) $display("  mismatch n_223 (node 223) at sample %0d", samples); end
          if (nx[40] !== (bytes[28] >> 2 & 1)) begin errs[40] = errs[40] + 1; bad = bad + 1; if (errs[40] <= 2) $display("  mismatch n_226 (node 226) at sample %0d", samples); end
          if (nx[41] !== (bytes[33] >> 2 & 1)) begin errs[41] = errs[41] + 1; bad = bad + 1; if (errs[41] <= 2) $display("  mismatch n_266 (node 266) at sample %0d", samples); end
          if (nx[42] !== (bytes[36] >> 6 & 1)) begin errs[42] = errs[42] + 1; bad = bad + 1; if (errs[42] <= 2) $display("  mismatch pipeUNK20 (node 294) at sample %0d", samples); end
          if (nx[43] !== (bytes[37] >> 1 & 1)) begin errs[43] = errs[43] + 1; bad = bad + 1; if (errs[43] <= 2) $display("  mismatch #NMIP (node 297) at sample %0d", samples); end
          if (nx[44] !== (bytes[40] >> 2 & 1)) begin errs[44] = errs[44] + 1; bad = bad + 1; if (errs[44] <= 2) $display("  mismatch n_322 (node 322) at sample %0d", samples); end
          if (nx[45] !== (bytes[40] >> 3 & 1)) begin errs[45] = errs[45] + 1; bad = bad + 1; if (errs[45] <= 2) $display("  mismatch n_323 (node 323) at sample %0d", samples); end
          if (nx[46] !== (bytes[41] >> 2 & 1)) begin errs[46] = errs[46] + 1; bad = bad + 1; if (errs[46] <= 2) $display("  mismatch n_330 (node 330) at sample %0d", samples); end
          if (nx[47] !== (bytes[42] >> 2 & 1)) begin errs[47] = errs[47] + 1; bad = bad + 1; if (errs[47] <= 2) $display("  mismatch pipeUNK08 (node 338) at sample %0d", samples); end
          if (nx[48] !== (bytes[42] >> 3 & 1)) begin errs[48] = errs[48] + 1; bad = bad + 1; if (errs[48] <= 2) $display("  mismatch n_339 (node 339) at sample %0d", samples); end
          if (nx[49] !== (bytes[43] >> 2 & 1)) begin errs[49] = errs[49] + 1; bad = bad + 1; if (errs[49] <= 2) $display("  mismatch n_346 (node 346) at sample %0d", samples); end
          if (nx[50] !== (bytes[43] >> 4 & 1)) begin errs[50] = errs[50] + 1; bad = bad + 1; if (errs[50] <= 2) $display("  mismatch p3 (node 348) at sample %0d", samples); end
          if (nx[51] !== (bytes[44] >> 1 & 1)) begin errs[51] = errs[51] + 1; bad = bad + 1; if (errs[51] <= 2) $display("  mismatch RnWstretched (node 353) at sample %0d", samples); end
          if (nx[52] !== (bytes[44] >> 5 & 1)) begin errs[52] = errs[52] + 1; bad = bad + 1; if (errs[52] <= 2) $display("  mismatch pipeVectorA0 (node 357) at sample %0d", samples); end
          if (nx[53] !== (bytes[44] >> 7 & 1)) begin errs[53] = errs[53] + 1; bad = bad + 1; if (errs[53] <= 2) $display("  mismatch n_359 (node 359) at sample %0d", samples); end
          if (nx[54] !== (bytes[45] >> 2 & 1)) begin errs[54] = errs[54] + 1; bad = bad + 1; if (errs[54] <= 2) $display("  mismatch dpc14_SRS (node 362) at sample %0d", samples); end
          if (nx[55] !== (bytes[45] >> 7 & 1)) begin errs[55] = errs[55] + 1; bad = bad + 1; if (errs[55] <= 2) $display("  mismatch n_367 (node 367) at sample %0d", samples); end
          if (nx[56] !== (bytes[47] >> 4 & 1)) begin errs[56] = errs[56] + 1; bad = bad + 1; if (errs[56] <= 2) $display("  mismatch n_380 (node 380) at sample %0d", samples); end
          if (nx[57] !== (bytes[47] >> 5 & 1)) begin errs[57] = errs[57] + 1; bad = bad + 1; if (errs[57] <= 2) $display("  mismatch n_381 (node 381) at sample %0d", samples); end
          if (nx[58] !== (bytes[49] >> 1 & 1)) begin errs[58] = errs[58] + 1; bad = bad + 1; if (errs[58] <= 2) $display("  mismatch n_393 (node 393) at sample %0d", samples); end
          if (nx[59] !== (bytes[49] >> 3 & 1)) begin errs[59] = errs[59] + 1; bad = bad + 1; if (errs[59] <= 2) $display("  mismatch n_395 (node 395) at sample %0d", samples); end
          if (nx[60] !== (bytes[49] >> 6 & 1)) begin errs[60] = errs[60] + 1; bad = bad + 1; if (errs[60] <= 2) $display("  mismatch n_398 (node 398) at sample %0d", samples); end
          if (nx[61] !== (bytes[50] >> 2 & 1)) begin errs[61] = errs[61] + 1; bad = bad + 1; if (errs[61] <= 2) $display("  mismatch n_402 (node 402) at sample %0d", samples); end
          if (nx[62] !== (bytes[51] >> 0 & 1)) begin errs[62] = errs[62] + 1; bad = bad + 1; if (errs[62] <= 2) $display("  mismatch n_408 (node 408) at sample %0d", samples); end
          if (nx[63] !== (bytes[51] >> 7 & 1)) begin errs[63] = errs[63] + 1; bad = bad + 1; if (errs[63] <= 2) $display("  mismatch n_415 (node 415) at sample %0d", samples); end
          if (nx[64] !== (bytes[53] >> 2 & 1)) begin errs[64] = errs[64] + 1; bad = bad + 1; if (errs[64] <= 2) $display("  mismatch n_426 (node 426) at sample %0d", samples); end
          if (nx[65] !== (bytes[53] >> 7 & 1)) begin errs[65] = errs[65] + 1; bad = bad + 1; if (errs[65] <= 2) $display("  mismatch n_431 (node 431) at sample %0d", samples); end
          if (nx[66] !== (bytes[55] >> 3 & 1)) begin errs[66] = errs[66] + 1; bad = bad + 1; if (errs[66] <= 2) $display("  mismatch pipeUNK06 (node 443) at sample %0d", samples); end
          if (nx[67] !== (bytes[56] >> 1 & 1)) begin errs[67] = errs[67] + 1; bad = bad + 1; if (errs[67] <= 2) $display("  mismatch pipephi2Reset0 (node 449) at sample %0d", samples); end
          if (nx[68] !== (bytes[56] >> 6 & 1)) begin errs[68] = errs[68] + 1; bad = bad + 1; if (errs[68] <= 2) $display("  mismatch n_454 (node 454) at sample %0d", samples); end
          if (nx[69] !== (bytes[56] >> 7 & 1)) begin errs[69] = errs[69] + 1; bad = bad + 1; if (errs[69] <= 2) $display("  mismatch n_455 (node 455) at sample %0d", samples); end
          if (nx[70] !== (bytes[57] >> 0 & 1)) begin errs[70] = errs[70] + 1; bad = bad + 1; if (errs[70] <= 2) $display("  mismatch pipeUNK40 (node 456) at sample %0d", samples); end
          if (nx[71] !== (bytes[57] >> 3 & 1)) begin errs[71] = errs[71] + 1; bad = bad + 1; if (errs[71] <= 2) $display("  mismatch n_459 (node 459) at sample %0d", samples); end
          if (nx[72] !== (bytes[57] >> 4 & 1)) begin errs[72] = errs[72] + 1; bad = bad + 1; if (errs[72] <= 2) $display("  mismatch n_460 (node 460) at sample %0d", samples); end
          if (nx[73] !== (bytes[59] >> 3 & 1)) begin errs[73] = errs[73] + 1; bad = bad + 1; if (errs[73] <= 2) $display("  mismatch n_475 (node 475) at sample %0d", samples); end
          if (nx[74] !== (bytes[65] >> 1 & 1)) begin errs[74] = errs[74] + 1; bad = bad + 1; if (errs[74] <= 2) $display("  mismatch n_521 (node 521) at sample %0d", samples); end
          if (nx[75] !== (bytes[65] >> 7 & 1)) begin errs[75] = errs[75] + 1; bad = bad + 1; if (errs[75] <= 2) $display("  mismatch notdor1 (node 527) at sample %0d", samples); end
          if (nx[76] !== (bytes[67] >> 3 & 1)) begin errs[76] = errs[76] + 1; bad = bad + 1; if (errs[76] <= 2) $display("  mismatch sync (node 539) at sample %0d", samples); end
          if (nx[77] !== (bytes[69] >> 5 & 1)) begin errs[77] = errs[77] + 1; bad = bad + 1; if (errs[77] <= 2) $display("  mismatch n_557 (node 557) at sample %0d", samples); end
          if (nx[78] !== (bytes[69] >> 7 & 1)) begin errs[78] = errs[78] + 1; bad = bad + 1; if (errs[78] <= 2) $display("  mismatch #notRdy0.delay (node 559) at sample %0d", samples); end
          if (nx[79] !== (bytes[70] >> 1 & 1)) begin errs[79] = errs[79] + 1; bad = bad + 1; if (errs[79] <= 2) $display("  mismatch pipeUNK22 (node 561) at sample %0d", samples); end
          if (nx[80] !== (bytes[70] >> 2 & 1)) begin errs[80] = errs[80] + 1; bad = bad + 1; if (errs[80] <= 2) $display("  mismatch n_562 (node 562) at sample %0d", samples); end
          if (nx[81] !== (bytes[71] >> 1 & 1)) begin errs[81] = errs[81] + 1; bad = bad + 1; if (errs[81] <= 2) $display("  mismatch n_569 (node 569) at sample %0d", samples); end
          if (nx[82] !== (bytes[72] >> 4 & 1)) begin errs[82] = errs[82] + 1; bad = bad + 1; if (errs[82] <= 2) $display("  mismatch n_580 (node 580) at sample %0d", samples); end
          if (nx[83] !== (bytes[72] >> 5 & 1)) begin errs[83] = errs[83] + 1; bad = bad + 1; if (errs[83] <= 2) $display("  mismatch n_581 (node 581) at sample %0d", samples); end
          if (nx[84] !== (bytes[73] >> 1 & 1)) begin errs[84] = errs[84] + 1; bad = bad + 1; if (errs[84] <= 2) $display("  mismatch n_585 (node 585) at sample %0d", samples); end
          if (nx[85] !== (bytes[73] >> 6 & 1)) begin errs[85] = errs[85] + 1; bad = bad + 1; if (errs[85] <= 2) $display("  mismatch n_590 (node 590) at sample %0d", samples); end
          if (nx[86] !== (bytes[74] >> 5 & 1)) begin errs[86] = errs[86] + 1; bad = bad + 1; if (errs[86] <= 2) $display("  mismatch n_597 (node 597) at sample %0d", samples); end
          if (nx[87] !== (bytes[74] >> 7 & 1)) begin errs[87] = errs[87] + 1; bad = bad + 1; if (errs[87] <= 2) $display("  mismatch n_599 (node 599) at sample %0d", samples); end
          if (nx[88] !== (bytes[76] >> 6 & 1)) begin errs[88] = errs[88] + 1; bad = bad + 1; if (errs[88] <= 2) $display("  mismatch pipeUNK31 (node 614) at sample %0d", samples); end
          if (nx[89] !== (bytes[77] >> 3 & 1)) begin errs[89] = errs[89] + 1; bad = bad + 1; if (errs[89] <= 2) $display("  mismatch n_619 (node 619) at sample %0d", samples); end
          if (nx[90] !== (bytes[77] >> 5 & 1)) begin errs[90] = errs[90] + 1; bad = bad + 1; if (errs[90] <= 2) $display("  mismatch n_621 (node 621) at sample %0d", samples); end
          if (nx[91] !== (bytes[78] >> 3 & 1)) begin errs[91] = errs[91] + 1; bad = bad + 1; if (errs[91] <= 2) $display("  mismatch p1 (node 627) at sample %0d", samples); end
          if (nx[92] !== (bytes[79] >> 1 & 1)) begin errs[92] = errs[92] + 1; bad = bad + 1; if (errs[92] <= 2) $display("  mismatch n_633 (node 633) at sample %0d", samples); end
          if (nx[93] !== (bytes[79] >> 2 & 1)) begin errs[93] = errs[93] + 1; bad = bad + 1; if (errs[93] <= 2) $display("  mismatch n_634 (node 634) at sample %0d", samples); end
          if (nx[94] !== (bytes[79] >> 3 & 1)) begin errs[94] = errs[94] + 1; bad = bad + 1; if (errs[94] <= 2) $display("  mismatch n_635 (node 635) at sample %0d", samples); end
          if (nx[95] !== (bytes[80] >> 2 & 1)) begin errs[95] = errs[95] + 1; bad = bad + 1; if (errs[95] <= 2) $display("  mismatch n_642 (node 642) at sample %0d", samples); end
          if (nx[96] !== (bytes[80] >> 4 & 1)) begin errs[96] = errs[96] + 1; bad = bad + 1; if (errs[96] <= 2) $display("  mismatch n_644 (node 644) at sample %0d", samples); end
          if (nx[97] !== (bytes[81] >> 5 & 1)) begin errs[97] = errs[97] + 1; bad = bad + 1; if (errs[97] <= 2) $display("  mismatch n_653 (node 653) at sample %0d", samples); end
          if (nx[98] !== (bytes[82] >> 0 & 1)) begin errs[98] = errs[98] + 1; bad = bad + 1; if (errs[98] <= 2) $display("  mismatch n_656 (node 656) at sample %0d", samples); end
          if (nx[99] !== (bytes[82] >> 3 & 1)) begin errs[99] = errs[99] + 1; bad = bad + 1; if (errs[99] <= 2) $display("  mismatch n_659 (node 659) at sample %0d", samples); end
          if (nx[100] !== (bytes[83] >> 2 & 1)) begin errs[100] = errs[100] + 1; bad = bad + 1; if (errs[100] <= 2) $display("  mismatch n_666 (node 666) at sample %0d", samples); end
          if (nx[101] !== (bytes[83] >> 7 & 1)) begin errs[101] = errs[101] + 1; bad = bad + 1; if (errs[101] <= 2) $display("  mismatch n_671 (node 671) at sample %0d", samples); end
          if (nx[102] !== (bytes[84] >> 3 & 1)) begin errs[102] = errs[102] + 1; bad = bad + 1; if (errs[102] <= 2) $display("  mismatch IRQP (node 675) at sample %0d", samples); end
          if (nx[103] !== (bytes[85] >> 0 & 1)) begin errs[103] = errs[103] + 1; bad = bad + 1; if (errs[103] <= 2) $display("  mismatch n_680 (node 680) at sample %0d", samples); end
          if (nx[104] !== (bytes[85] >> 3 & 1)) begin errs[104] = errs[104] + 1; bad = bad + 1; if (errs[104] <= 2) $display("  mismatch pipedpc28 (node 683) at sample %0d", samples); end
          if (nx[105] !== (bytes[86] >> 0 & 1)) begin errs[105] = errs[105] + 1; bad = bad + 1; if (errs[105] <= 2) $display("  mismatch n_688 (node 688) at sample %0d", samples); end
          if (nx[106] !== (bytes[87] >> 2 & 1)) begin errs[106] = errs[106] + 1; bad = bad + 1; if (errs[106] <= 2) $display("  mismatch n_698 (node 698) at sample %0d", samples); end
          if (nx[107] !== (bytes[88] >> 2 & 1)) begin errs[107] = errs[107] + 1; bad = bad + 1; if (errs[107] <= 2) $display("  mismatch pipeT3out (node 706) at sample %0d", samples); end
          if (nx[108] !== (bytes[88] >> 7 & 1)) begin errs[108] = errs[108] + 1; bad = bad + 1; if (errs[108] <= 2) $display("  mismatch n_711 (node 711) at sample %0d", samples); end
          if (nx[109] !== (bytes[89] >> 4 & 1)) begin errs[109] = errs[109] + 1; bad = bad + 1; if (errs[109] <= 2) $display("  mismatch n_716 (node 716) at sample %0d", samples); end
          if (nx[110] !== (bytes[91] >> 1 & 1)) begin errs[110] = errs[110] + 1; bad = bad + 1; if (errs[110] <= 2) $display("  mismatch pipeUNK36 (node 729) at sample %0d", samples); end
          if (nx[111] !== (bytes[92] >> 6 & 1)) begin errs[111] = errs[111] + 1; bad = bad + 1; if (errs[111] <= 2) $display("  mismatch n_742 (node 742) at sample %0d", samples); end
          if (nx[112] !== (bytes[94] >> 4 & 1)) begin errs[112] = errs[112] + 1; bad = bad + 1; if (errs[112] <= 2) $display("  mismatch n_756 (node 756) at sample %0d", samples); end
          if (nx[113] !== (bytes[94] >> 6 & 1)) begin errs[113] = errs[113] + 1; bad = bad + 1; if (errs[113] <= 2) $display("  mismatch pd0 (node 758) at sample %0d", samples); end
          if (nx[114] !== (bytes[94] >> 7 & 1)) begin errs[114] = errs[114] + 1; bad = bad + 1; if (errs[114] <= 2) $display("  mismatch n_759 (node 759) at sample %0d", samples); end
          if (nx[115] !== (bytes[95] >> 0 & 1)) begin errs[115] = errs[115] + 1; bad = bad + 1; if (errs[115] <= 2) $display("  mismatch n_760 (node 760) at sample %0d", samples); end
          if (nx[116] !== (bytes[95] >> 6 & 1)) begin errs[116] = errs[116] + 1; bad = bad + 1; if (errs[116] <= 2) $display("  mismatch n_766 (node 766) at sample %0d", samples); end
          if (nx[117] !== (bytes[97] >> 4 & 1)) begin errs[117] = errs[117] + 1; bad = bad + 1; if (errs[117] <= 2) $display("  mismatch #pchp0 (node 780) at sample %0d", samples); end
          if (nx[118] !== (bytes[98] >> 1 & 1)) begin errs[118] = errs[118] + 1; bad = bad + 1; if (errs[118] <= 2) $display("  mismatch n_785 (node 785) at sample %0d", samples); end
          if (nx[119] !== (bytes[99] >> 0 & 1)) begin errs[119] = errs[119] + 1; bad = bad + 1; if (errs[119] <= 2) $display("  mismatch #TWOCYCLE.phi1 (node 792) at sample %0d", samples); end
          if (nx[120] !== (bytes[99] >> 4 & 1)) begin errs[120] = errs[120] + 1; bad = bad + 1; if (errs[120] <= 2) $display("  mismatch n_796 (node 796) at sample %0d", samples); end
          if (nx[121] !== (bytes[99] >> 7 & 1)) begin errs[121] = errs[121] + 1; bad = bad + 1; if (errs[121] <= 2) $display("  mismatch n_799 (node 799) at sample %0d", samples); end
          if (nx[122] !== (bytes[100] >> 5 & 1)) begin errs[122] = errs[122] + 1; bad = bad + 1; if (errs[122] <= 2) $display("  mismatch n_805 (node 805) at sample %0d", samples); end
          if (nx[123] !== (bytes[100] >> 7 & 1)) begin errs[123] = errs[123] + 1; bad = bad + 1; if (errs[123] <= 2) $display("  mismatch n_807 (node 807) at sample %0d", samples); end
          if (nx[124] !== (bytes[102] >> 0 & 1)) begin errs[124] = errs[124] + 1; bad = bad + 1; if (errs[124] <= 2) $display("  mismatch n_816 (node 816) at sample %0d", samples); end
          if (nx[125] !== (bytes[102] >> 7 & 1)) begin errs[125] = errs[125] + 1; bad = bad + 1; if (errs[125] <= 2) $display("  mismatch notdor3 (node 823) at sample %0d", samples); end
          if (nx[126] !== (bytes[103] >> 2 & 1)) begin errs[126] = errs[126] + 1; bad = bad + 1; if (errs[126] <= 2) $display("  mismatch n_826 (node 826) at sample %0d", samples); end
          if (nx[127] !== (bytes[106] >> 0 & 1)) begin errs[127] = errs[127] + 1; bad = bad + 1; if (errs[127] <= 2) $display("  mismatch pipeUNK33 (node 848) at sample %0d", samples); end
          if (nx[128] !== (bytes[106] >> 6 & 1)) begin errs[128] = errs[128] + 1; bad = bad + 1; if (errs[128] <= 2) $display("  mismatch n_854 (node 854) at sample %0d", samples); end
          if (nx[129] !== (bytes[106] >> 7 & 1)) begin errs[129] = errs[129] + 1; bad = bad + 1; if (errs[129] <= 2) $display("  mismatch n_855 (node 855) at sample %0d", samples); end
          if (nx[130] !== (bytes[107] >> 0 & 1)) begin errs[130] = errs[130] + 1; bad = bad + 1; if (errs[130] <= 2) $display("  mismatch n_856 (node 856) at sample %0d", samples); end
          if (nx[131] !== (bytes[107] >> 7 & 1)) begin errs[131] = errs[131] + 1; bad = bad + 1; if (errs[131] <= 2) $display("  mismatch dpc43_DL/DB (node 863) at sample %0d", samples); end
          if (nx[132] !== (bytes[108] >> 1 & 1)) begin errs[132] = errs[132] + 1; bad = bad + 1; if (errs[132] <= 2) $display("  mismatch n_865 (node 865) at sample %0d", samples); end
          if (nx[133] !== (bytes[108] >> 5 & 1)) begin errs[133] = errs[133] + 1; bad = bad + 1; if (errs[133] <= 2) $display("  mismatch n_869 (node 869) at sample %0d", samples); end
          if (nx[134] !== (bytes[109] >> 1 & 1)) begin errs[134] = errs[134] + 1; bad = bad + 1; if (errs[134] <= 2) $display("  mismatch notdor4 (node 873) at sample %0d", samples); end
          if (nx[135] !== (bytes[109] >> 6 & 1)) begin errs[135] = errs[135] + 1; bad = bad + 1; if (errs[135] <= 2) $display("  mismatch n_878 (node 878) at sample %0d", samples); end
          if (nx[136] !== (bytes[111] >> 6 & 1)) begin errs[136] = errs[136] + 1; bad = bad + 1; if (errs[136] <= 2) $display("  mismatch pd3 (node 894) at sample %0d", samples); end
          if (nx[137] !== (bytes[112] >> 3 & 1)) begin errs[137] = errs[137] + 1; bad = bad + 1; if (errs[137] <= 2) $display("  mismatch pipeUNK18 (node 899) at sample %0d", samples); end
          if (nx[138] !== (bytes[112] >> 6 & 1)) begin errs[138] = errs[138] + 1; bad = bad + 1; if (errs[138] <= 2) $display("  mismatch n_902 (node 902) at sample %0d", samples); end
          if (nx[139] !== (bytes[112] >> 7 & 1)) begin errs[139] = errs[139] + 1; bad = bad + 1; if (errs[139] <= 2) $display("  mismatch n_903 (node 903) at sample %0d", samples); end
          if (nx[140] !== (bytes[114] >> 0 & 1)) begin errs[140] = errs[140] + 1; bad = bad + 1; if (errs[140] <= 2) $display("  mismatch n_912 (node 912) at sample %0d", samples); end
          if (nx[141] !== (bytes[114] >> 2 & 1)) begin errs[141] = errs[141] + 1; bad = bad + 1; if (errs[141] <= 2) $display("  mismatch n_914 (node 914) at sample %0d", samples); end
          if (nx[142] !== (bytes[115] >> 2 & 1)) begin errs[142] = errs[142] + 1; bad = bad + 1; if (errs[142] <= 2) $display("  mismatch n_922 (node 922) at sample %0d", samples); end
          if (nx[143] !== (bytes[117] >> 4 & 1)) begin errs[143] = errs[143] + 1; bad = bad + 1; if (errs[143] <= 2) $display("  mismatch pipeT5out (node 940) at sample %0d", samples); end
          if (nx[144] !== (bytes[120] >> 0 & 1)) begin errs[144] = errs[144] + 1; bad = bad + 1; if (errs[144] <= 2) $display("  mismatch pipeUNK32 (node 960) at sample %0d", samples); end
          if (nx[145] !== (bytes[120] >> 3 & 1)) begin errs[145] = errs[145] + 1; bad = bad + 1; if (errs[145] <= 2) $display("  mismatch n_963 (node 963) at sample %0d", samples); end
          if (nx[146] !== (bytes[121] >> 0 & 1)) begin errs[146] = errs[146] + 1; bad = bad + 1; if (errs[146] <= 2) $display("  mismatch n_968 (node 968) at sample %0d", samples); end
          if (nx[147] !== (bytes[121] >> 4 & 1)) begin errs[147] = errs[147] + 1; bad = bad + 1; if (errs[147] <= 2) $display("  mismatch n_972 (node 972) at sample %0d", samples); end
          if (nx[148] !== (bytes[121] >> 6 & 1)) begin errs[148] = errs[148] + 1; bad = bad + 1; if (errs[148] <= 2) $display("  mismatch pipeUNK02 (node 974) at sample %0d", samples); end
          if (nx[149] !== (bytes[121] >> 7 & 1)) begin errs[149] = errs[149] + 1; bad = bad + 1; if (errs[149] <= 2) $display("  mismatch n_975 (node 975) at sample %0d", samples); end
          if (nx[150] !== (bytes[122] >> 6 & 1)) begin errs[150] = errs[150] + 1; bad = bad + 1; if (errs[150] <= 2) $display("  mismatch n_982 (node 982) at sample %0d", samples); end
          if (nx[151] !== (bytes[124] >> 2 & 1)) begin errs[151] = errs[151] + 1; bad = bad + 1; if (errs[151] <= 2) $display("  mismatch n_994 (node 994) at sample %0d", samples); end
          if (nx[152] !== (bytes[124] >> 7 & 1)) begin errs[152] = errs[152] + 1; bad = bad + 1; if (errs[152] <= 2) $display("  mismatch n_999 (node 999) at sample %0d", samples); end
          if (nx[153] !== (bytes[126] >> 0 & 1)) begin errs[153] = errs[153] + 1; bad = bad + 1; if (errs[153] <= 2) $display("  mismatch pipeUNK29 (node 1008) at sample %0d", samples); end
          if (nx[154] !== (bytes[128] >> 6 & 1)) begin errs[154] = errs[154] + 1; bad = bad + 1; if (errs[154] <= 2) $display("  mismatch n_1030 (node 1030) at sample %0d", samples); end
          if (nx[155] !== (bytes[129] >> 0 & 1)) begin errs[155] = errs[155] + 1; bad = bad + 1; if (errs[155] <= 2) $display("  mismatch NMIP (node 1032) at sample %0d", samples); end
          if (nx[156] !== (bytes[129] >> 4 & 1)) begin errs[156] = errs[156] + 1; bad = bad + 1; if (errs[156] <= 2) $display("  mismatch pipephi2Reset0x (node 1036) at sample %0d", samples); end
          if (nx[157] !== (bytes[130] >> 1 & 1)) begin errs[157] = errs[157] + 1; bad = bad + 1; if (errs[157] <= 2) $display("  mismatch n_1041 (node 1041) at sample %0d", samples); end
          if (nx[158] !== (bytes[131] >> 1 & 1)) begin errs[158] = errs[158] + 1; bad = bad + 1; if (errs[158] <= 2) $display("  mismatch n_1049 (node 1049) at sample %0d", samples); end
          if (nx[159] !== (bytes[132] >> 3 & 1)) begin errs[159] = errs[159] + 1; bad = bad + 1; if (errs[159] <= 2) $display("  mismatch n_1059 (node 1059) at sample %0d", samples); end
          if (nx[160] !== (bytes[135] >> 0 & 1)) begin errs[160] = errs[160] + 1; bad = bad + 1; if (errs[160] <= 2) $display("  mismatch n_1080 (node 1080) at sample %0d", samples); end
          if (nx[161] !== (bytes[137] >> 4 & 1)) begin errs[161] = errs[161] + 1; bad = bad + 1; if (errs[161] <= 2) $display("  mismatch n_1100 (node 1100) at sample %0d", samples); end
          if (nx[162] !== (bytes[137] >> 7 & 1)) begin errs[162] = errs[162] + 1; bad = bad + 1; if (errs[162] <= 2) $display("  mismatch n_1103 (node 1103) at sample %0d", samples); end
          if (nx[163] !== (bytes[138] >> 0 & 1)) begin errs[163] = errs[163] + 1; bad = bad + 1; if (errs[163] <= 2) $display("  mismatch pipeUNK42 (node 1104) at sample %0d", samples); end
          if (nx[164] !== (bytes[139] >> 1 & 1)) begin errs[164] = errs[164] + 1; bad = bad + 1; if (errs[164] <= 2) $display("  mismatch n_1113 (node 1113) at sample %0d", samples); end
          if (nx[165] !== (bytes[139] >> 6 & 1)) begin errs[165] = errs[165] + 1; bad = bad + 1; if (errs[165] <= 2) $display("  mismatch n_1118 (node 1118) at sample %0d", samples); end
          if (nx[166] !== (bytes[140] >> 1 & 1)) begin errs[166] = errs[166] + 1; bad = bad + 1; if (errs[166] <= 2) $display("  mismatch n_1121 (node 1121) at sample %0d", samples); end
          if (nx[167] !== (bytes[140] >> 4 & 1)) begin errs[167] = errs[167] + 1; bad = bad + 1; if (errs[167] <= 2) $display("  mismatch n_1124 (node 1124) at sample %0d", samples); end
          if (nx[168] !== (bytes[140] >> 6 & 1)) begin errs[168] = errs[168] + 1; bad = bad + 1; if (errs[168] <= 2) $display("  mismatch n_1126 (node 1126) at sample %0d", samples); end
          if (nx[169] !== (bytes[141] >> 3 & 1)) begin errs[169] = errs[169] + 1; bad = bad + 1; if (errs[169] <= 2) $display("  mismatch pipe#WR.phi2 (node 1131) at sample %0d", samples); end
          if (nx[170] !== (bytes[141] >> 4 & 1)) begin errs[170] = errs[170] + 1; bad = bad + 1; if (errs[170] <= 2) $display("  mismatch n_1132 (node 1132) at sample %0d", samples); end
          if (nx[171] !== (bytes[143] >> 5 & 1)) begin errs[171] = errs[171] + 1; bad = bad + 1; if (errs[171] <= 2) $display("  mismatch n_1149 (node 1149) at sample %0d", samples); end
          if (nx[172] !== (bytes[145] >> 1 & 1)) begin errs[172] = errs[172] + 1; bad = bad + 1; if (errs[172] <= 2) $display("  mismatch n_1161 (node 1161) at sample %0d", samples); end
          if (nx[173] !== (bytes[147] >> 1 & 1)) begin errs[173] = errs[173] + 1; bad = bad + 1; if (errs[173] <= 2) $display("  mismatch n_1177 (node 1177) at sample %0d", samples); end
          if (nx[174] !== (bytes[148] >> 5 & 1)) begin errs[174] = errs[174] + 1; bad = bad + 1; if (errs[174] <= 2) $display("  mismatch n_1189 (node 1189) at sample %0d", samples); end
          if (nx[175] !== (bytes[148] >> 7 & 1)) begin errs[175] = errs[175] + 1; bad = bad + 1; if (errs[175] <= 2) $display("  mismatch n_1191 (node 1191) at sample %0d", samples); end
          if (nx[176] !== (bytes[151] >> 4 & 1)) begin errs[176] = errs[176] + 1; bad = bad + 1; if (errs[176] <= 2) $display("  mismatch s6 (node 1212) at sample %0d", samples); end
          if (nx[177] !== (bytes[154] >> 3 & 1)) begin errs[177] = errs[177] + 1; bad = bad + 1; if (errs[177] <= 2) $display("  mismatch dpc32_PCHADH (node 1235) at sample %0d", samples); end
          if (nx[178] !== (bytes[156] >> 1 & 1)) begin errs[178] = errs[178] + 1; bad = bad + 1; if (errs[178] <= 2) $display("  mismatch n_1249 (node 1249) at sample %0d", samples); end
          if (nx[179] !== (bytes[156] >> 4 & 1)) begin errs[179] = errs[179] + 1; bad = bad + 1; if (errs[179] <= 2) $display("  mismatch n_1252 (node 1252) at sample %0d", samples); end
          if (nx[180] !== (bytes[156] >> 6 & 1)) begin errs[180] = errs[180] + 1; bad = bad + 1; if (errs[180] <= 2) $display("  mismatch n_1254 (node 1254) at sample %0d", samples); end
          if (nx[181] !== (bytes[158] >> 2 & 1)) begin errs[181] = errs[181] + 1; bad = bad + 1; if (errs[181] <= 2) $display("  mismatch notdor5 (node 1266) at sample %0d", samples); end
          if (nx[182] !== (bytes[158] >> 5 & 1)) begin errs[182] = errs[182] + 1; bad = bad + 1; if (errs[182] <= 2) $display("  mismatch n_1269 (node 1269) at sample %0d", samples); end
          if (nx[183] !== (bytes[159] >> 0 & 1)) begin errs[183] = errs[183] + 1; bad = bad + 1; if (errs[183] <= 2) $display("  mismatch notRdy0.phi1 (node 1272) at sample %0d", samples); end
          if (nx[184] !== (bytes[159] >> 2 & 1)) begin errs[184] = errs[184] + 1; bad = bad + 1; if (errs[184] <= 2) $display("  mismatch n_1274 (node 1274) at sample %0d", samples); end
          if (nx[185] !== (bytes[159] >> 4 & 1)) begin errs[185] = errs[185] + 1; bad = bad + 1; if (errs[185] <= 2) $display("  mismatch n_1276 (node 1276) at sample %0d", samples); end
          if (nx[186] !== (bytes[159] >> 6 & 1)) begin errs[186] = errs[186] + 1; bad = bad + 1; if (errs[186] <= 2) $display("  mismatch n_1278 (node 1278) at sample %0d", samples); end
          if (nx[187] !== (bytes[159] >> 7 & 1)) begin errs[187] = errs[187] + 1; bad = bad + 1; if (errs[187] <= 2) $display("  mismatch n_1279 (node 1279) at sample %0d", samples); end
          if (nx[188] !== (bytes[160] >> 3 & 1)) begin errs[188] = errs[188] + 1; bad = bad + 1; if (errs[188] <= 2) $display("  mismatch pipeUNK12 (node 1283) at sample %0d", samples); end
          if (nx[189] !== (bytes[160] >> 4 & 1)) begin errs[189] = errs[189] + 1; bad = bad + 1; if (errs[189] <= 2) $display("  mismatch notidl3 (node 1284) at sample %0d", samples); end
          if (nx[190] !== (bytes[161] >> 0 & 1)) begin errs[190] = errs[190] + 1; bad = bad + 1; if (errs[190] <= 2) $display("  mismatch notdor2 (node 1288) at sample %0d", samples); end
          if (nx[191] !== (bytes[161] >> 3 & 1)) begin errs[191] = errs[191] + 1; bad = bad + 1; if (errs[191] <= 2) $display("  mismatch n_1291 (node 1291) at sample %0d", samples); end
          if (nx[192] !== (bytes[162] >> 0 & 1)) begin errs[192] = errs[192] + 1; bad = bad + 1; if (errs[192] <= 2) $display("  mismatch n_1296 (node 1296) at sample %0d", samples); end
          if (nx[193] !== (bytes[167] >> 2 & 1)) begin errs[193] = errs[193] + 1; bad = bad + 1; if (errs[193] <= 2) $display("  mismatch n_1338 (node 1338) at sample %0d", samples); end
          if (nx[194] !== (bytes[167] >> 5 & 1)) begin errs[194] = errs[194] + 1; bad = bad + 1; if (errs[194] <= 2) $display("  mismatch n_1341 (node 1341) at sample %0d", samples); end
          if (nx[195] !== (bytes[170] >> 0 & 1)) begin errs[195] = errs[195] + 1; bad = bad + 1; if (errs[195] <= 2) $display("  mismatch n_1360 (node 1360) at sample %0d", samples); end
          if (nx[196] !== (bytes[170] >> 2 & 1)) begin errs[196] = errs[196] + 1; bad = bad + 1; if (errs[196] <= 2) $display("  mismatch n_1362 (node 1362) at sample %0d", samples); end
          if (nx[197] !== (bytes[170] >> 5 & 1)) begin errs[197] = errs[197] + 1; bad = bad + 1; if (errs[197] <= 2) $display("  mismatch n_1365 (node 1365) at sample %0d", samples); end
          if (nx[198] !== (bytes[171] >> 5 & 1)) begin errs[198] = errs[198] + 1; bad = bad + 1; if (errs[198] <= 2) $display("  mismatch pipeT4out (node 1373) at sample %0d", samples); end
          if (nx[199] !== (bytes[174] >> 3 & 1)) begin errs[199] = errs[199] + 1; bad = bad + 1; if (errs[199] <= 2) $display("  mismatch n_1395 (node 1395) at sample %0d", samples); end
          if (nx[200] !== (bytes[175] >> 4 & 1)) begin errs[200] = errs[200] + 1; bad = bad + 1; if (errs[200] <= 2) $display("  mismatch n_1404 (node 1404) at sample %0d", samples); end
          if (nx[201] !== (bytes[176] >> 1 & 1)) begin errs[201] = errs[201] + 1; bad = bad + 1; if (errs[201] <= 2) $display("  mismatch n_1409 (node 1409) at sample %0d", samples); end
          if (nx[202] !== (bytes[177] >> 2 & 1)) begin errs[202] = errs[202] + 1; bad = bad + 1; if (errs[202] <= 2) $display("  mismatch notdor6 (node 1418) at sample %0d", samples); end
          if (nx[203] !== (bytes[178] >> 2 & 1)) begin errs[203] = errs[203] + 1; bad = bad + 1; if (errs[203] <= 2) $display("  mismatch n_1426 (node 1426) at sample %0d", samples); end
          if (nx[204] !== (bytes[178] >> 7 & 1)) begin errs[204] = errs[204] + 1; bad = bad + 1; if (errs[204] <= 2) $display("  mismatch pipe#VEC (node 1431) at sample %0d", samples); end
          if (nx[205] !== (bytes[179] >> 4 & 1)) begin errs[205] = errs[205] + 1; bad = bad + 1; if (errs[205] <= 2) $display("  mismatch pipeUNK03 (node 1436) at sample %0d", samples); end
          if (nx[206] !== (bytes[179] >> 6 & 1)) begin errs[206] = errs[206] + 1; bad = bad + 1; if (errs[206] <= 2) $display("  mismatch pipeUNK41 (node 1438) at sample %0d", samples); end
          if (nx[207] !== (bytes[180] >> 5 & 1)) begin errs[207] = errs[207] + 1; bad = bad + 1; if (errs[207] <= 2) $display("  mismatch n_1445 (node 1445) at sample %0d", samples); end
          if (nx[208] !== (bytes[180] >> 7 & 1)) begin errs[208] = errs[208] + 1; bad = bad + 1; if (errs[208] <= 2) $display("  mismatch n_1447 (node 1447) at sample %0d", samples); end
          if (nx[209] !== (bytes[181] >> 2 & 1)) begin errs[209] = errs[209] + 1; bad = bad + 1; if (errs[209] <= 2) $display("  mismatch n_1450 (node 1450) at sample %0d", samples); end
          if (nx[210] !== (bytes[181] >> 4 & 1)) begin errs[210] = errs[210] + 1; bad = bad + 1; if (errs[210] <= 2) $display("  mismatch n_1452 (node 1452) at sample %0d", samples); end
          if (nx[211] !== (bytes[182] >> 0 & 1)) begin errs[211] = errs[211] + 1; bad = bad + 1; if (errs[211] <= 2) $display("  mismatch n_1456 (node 1456) at sample %0d", samples); end
          if (nx[212] !== (bytes[183] >> 3 & 1)) begin errs[212] = errs[212] + 1; bad = bad + 1; if (errs[212] <= 2) $display("  mismatch n_1467 (node 1467) at sample %0d", samples); end
          if (nx[213] !== (bytes[183] >> 6 & 1)) begin errs[213] = errs[213] + 1; bad = bad + 1; if (errs[213] <= 2) $display("  mismatch n_1470 (node 1470) at sample %0d", samples); end
          if (nx[214] !== (bytes[184] >> 0 & 1)) begin errs[214] = errs[214] + 1; bad = bad + 1; if (errs[214] <= 2) $display("  mismatch n_1472 (node 1472) at sample %0d", samples); end
          if (nx[215] !== (bytes[184] >> 5 & 1)) begin errs[215] = errs[215] + 1; bad = bad + 1; if (errs[215] <= 2) $display("  mismatch n_1477 (node 1477) at sample %0d", samples); end
          if (nx[216] !== (bytes[185] >> 0 & 1)) begin errs[216] = errs[216] + 1; bad = bad + 1; if (errs[216] <= 2) $display("  mismatch n_1480 (node 1480) at sample %0d", samples); end
          if (nx[217] !== (bytes[188] >> 1 & 1)) begin errs[217] = errs[217] + 1; bad = bad + 1; if (errs[217] <= 2) $display("  mismatch n_1505 (node 1505) at sample %0d", samples); end
          if (nx[218] !== (bytes[188] >> 4 & 1)) begin errs[218] = errs[218] + 1; bad = bad + 1; if (errs[218] <= 2) $display("  mismatch n_1508 (node 1508) at sample %0d", samples); end
          if (nx[219] !== (bytes[188] >> 6 & 1)) begin errs[219] = errs[219] + 1; bad = bad + 1; if (errs[219] <= 2) $display("  mismatch n_1510 (node 1510) at sample %0d", samples); end
          if (nx[220] !== (bytes[191] >> 0 & 1)) begin errs[220] = errs[220] + 1; bad = bad + 1; if (errs[220] <= 2) $display("  mismatch n_1528 (node 1528) at sample %0d", samples); end
          if (nx[221] !== (bytes[191] >> 1 & 1)) begin errs[221] = errs[221] + 1; bad = bad + 1; if (errs[221] <= 2) $display("  mismatch n_1529 (node 1529) at sample %0d", samples); end
          if (nx[222] !== (bytes[191] >> 2 & 1)) begin errs[222] = errs[222] + 1; bad = bad + 1; if (errs[222] <= 2) $display("  mismatch pipeUNK01 (node 1530) at sample %0d", samples); end
          if (nx[223] !== (bytes[191] >> 5 & 1)) begin errs[223] = errs[223] + 1; bad = bad + 1; if (errs[223] <= 2) $display("  mismatch n_1533 (node 1533) at sample %0d", samples); end
          if (nx[224] !== (bytes[192] >> 2 & 1)) begin errs[224] = errs[224] + 1; bad = bad + 1; if (errs[224] <= 2) $display("  mismatch n_1538 (node 1538) at sample %0d", samples); end
          if (nx[225] !== (bytes[193] >> 1 & 1)) begin errs[225] = errs[225] + 1; bad = bad + 1; if (errs[225] <= 2) $display("  mismatch n_1545 (node 1545) at sample %0d", samples); end
          if (nx[226] !== (bytes[194] >> 1 & 1)) begin errs[226] = errs[226] + 1; bad = bad + 1; if (errs[226] <= 2) $display("  mismatch p2 (node 1553) at sample %0d", samples); end
          if (nx[227] !== (bytes[194] >> 3 & 1)) begin errs[227] = errs[227] + 1; bad = bad + 1; if (errs[227] <= 2) $display("  mismatch n_1555 (node 1555) at sample %0d", samples); end
          if (nx[228] !== (bytes[195] >> 3 & 1)) begin errs[228] = errs[228] + 1; bad = bad + 1; if (errs[228] <= 2) $display("  mismatch n_1563 (node 1563) at sample %0d", samples); end
          if (nx[229] !== (bytes[195] >> 5 & 1)) begin errs[229] = errs[229] + 1; bad = bad + 1; if (errs[229] <= 2) $display("  mismatch n_1565 (node 1565) at sample %0d", samples); end
          if (nx[230] !== (bytes[196] >> 2 & 1)) begin errs[230] = errs[230] + 1; bad = bad + 1; if (errs[230] <= 2) $display("  mismatch n_1570 (node 1570) at sample %0d", samples); end
          if (nx[231] !== (bytes[196] >> 6 & 1)) begin errs[231] = errs[231] + 1; bad = bad + 1; if (errs[231] <= 2) $display("  mismatch n_1574 (node 1574) at sample %0d", samples); end
          if (nx[232] !== (bytes[197] >> 1 & 1)) begin errs[232] = errs[232] + 1; bad = bad + 1; if (errs[232] <= 2) $display("  mismatch pipeUNK15 (node 1577) at sample %0d", samples); end
          if (nx[233] !== (bytes[197] >> 3 & 1)) begin errs[233] = errs[233] + 1; bad = bad + 1; if (errs[233] <= 2) $display("  mismatch n_1579 (node 1579) at sample %0d", samples); end
          if (nx[234] !== (bytes[197] >> 5 & 1)) begin errs[234] = errs[234] + 1; bad = bad + 1; if (errs[234] <= 2) $display("  mismatch n_1581 (node 1581) at sample %0d", samples); end
          if (nx[235] !== (bytes[198] >> 0 & 1)) begin errs[235] = errs[235] + 1; bad = bad + 1; if (errs[235] <= 2) $display("  mismatch n_1584 (node 1584) at sample %0d", samples); end
          if (nx[236] !== (bytes[200] >> 2 & 1)) begin errs[236] = errs[236] + 1; bad = bad + 1; if (errs[236] <= 2) $display("  mismatch n_1602 (node 1602) at sample %0d", samples); end
          if (nx[237] !== (bytes[200] >> 6 & 1)) begin errs[237] = errs[237] + 1; bad = bad + 1; if (errs[237] <= 2) $display("  mismatch n_1606 (node 1606) at sample %0d", samples); end
          if (nx[238] !== (bytes[201] >> 0 & 1)) begin errs[238] = errs[238] + 1; bad = bad + 1; if (errs[238] <= 2) $display("  mismatch n_1608 (node 1608) at sample %0d", samples); end
          if (nx[239] !== (bytes[201] >> 7 & 1)) begin errs[239] = errs[239] + 1; bad = bad + 1; if (errs[239] <= 2) $display("  mismatch n_1615 (node 1615) at sample %0d", samples); end
          if (nx[240] !== (bytes[203] >> 0 & 1)) begin errs[240] = errs[240] + 1; bad = bad + 1; if (errs[240] <= 2) $display("  mismatch n_1624 (node 1624) at sample %0d", samples); end
          if (nx[241] !== (bytes[203] >> 1 & 1)) begin errs[241] = errs[241] + 1; bad = bad + 1; if (errs[241] <= 2) $display("  mismatch p6 (node 1625) at sample %0d", samples); end
          if (nx[242] !== (bytes[204] >> 1 & 1)) begin errs[242] = errs[242] + 1; bad = bad + 1; if (errs[242] <= 2) $display("  mismatch n_1633 (node 1633) at sample %0d", samples); end
          if (nx[243] !== (bytes[204] >> 7 & 1)) begin errs[243] = errs[243] + 1; bad = bad + 1; if (errs[243] <= 2) $display("  mismatch n_1639 (node 1639) at sample %0d", samples); end
          if (nx[244] !== (bytes[206] >> 4 & 1)) begin errs[244] = errs[244] + 1; bad = bad + 1; if (errs[244] <= 2) $display("  mismatch pipeUNK30 (node 1652) at sample %0d", samples); end
          if (nx[245] !== (bytes[209] >> 1 & 1)) begin errs[245] = errs[245] + 1; bad = bad + 1; if (errs[245] <= 2) $display("  mismatch n_1673 (node 1673) at sample %0d", samples); end
          if (nx[246] !== (bytes[209] >> 2 & 1)) begin errs[246] = errs[246] + 1; bad = bad + 1; if (errs[246] <= 2) $display("  mismatch n_1674 (node 1674) at sample %0d", samples); end
          if (nx[247] !== (bytes[209] >> 7 & 1)) begin errs[247] = errs[247] + 1; bad = bad + 1; if (errs[247] <= 2) $display("  mismatch n_1679 (node 1679) at sample %0d", samples); end
          if (nx[248] !== (bytes[210] >> 3 & 1)) begin errs[248] = errs[248] + 1; bad = bad + 1; if (errs[248] <= 2) $display("  mismatch n_1683 (node 1683) at sample %0d", samples); end
          if (nx[249] !== (bytes[211] >> 4 & 1)) begin errs[249] = errs[249] + 1; bad = bad + 1; if (errs[249] <= 2) $display("  mismatch n_1692 (node 1692) at sample %0d", samples); end
          if (nx[250] !== (bytes[211] >> 5 & 1)) begin errs[250] = errs[250] + 1; bad = bad + 1; if (errs[250] <= 2) $display("  mismatch n_1693 (node 1693) at sample %0d", samples); end
          if (nx[251] !== (bytes[212] >> 3 & 1)) begin errs[251] = errs[251] + 1; bad = bad + 1; if (errs[251] <= 2) $display("  mismatch n_1699 (node 1699) at sample %0d", samples); end
          if (nx[252] !== (bytes[213] >> 2 & 1)) begin errs[252] = errs[252] + 1; bad = bad + 1; if (errs[252] <= 2) $display("  mismatch n_1706 (node 1706) at sample %0d", samples); end
        end
      end
    end
    nodes_bad = 0;
    for (i = 0; i < 253; i = i + 1) if (errs[i] != 0) nodes_bad = nodes_bad + 1;
    $display("state_main: samples=%0d latches=253 nodes_bad=%0d errors=%0d", samples, nodes_bad, bad);
    nbad = 0;
    for (i = 0; i < 253; i = i + 1)
      if (errs[i] != 0 && nbad < 12) begin nbad = nbad + 1; $display("  latch[%0d] errs=%0d", i, errs[i]); end
    $finish;
  end
  reg [7:0] prev [0:215];
endmodule
