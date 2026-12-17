`timescale 1ns/1ps
module tb_state2;
  reg [286:0] gin;
  reg [131:0] q;
  wire [131:0] nx;
  integer errs [0:131];
  reg [7:0] bytes [0:215];
  integer fd, i, b, c, samples, bad, nodes_bad, nbad, done;
  nl_state2 dut(.gin(gin), .q(q), .nx(nx));
  initial begin
    samples = 0; bad = 0; done = 0;
    for (i = 0; i < 132; i = i + 1) errs[i] = 0;
    fd = $fopen("out/opvec.nodes", "rb");
    while (!done) begin
      for (b = 0; b < 216; b = b + 1)
        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end
      if (!done) begin
        samples = samples + 1;
        for (i = 0; i < 216; i = i + 1) prev[i] = bytes[i];
        for (b = 0; b < 216; b = b + 1)
          if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end
        if (!done) begin
          gin[0] = bytes[1] >> 0 & 1;
          gin[1] = bytes[1] >> 3 & 1;
          gin[2] = bytes[2] >> 4 & 1;
          gin[3] = bytes[2] >> 7 & 1;
          gin[4] = bytes[3] >> 4 & 1;
          gin[5] = bytes[4] >> 6 & 1;
          gin[6] = bytes[5] >> 0 & 1;
          gin[7] = bytes[5] >> 4 & 1;
          gin[8] = bytes[5] >> 6 & 1;
          gin[9] = bytes[7] >> 7 & 1;
          gin[10] = bytes[9] >> 6 & 1;
          gin[11] = bytes[9] >> 7 & 1;
          gin[12] = bytes[10] >> 3 & 1;
          gin[13] = bytes[11] >> 4 & 1;
          gin[14] = bytes[12] >> 1 & 1;
          gin[15] = bytes[12] >> 3 & 1;
          gin[16] = bytes[14] >> 6 & 1;
          gin[17] = bytes[14] >> 7 & 1;
          gin[18] = bytes[15] >> 7 & 1;
          gin[19] = bytes[18] >> 7 & 1;
          gin[20] = bytes[19] >> 1 & 1;
          gin[21] = bytes[20] >> 3 & 1;
          gin[22] = bytes[21] >> 4 & 1;
          gin[23] = bytes[22] >> 2 & 1;
          gin[24] = bytes[22] >> 6 & 1;
          gin[25] = bytes[25] >> 4 & 1;
          gin[26] = bytes[25] >> 6 & 1;
          gin[27] = bytes[25] >> 7 & 1;
          gin[28] = bytes[28] >> 0 & 1;
          gin[29] = bytes[28] >> 3 & 1;
          gin[30] = bytes[29] >> 0 & 1;
          gin[31] = bytes[29] >> 1 & 1;
          gin[32] = bytes[29] >> 2 & 1;
          gin[33] = bytes[29] >> 4 & 1;
          gin[34] = bytes[31] >> 0 & 1;
          gin[35] = bytes[31] >> 5 & 1;
          gin[36] = bytes[32] >> 2 & 1;
          gin[37] = bytes[32] >> 6 & 1;
          gin[38] = bytes[33] >> 0 & 1;
          gin[39] = bytes[33] >> 5 & 1;
          gin[40] = bytes[33] >> 6 & 1;
          gin[41] = bytes[34] >> 7 & 1;
          gin[42] = bytes[35] >> 4 & 1;
          gin[43] = bytes[35] >> 7 & 1;
          gin[44] = bytes[36] >> 0 & 1;
          gin[45] = bytes[36] >> 1 & 1;
          gin[46] = bytes[36] >> 5 & 1;
          gin[47] = bytes[37] >> 1 & 1;
          gin[48] = bytes[37] >> 3 & 1;
          gin[49] = bytes[38] >> 6 & 1;
          gin[50] = bytes[38] >> 7 & 1;
          gin[51] = bytes[39] >> 0 & 1;
          gin[52] = bytes[39] >> 7 & 1;
          gin[53] = bytes[40] >> 4 & 1;
          gin[54] = bytes[41] >> 2 & 1;
          gin[55] = bytes[41] >> 5 & 1;
          gin[56] = bytes[43] >> 0 & 1;
          gin[57] = bytes[43] >> 1 & 1;
          gin[58] = bytes[44] >> 1 & 1;
          gin[59] = bytes[44] >> 6 & 1;
          gin[60] = bytes[47] >> 3 & 1;
          gin[61] = bytes[48] >> 4 & 1;
          gin[62] = bytes[49] >> 0 & 1;
          gin[63] = bytes[49] >> 5 & 1;
          gin[64] = bytes[51] >> 1 & 1;
          gin[65] = bytes[51] >> 2 & 1;
          gin[66] = bytes[52] >> 1 & 1;
          gin[67] = bytes[52] >> 6 & 1;
          gin[68] = bytes[53] >> 4 & 1;
          gin[69] = bytes[55] >> 0 & 1;
          gin[70] = bytes[55] >> 4 & 1;
          gin[71] = bytes[55] >> 5 & 1;
          gin[72] = bytes[56] >> 5 & 1;
          gin[73] = bytes[57] >> 6 & 1;
          gin[74] = bytes[58] >> 2 & 1;
          gin[75] = bytes[58] >> 4 & 1;
          gin[76] = bytes[59] >> 0 & 1;
          gin[77] = bytes[59] >> 2 & 1;
          gin[78] = bytes[59] >> 5 & 1;
          gin[79] = bytes[60] >> 0 & 1;
          gin[80] = bytes[60] >> 4 & 1;
          gin[81] = bytes[61] >> 1 & 1;
          gin[82] = bytes[62] >> 3 & 1;
          gin[83] = bytes[63] >> 0 & 1;
          gin[84] = bytes[64] >> 7 & 1;
          gin[85] = bytes[65] >> 3 & 1;
          gin[86] = bytes[66] >> 2 & 1;
          gin[87] = bytes[67] >> 2 & 1;
          gin[88] = bytes[67] >> 5 & 1;
          gin[89] = bytes[69] >> 1 & 1;
          gin[90] = bytes[70] >> 6 & 1;
          gin[91] = bytes[70] >> 7 & 1;
          gin[92] = bytes[71] >> 2 & 1;
          gin[93] = bytes[71] >> 3 & 1;
          gin[94] = bytes[75] >> 0 & 1;
          gin[95] = bytes[75] >> 4 & 1;
          gin[96] = bytes[76] >> 1 & 1;
          gin[97] = bytes[76] >> 5 & 1;
          gin[98] = bytes[77] >> 0 & 1;
          gin[99] = bytes[77] >> 4 & 1;
          gin[100] = bytes[78] >> 2 & 1;
          gin[101] = bytes[78] >> 5 & 1;
          gin[102] = bytes[79] >> 6 & 1;
          gin[103] = bytes[80] >> 6 & 1;
          gin[104] = bytes[83] >> 4 & 1;
          gin[105] = bytes[83] >> 6 & 1;
          gin[106] = bytes[85] >> 5 & 1;
          gin[107] = bytes[86] >> 7 & 1;
          gin[108] = bytes[87] >> 0 & 1;
          gin[109] = bytes[87] >> 4 & 1;
          gin[110] = bytes[88] >> 2 & 1;
          gin[111] = bytes[88] >> 6 & 1;
          gin[112] = bytes[89] >> 3 & 1;
          gin[113] = bytes[91] >> 4 & 1;
          gin[114] = bytes[92] >> 3 & 1;
          gin[115] = bytes[92] >> 7 & 1;
          gin[116] = bytes[93] >> 2 & 1;
          gin[117] = bytes[93] >> 3 & 1;
          gin[118] = bytes[94] >> 3 & 1;
          gin[119] = bytes[94] >> 5 & 1;
          gin[120] = bytes[95] >> 1 & 1;
          gin[121] = bytes[96] >> 1 & 1;
          gin[122] = bytes[96] >> 7 & 1;
          gin[123] = bytes[97] >> 3 & 1;
          gin[124] = bytes[98] >> 6 & 1;
          gin[125] = bytes[99] >> 0 & 1;
          gin[126] = bytes[100] >> 7 & 1;
          gin[127] = bytes[101] >> 3 & 1;
          gin[128] = bytes[101] >> 5 & 1;
          gin[129] = bytes[103] >> 0 & 1;
          gin[130] = bytes[103] >> 3 & 1;
          gin[131] = bytes[105] >> 4 & 1;
          gin[132] = bytes[105] >> 5 & 1;
          gin[133] = bytes[106] >> 5 & 1;
          gin[134] = bytes[106] >> 6 & 1;
          gin[135] = bytes[107] >> 6 & 1;
          gin[136] = bytes[108] >> 2 & 1;
          gin[137] = bytes[109] >> 3 & 1;
          gin[138] = bytes[109] >> 4 & 1;
          gin[139] = bytes[109] >> 5 & 1;
          gin[140] = bytes[109] >> 7 & 1;
          gin[141] = bytes[111] >> 0 & 1;
          gin[142] = bytes[112] >> 5 & 1;
          gin[143] = bytes[114] >> 4 & 1;
          gin[144] = bytes[114] >> 7 & 1;
          gin[145] = bytes[115] >> 3 & 1;
          gin[146] = bytes[115] >> 5 & 1;
          gin[147] = bytes[115] >> 7 & 1;
          gin[148] = bytes[116] >> 0 & 1;
          gin[149] = bytes[117] >> 1 & 1;
          gin[150] = bytes[117] >> 4 & 1;
          gin[151] = bytes[117] >> 7 & 1;
          gin[152] = bytes[118] >> 2 & 1;
          gin[153] = bytes[119] >> 2 & 1;
          gin[154] = bytes[120] >> 6 & 1;
          gin[155] = bytes[120] >> 7 & 1;
          gin[156] = bytes[121] >> 7 & 1;
          gin[157] = bytes[123] >> 2 & 1;
          gin[158] = bytes[123] >> 6 & 1;
          gin[159] = bytes[124] >> 3 & 1;
          gin[160] = bytes[124] >> 5 & 1;
          gin[161] = bytes[126] >> 0 & 1;
          gin[162] = bytes[127] >> 2 & 1;
          gin[163] = bytes[127] >> 5 & 1;
          gin[164] = bytes[128] >> 2 & 1;
          gin[165] = bytes[129] >> 0 & 1;
          gin[166] = bytes[129] >> 2 & 1;
          gin[167] = bytes[129] >> 7 & 1;
          gin[168] = bytes[131] >> 3 & 1;
          gin[169] = bytes[132] >> 0 & 1;
          gin[170] = bytes[132] >> 6 & 1;
          gin[171] = bytes[133] >> 6 & 1;
          gin[172] = bytes[134] >> 1 & 1;
          gin[173] = bytes[134] >> 5 & 1;
          gin[174] = bytes[134] >> 6 & 1;
          gin[175] = bytes[135] >> 2 & 1;
          gin[176] = bytes[135] >> 3 & 1;
          gin[177] = bytes[135] >> 5 & 1;
          gin[178] = bytes[136] >> 0 & 1;
          gin[179] = bytes[136] >> 3 & 1;
          gin[180] = bytes[137] >> 0 & 1;
          gin[181] = bytes[137] >> 3 & 1;
          gin[182] = bytes[137] >> 5 & 1;
          gin[183] = bytes[138] >> 2 & 1;
          gin[184] = bytes[138] >> 3 & 1;
          gin[185] = bytes[138] >> 7 & 1;
          gin[186] = bytes[140] >> 0 & 1;
          gin[187] = bytes[140] >> 2 & 1;
          gin[188] = bytes[141] >> 0 & 1;
          gin[189] = bytes[141] >> 1 & 1;
          gin[190] = bytes[142] >> 1 & 1;
          gin[191] = bytes[142] >> 7 & 1;
          gin[192] = bytes[144] >> 1 & 1;
          gin[193] = bytes[145] >> 6 & 1;
          gin[194] = bytes[146] >> 2 & 1;
          gin[195] = bytes[147] >> 5 & 1;
          gin[196] = bytes[148] >> 0 & 1;
          gin[197] = bytes[149] >> 3 & 1;
          gin[198] = bytes[150] >> 0 & 1;
          gin[199] = bytes[150] >> 5 & 1;
          gin[200] = bytes[151] >> 1 & 1;
          gin[201] = bytes[153] >> 5 & 1;
          gin[202] = bytes[154] >> 0 & 1;
          gin[203] = bytes[155] >> 0 & 1;
          gin[204] = bytes[155] >> 4 & 1;
          gin[205] = bytes[155] >> 5 & 1;
          gin[206] = bytes[156] >> 2 & 1;
          gin[207] = bytes[156] >> 5 & 1;
          gin[208] = bytes[157] >> 1 & 1;
          gin[209] = bytes[157] >> 6 & 1;
          gin[210] = bytes[158] >> 4 & 1;
          gin[211] = bytes[158] >> 5 & 1;
          gin[212] = bytes[158] >> 7 & 1;
          gin[213] = bytes[160] >> 5 & 1;
          gin[214] = bytes[161] >> 2 & 1;
          gin[215] = bytes[162] >> 4 & 1;
          gin[216] = bytes[163] >> 3 & 1;
          gin[217] = bytes[163] >> 5 & 1;
          gin[218] = bytes[164] >> 3 & 1;
          gin[219] = bytes[164] >> 4 & 1;
          gin[220] = bytes[166] >> 6 & 1;
          gin[221] = bytes[167] >> 6 & 1;
          gin[222] = bytes[167] >> 7 & 1;
          gin[223] = bytes[168] >> 1 & 1;
          gin[224] = bytes[168] >> 2 & 1;
          gin[225] = bytes[171] >> 4 & 1;
          gin[226] = bytes[171] >> 5 & 1;
          gin[227] = bytes[173] >> 2 & 1;
          gin[228] = bytes[174] >> 0 & 1;
          gin[229] = bytes[174] >> 7 & 1;
          gin[230] = bytes[175] >> 1 & 1;
          gin[231] = bytes[176] >> 7 & 1;
          gin[232] = bytes[177] >> 0 & 1;
          gin[233] = bytes[177] >> 7 & 1;
          gin[234] = bytes[178] >> 5 & 1;
          gin[235] = bytes[179] >> 4 & 1;
          gin[236] = bytes[180] >> 2 & 1;
          gin[237] = bytes[181] >> 5 & 1;
          gin[238] = bytes[182] >> 1 & 1;
          gin[239] = bytes[182] >> 3 & 1;
          gin[240] = bytes[182] >> 7 & 1;
          gin[241] = bytes[184] >> 0 & 1;
          gin[242] = bytes[185] >> 1 & 1;
          gin[243] = bytes[185] >> 6 & 1;
          gin[244] = bytes[186] >> 0 & 1;
          gin[245] = bytes[186] >> 4 & 1;
          gin[246] = bytes[186] >> 7 & 1;
          gin[247] = bytes[187] >> 4 & 1;
          gin[248] = bytes[188] >> 7 & 1;
          gin[249] = bytes[190] >> 3 & 1;
          gin[250] = bytes[191] >> 0 & 1;
          gin[251] = bytes[191] >> 2 & 1;
          gin[252] = bytes[192] >> 6 & 1;
          gin[253] = bytes[193] >> 0 & 1;
          gin[254] = bytes[195] >> 6 & 1;
          gin[255] = bytes[196] >> 2 & 1;
          gin[256] = bytes[197] >> 5 & 1;
          gin[257] = bytes[199] >> 2 & 1;
          gin[258] = bytes[199] >> 3 & 1;
          gin[259] = bytes[199] >> 4 & 1;
          gin[260] = bytes[199] >> 7 & 1;
          gin[261] = bytes[200] >> 5 & 1;
          gin[262] = bytes[200] >> 7 & 1;
          gin[263] = bytes[201] >> 1 & 1;
          gin[264] = bytes[201] >> 2 & 1;
          gin[265] = bytes[201] >> 5 & 1;
          gin[266] = bytes[201] >> 6 & 1;
          gin[267] = bytes[202] >> 4 & 1;
          gin[268] = bytes[203] >> 7 & 1;
          gin[269] = bytes[204] >> 2 & 1;
          gin[270] = bytes[204] >> 3 & 1;
          gin[271] = bytes[205] >> 1 & 1;
          gin[272] = bytes[205] >> 2 & 1;
          gin[273] = bytes[205] >> 3 & 1;
          gin[274] = bytes[207] >> 1 & 1;
          gin[275] = bytes[207] >> 4 & 1;
          gin[276] = bytes[207] >> 6 & 1;
          gin[277] = bytes[209] >> 3 & 1;
          gin[278] = bytes[209] >> 4 & 1;
          gin[279] = bytes[209] >> 5 & 1;
          gin[280] = bytes[209] >> 6 & 1;
          gin[281] = bytes[210] >> 2 & 1;
          gin[282] = bytes[211] >> 3 & 1;
          gin[283] = bytes[213] >> 0 & 1;
          gin[284] = bytes[214] >> 2 & 1;
          gin[285] = bytes[214] >> 3 & 1;
          gin[286] = bytes[215] >> 0 & 1;
          q[0] = prev[0] >> 2 & 1;
          q[1] = prev[0] >> 7 & 1;
          q[2] = prev[1] >> 1 & 1;
          q[3] = prev[1] >> 4 & 1;
          q[4] = prev[4] >> 5 & 1;
          q[5] = prev[5] >> 2 & 1;
          q[6] = prev[9] >> 2 & 1;
          q[7] = prev[12] >> 4 & 1;
          q[8] = prev[13] >> 2 & 1;
          q[9] = prev[16] >> 7 & 1;
          q[10] = prev[17] >> 1 & 1;
          q[11] = prev[17] >> 4 & 1;
          q[12] = prev[18] >> 3 & 1;
          q[13] = prev[18] >> 6 & 1;
          q[14] = prev[21] >> 3 & 1;
          q[15] = prev[25] >> 2 & 1;
          q[16] = prev[25] >> 3 & 1;
          q[17] = prev[29] >> 5 & 1;
          q[18] = prev[37] >> 2 & 1;
          q[19] = prev[40] >> 2 & 1;
          q[20] = prev[42] >> 7 & 1;
          q[21] = prev[43] >> 2 & 1;
          q[22] = prev[44] >> 4 & 1;
          q[23] = prev[44] >> 7 & 1;
          q[24] = prev[45] >> 7 & 1;
          q[25] = prev[46] >> 5 & 1;
          q[26] = prev[47] >> 4 & 1;
          q[27] = prev[47] >> 5 & 1;
          q[28] = prev[48] >> 3 & 1;
          q[29] = prev[49] >> 3 & 1;
          q[30] = prev[53] >> 2 & 1;
          q[31] = prev[53] >> 7 & 1;
          q[32] = prev[56] >> 6 & 1;
          q[33] = prev[56] >> 7 & 1;
          q[34] = prev[59] >> 3 & 1;
          q[35] = prev[63] >> 7 & 1;
          q[36] = prev[65] >> 0 & 1;
          q[37] = prev[67] >> 3 & 1;
          q[38] = prev[68] >> 1 & 1;
          q[39] = prev[69] >> 5 & 1;
          q[40] = prev[71] >> 1 & 1;
          q[41] = prev[72] >> 4 & 1;
          q[42] = prev[73] >> 1 & 1;
          q[43] = prev[76] >> 4 & 1;
          q[44] = prev[77] >> 3 & 1;
          q[45] = prev[79] >> 1 & 1;
          q[46] = prev[79] >> 2 & 1;
          q[47] = prev[79] >> 3 & 1;
          q[48] = prev[80] >> 3 & 1;
          q[49] = prev[82] >> 0 & 1;
          q[50] = prev[82] >> 5 & 1;
          q[51] = prev[87] >> 7 & 1;
          q[52] = prev[88] >> 7 & 1;
          q[53] = prev[90] >> 4 & 1;
          q[54] = prev[92] >> 6 & 1;
          q[55] = prev[95] >> 6 & 1;
          q[56] = prev[99] >> 1 & 1;
          q[57] = prev[99] >> 6 & 1;
          q[58] = prev[102] >> 0 & 1;
          q[59] = prev[103] >> 2 & 1;
          q[60] = prev[104] >> 3 & 1;
          q[61] = prev[107] >> 0 & 1;
          q[62] = prev[107] >> 7 & 1;
          q[63] = prev[108] >> 5 & 1;
          q[64] = prev[110] >> 1 & 1;
          q[65] = prev[110] >> 6 & 1;
          q[66] = prev[111] >> 3 & 1;
          q[67] = prev[112] >> 7 & 1;
          q[68] = prev[113] >> 7 & 1;
          q[69] = prev[114] >> 0 & 1;
          q[70] = prev[114] >> 2 & 1;
          q[71] = prev[115] >> 2 & 1;
          q[72] = prev[118] >> 5 & 1;
          q[73] = prev[120] >> 3 & 1;
          q[74] = prev[121] >> 4 & 1;
          q[75] = prev[124] >> 7 & 1;
          q[76] = prev[128] >> 6 & 1;
          q[77] = prev[130] >> 1 & 1;
          q[78] = prev[132] >> 3 & 1;
          q[79] = prev[134] >> 4 & 1;
          q[80] = prev[135] >> 0 & 1;
          q[81] = prev[136] >> 4 & 1;
          q[82] = prev[137] >> 4 & 1;
          q[83] = prev[137] >> 7 & 1;
          q[84] = prev[138] >> 1 & 1;
          q[85] = prev[139] >> 6 & 1;
          q[86] = prev[143] >> 7 & 1;
          q[87] = prev[147] >> 7 & 1;
          q[88] = prev[148] >> 5 & 1;
          q[89] = prev[148] >> 7 & 1;
          q[90] = prev[149] >> 6 & 1;
          q[91] = prev[155] >> 7 & 1;
          q[92] = prev[156] >> 1 & 1;
          q[93] = prev[156] >> 6 & 1;
          q[94] = prev[158] >> 0 & 1;
          q[95] = prev[159] >> 6 & 1;
          q[96] = prev[159] >> 7 & 1;
          q[97] = prev[162] >> 0 & 1;
          q[98] = prev[165] >> 5 & 1;
          q[99] = prev[170] >> 2 & 1;
          q[100] = prev[170] >> 5 & 1;
          q[101] = prev[172] >> 2 & 1;
          q[102] = prev[175] >> 6 & 1;
          q[103] = prev[177] >> 1 & 1;
          q[104] = prev[178] >> 2 & 1;
          q[105] = prev[180] >> 5 & 1;
          q[106] = prev[182] >> 0 & 1;
          q[107] = prev[183] >> 3 & 1;
          q[108] = prev[183] >> 6 & 1;
          q[109] = prev[185] >> 0 & 1;
          q[110] = prev[187] >> 5 & 1;
          q[111] = prev[188] >> 4 & 1;
          q[112] = prev[188] >> 6 & 1;
          q[113] = prev[192] >> 2 & 1;
          q[114] = prev[193] >> 1 & 1;
          q[115] = prev[194] >> 3 & 1;
          q[116] = prev[194] >> 7 & 1;
          q[117] = prev[195] >> 3 & 1;
          q[118] = prev[196] >> 0 & 1;
          q[119] = prev[198] >> 0 & 1;
          q[120] = prev[198] >> 6 & 1;
          q[121] = prev[199] >> 6 & 1;
          q[122] = prev[201] >> 0 & 1;
          q[123] = prev[201] >> 7 & 1;
          q[124] = prev[202] >> 0 & 1;
          q[125] = prev[204] >> 1 & 1;
          q[126] = prev[204] >> 7 & 1;
          q[127] = prev[205] >> 4 & 1;
          q[128] = prev[207] >> 3 & 1;
          q[129] = prev[211] >> 4 & 1;
          q[130] = prev[213] >> 2 & 1;
          q[131] = prev[215] >> 3 & 1;
          #1;
          if (nx[0] !== (bytes[0] >> 2 & 1)) begin errs[0] = errs[0] + 1; bad = bad + 1; if (errs[0] <= 2) $display("  mismatch n_2 (node 2) at sample %0d", samples); end
          if (nx[1] !== (bytes[0] >> 7 & 1)) begin errs[1] = errs[1] + 1; bad = bad + 1; if (errs[1] <= 2) $display("  mismatch n_7 (node 7) at sample %0d", samples); end
          if (nx[2] !== (bytes[1] >> 1 & 1)) begin errs[2] = errs[2] + 1; bad = bad + 1; if (errs[2] <= 2) $display("  mismatch n_9 (node 9) at sample %0d", samples); end
          if (nx[3] !== (bytes[1] >> 4 & 1)) begin errs[3] = errs[3] + 1; bad = bad + 1; if (errs[3] <= 2) $display("  mismatch n_12 (node 12) at sample %0d", samples); end
          if (nx[4] !== (bytes[4] >> 5 & 1)) begin errs[4] = errs[4] + 1; bad = bad + 1; if (errs[4] <= 2) $display("  mismatch n_37 (node 37) at sample %0d", samples); end
          if (nx[5] !== (bytes[5] >> 2 & 1)) begin errs[5] = errs[5] + 1; bad = bad + 1; if (errs[5] <= 2) $display("  mismatch n_42 (node 42) at sample %0d", samples); end
          if (nx[6] !== (bytes[9] >> 2 & 1)) begin errs[6] = errs[6] + 1; bad = bad + 1; if (errs[6] <= 2) $display("  mismatch n_74 (node 74) at sample %0d", samples); end
          if (nx[7] !== (bytes[12] >> 4 & 1)) begin errs[7] = errs[7] + 1; bad = bad + 1; if (errs[7] <= 2) $display("  mismatch n_100 (node 100) at sample %0d", samples); end
          if (nx[8] !== (bytes[13] >> 2 & 1)) begin errs[8] = errs[8] + 1; bad = bad + 1; if (errs[8] <= 2) $display("  mismatch n_106 (node 106) at sample %0d", samples); end
          if (nx[9] !== (bytes[16] >> 7 & 1)) begin errs[9] = errs[9] + 1; bad = bad + 1; if (errs[9] <= 2) $display("  mismatch n_135 (node 135) at sample %0d", samples); end
          if (nx[10] !== (bytes[17] >> 1 & 1)) begin errs[10] = errs[10] + 1; bad = bad + 1; if (errs[10] <= 2) $display("  mismatch n_137 (node 137) at sample %0d", samples); end
          if (nx[11] !== (bytes[17] >> 4 & 1)) begin errs[11] = errs[11] + 1; bad = bad + 1; if (errs[11] <= 2) $display("  mismatch dpc27_SBADH (node 140) at sample %0d", samples); end
          if (nx[12] !== (bytes[18] >> 3 & 1)) begin errs[12] = errs[12] + 1; bad = bad + 1; if (errs[12] <= 2) $display("  mismatch n_147 (node 147) at sample %0d", samples); end
          if (nx[13] !== (bytes[18] >> 6 & 1)) begin errs[13] = errs[13] + 1; bad = bad + 1; if (errs[13] <= 2) $display("  mismatch n_150 (node 150) at sample %0d", samples); end
          if (nx[14] !== (bytes[21] >> 3 & 1)) begin errs[14] = errs[14] + 1; bad = bad + 1; if (errs[14] <= 2) $display("  mismatch n_171 (node 171) at sample %0d", samples); end
          if (nx[15] !== (bytes[25] >> 2 & 1)) begin errs[15] = errs[15] + 1; bad = bad + 1; if (errs[15] <= 2) $display("  mismatch n_202 (node 202) at sample %0d", samples); end
          if (nx[16] !== (bytes[25] >> 3 & 1)) begin errs[16] = errs[16] + 1; bad = bad + 1; if (errs[16] <= 2) $display("  mismatch dpc29_0ADH17 (node 203) at sample %0d", samples); end
          if (nx[17] !== (bytes[29] >> 5 & 1)) begin errs[17] = errs[17] + 1; bad = bad + 1; if (errs[17] <= 2) $display("  mismatch n_237 (node 237) at sample %0d", samples); end
          if (nx[18] !== (bytes[37] >> 2 & 1)) begin errs[18] = errs[18] + 1; bad = bad + 1; if (errs[18] <= 2) $display("  mismatch n_298 (node 298) at sample %0d", samples); end
          if (nx[19] !== (bytes[40] >> 2 & 1)) begin errs[19] = errs[19] + 1; bad = bad + 1; if (errs[19] <= 2) $display("  mismatch n_322 (node 322) at sample %0d", samples); end
          if (nx[20] !== (bytes[42] >> 7 & 1)) begin errs[20] = errs[20] + 1; bad = bad + 1; if (errs[20] <= 2) $display("  mismatch n_343 (node 343) at sample %0d", samples); end
          if (nx[21] !== (bytes[43] >> 2 & 1)) begin errs[21] = errs[21] + 1; bad = bad + 1; if (errs[21] <= 2) $display("  mismatch n_346 (node 346) at sample %0d", samples); end
          if (nx[22] !== (bytes[44] >> 4 & 1)) begin errs[22] = errs[22] + 1; bad = bad + 1; if (errs[22] <= 2) $display("  mismatch n_356 (node 356) at sample %0d", samples); end
          if (nx[23] !== (bytes[44] >> 7 & 1)) begin errs[23] = errs[23] + 1; bad = bad + 1; if (errs[23] <= 2) $display("  mismatch n_359 (node 359) at sample %0d", samples); end
          if (nx[24] !== (bytes[45] >> 7 & 1)) begin errs[24] = errs[24] + 1; bad = bad + 1; if (errs[24] <= 2) $display("  mismatch n_367 (node 367) at sample %0d", samples); end
          if (nx[25] !== (bytes[46] >> 5 & 1)) begin errs[25] = errs[25] + 1; bad = bad + 1; if (errs[25] <= 2) $display("  mismatch n_373 (node 373) at sample %0d", samples); end
          if (nx[26] !== (bytes[47] >> 4 & 1)) begin errs[26] = errs[26] + 1; bad = bad + 1; if (errs[26] <= 2) $display("  mismatch n_380 (node 380) at sample %0d", samples); end
          if (nx[27] !== (bytes[47] >> 5 & 1)) begin errs[27] = errs[27] + 1; bad = bad + 1; if (errs[27] <= 2) $display("  mismatch n_381 (node 381) at sample %0d", samples); end
          if (nx[28] !== (bytes[48] >> 3 & 1)) begin errs[28] = errs[28] + 1; bad = bad + 1; if (errs[28] <= 2) $display("  mismatch n_387 (node 387) at sample %0d", samples); end
          if (nx[29] !== (bytes[49] >> 3 & 1)) begin errs[29] = errs[29] + 1; bad = bad + 1; if (errs[29] <= 2) $display("  mismatch n_395 (node 395) at sample %0d", samples); end
          if (nx[30] !== (bytes[53] >> 2 & 1)) begin errs[30] = errs[30] + 1; bad = bad + 1; if (errs[30] <= 2) $display("  mismatch n_426 (node 426) at sample %0d", samples); end
          if (nx[31] !== (bytes[53] >> 7 & 1)) begin errs[31] = errs[31] + 1; bad = bad + 1; if (errs[31] <= 2) $display("  mismatch n_431 (node 431) at sample %0d", samples); end
          if (nx[32] !== (bytes[56] >> 6 & 1)) begin errs[32] = errs[32] + 1; bad = bad + 1; if (errs[32] <= 2) $display("  mismatch n_454 (node 454) at sample %0d", samples); end
          if (nx[33] !== (bytes[56] >> 7 & 1)) begin errs[33] = errs[33] + 1; bad = bad + 1; if (errs[33] <= 2) $display("  mismatch n_455 (node 455) at sample %0d", samples); end
          if (nx[34] !== (bytes[59] >> 3 & 1)) begin errs[34] = errs[34] + 1; bad = bad + 1; if (errs[34] <= 2) $display("  mismatch n_475 (node 475) at sample %0d", samples); end
          if (nx[35] !== (bytes[63] >> 7 & 1)) begin errs[35] = errs[35] + 1; bad = bad + 1; if (errs[35] <= 2) $display("  mismatch n_511 (node 511) at sample %0d", samples); end
          if (nx[36] !== (bytes[65] >> 0 & 1)) begin errs[36] = errs[36] + 1; bad = bad + 1; if (errs[36] <= 2) $display("  mismatch n_520 (node 520) at sample %0d", samples); end
          if (nx[37] !== (bytes[67] >> 3 & 1)) begin errs[37] = errs[37] + 1; bad = bad + 1; if (errs[37] <= 2) $display("  mismatch sync (node 539) at sample %0d", samples); end
          if (nx[38] !== (bytes[68] >> 1 & 1)) begin errs[38] = errs[38] + 1; bad = bad + 1; if (errs[38] <= 2) $display("  mismatch n_545 (node 545) at sample %0d", samples); end
          if (nx[39] !== (bytes[69] >> 5 & 1)) begin errs[39] = errs[39] + 1; bad = bad + 1; if (errs[39] <= 2) $display("  mismatch n_557 (node 557) at sample %0d", samples); end
          if (nx[40] !== (bytes[71] >> 1 & 1)) begin errs[40] = errs[40] + 1; bad = bad + 1; if (errs[40] <= 2) $display("  mismatch n_569 (node 569) at sample %0d", samples); end
          if (nx[41] !== (bytes[72] >> 4 & 1)) begin errs[41] = errs[41] + 1; bad = bad + 1; if (errs[41] <= 2) $display("  mismatch n_580 (node 580) at sample %0d", samples); end
          if (nx[42] !== (bytes[73] >> 1 & 1)) begin errs[42] = errs[42] + 1; bad = bad + 1; if (errs[42] <= 2) $display("  mismatch n_585 (node 585) at sample %0d", samples); end
          if (nx[43] !== (bytes[76] >> 4 & 1)) begin errs[43] = errs[43] + 1; bad = bad + 1; if (errs[43] <= 2) $display("  mismatch n_612 (node 612) at sample %0d", samples); end
          if (nx[44] !== (bytes[77] >> 3 & 1)) begin errs[44] = errs[44] + 1; bad = bad + 1; if (errs[44] <= 2) $display("  mismatch n_619 (node 619) at sample %0d", samples); end
          if (nx[45] !== (bytes[79] >> 1 & 1)) begin errs[45] = errs[45] + 1; bad = bad + 1; if (errs[45] <= 2) $display("  mismatch n_633 (node 633) at sample %0d", samples); end
          if (nx[46] !== (bytes[79] >> 2 & 1)) begin errs[46] = errs[46] + 1; bad = bad + 1; if (errs[46] <= 2) $display("  mismatch n_634 (node 634) at sample %0d", samples); end
          if (nx[47] !== (bytes[79] >> 3 & 1)) begin errs[47] = errs[47] + 1; bad = bad + 1; if (errs[47] <= 2) $display("  mismatch n_635 (node 635) at sample %0d", samples); end
          if (nx[48] !== (bytes[80] >> 3 & 1)) begin errs[48] = errs[48] + 1; bad = bad + 1; if (errs[48] <= 2) $display("  mismatch n_643 (node 643) at sample %0d", samples); end
          if (nx[49] !== (bytes[82] >> 0 & 1)) begin errs[49] = errs[49] + 1; bad = bad + 1; if (errs[49] <= 2) $display("  mismatch n_656 (node 656) at sample %0d", samples); end
          if (nx[50] !== (bytes[82] >> 5 & 1)) begin errs[50] = errs[50] + 1; bad = bad + 1; if (errs[50] <= 2) $display("  mismatch n_661 (node 661) at sample %0d", samples); end
          if (nx[51] !== (bytes[87] >> 7 & 1)) begin errs[51] = errs[51] + 1; bad = bad + 1; if (errs[51] <= 2) $display("  mismatch n_703 (node 703) at sample %0d", samples); end
          if (nx[52] !== (bytes[88] >> 7 & 1)) begin errs[52] = errs[52] + 1; bad = bad + 1; if (errs[52] <= 2) $display("  mismatch n_711 (node 711) at sample %0d", samples); end
          if (nx[53] !== (bytes[90] >> 4 & 1)) begin errs[53] = errs[53] + 1; bad = bad + 1; if (errs[53] <= 2) $display("  mismatch n_724 (node 724) at sample %0d", samples); end
          if (nx[54] !== (bytes[92] >> 6 & 1)) begin errs[54] = errs[54] + 1; bad = bad + 1; if (errs[54] <= 2) $display("  mismatch n_742 (node 742) at sample %0d", samples); end
          if (nx[55] !== (bytes[95] >> 6 & 1)) begin errs[55] = errs[55] + 1; bad = bad + 1; if (errs[55] <= 2) $display("  mismatch n_766 (node 766) at sample %0d", samples); end
          if (nx[56] !== (bytes[99] >> 1 & 1)) begin errs[56] = errs[56] + 1; bad = bad + 1; if (errs[56] <= 2) $display("  mismatch n_793 (node 793) at sample %0d", samples); end
          if (nx[57] !== (bytes[99] >> 6 & 1)) begin errs[57] = errs[57] + 1; bad = bad + 1; if (errs[57] <= 2) $display("  mismatch n_798 (node 798) at sample %0d", samples); end
          if (nx[58] !== (bytes[102] >> 0 & 1)) begin errs[58] = errs[58] + 1; bad = bad + 1; if (errs[58] <= 2) $display("  mismatch n_816 (node 816) at sample %0d", samples); end
          if (nx[59] !== (bytes[103] >> 2 & 1)) begin errs[59] = errs[59] + 1; bad = bad + 1; if (errs[59] <= 2) $display("  mismatch n_826 (node 826) at sample %0d", samples); end
          if (nx[60] !== (bytes[104] >> 3 & 1)) begin errs[60] = errs[60] + 1; bad = bad + 1; if (errs[60] <= 2) $display("  mismatch n_835 (node 835) at sample %0d", samples); end
          if (nx[61] !== (bytes[107] >> 0 & 1)) begin errs[61] = errs[61] + 1; bad = bad + 1; if (errs[61] <= 2) $display("  mismatch n_856 (node 856) at sample %0d", samples); end
          if (nx[62] !== (bytes[107] >> 7 & 1)) begin errs[62] = errs[62] + 1; bad = bad + 1; if (errs[62] <= 2) $display("  mismatch dpc43_DL/DB (node 863) at sample %0d", samples); end
          if (nx[63] !== (bytes[108] >> 5 & 1)) begin errs[63] = errs[63] + 1; bad = bad + 1; if (errs[63] <= 2) $display("  mismatch n_869 (node 869) at sample %0d", samples); end
          if (nx[64] !== (bytes[110] >> 1 & 1)) begin errs[64] = errs[64] + 1; bad = bad + 1; if (errs[64] <= 2) $display("  mismatch n_881 (node 881) at sample %0d", samples); end
          if (nx[65] !== (bytes[110] >> 6 & 1)) begin errs[65] = errs[65] + 1; bad = bad + 1; if (errs[65] <= 2) $display("  mismatch n_886 (node 886) at sample %0d", samples); end
          if (nx[66] !== (bytes[111] >> 3 & 1)) begin errs[66] = errs[66] + 1; bad = bad + 1; if (errs[66] <= 2) $display("  mismatch n_891 (node 891) at sample %0d", samples); end
          if (nx[67] !== (bytes[112] >> 7 & 1)) begin errs[67] = errs[67] + 1; bad = bad + 1; if (errs[67] <= 2) $display("  mismatch n_903 (node 903) at sample %0d", samples); end
          if (nx[68] !== (bytes[113] >> 7 & 1)) begin errs[68] = errs[68] + 1; bad = bad + 1; if (errs[68] <= 2) $display("  mismatch n_911 (node 911) at sample %0d", samples); end
          if (nx[69] !== (bytes[114] >> 0 & 1)) begin errs[69] = errs[69] + 1; bad = bad + 1; if (errs[69] <= 2) $display("  mismatch n_912 (node 912) at sample %0d", samples); end
          if (nx[70] !== (bytes[114] >> 2 & 1)) begin errs[70] = errs[70] + 1; bad = bad + 1; if (errs[70] <= 2) $display("  mismatch n_914 (node 914) at sample %0d", samples); end
          if (nx[71] !== (bytes[115] >> 2 & 1)) begin errs[71] = errs[71] + 1; bad = bad + 1; if (errs[71] <= 2) $display("  mismatch n_922 (node 922) at sample %0d", samples); end
          if (nx[72] !== (bytes[118] >> 5 & 1)) begin errs[72] = errs[72] + 1; bad = bad + 1; if (errs[72] <= 2) $display("  mismatch n_949 (node 949) at sample %0d", samples); end
          if (nx[73] !== (bytes[120] >> 3 & 1)) begin errs[73] = errs[73] + 1; bad = bad + 1; if (errs[73] <= 2) $display("  mismatch n_963 (node 963) at sample %0d", samples); end
          if (nx[74] !== (bytes[121] >> 4 & 1)) begin errs[74] = errs[74] + 1; bad = bad + 1; if (errs[74] <= 2) $display("  mismatch n_972 (node 972) at sample %0d", samples); end
          if (nx[75] !== (bytes[124] >> 7 & 1)) begin errs[75] = errs[75] + 1; bad = bad + 1; if (errs[75] <= 2) $display("  mismatch n_999 (node 999) at sample %0d", samples); end
          if (nx[76] !== (bytes[128] >> 6 & 1)) begin errs[76] = errs[76] + 1; bad = bad + 1; if (errs[76] <= 2) $display("  mismatch n_1030 (node 1030) at sample %0d", samples); end
          if (nx[77] !== (bytes[130] >> 1 & 1)) begin errs[77] = errs[77] + 1; bad = bad + 1; if (errs[77] <= 2) $display("  mismatch n_1041 (node 1041) at sample %0d", samples); end
          if (nx[78] !== (bytes[132] >> 3 & 1)) begin errs[78] = errs[78] + 1; bad = bad + 1; if (errs[78] <= 2) $display("  mismatch n_1059 (node 1059) at sample %0d", samples); end
          if (nx[79] !== (bytes[134] >> 4 & 1)) begin errs[79] = errs[79] + 1; bad = bad + 1; if (errs[79] <= 2) $display("  mismatch n_1076 (node 1076) at sample %0d", samples); end
          if (nx[80] !== (bytes[135] >> 0 & 1)) begin errs[80] = errs[80] + 1; bad = bad + 1; if (errs[80] <= 2) $display("  mismatch n_1080 (node 1080) at sample %0d", samples); end
          if (nx[81] !== (bytes[136] >> 4 & 1)) begin errs[81] = errs[81] + 1; bad = bad + 1; if (errs[81] <= 2) $display("  mismatch n_1092 (node 1092) at sample %0d", samples); end
          if (nx[82] !== (bytes[137] >> 4 & 1)) begin errs[82] = errs[82] + 1; bad = bad + 1; if (errs[82] <= 2) $display("  mismatch n_1100 (node 1100) at sample %0d", samples); end
          if (nx[83] !== (bytes[137] >> 7 & 1)) begin errs[83] = errs[83] + 1; bad = bad + 1; if (errs[83] <= 2) $display("  mismatch n_1103 (node 1103) at sample %0d", samples); end
          if (nx[84] !== (bytes[138] >> 1 & 1)) begin errs[84] = errs[84] + 1; bad = bad + 1; if (errs[84] <= 2) $display("  mismatch n_1105 (node 1105) at sample %0d", samples); end
          if (nx[85] !== (bytes[139] >> 6 & 1)) begin errs[85] = errs[85] + 1; bad = bad + 1; if (errs[85] <= 2) $display("  mismatch n_1118 (node 1118) at sample %0d", samples); end
          if (nx[86] !== (bytes[143] >> 7 & 1)) begin errs[86] = errs[86] + 1; bad = bad + 1; if (errs[86] <= 2) $display("  mismatch n_1151 (node 1151) at sample %0d", samples); end
          if (nx[87] !== (bytes[147] >> 7 & 1)) begin errs[87] = errs[87] + 1; bad = bad + 1; if (errs[87] <= 2) $display("  mismatch n_1183 (node 1183) at sample %0d", samples); end
          if (nx[88] !== (bytes[148] >> 5 & 1)) begin errs[88] = errs[88] + 1; bad = bad + 1; if (errs[88] <= 2) $display("  mismatch n_1189 (node 1189) at sample %0d", samples); end
          if (nx[89] !== (bytes[148] >> 7 & 1)) begin errs[89] = errs[89] + 1; bad = bad + 1; if (errs[89] <= 2) $display("  mismatch n_1191 (node 1191) at sample %0d", samples); end
          if (nx[90] !== (bytes[149] >> 6 & 1)) begin errs[90] = errs[90] + 1; bad = bad + 1; if (errs[90] <= 2) $display("  mismatch n_1198 (node 1198) at sample %0d", samples); end
          if (nx[91] !== (bytes[155] >> 7 & 1)) begin errs[91] = errs[91] + 1; bad = bad + 1; if (errs[91] <= 2) $display("  mismatch n_1247 (node 1247) at sample %0d", samples); end
          if (nx[92] !== (bytes[156] >> 1 & 1)) begin errs[92] = errs[92] + 1; bad = bad + 1; if (errs[92] <= 2) $display("  mismatch n_1249 (node 1249) at sample %0d", samples); end
          if (nx[93] !== (bytes[156] >> 6 & 1)) begin errs[93] = errs[93] + 1; bad = bad + 1; if (errs[93] <= 2) $display("  mismatch n_1254 (node 1254) at sample %0d", samples); end
          if (nx[94] !== (bytes[158] >> 0 & 1)) begin errs[94] = errs[94] + 1; bad = bad + 1; if (errs[94] <= 2) $display("  mismatch n_1264 (node 1264) at sample %0d", samples); end
          if (nx[95] !== (bytes[159] >> 6 & 1)) begin errs[95] = errs[95] + 1; bad = bad + 1; if (errs[95] <= 2) $display("  mismatch n_1278 (node 1278) at sample %0d", samples); end
          if (nx[96] !== (bytes[159] >> 7 & 1)) begin errs[96] = errs[96] + 1; bad = bad + 1; if (errs[96] <= 2) $display("  mismatch n_1279 (node 1279) at sample %0d", samples); end
          if (nx[97] !== (bytes[162] >> 0 & 1)) begin errs[97] = errs[97] + 1; bad = bad + 1; if (errs[97] <= 2) $display("  mismatch n_1296 (node 1296) at sample %0d", samples); end
          if (nx[98] !== (bytes[165] >> 5 & 1)) begin errs[98] = errs[98] + 1; bad = bad + 1; if (errs[98] <= 2) $display("  mismatch n_1325 (node 1325) at sample %0d", samples); end
          if (nx[99] !== (bytes[170] >> 2 & 1)) begin errs[99] = errs[99] + 1; bad = bad + 1; if (errs[99] <= 2) $display("  mismatch n_1362 (node 1362) at sample %0d", samples); end
          if (nx[100] !== (bytes[170] >> 5 & 1)) begin errs[100] = errs[100] + 1; bad = bad + 1; if (errs[100] <= 2) $display("  mismatch n_1365 (node 1365) at sample %0d", samples); end
          if (nx[101] !== (bytes[172] >> 2 & 1)) begin errs[101] = errs[101] + 1; bad = bad + 1; if (errs[101] <= 2) $display("  mismatch n_1378 (node 1378) at sample %0d", samples); end
          if (nx[102] !== (bytes[175] >> 6 & 1)) begin errs[102] = errs[102] + 1; bad = bad + 1; if (errs[102] <= 2) $display("  mismatch n_1406 (node 1406) at sample %0d", samples); end
          if (nx[103] !== (bytes[177] >> 1 & 1)) begin errs[103] = errs[103] + 1; bad = bad + 1; if (errs[103] <= 2) $display("  mismatch n_1417 (node 1417) at sample %0d", samples); end
          if (nx[104] !== (bytes[178] >> 2 & 1)) begin errs[104] = errs[104] + 1; bad = bad + 1; if (errs[104] <= 2) $display("  mismatch n_1426 (node 1426) at sample %0d", samples); end
          if (nx[105] !== (bytes[180] >> 5 & 1)) begin errs[105] = errs[105] + 1; bad = bad + 1; if (errs[105] <= 2) $display("  mismatch n_1445 (node 1445) at sample %0d", samples); end
          if (nx[106] !== (bytes[182] >> 0 & 1)) begin errs[106] = errs[106] + 1; bad = bad + 1; if (errs[106] <= 2) $display("  mismatch n_1456 (node 1456) at sample %0d", samples); end
          if (nx[107] !== (bytes[183] >> 3 & 1)) begin errs[107] = errs[107] + 1; bad = bad + 1; if (errs[107] <= 2) $display("  mismatch n_1467 (node 1467) at sample %0d", samples); end
          if (nx[108] !== (bytes[183] >> 6 & 1)) begin errs[108] = errs[108] + 1; bad = bad + 1; if (errs[108] <= 2) $display("  mismatch n_1470 (node 1470) at sample %0d", samples); end
          if (nx[109] !== (bytes[185] >> 0 & 1)) begin errs[109] = errs[109] + 1; bad = bad + 1; if (errs[109] <= 2) $display("  mismatch n_1480 (node 1480) at sample %0d", samples); end
          if (nx[110] !== (bytes[187] >> 5 & 1)) begin errs[110] = errs[110] + 1; bad = bad + 1; if (errs[110] <= 2) $display("  mismatch n_1501 (node 1501) at sample %0d", samples); end
          if (nx[111] !== (bytes[188] >> 4 & 1)) begin errs[111] = errs[111] + 1; bad = bad + 1; if (errs[111] <= 2) $display("  mismatch n_1508 (node 1508) at sample %0d", samples); end
          if (nx[112] !== (bytes[188] >> 6 & 1)) begin errs[112] = errs[112] + 1; bad = bad + 1; if (errs[112] <= 2) $display("  mismatch n_1510 (node 1510) at sample %0d", samples); end
          if (nx[113] !== (bytes[192] >> 2 & 1)) begin errs[113] = errs[113] + 1; bad = bad + 1; if (errs[113] <= 2) $display("  mismatch n_1538 (node 1538) at sample %0d", samples); end
          if (nx[114] !== (bytes[193] >> 1 & 1)) begin errs[114] = errs[114] + 1; bad = bad + 1; if (errs[114] <= 2) $display("  mismatch n_1545 (node 1545) at sample %0d", samples); end
          if (nx[115] !== (bytes[194] >> 3 & 1)) begin errs[115] = errs[115] + 1; bad = bad + 1; if (errs[115] <= 2) $display("  mismatch n_1555 (node 1555) at sample %0d", samples); end
          if (nx[116] !== (bytes[194] >> 7 & 1)) begin errs[116] = errs[116] + 1; bad = bad + 1; if (errs[116] <= 2) $display("  mismatch n_1559 (node 1559) at sample %0d", samples); end
          if (nx[117] !== (bytes[195] >> 3 & 1)) begin errs[117] = errs[117] + 1; bad = bad + 1; if (errs[117] <= 2) $display("  mismatch n_1563 (node 1563) at sample %0d", samples); end
          if (nx[118] !== (bytes[196] >> 0 & 1)) begin errs[118] = errs[118] + 1; bad = bad + 1; if (errs[118] <= 2) $display("  mismatch n_1568 (node 1568) at sample %0d", samples); end
          if (nx[119] !== (bytes[198] >> 0 & 1)) begin errs[119] = errs[119] + 1; bad = bad + 1; if (errs[119] <= 2) $display("  mismatch n_1584 (node 1584) at sample %0d", samples); end
          if (nx[120] !== (bytes[198] >> 6 & 1)) begin errs[120] = errs[120] + 1; bad = bad + 1; if (errs[120] <= 2) $display("  mismatch n_1590 (node 1590) at sample %0d", samples); end
          if (nx[121] !== (bytes[199] >> 6 & 1)) begin errs[121] = errs[121] + 1; bad = bad + 1; if (errs[121] <= 2) $display("  mismatch n_1598 (node 1598) at sample %0d", samples); end
          if (nx[122] !== (bytes[201] >> 0 & 1)) begin errs[122] = errs[122] + 1; bad = bad + 1; if (errs[122] <= 2) $display("  mismatch n_1608 (node 1608) at sample %0d", samples); end
          if (nx[123] !== (bytes[201] >> 7 & 1)) begin errs[123] = errs[123] + 1; bad = bad + 1; if (errs[123] <= 2) $display("  mismatch n_1615 (node 1615) at sample %0d", samples); end
          if (nx[124] !== (bytes[202] >> 0 & 1)) begin errs[124] = errs[124] + 1; bad = bad + 1; if (errs[124] <= 2) $display("  mismatch n_1616 (node 1616) at sample %0d", samples); end
          if (nx[125] !== (bytes[204] >> 1 & 1)) begin errs[125] = errs[125] + 1; bad = bad + 1; if (errs[125] <= 2) $display("  mismatch n_1633 (node 1633) at sample %0d", samples); end
          if (nx[126] !== (bytes[204] >> 7 & 1)) begin errs[126] = errs[126] + 1; bad = bad + 1; if (errs[126] <= 2) $display("  mismatch n_1639 (node 1639) at sample %0d", samples); end
          if (nx[127] !== (bytes[205] >> 4 & 1)) begin errs[127] = errs[127] + 1; bad = bad + 1; if (errs[127] <= 2) $display("  mismatch n_1644 (node 1644) at sample %0d", samples); end
          if (nx[128] !== (bytes[207] >> 3 & 1)) begin errs[128] = errs[128] + 1; bad = bad + 1; if (errs[128] <= 2) $display("  mismatch n_1659 (node 1659) at sample %0d", samples); end
          if (nx[129] !== (bytes[211] >> 4 & 1)) begin errs[129] = errs[129] + 1; bad = bad + 1; if (errs[129] <= 2) $display("  mismatch n_1692 (node 1692) at sample %0d", samples); end
          if (nx[130] !== (bytes[213] >> 2 & 1)) begin errs[130] = errs[130] + 1; bad = bad + 1; if (errs[130] <= 2) $display("  mismatch n_1706 (node 1706) at sample %0d", samples); end
          if (nx[131] !== (bytes[215] >> 3 & 1)) begin errs[131] = errs[131] + 1; bad = bad + 1; if (errs[131] <= 2) $display("  mismatch n_1723 (node 1723) at sample %0d", samples); end
        end
      end
    end
    nodes_bad = 0;
    for (i = 0; i < 132; i = i + 1) if (errs[i] != 0) nodes_bad = nodes_bad + 1;
    $display("state2: samples=%0d latches=132 nodes_bad=%0d errors=%0d", samples, nodes_bad, bad);
    nbad = 0;
    for (i = 0; i < 132; i = i + 1)
      if (errs[i] != 0 && nbad < 10) begin nbad = nbad + 1; $display("  latch[%%0d] errs=%%0d", i, errs[i]); end
    $finish;
  end
  reg [7:0] prev [0:215];
endmodule
