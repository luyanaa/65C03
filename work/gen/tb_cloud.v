`timescale 1ns/1ps
module tb_cloud;
  reg [437:0] st;
  wire [1095:0] co;
  reg [7:0] bytes [0:215];
  integer errs [0:1095];
  integer fd, i, b, c, samples, bad, nodes_bad, nbad, done, skip, limit;
  reg keep;
  reg [1023:0] fname;
  nl_cloud dut(.st(st), .co(co));
  initial begin
    samples = 0; nodes_bad = 0; bad = 0; done = 0;
    if (!$value$plusargs("skip=%d", skip)) skip = 0;
    if (!$value$plusargs("limit=%d", limit)) limit = 4000;
    for (i = 0; i < 1096; i = i + 1) errs[i] = 0;
    if (!$value$plusargs("dump=%s", fname)) fname = "out/a20k.nodes";
    fd = $fopen(fname, "rb");
    if (fd == 0) begin $display("cannot open dump"); $finish; end
    while (!done) begin
      c = 0;
      for (b = 0; b < 216; b = b + 1)
        if (!done) begin
          c = $fgetc(fd);
          if (c < 0) done = 1; else bytes[b] = c[7:0];
        end
      if (!done) begin
        samples = samples + 1;
        keep = (samples > skip);
        st[0] = bytes[0] >> 1 & 1;
        st[1] = bytes[1] >> 5 & 1;
        st[2] = bytes[1] >> 7 & 1;
        st[3] = bytes[2] >> 2 & 1;
        st[4] = bytes[3] >> 0 & 1;
        st[5] = bytes[3] >> 4 & 1;
        st[6] = bytes[4] >> 0 & 1;
        st[7] = bytes[5] >> 0 & 1;
        st[8] = bytes[5] >> 3 & 1;
        st[9] = bytes[5] >> 4 & 1;
        st[10] = bytes[5] >> 5 & 1;
        st[11] = bytes[5] >> 7 & 1;
        st[12] = bytes[6] >> 1 & 1;
        st[13] = bytes[6] >> 2 & 1;
        st[14] = bytes[6] >> 4 & 1;
        st[15] = bytes[6] >> 6 & 1;
        st[16] = bytes[6] >> 7 & 1;
        st[17] = bytes[7] >> 0 & 1;
        st[18] = bytes[8] >> 0 & 1;
        st[19] = bytes[8] >> 2 & 1;
        st[20] = bytes[8] >> 4 & 1;
        st[21] = bytes[8] >> 5 & 1;
        st[22] = bytes[9] >> 1 & 1;
        st[23] = bytes[10] >> 1 & 1;
        st[24] = bytes[10] >> 2 & 1;
        st[25] = bytes[10] >> 5 & 1;
        st[26] = bytes[10] >> 6 & 1;
        st[27] = bytes[10] >> 7 & 1;
        st[28] = bytes[11] >> 0 & 1;
        st[29] = bytes[11] >> 4 & 1;
        st[30] = bytes[11] >> 6 & 1;
        st[31] = bytes[11] >> 7 & 1;
        st[32] = bytes[12] >> 0 & 1;
        st[33] = bytes[12] >> 2 & 1;
        st[34] = bytes[12] >> 3 & 1;
        st[35] = bytes[12] >> 5 & 1;
        st[36] = bytes[12] >> 7 & 1;
        st[37] = bytes[13] >> 3 & 1;
        st[38] = bytes[14] >> 2 & 1;
        st[39] = bytes[14] >> 3 & 1;
        st[40] = bytes[14] >> 4 & 1;
        st[41] = bytes[14] >> 7 & 1;
        st[42] = bytes[15] >> 1 & 1;
        st[43] = bytes[15] >> 6 & 1;
        st[44] = bytes[17] >> 0 & 1;
        st[45] = bytes[17] >> 2 & 1;
        st[46] = bytes[18] >> 7 & 1;
        st[47] = bytes[19] >> 1 & 1;
        st[48] = bytes[19] >> 6 & 1;
        st[49] = bytes[19] >> 7 & 1;
        st[50] = bytes[20] >> 2 & 1;
        st[51] = bytes[20] >> 4 & 1;
        st[52] = bytes[20] >> 6 & 1;
        st[53] = bytes[21] >> 2 & 1;
        st[54] = bytes[21] >> 7 & 1;
        st[55] = bytes[22] >> 5 & 1;
        st[56] = bytes[22] >> 7 & 1;
        st[57] = bytes[23] >> 1 & 1;
        st[58] = bytes[23] >> 5 & 1;
        st[59] = bytes[23] >> 6 & 1;
        st[60] = bytes[24] >> 5 & 1;
        st[61] = bytes[24] >> 7 & 1;
        st[62] = bytes[25] >> 5 & 1;
        st[63] = bytes[26] >> 2 & 1;
        st[64] = bytes[26] >> 6 & 1;
        st[65] = bytes[26] >> 7 & 1;
        st[66] = bytes[27] >> 6 & 1;
        st[67] = bytes[27] >> 7 & 1;
        st[68] = bytes[28] >> 2 & 1;
        st[69] = bytes[29] >> 3 & 1;
        st[70] = bytes[30] >> 6 & 1;
        st[71] = bytes[31] >> 0 & 1;
        st[72] = bytes[31] >> 2 & 1;
        st[73] = bytes[33] >> 1 & 1;
        st[74] = bytes[33] >> 2 & 1;
        st[75] = bytes[34] >> 4 & 1;
        st[76] = bytes[34] >> 5 & 1;
        st[77] = bytes[36] >> 1 & 1;
        st[78] = bytes[36] >> 4 & 1;
        st[79] = bytes[36] >> 6 & 1;
        st[80] = bytes[37] >> 0 & 1;
        st[81] = bytes[37] >> 1 & 1;
        st[82] = bytes[38] >> 0 & 1;
        st[83] = bytes[38] >> 1 & 1;
        st[84] = bytes[38] >> 6 & 1;
        st[85] = bytes[39] >> 1 & 1;
        st[86] = bytes[39] >> 3 & 1;
        st[87] = bytes[39] >> 4 & 1;
        st[88] = bytes[40] >> 3 & 1;
        st[89] = bytes[41] >> 2 & 1;
        st[90] = bytes[42] >> 2 & 1;
        st[91] = bytes[42] >> 3 & 1;
        st[92] = bytes[43] >> 4 & 1;
        st[93] = bytes[44] >> 1 & 1;
        st[94] = bytes[44] >> 5 & 1;
        st[95] = bytes[45] >> 0 & 1;
        st[96] = bytes[45] >> 1 & 1;
        st[97] = bytes[45] >> 2 & 1;
        st[98] = bytes[45] >> 4 & 1;
        st[99] = bytes[46] >> 1 & 1;
        st[100] = bytes[46] >> 7 & 1;
        st[101] = bytes[47] >> 1 & 1;
        st[102] = bytes[49] >> 1 & 1;
        st[103] = bytes[49] >> 2 & 1;
        st[104] = bytes[49] >> 6 & 1;
        st[105] = bytes[50] >> 2 & 1;
        st[106] = bytes[50] >> 6 & 1;
        st[107] = bytes[50] >> 7 & 1;
        st[108] = bytes[51] >> 0 & 1;
        st[109] = bytes[51] >> 5 & 1;
        st[110] = bytes[51] >> 7 & 1;
        st[111] = bytes[52] >> 0 & 1;
        st[112] = bytes[52] >> 2 & 1;
        st[113] = bytes[53] >> 5 & 1;
        st[114] = bytes[53] >> 6 & 1;
        st[115] = bytes[55] >> 3 & 1;
        st[116] = bytes[56] >> 0 & 1;
        st[117] = bytes[56] >> 1 & 1;
        st[118] = bytes[56] >> 4 & 1;
        st[119] = bytes[57] >> 0 & 1;
        st[120] = bytes[57] >> 3 & 1;
        st[121] = bytes[57] >> 4 & 1;
        st[122] = bytes[57] >> 7 & 1;
        st[123] = bytes[58] >> 5 & 1;
        st[124] = bytes[59] >> 5 & 1;
        st[125] = bytes[60] >> 3 & 1;
        st[126] = bytes[61] >> 5 & 1;
        st[127] = bytes[61] >> 7 & 1;
        st[128] = bytes[62] >> 2 & 1;
        st[129] = bytes[62] >> 6 & 1;
        st[130] = bytes[63] >> 5 & 1;
        st[131] = bytes[64] >> 0 & 1;
        st[132] = bytes[64] >> 2 & 1;
        st[133] = bytes[65] >> 1 & 1;
        st[134] = bytes[65] >> 4 & 1;
        st[135] = bytes[65] >> 6 & 1;
        st[136] = bytes[65] >> 7 & 1;
        st[137] = bytes[66] >> 1 & 1;
        st[138] = bytes[66] >> 2 & 1;
        st[139] = bytes[66] >> 6 & 1;
        st[140] = bytes[67] >> 0 & 1;
        st[141] = bytes[67] >> 1 & 1;
        st[142] = bytes[67] >> 5 & 1;
        st[143] = bytes[68] >> 3 & 1;
        st[144] = bytes[69] >> 2 & 1;
        st[145] = bytes[69] >> 7 & 1;
        st[146] = bytes[70] >> 0 & 1;
        st[147] = bytes[70] >> 1 & 1;
        st[148] = bytes[70] >> 2 & 1;
        st[149] = bytes[71] >> 5 & 1;
        st[150] = bytes[72] >> 0 & 1;
        st[151] = bytes[72] >> 1 & 1;
        st[152] = bytes[72] >> 5 & 1;
        st[153] = bytes[73] >> 0 & 1;
        st[154] = bytes[73] >> 5 & 1;
        st[155] = bytes[73] >> 6 & 1;
        st[156] = bytes[74] >> 4 & 1;
        st[157] = bytes[74] >> 5 & 1;
        st[158] = bytes[74] >> 6 & 1;
        st[159] = bytes[74] >> 7 & 1;
        st[160] = bytes[75] >> 1 & 1;
        st[161] = bytes[76] >> 2 & 1;
        st[162] = bytes[76] >> 6 & 1;
        st[163] = bytes[76] >> 7 & 1;
        st[164] = bytes[77] >> 5 & 1;
        st[165] = bytes[77] >> 6 & 1;
        st[166] = bytes[78] >> 3 & 1;
        st[167] = bytes[80] >> 2 & 1;
        st[168] = bytes[80] >> 4 & 1;
        st[169] = bytes[81] >> 2 & 1;
        st[170] = bytes[81] >> 5 & 1;
        st[171] = bytes[81] >> 6 & 1;
        st[172] = bytes[81] >> 7 & 1;
        st[173] = bytes[82] >> 3 & 1;
        st[174] = bytes[82] >> 7 & 1;
        st[175] = bytes[83] >> 2 & 1;
        st[176] = bytes[83] >> 4 & 1;
        st[177] = bytes[83] >> 7 & 1;
        st[178] = bytes[84] >> 3 & 1;
        st[179] = bytes[85] >> 0 & 1;
        st[180] = bytes[85] >> 3 & 1;
        st[181] = bytes[85] >> 4 & 1;
        st[182] = bytes[85] >> 5 & 1;
        st[183] = bytes[86] >> 0 & 1;
        st[184] = bytes[87] >> 1 & 1;
        st[185] = bytes[87] >> 2 & 1;
        st[186] = bytes[88] >> 0 & 1;
        st[187] = bytes[88] >> 1 & 1;
        st[188] = bytes[88] >> 2 & 1;
        st[189] = bytes[88] >> 3 & 1;
        st[190] = bytes[88] >> 6 & 1;
        st[191] = bytes[89] >> 4 & 1;
        st[192] = bytes[89] >> 7 & 1;
        st[193] = bytes[90] >> 2 & 1;
        st[194] = bytes[90] >> 7 & 1;
        st[195] = bytes[91] >> 1 & 1;
        st[196] = bytes[92] >> 1 & 1;
        st[197] = bytes[92] >> 2 & 1;
        st[198] = bytes[92] >> 4 & 1;
        st[199] = bytes[92] >> 5 & 1;
        st[200] = bytes[93] >> 1 & 1;
        st[201] = bytes[93] >> 7 & 1;
        st[202] = bytes[94] >> 0 & 1;
        st[203] = bytes[94] >> 4 & 1;
        st[204] = bytes[94] >> 6 & 1;
        st[205] = bytes[94] >> 7 & 1;
        st[206] = bytes[95] >> 0 & 1;
        st[207] = bytes[96] >> 0 & 1;
        st[208] = bytes[97] >> 1 & 1;
        st[209] = bytes[97] >> 4 & 1;
        st[210] = bytes[98] >> 1 & 1;
        st[211] = bytes[99] >> 0 & 1;
        st[212] = bytes[99] >> 4 & 1;
        st[213] = bytes[99] >> 7 & 1;
        st[214] = bytes[100] >> 1 & 1;
        st[215] = bytes[100] >> 5 & 1;
        st[216] = bytes[102] >> 4 & 1;
        st[217] = bytes[102] >> 7 & 1;
        st[218] = bytes[103] >> 1 & 1;
        st[219] = bytes[103] >> 4 & 1;
        st[220] = bytes[103] >> 5 & 1;
        st[221] = bytes[104] >> 0 & 1;
        st[222] = bytes[104] >> 1 & 1;
        st[223] = bytes[104] >> 4 & 1;
        st[224] = bytes[105] >> 3 & 1;
        st[225] = bytes[106] >> 0 & 1;
        st[226] = bytes[106] >> 6 & 1;
        st[227] = bytes[106] >> 7 & 1;
        st[228] = bytes[107] >> 2 & 1;
        st[229] = bytes[108] >> 0 & 1;
        st[230] = bytes[108] >> 1 & 1;
        st[231] = bytes[108] >> 4 & 1;
        st[232] = bytes[109] >> 1 & 1;
        st[233] = bytes[109] >> 6 & 1;
        st[234] = bytes[111] >> 4 & 1;
        st[235] = bytes[111] >> 5 & 1;
        st[236] = bytes[111] >> 6 & 1;
        st[237] = bytes[112] >> 1 & 1;
        st[238] = bytes[112] >> 2 & 1;
        st[239] = bytes[112] >> 3 & 1;
        st[240] = bytes[112] >> 4 & 1;
        st[241] = bytes[112] >> 6 & 1;
        st[242] = bytes[113] >> 3 & 1;
        st[243] = bytes[115] >> 7 & 1;
        st[244] = bytes[117] >> 4 & 1;
        st[245] = bytes[117] >> 7 & 1;
        st[246] = bytes[118] >> 1 & 1;
        st[247] = bytes[118] >> 4 & 1;
        st[248] = bytes[119] >> 3 & 1;
        st[249] = bytes[119] >> 5 & 1;
        st[250] = bytes[120] >> 0 & 1;
        st[251] = bytes[121] >> 0 & 1;
        st[252] = bytes[121] >> 6 & 1;
        st[253] = bytes[122] >> 1 & 1;
        st[254] = bytes[122] >> 2 & 1;
        st[255] = bytes[122] >> 6 & 1;
        st[256] = bytes[123] >> 5 & 1;
        st[257] = bytes[123] >> 7 & 1;
        st[258] = bytes[124] >> 1 & 1;
        st[259] = bytes[124] >> 2 & 1;
        st[260] = bytes[125] >> 1 & 1;
        st[261] = bytes[125] >> 5 & 1;
        st[262] = bytes[126] >> 0 & 1;
        st[263] = bytes[126] >> 3 & 1;
        st[264] = bytes[126] >> 5 & 1;
        st[265] = bytes[126] >> 6 & 1;
        st[266] = bytes[127] >> 4 & 1;
        st[267] = bytes[127] >> 6 & 1;
        st[268] = bytes[128] >> 3 & 1;
        st[269] = bytes[128] >> 5 & 1;
        st[270] = bytes[129] >> 4 & 1;
        st[271] = bytes[131] >> 1 & 1;
        st[272] = bytes[131] >> 3 & 1;
        st[273] = bytes[132] >> 5 & 1;
        st[274] = bytes[132] >> 6 & 1;
        st[275] = bytes[133] >> 0 & 1;
        st[276] = bytes[133] >> 4 & 1;
        st[277] = bytes[133] >> 7 & 1;
        st[278] = bytes[134] >> 6 & 1;
        st[279] = bytes[136] >> 7 & 1;
        st[280] = bytes[137] >> 2 & 1;
        st[281] = bytes[137] >> 6 & 1;
        st[282] = bytes[138] >> 0 & 1;
        st[283] = bytes[138] >> 4 & 1;
        st[284] = bytes[139] >> 1 & 1;
        st[285] = bytes[140] >> 1 & 1;
        st[286] = bytes[140] >> 3 & 1;
        st[287] = bytes[140] >> 4 & 1;
        st[288] = bytes[140] >> 6 & 1;
        st[289] = bytes[141] >> 0 & 1;
        st[290] = bytes[141] >> 3 & 1;
        st[291] = bytes[141] >> 4 & 1;
        st[292] = bytes[142] >> 0 & 1;
        st[293] = bytes[142] >> 3 & 1;
        st[294] = bytes[142] >> 6 & 1;
        st[295] = bytes[143] >> 3 & 1;
        st[296] = bytes[143] >> 4 & 1;
        st[297] = bytes[143] >> 5 & 1;
        st[298] = bytes[143] >> 6 & 1;
        st[299] = bytes[145] >> 0 & 1;
        st[300] = bytes[145] >> 1 & 1;
        st[301] = bytes[145] >> 2 & 1;
        st[302] = bytes[145] >> 7 & 1;
        st[303] = bytes[146] >> 3 & 1;
        st[304] = bytes[147] >> 0 & 1;
        st[305] = bytes[147] >> 1 & 1;
        st[306] = bytes[148] >> 4 & 1;
        st[307] = bytes[150] >> 1 & 1;
        st[308] = bytes[151] >> 4 & 1;
        st[309] = bytes[152] >> 0 & 1;
        st[310] = bytes[152] >> 5 & 1;
        st[311] = bytes[154] >> 2 & 1;
        st[312] = bytes[154] >> 3 & 1;
        st[313] = bytes[155] >> 2 & 1;
        st[314] = bytes[156] >> 0 & 1;
        st[315] = bytes[156] >> 4 & 1;
        st[316] = bytes[157] >> 7 & 1;
        st[317] = bytes[158] >> 2 & 1;
        st[318] = bytes[158] >> 5 & 1;
        st[319] = bytes[159] >> 0 & 1;
        st[320] = bytes[159] >> 2 & 1;
        st[321] = bytes[159] >> 4 & 1;
        st[322] = bytes[160] >> 2 & 1;
        st[323] = bytes[160] >> 3 & 1;
        st[324] = bytes[160] >> 4 & 1;
        st[325] = bytes[160] >> 7 & 1;
        st[326] = bytes[161] >> 0 & 1;
        st[327] = bytes[161] >> 3 & 1;
        st[328] = bytes[162] >> 1 & 1;
        st[329] = bytes[162] >> 2 & 1;
        st[330] = bytes[162] >> 3 & 1;
        st[331] = bytes[162] >> 4 & 1;
        st[332] = bytes[162] >> 6 & 1;
        st[333] = bytes[163] >> 3 & 1;
        st[334] = bytes[165] >> 1 & 1;
        st[335] = bytes[165] >> 6 & 1;
        st[336] = bytes[166] >> 3 & 1;
        st[337] = bytes[166] >> 4 & 1;
        st[338] = bytes[166] >> 5 & 1;
        st[339] = bytes[167] >> 0 & 1;
        st[340] = bytes[167] >> 2 & 1;
        st[341] = bytes[167] >> 5 & 1;
        st[342] = bytes[168] >> 5 & 1;
        st[343] = bytes[169] >> 1 & 1;
        st[344] = bytes[169] >> 7 & 1;
        st[345] = bytes[170] >> 0 & 1;
        st[346] = bytes[171] >> 5 & 1;
        st[347] = bytes[173] >> 3 & 1;
        st[348] = bytes[173] >> 4 & 1;
        st[349] = bytes[173] >> 6 & 1;
        st[350] = bytes[174] >> 1 & 1;
        st[351] = bytes[174] >> 3 & 1;
        st[352] = bytes[175] >> 3 & 1;
        st[353] = bytes[175] >> 4 & 1;
        st[354] = bytes[175] >> 5 & 1;
        st[355] = bytes[176] >> 1 & 1;
        st[356] = bytes[176] >> 3 & 1;
        st[357] = bytes[177] >> 2 & 1;
        st[358] = bytes[178] >> 0 & 1;
        st[359] = bytes[178] >> 7 & 1;
        st[360] = bytes[179] >> 0 & 1;
        st[361] = bytes[179] >> 3 & 1;
        st[362] = bytes[179] >> 4 & 1;
        st[363] = bytes[179] >> 5 & 1;
        st[364] = bytes[179] >> 6 & 1;
        st[365] = bytes[180] >> 2 & 1;
        st[366] = bytes[180] >> 7 & 1;
        st[367] = bytes[181] >> 2 & 1;
        st[368] = bytes[181] >> 3 & 1;
        st[369] = bytes[181] >> 4 & 1;
        st[370] = bytes[184] >> 0 & 1;
        st[371] = bytes[184] >> 1 & 1;
        st[372] = bytes[184] >> 5 & 1;
        st[373] = bytes[185] >> 3 & 1;
        st[374] = bytes[185] >> 5 & 1;
        st[375] = bytes[186] >> 2 & 1;
        st[376] = bytes[187] >> 7 & 1;
        st[377] = bytes[188] >> 1 & 1;
        st[378] = bytes[188] >> 5 & 1;
        st[379] = bytes[189] >> 1 & 1;
        st[380] = bytes[189] >> 2 & 1;
        st[381] = bytes[189] >> 4 & 1;
        st[382] = bytes[190] >> 2 & 1;
        st[383] = bytes[190] >> 7 & 1;
        st[384] = bytes[191] >> 0 & 1;
        st[385] = bytes[191] >> 1 & 1;
        st[386] = bytes[191] >> 2 & 1;
        st[387] = bytes[191] >> 4 & 1;
        st[388] = bytes[191] >> 5 & 1;
        st[389] = bytes[191] >> 7 & 1;
        st[390] = bytes[192] >> 1 & 1;
        st[391] = bytes[192] >> 3 & 1;
        st[392] = bytes[193] >> 7 & 1;
        st[393] = bytes[194] >> 1 & 1;
        st[394] = bytes[195] >> 5 & 1;
        st[395] = bytes[196] >> 2 & 1;
        st[396] = bytes[196] >> 4 & 1;
        st[397] = bytes[196] >> 6 & 1;
        st[398] = bytes[197] >> 1 & 1;
        st[399] = bytes[197] >> 3 & 1;
        st[400] = bytes[197] >> 5 & 1;
        st[401] = bytes[198] >> 7 & 1;
        st[402] = bytes[200] >> 2 & 1;
        st[403] = bytes[200] >> 3 & 1;
        st[404] = bytes[200] >> 6 & 1;
        st[405] = bytes[200] >> 7 & 1;
        st[406] = bytes[201] >> 1 & 1;
        st[407] = bytes[201] >> 3 & 1;
        st[408] = bytes[202] >> 4 & 1;
        st[409] = bytes[203] >> 0 & 1;
        st[410] = bytes[203] >> 1 & 1;
        st[411] = bytes[203] >> 3 & 1;
        st[412] = bytes[203] >> 6 & 1;
        st[413] = bytes[204] >> 4 & 1;
        st[414] = bytes[205] >> 5 & 1;
        st[415] = bytes[206] >> 0 & 1;
        st[416] = bytes[206] >> 3 & 1;
        st[417] = bytes[206] >> 4 & 1;
        st[418] = bytes[206] >> 5 & 1;
        st[419] = bytes[207] >> 5 & 1;
        st[420] = bytes[208] >> 3 & 1;
        st[421] = bytes[208] >> 5 & 1;
        st[422] = bytes[208] >> 6 & 1;
        st[423] = bytes[209] >> 0 & 1;
        st[424] = bytes[209] >> 1 & 1;
        st[425] = bytes[209] >> 2 & 1;
        st[426] = bytes[209] >> 3 & 1;
        st[427] = bytes[209] >> 6 & 1;
        st[428] = bytes[209] >> 7 & 1;
        st[429] = bytes[210] >> 0 & 1;
        st[430] = bytes[210] >> 3 & 1;
        st[431] = bytes[211] >> 2 & 1;
        st[432] = bytes[211] >> 5 & 1;
        st[433] = bytes[211] >> 7 & 1;
        st[434] = bytes[212] >> 2 & 1;
        st[435] = bytes[212] >> 3 & 1;
        st[436] = bytes[212] >> 6 & 1;
        st[437] = bytes[214] >> 1 & 1;
        #1;
        if (keep && co[0] !== (bytes[0] >> 0 & 1)) begin errs[0] = errs[0] + 1; bad = bad + 1; if (errs[0] <= 4) $display("  mismatch co[0] node 0 at sample %0d", samples); end
        if (keep && co[1] !== (bytes[0] >> 4 & 1)) begin errs[1] = errs[1] + 1; bad = bad + 1; if (errs[1] <= 4) $display("  mismatch co[1] node 4 at sample %0d", samples); end
        if (keep && co[2] !== (bytes[0] >> 5 & 1)) begin errs[2] = errs[2] + 1; bad = bad + 1; if (errs[2] <= 4) $display("  mismatch co[2] node 5 at sample %0d", samples); end
        if (keep && co[3] !== (bytes[0] >> 6 & 1)) begin errs[3] = errs[3] + 1; bad = bad + 1; if (errs[3] <= 4) $display("  mismatch co[3] node 6 at sample %0d", samples); end
        if (keep && co[4] !== (bytes[1] >> 0 & 1)) begin errs[4] = errs[4] + 1; bad = bad + 1; if (errs[4] <= 4) $display("  mismatch co[4] node 8 at sample %0d", samples); end
        if (keep && co[5] !== (bytes[1] >> 2 & 1)) begin errs[5] = errs[5] + 1; bad = bad + 1; if (errs[5] <= 4) $display("  mismatch co[5] node 10 at sample %0d", samples); end
        if (keep && co[6] !== (bytes[1] >> 3 & 1)) begin errs[6] = errs[6] + 1; bad = bad + 1; if (errs[6] <= 4) $display("  mismatch co[6] node 11 at sample %0d", samples); end
        if (keep && co[7] !== (bytes[1] >> 6 & 1)) begin errs[7] = errs[7] + 1; bad = bad + 1; if (errs[7] <= 4) $display("  mismatch co[7] node 14 at sample %0d", samples); end
        if (keep && co[8] !== (bytes[2] >> 0 & 1)) begin errs[8] = errs[8] + 1; bad = bad + 1; if (errs[8] <= 4) $display("  mismatch co[8] node 16 at sample %0d", samples); end
        if (keep && co[9] !== (bytes[2] >> 1 & 1)) begin errs[9] = errs[9] + 1; bad = bad + 1; if (errs[9] <= 4) $display("  mismatch co[9] node 17 at sample %0d", samples); end
        if (keep && co[10] !== (bytes[2] >> 3 & 1)) begin errs[10] = errs[10] + 1; bad = bad + 1; if (errs[10] <= 4) $display("  mismatch co[10] node 19 at sample %0d", samples); end
        if (keep && co[11] !== (bytes[2] >> 4 & 1)) begin errs[11] = errs[11] + 1; bad = bad + 1; if (errs[11] <= 4) $display("  mismatch co[11] node 20 at sample %0d", samples); end
        if (keep && co[12] !== (bytes[2] >> 5 & 1)) begin errs[12] = errs[12] + 1; bad = bad + 1; if (errs[12] <= 4) $display("  mismatch co[12] node 21 at sample %0d", samples); end
        if (keep && co[13] !== (bytes[2] >> 7 & 1)) begin errs[13] = errs[13] + 1; bad = bad + 1; if (errs[13] <= 4) $display("  mismatch co[13] node 23 at sample %0d", samples); end
        if (keep && co[14] !== (bytes[3] >> 1 & 1)) begin errs[14] = errs[14] + 1; bad = bad + 1; if (errs[14] <= 4) $display("  mismatch co[14] node 25 at sample %0d", samples); end
        if (keep && co[15] !== (bytes[3] >> 2 & 1)) begin errs[15] = errs[15] + 1; bad = bad + 1; if (errs[15] <= 4) $display("  mismatch co[15] node 26 at sample %0d", samples); end
        if (keep && co[16] !== (bytes[3] >> 5 & 1)) begin errs[16] = errs[16] + 1; bad = bad + 1; if (errs[16] <= 4) $display("  mismatch co[16] node 29 at sample %0d", samples); end
        if (keep && co[17] !== (bytes[3] >> 7 & 1)) begin errs[17] = errs[17] + 1; bad = bad + 1; if (errs[17] <= 4) $display("  mismatch co[17] node 31 at sample %0d", samples); end
        if (keep && co[18] !== (bytes[4] >> 1 & 1)) begin errs[18] = errs[18] + 1; bad = bad + 1; if (errs[18] <= 4) $display("  mismatch co[18] node 33 at sample %0d", samples); end
        if (keep && co[19] !== (bytes[4] >> 2 & 1)) begin errs[19] = errs[19] + 1; bad = bad + 1; if (errs[19] <= 4) $display("  mismatch co[19] node 34 at sample %0d", samples); end
        if (keep && co[20] !== (bytes[4] >> 3 & 1)) begin errs[20] = errs[20] + 1; bad = bad + 1; if (errs[20] <= 4) $display("  mismatch co[20] node 35 at sample %0d", samples); end
        if (keep && co[21] !== (bytes[4] >> 4 & 1)) begin errs[21] = errs[21] + 1; bad = bad + 1; if (errs[21] <= 4) $display("  mismatch co[21] node 36 at sample %0d", samples); end
        if (keep && co[22] !== (bytes[4] >> 6 & 1)) begin errs[22] = errs[22] + 1; bad = bad + 1; if (errs[22] <= 4) $display("  mismatch co[22] node 38 at sample %0d", samples); end
        if (keep && co[23] !== (bytes[4] >> 7 & 1)) begin errs[23] = errs[23] + 1; bad = bad + 1; if (errs[23] <= 4) $display("  mismatch co[23] node 39 at sample %0d", samples); end
        if (keep && co[24] !== (bytes[5] >> 6 & 1)) begin errs[24] = errs[24] + 1; bad = bad + 1; if (errs[24] <= 4) $display("  mismatch co[24] node 46 at sample %0d", samples); end
        if (keep && co[25] !== (bytes[6] >> 5 & 1)) begin errs[25] = errs[25] + 1; bad = bad + 1; if (errs[25] <= 4) $display("  mismatch co[25] node 53 at sample %0d", samples); end
        if (keep && co[26] !== (bytes[7] >> 2 & 1)) begin errs[26] = errs[26] + 1; bad = bad + 1; if (errs[26] <= 4) $display("  mismatch co[26] node 58 at sample %0d", samples); end
        if (keep && co[27] !== (bytes[7] >> 4 & 1)) begin errs[27] = errs[27] + 1; bad = bad + 1; if (errs[27] <= 4) $display("  mismatch co[27] node 60 at sample %0d", samples); end
        if (keep && co[28] !== (bytes[7] >> 5 & 1)) begin errs[28] = errs[28] + 1; bad = bad + 1; if (errs[28] <= 4) $display("  mismatch co[28] node 61 at sample %0d", samples); end
        if (keep && co[29] !== (bytes[7] >> 6 & 1)) begin errs[29] = errs[29] + 1; bad = bad + 1; if (errs[29] <= 4) $display("  mismatch co[29] node 62 at sample %0d", samples); end
        if (keep && co[30] !== (bytes[7] >> 7 & 1)) begin errs[30] = errs[30] + 1; bad = bad + 1; if (errs[30] <= 4) $display("  mismatch co[30] node 63 at sample %0d", samples); end
        if (keep && co[31] !== (bytes[8] >> 1 & 1)) begin errs[31] = errs[31] + 1; bad = bad + 1; if (errs[31] <= 4) $display("  mismatch co[31] node 65 at sample %0d", samples); end
        if (keep && co[32] !== (bytes[8] >> 3 & 1)) begin errs[32] = errs[32] + 1; bad = bad + 1; if (errs[32] <= 4) $display("  mismatch co[32] node 67 at sample %0d", samples); end
        if (keep && co[33] !== (bytes[8] >> 6 & 1)) begin errs[33] = errs[33] + 1; bad = bad + 1; if (errs[33] <= 4) $display("  mismatch co[33] node 70 at sample %0d", samples); end
        if (keep && co[34] !== (bytes[8] >> 7 & 1)) begin errs[34] = errs[34] + 1; bad = bad + 1; if (errs[34] <= 4) $display("  mismatch co[34] node 71 at sample %0d", samples); end
        if (keep && co[35] !== (bytes[9] >> 3 & 1)) begin errs[35] = errs[35] + 1; bad = bad + 1; if (errs[35] <= 4) $display("  mismatch co[35] node 75 at sample %0d", samples); end
        if (keep && co[36] !== (bytes[9] >> 4 & 1)) begin errs[36] = errs[36] + 1; bad = bad + 1; if (errs[36] <= 4) $display("  mismatch co[36] node 76 at sample %0d", samples); end
        if (keep && co[37] !== (bytes[9] >> 6 & 1)) begin errs[37] = errs[37] + 1; bad = bad + 1; if (errs[37] <= 4) $display("  mismatch co[37] node 78 at sample %0d", samples); end
        if (keep && co[38] !== (bytes[9] >> 7 & 1)) begin errs[38] = errs[38] + 1; bad = bad + 1; if (errs[38] <= 4) $display("  mismatch co[38] node 79 at sample %0d", samples); end
        if (keep && co[39] !== (bytes[10] >> 0 & 1)) begin errs[39] = errs[39] + 1; bad = bad + 1; if (errs[39] <= 4) $display("  mismatch co[39] node 80 at sample %0d", samples); end
        if (keep && co[40] !== (bytes[10] >> 3 & 1)) begin errs[40] = errs[40] + 1; bad = bad + 1; if (errs[40] <= 4) $display("  mismatch co[40] node 83 at sample %0d", samples); end
        if (keep && co[41] !== (bytes[10] >> 4 & 1)) begin errs[41] = errs[41] + 1; bad = bad + 1; if (errs[41] <= 4) $display("  mismatch co[41] node 84 at sample %0d", samples); end
        if (keep && co[42] !== (bytes[11] >> 2 & 1)) begin errs[42] = errs[42] + 1; bad = bad + 1; if (errs[42] <= 4) $display("  mismatch co[42] node 90 at sample %0d", samples); end
        if (keep && co[43] !== (bytes[11] >> 3 & 1)) begin errs[43] = errs[43] + 1; bad = bad + 1; if (errs[43] <= 4) $display("  mismatch co[43] node 91 at sample %0d", samples); end
        if (keep && co[44] !== (bytes[11] >> 5 & 1)) begin errs[44] = errs[44] + 1; bad = bad + 1; if (errs[44] <= 4) $display("  mismatch co[44] node 93 at sample %0d", samples); end
        if (keep && co[45] !== (bytes[12] >> 1 & 1)) begin errs[45] = errs[45] + 1; bad = bad + 1; if (errs[45] <= 4) $display("  mismatch co[45] node 97 at sample %0d", samples); end
        if (keep && co[46] !== (bytes[13] >> 0 & 1)) begin errs[46] = errs[46] + 1; bad = bad + 1; if (errs[46] <= 4) $display("  mismatch co[46] node 104 at sample %0d", samples); end
        if (keep && co[47] !== (bytes[13] >> 1 & 1)) begin errs[47] = errs[47] + 1; bad = bad + 1; if (errs[47] <= 4) $display("  mismatch co[47] node 105 at sample %0d", samples); end
        if (keep && co[48] !== (bytes[13] >> 4 & 1)) begin errs[48] = errs[48] + 1; bad = bad + 1; if (errs[48] <= 4) $display("  mismatch co[48] node 108 at sample %0d", samples); end
        if (keep && co[49] !== (bytes[13] >> 5 & 1)) begin errs[49] = errs[49] + 1; bad = bad + 1; if (errs[49] <= 4) $display("  mismatch co[49] node 109 at sample %0d", samples); end
        if (keep && co[50] !== (bytes[13] >> 6 & 1)) begin errs[50] = errs[50] + 1; bad = bad + 1; if (errs[50] <= 4) $display("  mismatch co[50] node 110 at sample %0d", samples); end
        if (keep && co[51] !== (bytes[13] >> 7 & 1)) begin errs[51] = errs[51] + 1; bad = bad + 1; if (errs[51] <= 4) $display("  mismatch co[51] node 111 at sample %0d", samples); end
        if (keep && co[52] !== (bytes[14] >> 1 & 1)) begin errs[52] = errs[52] + 1; bad = bad + 1; if (errs[52] <= 4) $display("  mismatch co[52] node 113 at sample %0d", samples); end
        if (keep && co[53] !== (bytes[14] >> 5 & 1)) begin errs[53] = errs[53] + 1; bad = bad + 1; if (errs[53] <= 4) $display("  mismatch co[53] node 117 at sample %0d", samples); end
        if (keep && co[54] !== (bytes[14] >> 6 & 1)) begin errs[54] = errs[54] + 1; bad = bad + 1; if (errs[54] <= 4) $display("  mismatch co[54] node 118 at sample %0d", samples); end
        if (keep && co[55] !== (bytes[15] >> 0 & 1)) begin errs[55] = errs[55] + 1; bad = bad + 1; if (errs[55] <= 4) $display("  mismatch co[55] node 120 at sample %0d", samples); end
        if (keep && co[56] !== (bytes[15] >> 2 & 1)) begin errs[56] = errs[56] + 1; bad = bad + 1; if (errs[56] <= 4) $display("  mismatch co[56] node 122 at sample %0d", samples); end
        if (keep && co[57] !== (bytes[15] >> 4 & 1)) begin errs[57] = errs[57] + 1; bad = bad + 1; if (errs[57] <= 4) $display("  mismatch co[57] node 124 at sample %0d", samples); end
        if (keep && co[58] !== (bytes[15] >> 5 & 1)) begin errs[58] = errs[58] + 1; bad = bad + 1; if (errs[58] <= 4) $display("  mismatch co[58] node 125 at sample %0d", samples); end
        if (keep && co[59] !== (bytes[15] >> 7 & 1)) begin errs[59] = errs[59] + 1; bad = bad + 1; if (errs[59] <= 4) $display("  mismatch co[59] node 127 at sample %0d", samples); end
        if (keep && co[60] !== (bytes[16] >> 0 & 1)) begin errs[60] = errs[60] + 1; bad = bad + 1; if (errs[60] <= 4) $display("  mismatch co[60] node 128 at sample %0d", samples); end
        if (keep && co[61] !== (bytes[16] >> 2 & 1)) begin errs[61] = errs[61] + 1; bad = bad + 1; if (errs[61] <= 4) $display("  mismatch co[61] node 130 at sample %0d", samples); end
        if (keep && co[62] !== (bytes[16] >> 3 & 1)) begin errs[62] = errs[62] + 1; bad = bad + 1; if (errs[62] <= 4) $display("  mismatch co[62] node 131 at sample %0d", samples); end
        if (keep && co[63] !== (bytes[16] >> 4 & 1)) begin errs[63] = errs[63] + 1; bad = bad + 1; if (errs[63] <= 4) $display("  mismatch co[63] node 132 at sample %0d", samples); end
        if (keep && co[64] !== (bytes[16] >> 5 & 1)) begin errs[64] = errs[64] + 1; bad = bad + 1; if (errs[64] <= 4) $display("  mismatch co[64] node 133 at sample %0d", samples); end
        if (keep && co[65] !== (bytes[16] >> 6 & 1)) begin errs[65] = errs[65] + 1; bad = bad + 1; if (errs[65] <= 4) $display("  mismatch co[65] node 134 at sample %0d", samples); end
        if (keep && co[66] !== (bytes[17] >> 3 & 1)) begin errs[66] = errs[66] + 1; bad = bad + 1; if (errs[66] <= 4) $display("  mismatch co[66] node 139 at sample %0d", samples); end
        if (keep && co[67] !== (bytes[17] >> 6 & 1)) begin errs[67] = errs[67] + 1; bad = bad + 1; if (errs[67] <= 4) $display("  mismatch co[67] node 142 at sample %0d", samples); end
        if (keep && co[68] !== (bytes[18] >> 1 & 1)) begin errs[68] = errs[68] + 1; bad = bad + 1; if (errs[68] <= 4) $display("  mismatch co[68] node 145 at sample %0d", samples); end
        if (keep && co[69] !== (bytes[18] >> 5 & 1)) begin errs[69] = errs[69] + 1; bad = bad + 1; if (errs[69] <= 4) $display("  mismatch co[69] node 149 at sample %0d", samples); end
        if (keep && co[70] !== (bytes[19] >> 0 & 1)) begin errs[70] = errs[70] + 1; bad = bad + 1; if (errs[70] <= 4) $display("  mismatch co[70] node 152 at sample %0d", samples); end
        if (keep && co[71] !== (bytes[19] >> 2 & 1)) begin errs[71] = errs[71] + 1; bad = bad + 1; if (errs[71] <= 4) $display("  mismatch co[71] node 154 at sample %0d", samples); end
        if (keep && co[72] !== (bytes[19] >> 4 & 1)) begin errs[72] = errs[72] + 1; bad = bad + 1; if (errs[72] <= 4) $display("  mismatch co[72] node 156 at sample %0d", samples); end
        if (keep && co[73] !== (bytes[19] >> 5 & 1)) begin errs[73] = errs[73] + 1; bad = bad + 1; if (errs[73] <= 4) $display("  mismatch co[73] node 157 at sample %0d", samples); end
        if (keep && co[74] !== (bytes[20] >> 0 & 1)) begin errs[74] = errs[74] + 1; bad = bad + 1; if (errs[74] <= 4) $display("  mismatch co[74] node 160 at sample %0d", samples); end
        if (keep && co[75] !== (bytes[20] >> 1 & 1)) begin errs[75] = errs[75] + 1; bad = bad + 1; if (errs[75] <= 4) $display("  mismatch co[75] node 161 at sample %0d", samples); end
        if (keep && co[76] !== (bytes[20] >> 3 & 1)) begin errs[76] = errs[76] + 1; bad = bad + 1; if (errs[76] <= 4) $display("  mismatch co[76] node 163 at sample %0d", samples); end
        if (keep && co[77] !== (bytes[20] >> 7 & 1)) begin errs[77] = errs[77] + 1; bad = bad + 1; if (errs[77] <= 4) $display("  mismatch co[77] node 167 at sample %0d", samples); end
        if (keep && co[78] !== (bytes[21] >> 1 & 1)) begin errs[78] = errs[78] + 1; bad = bad + 1; if (errs[78] <= 4) $display("  mismatch co[78] node 169 at sample %0d", samples); end
        if (keep && co[79] !== (bytes[21] >> 4 & 1)) begin errs[79] = errs[79] + 1; bad = bad + 1; if (errs[79] <= 4) $display("  mismatch co[79] node 172 at sample %0d", samples); end
        if (keep && co[80] !== (bytes[21] >> 6 & 1)) begin errs[80] = errs[80] + 1; bad = bad + 1; if (errs[80] <= 4) $display("  mismatch co[80] node 174 at sample %0d", samples); end
        if (keep && co[81] !== (bytes[22] >> 0 & 1)) begin errs[81] = errs[81] + 1; bad = bad + 1; if (errs[81] <= 4) $display("  mismatch co[81] node 176 at sample %0d", samples); end
        if (keep && co[82] !== (bytes[22] >> 2 & 1)) begin errs[82] = errs[82] + 1; bad = bad + 1; if (errs[82] <= 4) $display("  mismatch co[82] node 178 at sample %0d", samples); end
        if (keep && co[83] !== (bytes[22] >> 3 & 1)) begin errs[83] = errs[83] + 1; bad = bad + 1; if (errs[83] <= 4) $display("  mismatch co[83] node 179 at sample %0d", samples); end
        if (keep && co[84] !== (bytes[22] >> 4 & 1)) begin errs[84] = errs[84] + 1; bad = bad + 1; if (errs[84] <= 4) $display("  mismatch co[84] node 180 at sample %0d", samples); end
        if (keep && co[85] !== (bytes[22] >> 6 & 1)) begin errs[85] = errs[85] + 1; bad = bad + 1; if (errs[85] <= 4) $display("  mismatch co[85] node 182 at sample %0d", samples); end
        if (keep && co[86] !== (bytes[23] >> 0 & 1)) begin errs[86] = errs[86] + 1; bad = bad + 1; if (errs[86] <= 4) $display("  mismatch co[86] node 184 at sample %0d", samples); end
        if (keep && co[87] !== (bytes[23] >> 3 & 1)) begin errs[87] = errs[87] + 1; bad = bad + 1; if (errs[87] <= 4) $display("  mismatch co[87] node 187 at sample %0d", samples); end
        if (keep && co[88] !== (bytes[23] >> 4 & 1)) begin errs[88] = errs[88] + 1; bad = bad + 1; if (errs[88] <= 4) $display("  mismatch co[88] node 188 at sample %0d", samples); end
        if (keep && co[89] !== (bytes[23] >> 7 & 1)) begin errs[89] = errs[89] + 1; bad = bad + 1; if (errs[89] <= 4) $display("  mismatch co[89] node 191 at sample %0d", samples); end
        if (keep && co[90] !== (bytes[24] >> 0 & 1)) begin errs[90] = errs[90] + 1; bad = bad + 1; if (errs[90] <= 4) $display("  mismatch co[90] node 192 at sample %0d", samples); end
        if (keep && co[91] !== (bytes[24] >> 1 & 1)) begin errs[91] = errs[91] + 1; bad = bad + 1; if (errs[91] <= 4) $display("  mismatch co[91] node 193 at sample %0d", samples); end
        if (keep && co[92] !== (bytes[24] >> 2 & 1)) begin errs[92] = errs[92] + 1; bad = bad + 1; if (errs[92] <= 4) $display("  mismatch co[92] node 194 at sample %0d", samples); end
        if (keep && co[93] !== (bytes[24] >> 4 & 1)) begin errs[93] = errs[93] + 1; bad = bad + 1; if (errs[93] <= 4) $display("  mismatch co[93] node 196 at sample %0d", samples); end
        if (keep && co[94] !== (bytes[24] >> 6 & 1)) begin errs[94] = errs[94] + 1; bad = bad + 1; if (errs[94] <= 4) $display("  mismatch co[94] node 198 at sample %0d", samples); end
        if (keep && co[95] !== (bytes[25] >> 0 & 1)) begin errs[95] = errs[95] + 1; bad = bad + 1; if (errs[95] <= 4) $display("  mismatch co[95] node 200 at sample %0d", samples); end
        if (keep && co[96] !== (bytes[25] >> 1 & 1)) begin errs[96] = errs[96] + 1; bad = bad + 1; if (errs[96] <= 4) $display("  mismatch co[96] node 201 at sample %0d", samples); end
        if (keep && co[97] !== (bytes[25] >> 4 & 1)) begin errs[97] = errs[97] + 1; bad = bad + 1; if (errs[97] <= 4) $display("  mismatch co[97] node 204 at sample %0d", samples); end
        if (keep && co[98] !== (bytes[25] >> 6 & 1)) begin errs[98] = errs[98] + 1; bad = bad + 1; if (errs[98] <= 4) $display("  mismatch co[98] node 206 at sample %0d", samples); end
        if (keep && co[99] !== (bytes[25] >> 7 & 1)) begin errs[99] = errs[99] + 1; bad = bad + 1; if (errs[99] <= 4) $display("  mismatch co[99] node 207 at sample %0d", samples); end
        if (keep && co[100] !== (bytes[26] >> 5 & 1)) begin errs[100] = errs[100] + 1; bad = bad + 1; if (errs[100] <= 4) $display("  mismatch co[100] node 213 at sample %0d", samples); end
        if (keep && co[101] !== (bytes[27] >> 0 & 1)) begin errs[101] = errs[101] + 1; bad = bad + 1; if (errs[101] <= 4) $display("  mismatch co[101] node 216 at sample %0d", samples); end
        if (keep && co[102] !== (bytes[27] >> 1 & 1)) begin errs[102] = errs[102] + 1; bad = bad + 1; if (errs[102] <= 4) $display("  mismatch co[102] node 217 at sample %0d", samples); end
        if (keep && co[103] !== (bytes[27] >> 2 & 1)) begin errs[103] = errs[103] + 1; bad = bad + 1; if (errs[103] <= 4) $display("  mismatch co[103] node 218 at sample %0d", samples); end
        if (keep && co[104] !== (bytes[27] >> 3 & 1)) begin errs[104] = errs[104] + 1; bad = bad + 1; if (errs[104] <= 4) $display("  mismatch co[104] node 219 at sample %0d", samples); end
        if (keep && co[105] !== (bytes[27] >> 4 & 1)) begin errs[105] = errs[105] + 1; bad = bad + 1; if (errs[105] <= 4) $display("  mismatch co[105] node 220 at sample %0d", samples); end
        if (keep && co[106] !== (bytes[27] >> 5 & 1)) begin errs[106] = errs[106] + 1; bad = bad + 1; if (errs[106] <= 4) $display("  mismatch co[106] node 221 at sample %0d", samples); end
        if (keep && co[107] !== (bytes[28] >> 0 & 1)) begin errs[107] = errs[107] + 1; bad = bad + 1; if (errs[107] <= 4) $display("  mismatch co[107] node 224 at sample %0d", samples); end
        if (keep && co[108] !== (bytes[28] >> 1 & 1)) begin errs[108] = errs[108] + 1; bad = bad + 1; if (errs[108] <= 4) $display("  mismatch co[108] node 225 at sample %0d", samples); end
        if (keep && co[109] !== (bytes[28] >> 3 & 1)) begin errs[109] = errs[109] + 1; bad = bad + 1; if (errs[109] <= 4) $display("  mismatch co[109] node 227 at sample %0d", samples); end
        if (keep && co[110] !== (bytes[28] >> 4 & 1)) begin errs[110] = errs[110] + 1; bad = bad + 1; if (errs[110] <= 4) $display("  mismatch co[110] node 228 at sample %0d", samples); end
        if (keep && co[111] !== (bytes[28] >> 5 & 1)) begin errs[111] = errs[111] + 1; bad = bad + 1; if (errs[111] <= 4) $display("  mismatch co[111] node 229 at sample %0d", samples); end
        if (keep && co[112] !== (bytes[28] >> 7 & 1)) begin errs[112] = errs[112] + 1; bad = bad + 1; if (errs[112] <= 4) $display("  mismatch co[112] node 231 at sample %0d", samples); end
        if (keep && co[113] !== (bytes[29] >> 0 & 1)) begin errs[113] = errs[113] + 1; bad = bad + 1; if (errs[113] <= 4) $display("  mismatch co[113] node 232 at sample %0d", samples); end
        if (keep && co[114] !== (bytes[29] >> 1 & 1)) begin errs[114] = errs[114] + 1; bad = bad + 1; if (errs[114] <= 4) $display("  mismatch co[114] node 233 at sample %0d", samples); end
        if (keep && co[115] !== (bytes[29] >> 2 & 1)) begin errs[115] = errs[115] + 1; bad = bad + 1; if (errs[115] <= 4) $display("  mismatch co[115] node 234 at sample %0d", samples); end
        if (keep && co[116] !== (bytes[29] >> 4 & 1)) begin errs[116] = errs[116] + 1; bad = bad + 1; if (errs[116] <= 4) $display("  mismatch co[116] node 236 at sample %0d", samples); end
        if (keep && co[117] !== (bytes[29] >> 6 & 1)) begin errs[117] = errs[117] + 1; bad = bad + 1; if (errs[117] <= 4) $display("  mismatch co[117] node 238 at sample %0d", samples); end
        if (keep && co[118] !== (bytes[30] >> 1 & 1)) begin errs[118] = errs[118] + 1; bad = bad + 1; if (errs[118] <= 4) $display("  mismatch co[118] node 241 at sample %0d", samples); end
        if (keep && co[119] !== (bytes[30] >> 3 & 1)) begin errs[119] = errs[119] + 1; bad = bad + 1; if (errs[119] <= 4) $display("  mismatch co[119] node 243 at sample %0d", samples); end
        if (keep && co[120] !== (bytes[30] >> 4 & 1)) begin errs[120] = errs[120] + 1; bad = bad + 1; if (errs[120] <= 4) $display("  mismatch co[120] node 244 at sample %0d", samples); end
        if (keep && co[121] !== (bytes[30] >> 5 & 1)) begin errs[121] = errs[121] + 1; bad = bad + 1; if (errs[121] <= 4) $display("  mismatch co[121] node 245 at sample %0d", samples); end
        if (keep && co[122] !== (bytes[31] >> 1 & 1)) begin errs[122] = errs[122] + 1; bad = bad + 1; if (errs[122] <= 4) $display("  mismatch co[122] node 249 at sample %0d", samples); end
        if (keep && co[123] !== (bytes[31] >> 3 & 1)) begin errs[123] = errs[123] + 1; bad = bad + 1; if (errs[123] <= 4) $display("  mismatch co[123] node 251 at sample %0d", samples); end
        if (keep && co[124] !== (bytes[31] >> 4 & 1)) begin errs[124] = errs[124] + 1; bad = bad + 1; if (errs[124] <= 4) $display("  mismatch co[124] node 252 at sample %0d", samples); end
        if (keep && co[125] !== (bytes[31] >> 5 & 1)) begin errs[125] = errs[125] + 1; bad = bad + 1; if (errs[125] <= 4) $display("  mismatch co[125] node 253 at sample %0d", samples); end
        if (keep && co[126] !== (bytes[31] >> 7 & 1)) begin errs[126] = errs[126] + 1; bad = bad + 1; if (errs[126] <= 4) $display("  mismatch co[126] node 255 at sample %0d", samples); end
        if (keep && co[127] !== (bytes[32] >> 0 & 1)) begin errs[127] = errs[127] + 1; bad = bad + 1; if (errs[127] <= 4) $display("  mismatch co[127] node 256 at sample %0d", samples); end
        if (keep && co[128] !== (bytes[32] >> 1 & 1)) begin errs[128] = errs[128] + 1; bad = bad + 1; if (errs[128] <= 4) $display("  mismatch co[128] node 257 at sample %0d", samples); end
        if (keep && co[129] !== (bytes[32] >> 2 & 1)) begin errs[129] = errs[129] + 1; bad = bad + 1; if (errs[129] <= 4) $display("  mismatch co[129] node 258 at sample %0d", samples); end
        if (keep && co[130] !== (bytes[32] >> 3 & 1)) begin errs[130] = errs[130] + 1; bad = bad + 1; if (errs[130] <= 4) $display("  mismatch co[130] node 259 at sample %0d", samples); end
        if (keep && co[131] !== (bytes[32] >> 4 & 1)) begin errs[131] = errs[131] + 1; bad = bad + 1; if (errs[131] <= 4) $display("  mismatch co[131] node 260 at sample %0d", samples); end
        if (keep && co[132] !== (bytes[32] >> 5 & 1)) begin errs[132] = errs[132] + 1; bad = bad + 1; if (errs[132] <= 4) $display("  mismatch co[132] node 261 at sample %0d", samples); end
        if (keep && co[133] !== (bytes[32] >> 6 & 1)) begin errs[133] = errs[133] + 1; bad = bad + 1; if (errs[133] <= 4) $display("  mismatch co[133] node 262 at sample %0d", samples); end
        if (keep && co[134] !== (bytes[33] >> 0 & 1)) begin errs[134] = errs[134] + 1; bad = bad + 1; if (errs[134] <= 4) $display("  mismatch co[134] node 264 at sample %0d", samples); end
        if (keep && co[135] !== (bytes[33] >> 3 & 1)) begin errs[135] = errs[135] + 1; bad = bad + 1; if (errs[135] <= 4) $display("  mismatch co[135] node 267 at sample %0d", samples); end
        if (keep && co[136] !== (bytes[33] >> 5 & 1)) begin errs[136] = errs[136] + 1; bad = bad + 1; if (errs[136] <= 4) $display("  mismatch co[136] node 269 at sample %0d", samples); end
        if (keep && co[137] !== (bytes[33] >> 6 & 1)) begin errs[137] = errs[137] + 1; bad = bad + 1; if (errs[137] <= 4) $display("  mismatch co[137] node 270 at sample %0d", samples); end
        if (keep && co[138] !== (bytes[33] >> 7 & 1)) begin errs[138] = errs[138] + 1; bad = bad + 1; if (errs[138] <= 4) $display("  mismatch co[138] node 271 at sample %0d", samples); end
        if (keep && co[139] !== (bytes[34] >> 0 & 1)) begin errs[139] = errs[139] + 1; bad = bad + 1; if (errs[139] <= 4) $display("  mismatch co[139] node 272 at sample %0d", samples); end
        if (keep && co[140] !== (bytes[34] >> 1 & 1)) begin errs[140] = errs[140] + 1; bad = bad + 1; if (errs[140] <= 4) $display("  mismatch co[140] node 273 at sample %0d", samples); end
        if (keep && co[141] !== (bytes[34] >> 3 & 1)) begin errs[141] = errs[141] + 1; bad = bad + 1; if (errs[141] <= 4) $display("  mismatch co[141] node 275 at sample %0d", samples); end
        if (keep && co[142] !== (bytes[34] >> 6 & 1)) begin errs[142] = errs[142] + 1; bad = bad + 1; if (errs[142] <= 4) $display("  mismatch co[142] node 278 at sample %0d", samples); end
        if (keep && co[143] !== (bytes[34] >> 7 & 1)) begin errs[143] = errs[143] + 1; bad = bad + 1; if (errs[143] <= 4) $display("  mismatch co[143] node 279 at sample %0d", samples); end
        if (keep && co[144] !== (bytes[35] >> 1 & 1)) begin errs[144] = errs[144] + 1; bad = bad + 1; if (errs[144] <= 4) $display("  mismatch co[144] node 281 at sample %0d", samples); end
        if (keep && co[145] !== (bytes[35] >> 2 & 1)) begin errs[145] = errs[145] + 1; bad = bad + 1; if (errs[145] <= 4) $display("  mismatch co[145] node 282 at sample %0d", samples); end
        if (keep && co[146] !== (bytes[35] >> 4 & 1)) begin errs[146] = errs[146] + 1; bad = bad + 1; if (errs[146] <= 4) $display("  mismatch co[146] node 284 at sample %0d", samples); end
        if (keep && co[147] !== (bytes[35] >> 5 & 1)) begin errs[147] = errs[147] + 1; bad = bad + 1; if (errs[147] <= 4) $display("  mismatch co[147] node 285 at sample %0d", samples); end
        if (keep && co[148] !== (bytes[35] >> 6 & 1)) begin errs[148] = errs[148] + 1; bad = bad + 1; if (errs[148] <= 4) $display("  mismatch co[148] node 286 at sample %0d", samples); end
        if (keep && co[149] !== (bytes[35] >> 7 & 1)) begin errs[149] = errs[149] + 1; bad = bad + 1; if (errs[149] <= 4) $display("  mismatch co[149] node 287 at sample %0d", samples); end
        if (keep && co[150] !== (bytes[36] >> 0 & 1)) begin errs[150] = errs[150] + 1; bad = bad + 1; if (errs[150] <= 4) $display("  mismatch co[150] node 288 at sample %0d", samples); end
        if (keep && co[151] !== (bytes[36] >> 3 & 1)) begin errs[151] = errs[151] + 1; bad = bad + 1; if (errs[151] <= 4) $display("  mismatch co[151] node 291 at sample %0d", samples); end
        if (keep && co[152] !== (bytes[36] >> 5 & 1)) begin errs[152] = errs[152] + 1; bad = bad + 1; if (errs[152] <= 4) $display("  mismatch co[152] node 293 at sample %0d", samples); end
        if (keep && co[153] !== (bytes[36] >> 7 & 1)) begin errs[153] = errs[153] + 1; bad = bad + 1; if (errs[153] <= 4) $display("  mismatch co[153] node 295 at sample %0d", samples); end
        if (keep && co[154] !== (bytes[37] >> 3 & 1)) begin errs[154] = errs[154] + 1; bad = bad + 1; if (errs[154] <= 4) $display("  mismatch co[154] node 299 at sample %0d", samples); end
        if (keep && co[155] !== (bytes[37] >> 4 & 1)) begin errs[155] = errs[155] + 1; bad = bad + 1; if (errs[155] <= 4) $display("  mismatch co[155] node 300 at sample %0d", samples); end
        if (keep && co[156] !== (bytes[37] >> 5 & 1)) begin errs[156] = errs[156] + 1; bad = bad + 1; if (errs[156] <= 4) $display("  mismatch co[156] node 301 at sample %0d", samples); end
        if (keep && co[157] !== (bytes[37] >> 6 & 1)) begin errs[157] = errs[157] + 1; bad = bad + 1; if (errs[157] <= 4) $display("  mismatch co[157] node 302 at sample %0d", samples); end
        if (keep && co[158] !== (bytes[37] >> 7 & 1)) begin errs[158] = errs[158] + 1; bad = bad + 1; if (errs[158] <= 4) $display("  mismatch co[158] node 303 at sample %0d", samples); end
        if (keep && co[159] !== (bytes[38] >> 2 & 1)) begin errs[159] = errs[159] + 1; bad = bad + 1; if (errs[159] <= 4) $display("  mismatch co[159] node 306 at sample %0d", samples); end
        if (keep && co[160] !== (bytes[38] >> 3 & 1)) begin errs[160] = errs[160] + 1; bad = bad + 1; if (errs[160] <= 4) $display("  mismatch co[160] node 307 at sample %0d", samples); end
        if (keep && co[161] !== (bytes[38] >> 5 & 1)) begin errs[161] = errs[161] + 1; bad = bad + 1; if (errs[161] <= 4) $display("  mismatch co[161] node 309 at sample %0d", samples); end
        if (keep && co[162] !== (bytes[38] >> 7 & 1)) begin errs[162] = errs[162] + 1; bad = bad + 1; if (errs[162] <= 4) $display("  mismatch co[162] node 311 at sample %0d", samples); end
        if (keep && co[163] !== (bytes[39] >> 0 & 1)) begin errs[163] = errs[163] + 1; bad = bad + 1; if (errs[163] <= 4) $display("  mismatch co[163] node 312 at sample %0d", samples); end
        if (keep && co[164] !== (bytes[39] >> 5 & 1)) begin errs[164] = errs[164] + 1; bad = bad + 1; if (errs[164] <= 4) $display("  mismatch co[164] node 317 at sample %0d", samples); end
        if (keep && co[165] !== (bytes[39] >> 6 & 1)) begin errs[165] = errs[165] + 1; bad = bad + 1; if (errs[165] <= 4) $display("  mismatch co[165] node 318 at sample %0d", samples); end
        if (keep && co[166] !== (bytes[39] >> 7 & 1)) begin errs[166] = errs[166] + 1; bad = bad + 1; if (errs[166] <= 4) $display("  mismatch co[166] node 319 at sample %0d", samples); end
        if (keep && co[167] !== (bytes[40] >> 0 & 1)) begin errs[167] = errs[167] + 1; bad = bad + 1; if (errs[167] <= 4) $display("  mismatch co[167] node 320 at sample %0d", samples); end
        if (keep && co[168] !== (bytes[40] >> 1 & 1)) begin errs[168] = errs[168] + 1; bad = bad + 1; if (errs[168] <= 4) $display("  mismatch co[168] node 321 at sample %0d", samples); end
        if (keep && co[169] !== (bytes[40] >> 4 & 1)) begin errs[169] = errs[169] + 1; bad = bad + 1; if (errs[169] <= 4) $display("  mismatch co[169] node 324 at sample %0d", samples); end
        if (keep && co[170] !== (bytes[40] >> 7 & 1)) begin errs[170] = errs[170] + 1; bad = bad + 1; if (errs[170] <= 4) $display("  mismatch co[170] node 327 at sample %0d", samples); end
        if (keep && co[171] !== (bytes[41] >> 0 & 1)) begin errs[171] = errs[171] + 1; bad = bad + 1; if (errs[171] <= 4) $display("  mismatch co[171] node 328 at sample %0d", samples); end
        if (keep && co[172] !== (bytes[41] >> 1 & 1)) begin errs[172] = errs[172] + 1; bad = bad + 1; if (errs[172] <= 4) $display("  mismatch co[172] node 329 at sample %0d", samples); end
        if (keep && co[173] !== (bytes[41] >> 5 & 1)) begin errs[173] = errs[173] + 1; bad = bad + 1; if (errs[173] <= 4) $display("  mismatch co[173] node 333 at sample %0d", samples); end
        if (keep && co[174] !== (bytes[41] >> 6 & 1)) begin errs[174] = errs[174] + 1; bad = bad + 1; if (errs[174] <= 4) $display("  mismatch co[174] node 334 at sample %0d", samples); end
        if (keep && co[175] !== (bytes[41] >> 7 & 1)) begin errs[175] = errs[175] + 1; bad = bad + 1; if (errs[175] <= 4) $display("  mismatch co[175] node 335 at sample %0d", samples); end
        if (keep && co[176] !== (bytes[42] >> 1 & 1)) begin errs[176] = errs[176] + 1; bad = bad + 1; if (errs[176] <= 4) $display("  mismatch co[176] node 337 at sample %0d", samples); end
        if (keep && co[177] !== (bytes[42] >> 4 & 1)) begin errs[177] = errs[177] + 1; bad = bad + 1; if (errs[177] <= 4) $display("  mismatch co[177] node 340 at sample %0d", samples); end
        if (keep && co[178] !== (bytes[42] >> 5 & 1)) begin errs[178] = errs[178] + 1; bad = bad + 1; if (errs[178] <= 4) $display("  mismatch co[178] node 341 at sample %0d", samples); end
        if (keep && co[179] !== (bytes[42] >> 6 & 1)) begin errs[179] = errs[179] + 1; bad = bad + 1; if (errs[179] <= 4) $display("  mismatch co[179] node 342 at sample %0d", samples); end
        if (keep && co[180] !== (bytes[43] >> 0 & 1)) begin errs[180] = errs[180] + 1; bad = bad + 1; if (errs[180] <= 4) $display("  mismatch co[180] node 344 at sample %0d", samples); end
        if (keep && co[181] !== (bytes[43] >> 1 & 1)) begin errs[181] = errs[181] + 1; bad = bad + 1; if (errs[181] <= 4) $display("  mismatch co[181] node 345 at sample %0d", samples); end
        if (keep && co[182] !== (bytes[43] >> 3 & 1)) begin errs[182] = errs[182] + 1; bad = bad + 1; if (errs[182] <= 4) $display("  mismatch co[182] node 347 at sample %0d", samples); end
        if (keep && co[183] !== (bytes[44] >> 0 & 1)) begin errs[183] = errs[183] + 1; bad = bad + 1; if (errs[183] <= 4) $display("  mismatch co[183] node 352 at sample %0d", samples); end
        if (keep && co[184] !== (bytes[44] >> 2 & 1)) begin errs[184] = errs[184] + 1; bad = bad + 1; if (errs[184] <= 4) $display("  mismatch co[184] node 354 at sample %0d", samples); end
        if (keep && co[185] !== (bytes[44] >> 3 & 1)) begin errs[185] = errs[185] + 1; bad = bad + 1; if (errs[185] <= 4) $display("  mismatch co[185] node 355 at sample %0d", samples); end
        if (keep && co[186] !== (bytes[44] >> 6 & 1)) begin errs[186] = errs[186] + 1; bad = bad + 1; if (errs[186] <= 4) $display("  mismatch co[186] node 358 at sample %0d", samples); end
        if (keep && co[187] !== (bytes[45] >> 5 & 1)) begin errs[187] = errs[187] + 1; bad = bad + 1; if (errs[187] <= 4) $display("  mismatch co[187] node 365 at sample %0d", samples); end
        if (keep && co[188] !== (bytes[45] >> 6 & 1)) begin errs[188] = errs[188] + 1; bad = bad + 1; if (errs[188] <= 4) $display("  mismatch co[188] node 366 at sample %0d", samples); end
        if (keep && co[189] !== (bytes[46] >> 0 & 1)) begin errs[189] = errs[189] + 1; bad = bad + 1; if (errs[189] <= 4) $display("  mismatch co[189] node 368 at sample %0d", samples); end
        if (keep && co[190] !== (bytes[46] >> 2 & 1)) begin errs[190] = errs[190] + 1; bad = bad + 1; if (errs[190] <= 4) $display("  mismatch co[190] node 370 at sample %0d", samples); end
        if (keep && co[191] !== (bytes[46] >> 4 & 1)) begin errs[191] = errs[191] + 1; bad = bad + 1; if (errs[191] <= 4) $display("  mismatch co[191] node 372 at sample %0d", samples); end
        if (keep && co[192] !== (bytes[46] >> 6 & 1)) begin errs[192] = errs[192] + 1; bad = bad + 1; if (errs[192] <= 4) $display("  mismatch co[192] node 374 at sample %0d", samples); end
        if (keep && co[193] !== (bytes[47] >> 0 & 1)) begin errs[193] = errs[193] + 1; bad = bad + 1; if (errs[193] <= 4) $display("  mismatch co[193] node 376 at sample %0d", samples); end
        if (keep && co[194] !== (bytes[47] >> 2 & 1)) begin errs[194] = errs[194] + 1; bad = bad + 1; if (errs[194] <= 4) $display("  mismatch co[194] node 378 at sample %0d", samples); end
        if (keep && co[195] !== (bytes[47] >> 3 & 1)) begin errs[195] = errs[195] + 1; bad = bad + 1; if (errs[195] <= 4) $display("  mismatch co[195] node 379 at sample %0d", samples); end
        if (keep && co[196] !== (bytes[47] >> 6 & 1)) begin errs[196] = errs[196] + 1; bad = bad + 1; if (errs[196] <= 4) $display("  mismatch co[196] node 382 at sample %0d", samples); end
        if (keep && co[197] !== (bytes[47] >> 7 & 1)) begin errs[197] = errs[197] + 1; bad = bad + 1; if (errs[197] <= 4) $display("  mismatch co[197] node 383 at sample %0d", samples); end
        if (keep && co[198] !== (bytes[48] >> 0 & 1)) begin errs[198] = errs[198] + 1; bad = bad + 1; if (errs[198] <= 4) $display("  mismatch co[198] node 384 at sample %0d", samples); end
        if (keep && co[199] !== (bytes[48] >> 1 & 1)) begin errs[199] = errs[199] + 1; bad = bad + 1; if (errs[199] <= 4) $display("  mismatch co[199] node 385 at sample %0d", samples); end
        if (keep && co[200] !== (bytes[48] >> 2 & 1)) begin errs[200] = errs[200] + 1; bad = bad + 1; if (errs[200] <= 4) $display("  mismatch co[200] node 386 at sample %0d", samples); end
        if (keep && co[201] !== (bytes[48] >> 4 & 1)) begin errs[201] = errs[201] + 1; bad = bad + 1; if (errs[201] <= 4) $display("  mismatch co[201] node 388 at sample %0d", samples); end
        if (keep && co[202] !== (bytes[48] >> 5 & 1)) begin errs[202] = errs[202] + 1; bad = bad + 1; if (errs[202] <= 4) $display("  mismatch co[202] node 389 at sample %0d", samples); end
        if (keep && co[203] !== (bytes[48] >> 6 & 1)) begin errs[203] = errs[203] + 1; bad = bad + 1; if (errs[203] <= 4) $display("  mismatch co[203] node 390 at sample %0d", samples); end
        if (keep && co[204] !== (bytes[49] >> 0 & 1)) begin errs[204] = errs[204] + 1; bad = bad + 1; if (errs[204] <= 4) $display("  mismatch co[204] node 392 at sample %0d", samples); end
        if (keep && co[205] !== (bytes[49] >> 4 & 1)) begin errs[205] = errs[205] + 1; bad = bad + 1; if (errs[205] <= 4) $display("  mismatch co[205] node 396 at sample %0d", samples); end
        if (keep && co[206] !== (bytes[49] >> 5 & 1)) begin errs[206] = errs[206] + 1; bad = bad + 1; if (errs[206] <= 4) $display("  mismatch co[206] node 397 at sample %0d", samples); end
        if (keep && co[207] !== (bytes[50] >> 0 & 1)) begin errs[207] = errs[207] + 1; bad = bad + 1; if (errs[207] <= 4) $display("  mismatch co[207] node 400 at sample %0d", samples); end
        if (keep && co[208] !== (bytes[50] >> 3 & 1)) begin errs[208] = errs[208] + 1; bad = bad + 1; if (errs[208] <= 4) $display("  mismatch co[208] node 403 at sample %0d", samples); end
        if (keep && co[209] !== (bytes[51] >> 1 & 1)) begin errs[209] = errs[209] + 1; bad = bad + 1; if (errs[209] <= 4) $display("  mismatch co[209] node 409 at sample %0d", samples); end
        if (keep && co[210] !== (bytes[51] >> 2 & 1)) begin errs[210] = errs[210] + 1; bad = bad + 1; if (errs[210] <= 4) $display("  mismatch co[210] node 410 at sample %0d", samples); end
        if (keep && co[211] !== (bytes[51] >> 4 & 1)) begin errs[211] = errs[211] + 1; bad = bad + 1; if (errs[211] <= 4) $display("  mismatch co[211] node 412 at sample %0d", samples); end
        if (keep && co[212] !== (bytes[52] >> 3 & 1)) begin errs[212] = errs[212] + 1; bad = bad + 1; if (errs[212] <= 4) $display("  mismatch co[212] node 419 at sample %0d", samples); end
        if (keep && co[213] !== (bytes[52] >> 4 & 1)) begin errs[213] = errs[213] + 1; bad = bad + 1; if (errs[213] <= 4) $display("  mismatch co[213] node 420 at sample %0d", samples); end
        if (keep && co[214] !== (bytes[52] >> 6 & 1)) begin errs[214] = errs[214] + 1; bad = bad + 1; if (errs[214] <= 4) $display("  mismatch co[214] node 422 at sample %0d", samples); end
        if (keep && co[215] !== (bytes[53] >> 0 & 1)) begin errs[215] = errs[215] + 1; bad = bad + 1; if (errs[215] <= 4) $display("  mismatch co[215] node 424 at sample %0d", samples); end
        if (keep && co[216] !== (bytes[53] >> 1 & 1)) begin errs[216] = errs[216] + 1; bad = bad + 1; if (errs[216] <= 4) $display("  mismatch co[216] node 425 at sample %0d", samples); end
        if (keep && co[217] !== (bytes[53] >> 3 & 1)) begin errs[217] = errs[217] + 1; bad = bad + 1; if (errs[217] <= 4) $display("  mismatch co[217] node 427 at sample %0d", samples); end
        if (keep && co[218] !== (bytes[53] >> 4 & 1)) begin errs[218] = errs[218] + 1; bad = bad + 1; if (errs[218] <= 4) $display("  mismatch co[218] node 428 at sample %0d", samples); end
        if (keep && co[219] !== (bytes[54] >> 0 & 1)) begin errs[219] = errs[219] + 1; bad = bad + 1; if (errs[219] <= 4) $display("  mismatch co[219] node 432 at sample %0d", samples); end
        if (keep && co[220] !== (bytes[54] >> 2 & 1)) begin errs[220] = errs[220] + 1; bad = bad + 1; if (errs[220] <= 4) $display("  mismatch co[220] node 434 at sample %0d", samples); end
        if (keep && co[221] !== (bytes[55] >> 0 & 1)) begin errs[221] = errs[221] + 1; bad = bad + 1; if (errs[221] <= 4) $display("  mismatch co[221] node 440 at sample %0d", samples); end
        if (keep && co[222] !== (bytes[55] >> 1 & 1)) begin errs[222] = errs[222] + 1; bad = bad + 1; if (errs[222] <= 4) $display("  mismatch co[222] node 441 at sample %0d", samples); end
        if (keep && co[223] !== (bytes[55] >> 2 & 1)) begin errs[223] = errs[223] + 1; bad = bad + 1; if (errs[223] <= 4) $display("  mismatch co[223] node 442 at sample %0d", samples); end
        if (keep && co[224] !== (bytes[55] >> 4 & 1)) begin errs[224] = errs[224] + 1; bad = bad + 1; if (errs[224] <= 4) $display("  mismatch co[224] node 444 at sample %0d", samples); end
        if (keep && co[225] !== (bytes[55] >> 5 & 1)) begin errs[225] = errs[225] + 1; bad = bad + 1; if (errs[225] <= 4) $display("  mismatch co[225] node 445 at sample %0d", samples); end
        if (keep && co[226] !== (bytes[55] >> 6 & 1)) begin errs[226] = errs[226] + 1; bad = bad + 1; if (errs[226] <= 4) $display("  mismatch co[226] node 446 at sample %0d", samples); end
        if (keep && co[227] !== (bytes[55] >> 7 & 1)) begin errs[227] = errs[227] + 1; bad = bad + 1; if (errs[227] <= 4) $display("  mismatch co[227] node 447 at sample %0d", samples); end
        if (keep && co[228] !== (bytes[56] >> 5 & 1)) begin errs[228] = errs[228] + 1; bad = bad + 1; if (errs[228] <= 4) $display("  mismatch co[228] node 453 at sample %0d", samples); end
        if (keep && co[229] !== (bytes[57] >> 1 & 1)) begin errs[229] = errs[229] + 1; bad = bad + 1; if (errs[229] <= 4) $display("  mismatch co[229] node 457 at sample %0d", samples); end
        if (keep && co[230] !== (bytes[57] >> 5 & 1)) begin errs[230] = errs[230] + 1; bad = bad + 1; if (errs[230] <= 4) $display("  mismatch co[230] node 461 at sample %0d", samples); end
        if (keep && co[231] !== (bytes[57] >> 6 & 1)) begin errs[231] = errs[231] + 1; bad = bad + 1; if (errs[231] <= 4) $display("  mismatch co[231] node 462 at sample %0d", samples); end
        if (keep && co[232] !== (bytes[58] >> 1 & 1)) begin errs[232] = errs[232] + 1; bad = bad + 1; if (errs[232] <= 4) $display("  mismatch co[232] node 465 at sample %0d", samples); end
        if (keep && co[233] !== (bytes[58] >> 2 & 1)) begin errs[233] = errs[233] + 1; bad = bad + 1; if (errs[233] <= 4) $display("  mismatch co[233] node 466 at sample %0d", samples); end
        if (keep && co[234] !== (bytes[58] >> 3 & 1)) begin errs[234] = errs[234] + 1; bad = bad + 1; if (errs[234] <= 4) $display("  mismatch co[234] node 467 at sample %0d", samples); end
        if (keep && co[235] !== (bytes[58] >> 4 & 1)) begin errs[235] = errs[235] + 1; bad = bad + 1; if (errs[235] <= 4) $display("  mismatch co[235] node 468 at sample %0d", samples); end
        if (keep && co[236] !== (bytes[58] >> 6 & 1)) begin errs[236] = errs[236] + 1; bad = bad + 1; if (errs[236] <= 4) $display("  mismatch co[236] node 470 at sample %0d", samples); end
        if (keep && co[237] !== (bytes[59] >> 0 & 1)) begin errs[237] = errs[237] + 1; bad = bad + 1; if (errs[237] <= 4) $display("  mismatch co[237] node 472 at sample %0d", samples); end
        if (keep && co[238] !== (bytes[59] >> 1 & 1)) begin errs[238] = errs[238] + 1; bad = bad + 1; if (errs[238] <= 4) $display("  mismatch co[238] node 473 at sample %0d", samples); end
        if (keep && co[239] !== (bytes[59] >> 2 & 1)) begin errs[239] = errs[239] + 1; bad = bad + 1; if (errs[239] <= 4) $display("  mismatch co[239] node 474 at sample %0d", samples); end
        if (keep && co[240] !== (bytes[59] >> 4 & 1)) begin errs[240] = errs[240] + 1; bad = bad + 1; if (errs[240] <= 4) $display("  mismatch co[240] node 476 at sample %0d", samples); end
        if (keep && co[241] !== (bytes[59] >> 7 & 1)) begin errs[241] = errs[241] + 1; bad = bad + 1; if (errs[241] <= 4) $display("  mismatch co[241] node 479 at sample %0d", samples); end
        if (keep && co[242] !== (bytes[60] >> 0 & 1)) begin errs[242] = errs[242] + 1; bad = bad + 1; if (errs[242] <= 4) $display("  mismatch co[242] node 480 at sample %0d", samples); end
        if (keep && co[243] !== (bytes[60] >> 4 & 1)) begin errs[243] = errs[243] + 1; bad = bad + 1; if (errs[243] <= 4) $display("  mismatch co[243] node 484 at sample %0d", samples); end
        if (keep && co[244] !== (bytes[60] >> 5 & 1)) begin errs[244] = errs[244] + 1; bad = bad + 1; if (errs[244] <= 4) $display("  mismatch co[244] node 485 at sample %0d", samples); end
        if (keep && co[245] !== (bytes[60] >> 7 & 1)) begin errs[245] = errs[245] + 1; bad = bad + 1; if (errs[245] <= 4) $display("  mismatch co[245] node 487 at sample %0d", samples); end
        if (keep && co[246] !== (bytes[61] >> 1 & 1)) begin errs[246] = errs[246] + 1; bad = bad + 1; if (errs[246] <= 4) $display("  mismatch co[246] node 489 at sample %0d", samples); end
        if (keep && co[247] !== (bytes[61] >> 2 & 1)) begin errs[247] = errs[247] + 1; bad = bad + 1; if (errs[247] <= 4) $display("  mismatch co[247] node 490 at sample %0d", samples); end
        if (keep && co[248] !== (bytes[61] >> 3 & 1)) begin errs[248] = errs[248] + 1; bad = bad + 1; if (errs[248] <= 4) $display("  mismatch co[248] node 491 at sample %0d", samples); end
        if (keep && co[249] !== (bytes[61] >> 4 & 1)) begin errs[249] = errs[249] + 1; bad = bad + 1; if (errs[249] <= 4) $display("  mismatch co[249] node 492 at sample %0d", samples); end
        if (keep && co[250] !== (bytes[62] >> 0 & 1)) begin errs[250] = errs[250] + 1; bad = bad + 1; if (errs[250] <= 4) $display("  mismatch co[250] node 496 at sample %0d", samples); end
        if (keep && co[251] !== (bytes[62] >> 3 & 1)) begin errs[251] = errs[251] + 1; bad = bad + 1; if (errs[251] <= 4) $display("  mismatch co[251] node 499 at sample %0d", samples); end
        if (keep && co[252] !== (bytes[62] >> 4 & 1)) begin errs[252] = errs[252] + 1; bad = bad + 1; if (errs[252] <= 4) $display("  mismatch co[252] node 500 at sample %0d", samples); end
        if (keep && co[253] !== (bytes[62] >> 5 & 1)) begin errs[253] = errs[253] + 1; bad = bad + 1; if (errs[253] <= 4) $display("  mismatch co[253] node 501 at sample %0d", samples); end
        if (keep && co[254] !== (bytes[62] >> 7 & 1)) begin errs[254] = errs[254] + 1; bad = bad + 1; if (errs[254] <= 4) $display("  mismatch co[254] node 503 at sample %0d", samples); end
        if (keep && co[255] !== (bytes[63] >> 0 & 1)) begin errs[255] = errs[255] + 1; bad = bad + 1; if (errs[255] <= 4) $display("  mismatch co[255] node 504 at sample %0d", samples); end
        if (keep && co[256] !== (bytes[63] >> 1 & 1)) begin errs[256] = errs[256] + 1; bad = bad + 1; if (errs[256] <= 4) $display("  mismatch co[256] node 505 at sample %0d", samples); end
        if (keep && co[257] !== (bytes[63] >> 2 & 1)) begin errs[257] = errs[257] + 1; bad = bad + 1; if (errs[257] <= 4) $display("  mismatch co[257] node 506 at sample %0d", samples); end
        if (keep && co[258] !== (bytes[63] >> 3 & 1)) begin errs[258] = errs[258] + 1; bad = bad + 1; if (errs[258] <= 4) $display("  mismatch co[258] node 507 at sample %0d", samples); end
        if (keep && co[259] !== (bytes[63] >> 6 & 1)) begin errs[259] = errs[259] + 1; bad = bad + 1; if (errs[259] <= 4) $display("  mismatch co[259] node 510 at sample %0d", samples); end
        if (keep && co[260] !== (bytes[64] >> 1 & 1)) begin errs[260] = errs[260] + 1; bad = bad + 1; if (errs[260] <= 4) $display("  mismatch co[260] node 513 at sample %0d", samples); end
        if (keep && co[261] !== (bytes[64] >> 3 & 1)) begin errs[261] = errs[261] + 1; bad = bad + 1; if (errs[261] <= 4) $display("  mismatch co[261] node 515 at sample %0d", samples); end
        if (keep && co[262] !== (bytes[64] >> 4 & 1)) begin errs[262] = errs[262] + 1; bad = bad + 1; if (errs[262] <= 4) $display("  mismatch co[262] node 516 at sample %0d", samples); end
        if (keep && co[263] !== (bytes[64] >> 5 & 1)) begin errs[263] = errs[263] + 1; bad = bad + 1; if (errs[263] <= 4) $display("  mismatch co[263] node 517 at sample %0d", samples); end
        if (keep && co[264] !== (bytes[64] >> 7 & 1)) begin errs[264] = errs[264] + 1; bad = bad + 1; if (errs[264] <= 4) $display("  mismatch co[264] node 519 at sample %0d", samples); end
        if (keep && co[265] !== (bytes[65] >> 2 & 1)) begin errs[265] = errs[265] + 1; bad = bad + 1; if (errs[265] <= 4) $display("  mismatch co[265] node 522 at sample %0d", samples); end
        if (keep && co[266] !== (bytes[65] >> 3 & 1)) begin errs[266] = errs[266] + 1; bad = bad + 1; if (errs[266] <= 4) $display("  mismatch co[266] node 523 at sample %0d", samples); end
        if (keep && co[267] !== (bytes[65] >> 5 & 1)) begin errs[267] = errs[267] + 1; bad = bad + 1; if (errs[267] <= 4) $display("  mismatch co[267] node 525 at sample %0d", samples); end
        if (keep && co[268] !== (bytes[66] >> 0 & 1)) begin errs[268] = errs[268] + 1; bad = bad + 1; if (errs[268] <= 4) $display("  mismatch co[268] node 528 at sample %0d", samples); end
        if (keep && co[269] !== (bytes[66] >> 3 & 1)) begin errs[269] = errs[269] + 1; bad = bad + 1; if (errs[269] <= 4) $display("  mismatch co[269] node 531 at sample %0d", samples); end
        if (keep && co[270] !== (bytes[66] >> 5 & 1)) begin errs[270] = errs[270] + 1; bad = bad + 1; if (errs[270] <= 4) $display("  mismatch co[270] node 533 at sample %0d", samples); end
        if (keep && co[271] !== (bytes[66] >> 7 & 1)) begin errs[271] = errs[271] + 1; bad = bad + 1; if (errs[271] <= 4) $display("  mismatch co[271] node 535 at sample %0d", samples); end
        if (keep && co[272] !== (bytes[67] >> 2 & 1)) begin errs[272] = errs[272] + 1; bad = bad + 1; if (errs[272] <= 4) $display("  mismatch co[272] node 538 at sample %0d", samples); end
        if (keep && co[273] !== (bytes[67] >> 4 & 1)) begin errs[273] = errs[273] + 1; bad = bad + 1; if (errs[273] <= 4) $display("  mismatch co[273] node 540 at sample %0d", samples); end
        if (keep && co[274] !== (bytes[67] >> 7 & 1)) begin errs[274] = errs[274] + 1; bad = bad + 1; if (errs[274] <= 4) $display("  mismatch co[274] node 543 at sample %0d", samples); end
        if (keep && co[275] !== (bytes[68] >> 0 & 1)) begin errs[275] = errs[275] + 1; bad = bad + 1; if (errs[275] <= 4) $display("  mismatch co[275] node 544 at sample %0d", samples); end
        if (keep && co[276] !== (bytes[68] >> 2 & 1)) begin errs[276] = errs[276] + 1; bad = bad + 1; if (errs[276] <= 4) $display("  mismatch co[276] node 546 at sample %0d", samples); end
        if (keep && co[277] !== (bytes[68] >> 4 & 1)) begin errs[277] = errs[277] + 1; bad = bad + 1; if (errs[277] <= 4) $display("  mismatch co[277] node 548 at sample %0d", samples); end
        if (keep && co[278] !== (bytes[68] >> 6 & 1)) begin errs[278] = errs[278] + 1; bad = bad + 1; if (errs[278] <= 4) $display("  mismatch co[278] node 550 at sample %0d", samples); end
        if (keep && co[279] !== (bytes[68] >> 7 & 1)) begin errs[279] = errs[279] + 1; bad = bad + 1; if (errs[279] <= 4) $display("  mismatch co[279] node 551 at sample %0d", samples); end
        if (keep && co[280] !== (bytes[69] >> 0 & 1)) begin errs[280] = errs[280] + 1; bad = bad + 1; if (errs[280] <= 4) $display("  mismatch co[280] node 552 at sample %0d", samples); end
        if (keep && co[281] !== (bytes[69] >> 1 & 1)) begin errs[281] = errs[281] + 1; bad = bad + 1; if (errs[281] <= 4) $display("  mismatch co[281] node 553 at sample %0d", samples); end
        if (keep && co[282] !== (bytes[69] >> 3 & 1)) begin errs[282] = errs[282] + 1; bad = bad + 1; if (errs[282] <= 4) $display("  mismatch co[282] node 555 at sample %0d", samples); end
        if (keep && co[283] !== (bytes[69] >> 4 & 1)) begin errs[283] = errs[283] + 1; bad = bad + 1; if (errs[283] <= 4) $display("  mismatch co[283] node 556 at sample %0d", samples); end
        if (keep && co[284] !== (bytes[70] >> 5 & 1)) begin errs[284] = errs[284] + 1; bad = bad + 1; if (errs[284] <= 4) $display("  mismatch co[284] node 565 at sample %0d", samples); end
        if (keep && co[285] !== (bytes[70] >> 6 & 1)) begin errs[285] = errs[285] + 1; bad = bad + 1; if (errs[285] <= 4) $display("  mismatch co[285] node 566 at sample %0d", samples); end
        if (keep && co[286] !== (bytes[70] >> 7 & 1)) begin errs[286] = errs[286] + 1; bad = bad + 1; if (errs[286] <= 4) $display("  mismatch co[286] node 567 at sample %0d", samples); end
        if (keep && co[287] !== (bytes[71] >> 0 & 1)) begin errs[287] = errs[287] + 1; bad = bad + 1; if (errs[287] <= 4) $display("  mismatch co[287] node 568 at sample %0d", samples); end
        if (keep && co[288] !== (bytes[71] >> 2 & 1)) begin errs[288] = errs[288] + 1; bad = bad + 1; if (errs[288] <= 4) $display("  mismatch co[288] node 570 at sample %0d", samples); end
        if (keep && co[289] !== (bytes[71] >> 3 & 1)) begin errs[289] = errs[289] + 1; bad = bad + 1; if (errs[289] <= 4) $display("  mismatch co[289] node 571 at sample %0d", samples); end
        if (keep && co[290] !== (bytes[71] >> 4 & 1)) begin errs[290] = errs[290] + 1; bad = bad + 1; if (errs[290] <= 4) $display("  mismatch co[290] node 572 at sample %0d", samples); end
        if (keep && co[291] !== (bytes[71] >> 7 & 1)) begin errs[291] = errs[291] + 1; bad = bad + 1; if (errs[291] <= 4) $display("  mismatch co[291] node 575 at sample %0d", samples); end
        if (keep && co[292] !== (bytes[72] >> 3 & 1)) begin errs[292] = errs[292] + 1; bad = bad + 1; if (errs[292] <= 4) $display("  mismatch co[292] node 579 at sample %0d", samples); end
        if (keep && co[293] !== (bytes[72] >> 6 & 1)) begin errs[293] = errs[293] + 1; bad = bad + 1; if (errs[293] <= 4) $display("  mismatch co[293] node 582 at sample %0d", samples); end
        if (keep && co[294] !== (bytes[73] >> 2 & 1)) begin errs[294] = errs[294] + 1; bad = bad + 1; if (errs[294] <= 4) $display("  mismatch co[294] node 586 at sample %0d", samples); end
        if (keep && co[295] !== (bytes[73] >> 3 & 1)) begin errs[295] = errs[295] + 1; bad = bad + 1; if (errs[295] <= 4) $display("  mismatch co[295] node 587 at sample %0d", samples); end
        if (keep && co[296] !== (bytes[73] >> 4 & 1)) begin errs[296] = errs[296] + 1; bad = bad + 1; if (errs[296] <= 4) $display("  mismatch co[296] node 588 at sample %0d", samples); end
        if (keep && co[297] !== (bytes[74] >> 0 & 1)) begin errs[297] = errs[297] + 1; bad = bad + 1; if (errs[297] <= 4) $display("  mismatch co[297] node 592 at sample %0d", samples); end
        if (keep && co[298] !== (bytes[74] >> 1 & 1)) begin errs[298] = errs[298] + 1; bad = bad + 1; if (errs[298] <= 4) $display("  mismatch co[298] node 593 at sample %0d", samples); end
        if (keep && co[299] !== (bytes[74] >> 2 & 1)) begin errs[299] = errs[299] + 1; bad = bad + 1; if (errs[299] <= 4) $display("  mismatch co[299] node 594 at sample %0d", samples); end
        if (keep && co[300] !== (bytes[74] >> 3 & 1)) begin errs[300] = errs[300] + 1; bad = bad + 1; if (errs[300] <= 4) $display("  mismatch co[300] node 595 at sample %0d", samples); end
        if (keep && co[301] !== (bytes[75] >> 0 & 1)) begin errs[301] = errs[301] + 1; bad = bad + 1; if (errs[301] <= 4) $display("  mismatch co[301] node 600 at sample %0d", samples); end
        if (keep && co[302] !== (bytes[75] >> 2 & 1)) begin errs[302] = errs[302] + 1; bad = bad + 1; if (errs[302] <= 4) $display("  mismatch co[302] node 602 at sample %0d", samples); end
        if (keep && co[303] !== (bytes[75] >> 3 & 1)) begin errs[303] = errs[303] + 1; bad = bad + 1; if (errs[303] <= 4) $display("  mismatch co[303] node 603 at sample %0d", samples); end
        if (keep && co[304] !== (bytes[75] >> 4 & 1)) begin errs[304] = errs[304] + 1; bad = bad + 1; if (errs[304] <= 4) $display("  mismatch co[304] node 604 at sample %0d", samples); end
        if (keep && co[305] !== (bytes[75] >> 7 & 1)) begin errs[305] = errs[305] + 1; bad = bad + 1; if (errs[305] <= 4) $display("  mismatch co[305] node 607 at sample %0d", samples); end
        if (keep && co[306] !== (bytes[76] >> 0 & 1)) begin errs[306] = errs[306] + 1; bad = bad + 1; if (errs[306] <= 4) $display("  mismatch co[306] node 608 at sample %0d", samples); end
        if (keep && co[307] !== (bytes[76] >> 1 & 1)) begin errs[307] = errs[307] + 1; bad = bad + 1; if (errs[307] <= 4) $display("  mismatch co[307] node 609 at sample %0d", samples); end
        if (keep && co[308] !== (bytes[76] >> 3 & 1)) begin errs[308] = errs[308] + 1; bad = bad + 1; if (errs[308] <= 4) $display("  mismatch co[308] node 611 at sample %0d", samples); end
        if (keep && co[309] !== (bytes[76] >> 5 & 1)) begin errs[309] = errs[309] + 1; bad = bad + 1; if (errs[309] <= 4) $display("  mismatch co[309] node 613 at sample %0d", samples); end
        if (keep && co[310] !== (bytes[77] >> 0 & 1)) begin errs[310] = errs[310] + 1; bad = bad + 1; if (errs[310] <= 4) $display("  mismatch co[310] node 616 at sample %0d", samples); end
        if (keep && co[311] !== (bytes[77] >> 1 & 1)) begin errs[311] = errs[311] + 1; bad = bad + 1; if (errs[311] <= 4) $display("  mismatch co[311] node 617 at sample %0d", samples); end
        if (keep && co[312] !== (bytes[77] >> 4 & 1)) begin errs[312] = errs[312] + 1; bad = bad + 1; if (errs[312] <= 4) $display("  mismatch co[312] node 620 at sample %0d", samples); end
        if (keep && co[313] !== (bytes[77] >> 7 & 1)) begin errs[313] = errs[313] + 1; bad = bad + 1; if (errs[313] <= 4) $display("  mismatch co[313] node 623 at sample %0d", samples); end
        if (keep && co[314] !== (bytes[78] >> 1 & 1)) begin errs[314] = errs[314] + 1; bad = bad + 1; if (errs[314] <= 4) $display("  mismatch co[314] node 625 at sample %0d", samples); end
        if (keep && co[315] !== (bytes[78] >> 2 & 1)) begin errs[315] = errs[315] + 1; bad = bad + 1; if (errs[315] <= 4) $display("  mismatch co[315] node 626 at sample %0d", samples); end
        if (keep && co[316] !== (bytes[78] >> 4 & 1)) begin errs[316] = errs[316] + 1; bad = bad + 1; if (errs[316] <= 4) $display("  mismatch co[316] node 628 at sample %0d", samples); end
        if (keep && co[317] !== (bytes[78] >> 5 & 1)) begin errs[317] = errs[317] + 1; bad = bad + 1; if (errs[317] <= 4) $display("  mismatch co[317] node 629 at sample %0d", samples); end
        if (keep && co[318] !== (bytes[78] >> 6 & 1)) begin errs[318] = errs[318] + 1; bad = bad + 1; if (errs[318] <= 4) $display("  mismatch co[318] node 630 at sample %0d", samples); end
        if (keep && co[319] !== (bytes[78] >> 7 & 1)) begin errs[319] = errs[319] + 1; bad = bad + 1; if (errs[319] <= 4) $display("  mismatch co[319] node 631 at sample %0d", samples); end
        if (keep && co[320] !== (bytes[79] >> 0 & 1)) begin errs[320] = errs[320] + 1; bad = bad + 1; if (errs[320] <= 4) $display("  mismatch co[320] node 632 at sample %0d", samples); end
        if (keep && co[321] !== (bytes[79] >> 4 & 1)) begin errs[321] = errs[321] + 1; bad = bad + 1; if (errs[321] <= 4) $display("  mismatch co[321] node 636 at sample %0d", samples); end
        if (keep && co[322] !== (bytes[79] >> 5 & 1)) begin errs[322] = errs[322] + 1; bad = bad + 1; if (errs[322] <= 4) $display("  mismatch co[322] node 637 at sample %0d", samples); end
        if (keep && co[323] !== (bytes[79] >> 6 & 1)) begin errs[323] = errs[323] + 1; bad = bad + 1; if (errs[323] <= 4) $display("  mismatch co[323] node 638 at sample %0d", samples); end
        if (keep && co[324] !== (bytes[80] >> 0 & 1)) begin errs[324] = errs[324] + 1; bad = bad + 1; if (errs[324] <= 4) $display("  mismatch co[324] node 640 at sample %0d", samples); end
        if (keep && co[325] !== (bytes[80] >> 1 & 1)) begin errs[325] = errs[325] + 1; bad = bad + 1; if (errs[325] <= 4) $display("  mismatch co[325] node 641 at sample %0d", samples); end
        if (keep && co[326] !== (bytes[80] >> 5 & 1)) begin errs[326] = errs[326] + 1; bad = bad + 1; if (errs[326] <= 4) $display("  mismatch co[326] node 645 at sample %0d", samples); end
        if (keep && co[327] !== (bytes[80] >> 6 & 1)) begin errs[327] = errs[327] + 1; bad = bad + 1; if (errs[327] <= 4) $display("  mismatch co[327] node 646 at sample %0d", samples); end
        if (keep && co[328] !== (bytes[80] >> 7 & 1)) begin errs[328] = errs[328] + 1; bad = bad + 1; if (errs[328] <= 4) $display("  mismatch co[328] node 647 at sample %0d", samples); end
        if (keep && co[329] !== (bytes[82] >> 4 & 1)) begin errs[329] = errs[329] + 1; bad = bad + 1; if (errs[329] <= 4) $display("  mismatch co[329] node 660 at sample %0d", samples); end
        if (keep && co[330] !== (bytes[82] >> 6 & 1)) begin errs[330] = errs[330] + 1; bad = bad + 1; if (errs[330] <= 4) $display("  mismatch co[330] node 662 at sample %0d", samples); end
        if (keep && co[331] !== (bytes[83] >> 0 & 1)) begin errs[331] = errs[331] + 1; bad = bad + 1; if (errs[331] <= 4) $display("  mismatch co[331] node 664 at sample %0d", samples); end
        if (keep && co[332] !== (bytes[83] >> 1 & 1)) begin errs[332] = errs[332] + 1; bad = bad + 1; if (errs[332] <= 4) $display("  mismatch co[332] node 665 at sample %0d", samples); end
        if (keep && co[333] !== (bytes[83] >> 3 & 1)) begin errs[333] = errs[333] + 1; bad = bad + 1; if (errs[333] <= 4) $display("  mismatch co[333] node 667 at sample %0d", samples); end
        if (keep && co[334] !== (bytes[83] >> 5 & 1)) begin errs[334] = errs[334] + 1; bad = bad + 1; if (errs[334] <= 4) $display("  mismatch co[334] node 669 at sample %0d", samples); end
        if (keep && co[335] !== (bytes[83] >> 6 & 1)) begin errs[335] = errs[335] + 1; bad = bad + 1; if (errs[335] <= 4) $display("  mismatch co[335] node 670 at sample %0d", samples); end
        if (keep && co[336] !== (bytes[84] >> 1 & 1)) begin errs[336] = errs[336] + 1; bad = bad + 1; if (errs[336] <= 4) $display("  mismatch co[336] node 673 at sample %0d", samples); end
        if (keep && co[337] !== (bytes[84] >> 2 & 1)) begin errs[337] = errs[337] + 1; bad = bad + 1; if (errs[337] <= 4) $display("  mismatch co[337] node 674 at sample %0d", samples); end
        if (keep && co[338] !== (bytes[84] >> 5 & 1)) begin errs[338] = errs[338] + 1; bad = bad + 1; if (errs[338] <= 4) $display("  mismatch co[338] node 677 at sample %0d", samples); end
        if (keep && co[339] !== (bytes[84] >> 6 & 1)) begin errs[339] = errs[339] + 1; bad = bad + 1; if (errs[339] <= 4) $display("  mismatch co[339] node 678 at sample %0d", samples); end
        if (keep && co[340] !== (bytes[85] >> 2 & 1)) begin errs[340] = errs[340] + 1; bad = bad + 1; if (errs[340] <= 4) $display("  mismatch co[340] node 682 at sample %0d", samples); end
        if (keep && co[341] !== (bytes[85] >> 6 & 1)) begin errs[341] = errs[341] + 1; bad = bad + 1; if (errs[341] <= 4) $display("  mismatch co[341] node 686 at sample %0d", samples); end
        if (keep && co[342] !== (bytes[86] >> 1 & 1)) begin errs[342] = errs[342] + 1; bad = bad + 1; if (errs[342] <= 4) $display("  mismatch co[342] node 689 at sample %0d", samples); end
        if (keep && co[343] !== (bytes[86] >> 2 & 1)) begin errs[343] = errs[343] + 1; bad = bad + 1; if (errs[343] <= 4) $display("  mismatch co[343] node 690 at sample %0d", samples); end
        if (keep && co[344] !== (bytes[86] >> 3 & 1)) begin errs[344] = errs[344] + 1; bad = bad + 1; if (errs[344] <= 4) $display("  mismatch co[344] node 691 at sample %0d", samples); end
        if (keep && co[345] !== (bytes[86] >> 4 & 1)) begin errs[345] = errs[345] + 1; bad = bad + 1; if (errs[345] <= 4) $display("  mismatch co[345] node 692 at sample %0d", samples); end
        if (keep && co[346] !== (bytes[86] >> 5 & 1)) begin errs[346] = errs[346] + 1; bad = bad + 1; if (errs[346] <= 4) $display("  mismatch co[346] node 693 at sample %0d", samples); end
        if (keep && co[347] !== (bytes[86] >> 7 & 1)) begin errs[347] = errs[347] + 1; bad = bad + 1; if (errs[347] <= 4) $display("  mismatch co[347] node 695 at sample %0d", samples); end
        if (keep && co[348] !== (bytes[87] >> 0 & 1)) begin errs[348] = errs[348] + 1; bad = bad + 1; if (errs[348] <= 4) $display("  mismatch co[348] node 696 at sample %0d", samples); end
        if (keep && co[349] !== (bytes[87] >> 3 & 1)) begin errs[349] = errs[349] + 1; bad = bad + 1; if (errs[349] <= 4) $display("  mismatch co[349] node 699 at sample %0d", samples); end
        if (keep && co[350] !== (bytes[87] >> 4 & 1)) begin errs[350] = errs[350] + 1; bad = bad + 1; if (errs[350] <= 4) $display("  mismatch co[350] node 700 at sample %0d", samples); end
        if (keep && co[351] !== (bytes[87] >> 6 & 1)) begin errs[351] = errs[351] + 1; bad = bad + 1; if (errs[351] <= 4) $display("  mismatch co[351] node 702 at sample %0d", samples); end
        if (keep && co[352] !== (bytes[88] >> 4 & 1)) begin errs[352] = errs[352] + 1; bad = bad + 1; if (errs[352] <= 4) $display("  mismatch co[352] node 708 at sample %0d", samples); end
        if (keep && co[353] !== (bytes[88] >> 5 & 1)) begin errs[353] = errs[353] + 1; bad = bad + 1; if (errs[353] <= 4) $display("  mismatch co[353] node 709 at sample %0d", samples); end
        if (keep && co[354] !== (bytes[89] >> 0 & 1)) begin errs[354] = errs[354] + 1; bad = bad + 1; if (errs[354] <= 4) $display("  mismatch co[354] node 712 at sample %0d", samples); end
        if (keep && co[355] !== (bytes[89] >> 1 & 1)) begin errs[355] = errs[355] + 1; bad = bad + 1; if (errs[355] <= 4) $display("  mismatch co[355] node 713 at sample %0d", samples); end
        if (keep && co[356] !== (bytes[89] >> 2 & 1)) begin errs[356] = errs[356] + 1; bad = bad + 1; if (errs[356] <= 4) $display("  mismatch co[356] node 714 at sample %0d", samples); end
        if (keep && co[357] !== (bytes[89] >> 3 & 1)) begin errs[357] = errs[357] + 1; bad = bad + 1; if (errs[357] <= 4) $display("  mismatch co[357] node 715 at sample %0d", samples); end
        if (keep && co[358] !== (bytes[89] >> 5 & 1)) begin errs[358] = errs[358] + 1; bad = bad + 1; if (errs[358] <= 4) $display("  mismatch co[358] node 717 at sample %0d", samples); end
        if (keep && co[359] !== (bytes[89] >> 6 & 1)) begin errs[359] = errs[359] + 1; bad = bad + 1; if (errs[359] <= 4) $display("  mismatch co[359] node 718 at sample %0d", samples); end
        if (keep && co[360] !== (bytes[90] >> 0 & 1)) begin errs[360] = errs[360] + 1; bad = bad + 1; if (errs[360] <= 4) $display("  mismatch co[360] node 720 at sample %0d", samples); end
        if (keep && co[361] !== (bytes[90] >> 5 & 1)) begin errs[361] = errs[361] + 1; bad = bad + 1; if (errs[361] <= 4) $display("  mismatch co[361] node 725 at sample %0d", samples); end
        if (keep && co[362] !== (bytes[90] >> 6 & 1)) begin errs[362] = errs[362] + 1; bad = bad + 1; if (errs[362] <= 4) $display("  mismatch co[362] node 726 at sample %0d", samples); end
        if (keep && co[363] !== (bytes[91] >> 0 & 1)) begin errs[363] = errs[363] + 1; bad = bad + 1; if (errs[363] <= 4) $display("  mismatch co[363] node 728 at sample %0d", samples); end
        if (keep && co[364] !== (bytes[91] >> 2 & 1)) begin errs[364] = errs[364] + 1; bad = bad + 1; if (errs[364] <= 4) $display("  mismatch co[364] node 730 at sample %0d", samples); end
        if (keep && co[365] !== (bytes[91] >> 3 & 1)) begin errs[365] = errs[365] + 1; bad = bad + 1; if (errs[365] <= 4) $display("  mismatch co[365] node 731 at sample %0d", samples); end
        if (keep && co[366] !== (bytes[91] >> 4 & 1)) begin errs[366] = errs[366] + 1; bad = bad + 1; if (errs[366] <= 4) $display("  mismatch co[366] node 732 at sample %0d", samples); end
        if (keep && co[367] !== (bytes[91] >> 7 & 1)) begin errs[367] = errs[367] + 1; bad = bad + 1; if (errs[367] <= 4) $display("  mismatch co[367] node 735 at sample %0d", samples); end
        if (keep && co[368] !== (bytes[92] >> 3 & 1)) begin errs[368] = errs[368] + 1; bad = bad + 1; if (errs[368] <= 4) $display("  mismatch co[368] node 739 at sample %0d", samples); end
        if (keep && co[369] !== (bytes[92] >> 7 & 1)) begin errs[369] = errs[369] + 1; bad = bad + 1; if (errs[369] <= 4) $display("  mismatch co[369] node 743 at sample %0d", samples); end
        if (keep && co[370] !== (bytes[93] >> 0 & 1)) begin errs[370] = errs[370] + 1; bad = bad + 1; if (errs[370] <= 4) $display("  mismatch co[370] node 744 at sample %0d", samples); end
        if (keep && co[371] !== (bytes[93] >> 2 & 1)) begin errs[371] = errs[371] + 1; bad = bad + 1; if (errs[371] <= 4) $display("  mismatch co[371] node 746 at sample %0d", samples); end
        if (keep && co[372] !== (bytes[93] >> 3 & 1)) begin errs[372] = errs[372] + 1; bad = bad + 1; if (errs[372] <= 4) $display("  mismatch co[372] node 747 at sample %0d", samples); end
        if (keep && co[373] !== (bytes[93] >> 4 & 1)) begin errs[373] = errs[373] + 1; bad = bad + 1; if (errs[373] <= 4) $display("  mismatch co[373] node 748 at sample %0d", samples); end
        if (keep && co[374] !== (bytes[93] >> 6 & 1)) begin errs[374] = errs[374] + 1; bad = bad + 1; if (errs[374] <= 4) $display("  mismatch co[374] node 750 at sample %0d", samples); end
        if (keep && co[375] !== (bytes[94] >> 1 & 1)) begin errs[375] = errs[375] + 1; bad = bad + 1; if (errs[375] <= 4) $display("  mismatch co[375] node 753 at sample %0d", samples); end
        if (keep && co[376] !== (bytes[94] >> 2 & 1)) begin errs[376] = errs[376] + 1; bad = bad + 1; if (errs[376] <= 4) $display("  mismatch co[376] node 754 at sample %0d", samples); end
        if (keep && co[377] !== (bytes[94] >> 3 & 1)) begin errs[377] = errs[377] + 1; bad = bad + 1; if (errs[377] <= 4) $display("  mismatch co[377] node 755 at sample %0d", samples); end
        if (keep && co[378] !== (bytes[94] >> 5 & 1)) begin errs[378] = errs[378] + 1; bad = bad + 1; if (errs[378] <= 4) $display("  mismatch co[378] node 757 at sample %0d", samples); end
        if (keep && co[379] !== (bytes[95] >> 1 & 1)) begin errs[379] = errs[379] + 1; bad = bad + 1; if (errs[379] <= 4) $display("  mismatch co[379] node 761 at sample %0d", samples); end
        if (keep && co[380] !== (bytes[95] >> 2 & 1)) begin errs[380] = errs[380] + 1; bad = bad + 1; if (errs[380] <= 4) $display("  mismatch co[380] node 762 at sample %0d", samples); end
        if (keep && co[381] !== (bytes[95] >> 3 & 1)) begin errs[381] = errs[381] + 1; bad = bad + 1; if (errs[381] <= 4) $display("  mismatch co[381] node 763 at sample %0d", samples); end
        if (keep && co[382] !== (bytes[95] >> 4 & 1)) begin errs[382] = errs[382] + 1; bad = bad + 1; if (errs[382] <= 4) $display("  mismatch co[382] node 764 at sample %0d", samples); end
        if (keep && co[383] !== (bytes[96] >> 1 & 1)) begin errs[383] = errs[383] + 1; bad = bad + 1; if (errs[383] <= 4) $display("  mismatch co[383] node 769 at sample %0d", samples); end
        if (keep && co[384] !== (bytes[96] >> 2 & 1)) begin errs[384] = errs[384] + 1; bad = bad + 1; if (errs[384] <= 4) $display("  mismatch co[384] node 770 at sample %0d", samples); end
        if (keep && co[385] !== (bytes[96] >> 3 & 1)) begin errs[385] = errs[385] + 1; bad = bad + 1; if (errs[385] <= 4) $display("  mismatch co[385] node 771 at sample %0d", samples); end
        if (keep && co[386] !== (bytes[96] >> 4 & 1)) begin errs[386] = errs[386] + 1; bad = bad + 1; if (errs[386] <= 4) $display("  mismatch co[386] node 772 at sample %0d", samples); end
        if (keep && co[387] !== (bytes[96] >> 5 & 1)) begin errs[387] = errs[387] + 1; bad = bad + 1; if (errs[387] <= 4) $display("  mismatch co[387] node 773 at sample %0d", samples); end
        if (keep && co[388] !== (bytes[96] >> 6 & 1)) begin errs[388] = errs[388] + 1; bad = bad + 1; if (errs[388] <= 4) $display("  mismatch co[388] node 774 at sample %0d", samples); end
        if (keep && co[389] !== (bytes[96] >> 7 & 1)) begin errs[389] = errs[389] + 1; bad = bad + 1; if (errs[389] <= 4) $display("  mismatch co[389] node 775 at sample %0d", samples); end
        if (keep && co[390] !== (bytes[97] >> 0 & 1)) begin errs[390] = errs[390] + 1; bad = bad + 1; if (errs[390] <= 4) $display("  mismatch co[390] node 776 at sample %0d", samples); end
        if (keep && co[391] !== (bytes[97] >> 2 & 1)) begin errs[391] = errs[391] + 1; bad = bad + 1; if (errs[391] <= 4) $display("  mismatch co[391] node 778 at sample %0d", samples); end
        if (keep && co[392] !== (bytes[97] >> 3 & 1)) begin errs[392] = errs[392] + 1; bad = bad + 1; if (errs[392] <= 4) $display("  mismatch co[392] node 779 at sample %0d", samples); end
        if (keep && co[393] !== (bytes[97] >> 5 & 1)) begin errs[393] = errs[393] + 1; bad = bad + 1; if (errs[393] <= 4) $display("  mismatch co[393] node 781 at sample %0d", samples); end
        if (keep && co[394] !== (bytes[97] >> 6 & 1)) begin errs[394] = errs[394] + 1; bad = bad + 1; if (errs[394] <= 4) $display("  mismatch co[394] node 782 at sample %0d", samples); end
        if (keep && co[395] !== (bytes[97] >> 7 & 1)) begin errs[395] = errs[395] + 1; bad = bad + 1; if (errs[395] <= 4) $display("  mismatch co[395] node 783 at sample %0d", samples); end
        if (keep && co[396] !== (bytes[98] >> 0 & 1)) begin errs[396] = errs[396] + 1; bad = bad + 1; if (errs[396] <= 4) $display("  mismatch co[396] node 784 at sample %0d", samples); end
        if (keep && co[397] !== (bytes[98] >> 2 & 1)) begin errs[397] = errs[397] + 1; bad = bad + 1; if (errs[397] <= 4) $display("  mismatch co[397] node 786 at sample %0d", samples); end
        if (keep && co[398] !== (bytes[98] >> 3 & 1)) begin errs[398] = errs[398] + 1; bad = bad + 1; if (errs[398] <= 4) $display("  mismatch co[398] node 787 at sample %0d", samples); end
        if (keep && co[399] !== (bytes[98] >> 4 & 1)) begin errs[399] = errs[399] + 1; bad = bad + 1; if (errs[399] <= 4) $display("  mismatch co[399] node 788 at sample %0d", samples); end
        if (keep && co[400] !== (bytes[98] >> 5 & 1)) begin errs[400] = errs[400] + 1; bad = bad + 1; if (errs[400] <= 4) $display("  mismatch co[400] node 789 at sample %0d", samples); end
        if (keep && co[401] !== (bytes[98] >> 6 & 1)) begin errs[401] = errs[401] + 1; bad = bad + 1; if (errs[401] <= 4) $display("  mismatch co[401] node 790 at sample %0d", samples); end
        if (keep && co[402] !== (bytes[98] >> 7 & 1)) begin errs[402] = errs[402] + 1; bad = bad + 1; if (errs[402] <= 4) $display("  mismatch co[402] node 791 at sample %0d", samples); end
        if (keep && co[403] !== (bytes[99] >> 3 & 1)) begin errs[403] = errs[403] + 1; bad = bad + 1; if (errs[403] <= 4) $display("  mismatch co[403] node 795 at sample %0d", samples); end
        if (keep && co[404] !== (bytes[99] >> 5 & 1)) begin errs[404] = errs[404] + 1; bad = bad + 1; if (errs[404] <= 4) $display("  mismatch co[404] node 797 at sample %0d", samples); end
        if (keep && co[405] !== (bytes[100] >> 0 & 1)) begin errs[405] = errs[405] + 1; bad = bad + 1; if (errs[405] <= 4) $display("  mismatch co[405] node 800 at sample %0d", samples); end
        if (keep && co[406] !== (bytes[100] >> 3 & 1)) begin errs[406] = errs[406] + 1; bad = bad + 1; if (errs[406] <= 4) $display("  mismatch co[406] node 803 at sample %0d", samples); end
        if (keep && co[407] !== (bytes[100] >> 4 & 1)) begin errs[407] = errs[407] + 1; bad = bad + 1; if (errs[407] <= 4) $display("  mismatch co[407] node 804 at sample %0d", samples); end
        if (keep && co[408] !== (bytes[100] >> 7 & 1)) begin errs[408] = errs[408] + 1; bad = bad + 1; if (errs[408] <= 4) $display("  mismatch co[408] node 807 at sample %0d", samples); end
        if (keep && co[409] !== (bytes[101] >> 0 & 1)) begin errs[409] = errs[409] + 1; bad = bad + 1; if (errs[409] <= 4) $display("  mismatch co[409] node 808 at sample %0d", samples); end
        if (keep && co[410] !== (bytes[101] >> 1 & 1)) begin errs[410] = errs[410] + 1; bad = bad + 1; if (errs[410] <= 4) $display("  mismatch co[410] node 809 at sample %0d", samples); end
        if (keep && co[411] !== (bytes[101] >> 2 & 1)) begin errs[411] = errs[411] + 1; bad = bad + 1; if (errs[411] <= 4) $display("  mismatch co[411] node 810 at sample %0d", samples); end
        if (keep && co[412] !== (bytes[101] >> 3 & 1)) begin errs[412] = errs[412] + 1; bad = bad + 1; if (errs[412] <= 4) $display("  mismatch co[412] node 811 at sample %0d", samples); end
        if (keep && co[413] !== (bytes[101] >> 4 & 1)) begin errs[413] = errs[413] + 1; bad = bad + 1; if (errs[413] <= 4) $display("  mismatch co[413] node 812 at sample %0d", samples); end
        if (keep && co[414] !== (bytes[101] >> 5 & 1)) begin errs[414] = errs[414] + 1; bad = bad + 1; if (errs[414] <= 4) $display("  mismatch co[414] node 813 at sample %0d", samples); end
        if (keep && co[415] !== (bytes[101] >> 7 & 1)) begin errs[415] = errs[415] + 1; bad = bad + 1; if (errs[415] <= 4) $display("  mismatch co[415] node 815 at sample %0d", samples); end
        if (keep && co[416] !== (bytes[102] >> 1 & 1)) begin errs[416] = errs[416] + 1; bad = bad + 1; if (errs[416] <= 4) $display("  mismatch co[416] node 817 at sample %0d", samples); end
        if (keep && co[417] !== (bytes[102] >> 2 & 1)) begin errs[417] = errs[417] + 1; bad = bad + 1; if (errs[417] <= 4) $display("  mismatch co[417] node 818 at sample %0d", samples); end
        if (keep && co[418] !== (bytes[102] >> 3 & 1)) begin errs[418] = errs[418] + 1; bad = bad + 1; if (errs[418] <= 4) $display("  mismatch co[418] node 819 at sample %0d", samples); end
        if (keep && co[419] !== (bytes[102] >> 6 & 1)) begin errs[419] = errs[419] + 1; bad = bad + 1; if (errs[419] <= 4) $display("  mismatch co[419] node 822 at sample %0d", samples); end
        if (keep && co[420] !== (bytes[103] >> 0 & 1)) begin errs[420] = errs[420] + 1; bad = bad + 1; if (errs[420] <= 4) $display("  mismatch co[420] node 824 at sample %0d", samples); end
        if (keep && co[421] !== (bytes[103] >> 3 & 1)) begin errs[421] = errs[421] + 1; bad = bad + 1; if (errs[421] <= 4) $display("  mismatch co[421] node 827 at sample %0d", samples); end
        if (keep && co[422] !== (bytes[103] >> 6 & 1)) begin errs[422] = errs[422] + 1; bad = bad + 1; if (errs[422] <= 4) $display("  mismatch co[422] node 830 at sample %0d", samples); end
        if (keep && co[423] !== (bytes[104] >> 2 & 1)) begin errs[423] = errs[423] + 1; bad = bad + 1; if (errs[423] <= 4) $display("  mismatch co[423] node 834 at sample %0d", samples); end
        if (keep && co[424] !== (bytes[104] >> 5 & 1)) begin errs[424] = errs[424] + 1; bad = bad + 1; if (errs[424] <= 4) $display("  mismatch co[424] node 837 at sample %0d", samples); end
        if (keep && co[425] !== (bytes[104] >> 6 & 1)) begin errs[425] = errs[425] + 1; bad = bad + 1; if (errs[425] <= 4) $display("  mismatch co[425] node 838 at sample %0d", samples); end
        if (keep && co[426] !== (bytes[104] >> 7 & 1)) begin errs[426] = errs[426] + 1; bad = bad + 1; if (errs[426] <= 4) $display("  mismatch co[426] node 839 at sample %0d", samples); end
        if (keep && co[427] !== (bytes[105] >> 0 & 1)) begin errs[427] = errs[427] + 1; bad = bad + 1; if (errs[427] <= 4) $display("  mismatch co[427] node 840 at sample %0d", samples); end
        if (keep && co[428] !== (bytes[105] >> 2 & 1)) begin errs[428] = errs[428] + 1; bad = bad + 1; if (errs[428] <= 4) $display("  mismatch co[428] node 842 at sample %0d", samples); end
        if (keep && co[429] !== (bytes[105] >> 4 & 1)) begin errs[429] = errs[429] + 1; bad = bad + 1; if (errs[429] <= 4) $display("  mismatch co[429] node 844 at sample %0d", samples); end
        if (keep && co[430] !== (bytes[105] >> 5 & 1)) begin errs[430] = errs[430] + 1; bad = bad + 1; if (errs[430] <= 4) $display("  mismatch co[430] node 845 at sample %0d", samples); end
        if (keep && co[431] !== (bytes[105] >> 6 & 1)) begin errs[431] = errs[431] + 1; bad = bad + 1; if (errs[431] <= 4) $display("  mismatch co[431] node 846 at sample %0d", samples); end
        if (keep && co[432] !== (bytes[105] >> 7 & 1)) begin errs[432] = errs[432] + 1; bad = bad + 1; if (errs[432] <= 4) $display("  mismatch co[432] node 847 at sample %0d", samples); end
        if (keep && co[433] !== (bytes[106] >> 1 & 1)) begin errs[433] = errs[433] + 1; bad = bad + 1; if (errs[433] <= 4) $display("  mismatch co[433] node 849 at sample %0d", samples); end
        if (keep && co[434] !== (bytes[106] >> 2 & 1)) begin errs[434] = errs[434] + 1; bad = bad + 1; if (errs[434] <= 4) $display("  mismatch co[434] node 850 at sample %0d", samples); end
        if (keep && co[435] !== (bytes[106] >> 3 & 1)) begin errs[435] = errs[435] + 1; bad = bad + 1; if (errs[435] <= 4) $display("  mismatch co[435] node 851 at sample %0d", samples); end
        if (keep && co[436] !== (bytes[106] >> 4 & 1)) begin errs[436] = errs[436] + 1; bad = bad + 1; if (errs[436] <= 4) $display("  mismatch co[436] node 852 at sample %0d", samples); end
        if (keep && co[437] !== (bytes[106] >> 5 & 1)) begin errs[437] = errs[437] + 1; bad = bad + 1; if (errs[437] <= 4) $display("  mismatch co[437] node 853 at sample %0d", samples); end
        if (keep && co[438] !== (bytes[107] >> 1 & 1)) begin errs[438] = errs[438] + 1; bad = bad + 1; if (errs[438] <= 4) $display("  mismatch co[438] node 857 at sample %0d", samples); end
        if (keep && co[439] !== (bytes[107] >> 4 & 1)) begin errs[439] = errs[439] + 1; bad = bad + 1; if (errs[439] <= 4) $display("  mismatch co[439] node 860 at sample %0d", samples); end
        if (keep && co[440] !== (bytes[107] >> 5 & 1)) begin errs[440] = errs[440] + 1; bad = bad + 1; if (errs[440] <= 4) $display("  mismatch co[440] node 861 at sample %0d", samples); end
        if (keep && co[441] !== (bytes[107] >> 6 & 1)) begin errs[441] = errs[441] + 1; bad = bad + 1; if (errs[441] <= 4) $display("  mismatch co[441] node 862 at sample %0d", samples); end
        if (keep && co[442] !== (bytes[108] >> 3 & 1)) begin errs[442] = errs[442] + 1; bad = bad + 1; if (errs[442] <= 4) $display("  mismatch co[442] node 867 at sample %0d", samples); end
        if (keep && co[443] !== (bytes[109] >> 3 & 1)) begin errs[443] = errs[443] + 1; bad = bad + 1; if (errs[443] <= 4) $display("  mismatch co[443] node 875 at sample %0d", samples); end
        if (keep && co[444] !== (bytes[109] >> 4 & 1)) begin errs[444] = errs[444] + 1; bad = bad + 1; if (errs[444] <= 4) $display("  mismatch co[444] node 876 at sample %0d", samples); end
        if (keep && co[445] !== (bytes[109] >> 5 & 1)) begin errs[445] = errs[445] + 1; bad = bad + 1; if (errs[445] <= 4) $display("  mismatch co[445] node 877 at sample %0d", samples); end
        if (keep && co[446] !== (bytes[109] >> 7 & 1)) begin errs[446] = errs[446] + 1; bad = bad + 1; if (errs[446] <= 4) $display("  mismatch co[446] node 879 at sample %0d", samples); end
        if (keep && co[447] !== (bytes[110] >> 2 & 1)) begin errs[447] = errs[447] + 1; bad = bad + 1; if (errs[447] <= 4) $display("  mismatch co[447] node 882 at sample %0d", samples); end
        if (keep && co[448] !== (bytes[110] >> 5 & 1)) begin errs[448] = errs[448] + 1; bad = bad + 1; if (errs[448] <= 4) $display("  mismatch co[448] node 885 at sample %0d", samples); end
        if (keep && co[449] !== (bytes[111] >> 0 & 1)) begin errs[449] = errs[449] + 1; bad = bad + 1; if (errs[449] <= 4) $display("  mismatch co[449] node 888 at sample %0d", samples); end
        if (keep && co[450] !== (bytes[111] >> 1 & 1)) begin errs[450] = errs[450] + 1; bad = bad + 1; if (errs[450] <= 4) $display("  mismatch co[450] node 889 at sample %0d", samples); end
        if (keep && co[451] !== (bytes[111] >> 2 & 1)) begin errs[451] = errs[451] + 1; bad = bad + 1; if (errs[451] <= 4) $display("  mismatch co[451] node 890 at sample %0d", samples); end
        if (keep && co[452] !== (bytes[111] >> 7 & 1)) begin errs[452] = errs[452] + 1; bad = bad + 1; if (errs[452] <= 4) $display("  mismatch co[452] node 895 at sample %0d", samples); end
        if (keep && co[453] !== (bytes[112] >> 0 & 1)) begin errs[453] = errs[453] + 1; bad = bad + 1; if (errs[453] <= 4) $display("  mismatch co[453] node 896 at sample %0d", samples); end
        if (keep && co[454] !== (bytes[112] >> 5 & 1)) begin errs[454] = errs[454] + 1; bad = bad + 1; if (errs[454] <= 4) $display("  mismatch co[454] node 901 at sample %0d", samples); end
        if (keep && co[455] !== (bytes[113] >> 0 & 1)) begin errs[455] = errs[455] + 1; bad = bad + 1; if (errs[455] <= 4) $display("  mismatch co[455] node 904 at sample %0d", samples); end
        if (keep && co[456] !== (bytes[113] >> 1 & 1)) begin errs[456] = errs[456] + 1; bad = bad + 1; if (errs[456] <= 4) $display("  mismatch co[456] node 905 at sample %0d", samples); end
        if (keep && co[457] !== (bytes[113] >> 2 & 1)) begin errs[457] = errs[457] + 1; bad = bad + 1; if (errs[457] <= 4) $display("  mismatch co[457] node 906 at sample %0d", samples); end
        if (keep && co[458] !== (bytes[113] >> 5 & 1)) begin errs[458] = errs[458] + 1; bad = bad + 1; if (errs[458] <= 4) $display("  mismatch co[458] node 909 at sample %0d", samples); end
        if (keep && co[459] !== (bytes[113] >> 6 & 1)) begin errs[459] = errs[459] + 1; bad = bad + 1; if (errs[459] <= 4) $display("  mismatch co[459] node 910 at sample %0d", samples); end
        if (keep && co[460] !== (bytes[114] >> 1 & 1)) begin errs[460] = errs[460] + 1; bad = bad + 1; if (errs[460] <= 4) $display("  mismatch co[460] node 913 at sample %0d", samples); end
        if (keep && co[461] !== (bytes[114] >> 4 & 1)) begin errs[461] = errs[461] + 1; bad = bad + 1; if (errs[461] <= 4) $display("  mismatch co[461] node 916 at sample %0d", samples); end
        if (keep && co[462] !== (bytes[114] >> 5 & 1)) begin errs[462] = errs[462] + 1; bad = bad + 1; if (errs[462] <= 4) $display("  mismatch co[462] node 917 at sample %0d", samples); end
        if (keep && co[463] !== (bytes[114] >> 6 & 1)) begin errs[463] = errs[463] + 1; bad = bad + 1; if (errs[463] <= 4) $display("  mismatch co[463] node 918 at sample %0d", samples); end
        if (keep && co[464] !== (bytes[114] >> 7 & 1)) begin errs[464] = errs[464] + 1; bad = bad + 1; if (errs[464] <= 4) $display("  mismatch co[464] node 919 at sample %0d", samples); end
        if (keep && co[465] !== (bytes[115] >> 0 & 1)) begin errs[465] = errs[465] + 1; bad = bad + 1; if (errs[465] <= 4) $display("  mismatch co[465] node 920 at sample %0d", samples); end
        if (keep && co[466] !== (bytes[115] >> 3 & 1)) begin errs[466] = errs[466] + 1; bad = bad + 1; if (errs[466] <= 4) $display("  mismatch co[466] node 923 at sample %0d", samples); end
        if (keep && co[467] !== (bytes[115] >> 5 & 1)) begin errs[467] = errs[467] + 1; bad = bad + 1; if (errs[467] <= 4) $display("  mismatch co[467] node 925 at sample %0d", samples); end
        if (keep && co[468] !== (bytes[115] >> 6 & 1)) begin errs[468] = errs[468] + 1; bad = bad + 1; if (errs[468] <= 4) $display("  mismatch co[468] node 926 at sample %0d", samples); end
        if (keep && co[469] !== (bytes[116] >> 0 & 1)) begin errs[469] = errs[469] + 1; bad = bad + 1; if (errs[469] <= 4) $display("  mismatch co[469] node 928 at sample %0d", samples); end
        if (keep && co[470] !== (bytes[116] >> 2 & 1)) begin errs[470] = errs[470] + 1; bad = bad + 1; if (errs[470] <= 4) $display("  mismatch co[470] node 930 at sample %0d", samples); end
        if (keep && co[471] !== (bytes[116] >> 3 & 1)) begin errs[471] = errs[471] + 1; bad = bad + 1; if (errs[471] <= 4) $display("  mismatch co[471] node 931 at sample %0d", samples); end
        if (keep && co[472] !== (bytes[116] >> 4 & 1)) begin errs[472] = errs[472] + 1; bad = bad + 1; if (errs[472] <= 4) $display("  mismatch co[472] node 932 at sample %0d", samples); end
        if (keep && co[473] !== (bytes[116] >> 5 & 1)) begin errs[473] = errs[473] + 1; bad = bad + 1; if (errs[473] <= 4) $display("  mismatch co[473] node 933 at sample %0d", samples); end
        if (keep && co[474] !== (bytes[116] >> 6 & 1)) begin errs[474] = errs[474] + 1; bad = bad + 1; if (errs[474] <= 4) $display("  mismatch co[474] node 934 at sample %0d", samples); end
        if (keep && co[475] !== (bytes[117] >> 0 & 1)) begin errs[475] = errs[475] + 1; bad = bad + 1; if (errs[475] <= 4) $display("  mismatch co[475] node 936 at sample %0d", samples); end
        if (keep && co[476] !== (bytes[117] >> 1 & 1)) begin errs[476] = errs[476] + 1; bad = bad + 1; if (errs[476] <= 4) $display("  mismatch co[476] node 937 at sample %0d", samples); end
        if (keep && co[477] !== (bytes[117] >> 2 & 1)) begin errs[477] = errs[477] + 1; bad = bad + 1; if (errs[477] <= 4) $display("  mismatch co[477] node 938 at sample %0d", samples); end
        if (keep && co[478] !== (bytes[118] >> 0 & 1)) begin errs[478] = errs[478] + 1; bad = bad + 1; if (errs[478] <= 4) $display("  mismatch co[478] node 944 at sample %0d", samples); end
        if (keep && co[479] !== (bytes[118] >> 2 & 1)) begin errs[479] = errs[479] + 1; bad = bad + 1; if (errs[479] <= 4) $display("  mismatch co[479] node 946 at sample %0d", samples); end
        if (keep && co[480] !== (bytes[118] >> 3 & 1)) begin errs[480] = errs[480] + 1; bad = bad + 1; if (errs[480] <= 4) $display("  mismatch co[480] node 947 at sample %0d", samples); end
        if (keep && co[481] !== (bytes[118] >> 6 & 1)) begin errs[481] = errs[481] + 1; bad = bad + 1; if (errs[481] <= 4) $display("  mismatch co[481] node 950 at sample %0d", samples); end
        if (keep && co[482] !== (bytes[118] >> 7 & 1)) begin errs[482] = errs[482] + 1; bad = bad + 1; if (errs[482] <= 4) $display("  mismatch co[482] node 951 at sample %0d", samples); end
        if (keep && co[483] !== (bytes[119] >> 0 & 1)) begin errs[483] = errs[483] + 1; bad = bad + 1; if (errs[483] <= 4) $display("  mismatch co[483] node 952 at sample %0d", samples); end
        if (keep && co[484] !== (bytes[119] >> 2 & 1)) begin errs[484] = errs[484] + 1; bad = bad + 1; if (errs[484] <= 4) $display("  mismatch co[484] node 954 at sample %0d", samples); end
        if (keep && co[485] !== (bytes[119] >> 4 & 1)) begin errs[485] = errs[485] + 1; bad = bad + 1; if (errs[485] <= 4) $display("  mismatch co[485] node 956 at sample %0d", samples); end
        if (keep && co[486] !== (bytes[119] >> 6 & 1)) begin errs[486] = errs[486] + 1; bad = bad + 1; if (errs[486] <= 4) $display("  mismatch co[486] node 958 at sample %0d", samples); end
        if (keep && co[487] !== (bytes[119] >> 7 & 1)) begin errs[487] = errs[487] + 1; bad = bad + 1; if (errs[487] <= 4) $display("  mismatch co[487] node 959 at sample %0d", samples); end
        if (keep && co[488] !== (bytes[120] >> 1 & 1)) begin errs[488] = errs[488] + 1; bad = bad + 1; if (errs[488] <= 4) $display("  mismatch co[488] node 961 at sample %0d", samples); end
        if (keep && co[489] !== (bytes[120] >> 2 & 1)) begin errs[489] = errs[489] + 1; bad = bad + 1; if (errs[489] <= 4) $display("  mismatch co[489] node 962 at sample %0d", samples); end
        if (keep && co[490] !== (bytes[120] >> 4 & 1)) begin errs[490] = errs[490] + 1; bad = bad + 1; if (errs[490] <= 4) $display("  mismatch co[490] node 964 at sample %0d", samples); end
        if (keep && co[491] !== (bytes[120] >> 6 & 1)) begin errs[491] = errs[491] + 1; bad = bad + 1; if (errs[491] <= 4) $display("  mismatch co[491] node 966 at sample %0d", samples); end
        if (keep && co[492] !== (bytes[120] >> 7 & 1)) begin errs[492] = errs[492] + 1; bad = bad + 1; if (errs[492] <= 4) $display("  mismatch co[492] node 967 at sample %0d", samples); end
        if (keep && co[493] !== (bytes[121] >> 1 & 1)) begin errs[493] = errs[493] + 1; bad = bad + 1; if (errs[493] <= 4) $display("  mismatch co[493] node 969 at sample %0d", samples); end
        if (keep && co[494] !== (bytes[121] >> 3 & 1)) begin errs[494] = errs[494] + 1; bad = bad + 1; if (errs[494] <= 4) $display("  mismatch co[494] node 971 at sample %0d", samples); end
        if (keep && co[495] !== (bytes[121] >> 5 & 1)) begin errs[495] = errs[495] + 1; bad = bad + 1; if (errs[495] <= 4) $display("  mismatch co[495] node 973 at sample %0d", samples); end
        if (keep && co[496] !== (bytes[121] >> 7 & 1)) begin errs[496] = errs[496] + 1; bad = bad + 1; if (errs[496] <= 4) $display("  mismatch co[496] node 975 at sample %0d", samples); end
        if (keep && co[497] !== (bytes[122] >> 3 & 1)) begin errs[497] = errs[497] + 1; bad = bad + 1; if (errs[497] <= 4) $display("  mismatch co[497] node 979 at sample %0d", samples); end
        if (keep && co[498] !== (bytes[122] >> 4 & 1)) begin errs[498] = errs[498] + 1; bad = bad + 1; if (errs[498] <= 4) $display("  mismatch co[498] node 980 at sample %0d", samples); end
        if (keep && co[499] !== (bytes[122] >> 5 & 1)) begin errs[499] = errs[499] + 1; bad = bad + 1; if (errs[499] <= 4) $display("  mismatch co[499] node 981 at sample %0d", samples); end
        if (keep && co[500] !== (bytes[122] >> 7 & 1)) begin errs[500] = errs[500] + 1; bad = bad + 1; if (errs[500] <= 4) $display("  mismatch co[500] node 983 at sample %0d", samples); end
        if (keep && co[501] !== (bytes[123] >> 1 & 1)) begin errs[501] = errs[501] + 1; bad = bad + 1; if (errs[501] <= 4) $display("  mismatch co[501] node 985 at sample %0d", samples); end
        if (keep && co[502] !== (bytes[123] >> 2 & 1)) begin errs[502] = errs[502] + 1; bad = bad + 1; if (errs[502] <= 4) $display("  mismatch co[502] node 986 at sample %0d", samples); end
        if (keep && co[503] !== (bytes[123] >> 3 & 1)) begin errs[503] = errs[503] + 1; bad = bad + 1; if (errs[503] <= 4) $display("  mismatch co[503] node 987 at sample %0d", samples); end
        if (keep && co[504] !== (bytes[123] >> 4 & 1)) begin errs[504] = errs[504] + 1; bad = bad + 1; if (errs[504] <= 4) $display("  mismatch co[504] node 988 at sample %0d", samples); end
        if (keep && co[505] !== (bytes[123] >> 6 & 1)) begin errs[505] = errs[505] + 1; bad = bad + 1; if (errs[505] <= 4) $display("  mismatch co[505] node 990 at sample %0d", samples); end
        if (keep && co[506] !== (bytes[124] >> 0 & 1)) begin errs[506] = errs[506] + 1; bad = bad + 1; if (errs[506] <= 4) $display("  mismatch co[506] node 992 at sample %0d", samples); end
        if (keep && co[507] !== (bytes[124] >> 3 & 1)) begin errs[507] = errs[507] + 1; bad = bad + 1; if (errs[507] <= 4) $display("  mismatch co[507] node 995 at sample %0d", samples); end
        if (keep && co[508] !== (bytes[124] >> 4 & 1)) begin errs[508] = errs[508] + 1; bad = bad + 1; if (errs[508] <= 4) $display("  mismatch co[508] node 996 at sample %0d", samples); end
        if (keep && co[509] !== (bytes[124] >> 5 & 1)) begin errs[509] = errs[509] + 1; bad = bad + 1; if (errs[509] <= 4) $display("  mismatch co[509] node 997 at sample %0d", samples); end
        if (keep && co[510] !== (bytes[125] >> 2 & 1)) begin errs[510] = errs[510] + 1; bad = bad + 1; if (errs[510] <= 4) $display("  mismatch co[510] node 1002 at sample %0d", samples); end
        if (keep && co[511] !== (bytes[125] >> 3 & 1)) begin errs[511] = errs[511] + 1; bad = bad + 1; if (errs[511] <= 4) $display("  mismatch co[511] node 1003 at sample %0d", samples); end
        if (keep && co[512] !== (bytes[125] >> 6 & 1)) begin errs[512] = errs[512] + 1; bad = bad + 1; if (errs[512] <= 4) $display("  mismatch co[512] node 1006 at sample %0d", samples); end
        if (keep && co[513] !== (bytes[125] >> 7 & 1)) begin errs[513] = errs[513] + 1; bad = bad + 1; if (errs[513] <= 4) $display("  mismatch co[513] node 1007 at sample %0d", samples); end
        if (keep && co[514] !== (bytes[126] >> 2 & 1)) begin errs[514] = errs[514] + 1; bad = bad + 1; if (errs[514] <= 4) $display("  mismatch co[514] node 1010 at sample %0d", samples); end
        if (keep && co[515] !== (bytes[127] >> 1 & 1)) begin errs[515] = errs[515] + 1; bad = bad + 1; if (errs[515] <= 4) $display("  mismatch co[515] node 1017 at sample %0d", samples); end
        if (keep && co[516] !== (bytes[127] >> 2 & 1)) begin errs[516] = errs[516] + 1; bad = bad + 1; if (errs[516] <= 4) $display("  mismatch co[516] node 1018 at sample %0d", samples); end
        if (keep && co[517] !== (bytes[127] >> 3 & 1)) begin errs[517] = errs[517] + 1; bad = bad + 1; if (errs[517] <= 4) $display("  mismatch co[517] node 1019 at sample %0d", samples); end
        if (keep && co[518] !== (bytes[127] >> 5 & 1)) begin errs[518] = errs[518] + 1; bad = bad + 1; if (errs[518] <= 4) $display("  mismatch co[518] node 1021 at sample %0d", samples); end
        if (keep && co[519] !== (bytes[127] >> 7 & 1)) begin errs[519] = errs[519] + 1; bad = bad + 1; if (errs[519] <= 4) $display("  mismatch co[519] node 1023 at sample %0d", samples); end
        if (keep && co[520] !== (bytes[128] >> 0 & 1)) begin errs[520] = errs[520] + 1; bad = bad + 1; if (errs[520] <= 4) $display("  mismatch co[520] node 1024 at sample %0d", samples); end
        if (keep && co[521] !== (bytes[128] >> 1 & 1)) begin errs[521] = errs[521] + 1; bad = bad + 1; if (errs[521] <= 4) $display("  mismatch co[521] node 1025 at sample %0d", samples); end
        if (keep && co[522] !== (bytes[128] >> 2 & 1)) begin errs[522] = errs[522] + 1; bad = bad + 1; if (errs[522] <= 4) $display("  mismatch co[522] node 1026 at sample %0d", samples); end
        if (keep && co[523] !== (bytes[128] >> 4 & 1)) begin errs[523] = errs[523] + 1; bad = bad + 1; if (errs[523] <= 4) $display("  mismatch co[523] node 1028 at sample %0d", samples); end
        if (keep && co[524] !== (bytes[128] >> 7 & 1)) begin errs[524] = errs[524] + 1; bad = bad + 1; if (errs[524] <= 4) $display("  mismatch co[524] node 1031 at sample %0d", samples); end
        if (keep && co[525] !== (bytes[129] >> 0 & 1)) begin errs[525] = errs[525] + 1; bad = bad + 1; if (errs[525] <= 4) $display("  mismatch co[525] node 1032 at sample %0d", samples); end
        if (keep && co[526] !== (bytes[129] >> 1 & 1)) begin errs[526] = errs[526] + 1; bad = bad + 1; if (errs[526] <= 4) $display("  mismatch co[526] node 1033 at sample %0d", samples); end
        if (keep && co[527] !== (bytes[129] >> 2 & 1)) begin errs[527] = errs[527] + 1; bad = bad + 1; if (errs[527] <= 4) $display("  mismatch co[527] node 1034 at sample %0d", samples); end
        if (keep && co[528] !== (bytes[129] >> 3 & 1)) begin errs[528] = errs[528] + 1; bad = bad + 1; if (errs[528] <= 4) $display("  mismatch co[528] node 1035 at sample %0d", samples); end
        if (keep && co[529] !== (bytes[129] >> 5 & 1)) begin errs[529] = errs[529] + 1; bad = bad + 1; if (errs[529] <= 4) $display("  mismatch co[529] node 1037 at sample %0d", samples); end
        if (keep && co[530] !== (bytes[129] >> 6 & 1)) begin errs[530] = errs[530] + 1; bad = bad + 1; if (errs[530] <= 4) $display("  mismatch co[530] node 1038 at sample %0d", samples); end
        if (keep && co[531] !== (bytes[129] >> 7 & 1)) begin errs[531] = errs[531] + 1; bad = bad + 1; if (errs[531] <= 4) $display("  mismatch co[531] node 1039 at sample %0d", samples); end
        if (keep && co[532] !== (bytes[130] >> 2 & 1)) begin errs[532] = errs[532] + 1; bad = bad + 1; if (errs[532] <= 4) $display("  mismatch co[532] node 1042 at sample %0d", samples); end
        if (keep && co[533] !== (bytes[130] >> 3 & 1)) begin errs[533] = errs[533] + 1; bad = bad + 1; if (errs[533] <= 4) $display("  mismatch co[533] node 1043 at sample %0d", samples); end
        if (keep && co[534] !== (bytes[130] >> 4 & 1)) begin errs[534] = errs[534] + 1; bad = bad + 1; if (errs[534] <= 4) $display("  mismatch co[534] node 1044 at sample %0d", samples); end
        if (keep && co[535] !== (bytes[130] >> 5 & 1)) begin errs[535] = errs[535] + 1; bad = bad + 1; if (errs[535] <= 4) $display("  mismatch co[535] node 1045 at sample %0d", samples); end
        if (keep && co[536] !== (bytes[130] >> 7 & 1)) begin errs[536] = errs[536] + 1; bad = bad + 1; if (errs[536] <= 4) $display("  mismatch co[536] node 1047 at sample %0d", samples); end
        if (keep && co[537] !== (bytes[131] >> 0 & 1)) begin errs[537] = errs[537] + 1; bad = bad + 1; if (errs[537] <= 4) $display("  mismatch co[537] node 1048 at sample %0d", samples); end
        if (keep && co[538] !== (bytes[131] >> 2 & 1)) begin errs[538] = errs[538] + 1; bad = bad + 1; if (errs[538] <= 4) $display("  mismatch co[538] node 1050 at sample %0d", samples); end
        if (keep && co[539] !== (bytes[131] >> 4 & 1)) begin errs[539] = errs[539] + 1; bad = bad + 1; if (errs[539] <= 4) $display("  mismatch co[539] node 1052 at sample %0d", samples); end
        if (keep && co[540] !== (bytes[131] >> 6 & 1)) begin errs[540] = errs[540] + 1; bad = bad + 1; if (errs[540] <= 4) $display("  mismatch co[540] node 1054 at sample %0d", samples); end
        if (keep && co[541] !== (bytes[131] >> 7 & 1)) begin errs[541] = errs[541] + 1; bad = bad + 1; if (errs[541] <= 4) $display("  mismatch co[541] node 1055 at sample %0d", samples); end
        if (keep && co[542] !== (bytes[132] >> 0 & 1)) begin errs[542] = errs[542] + 1; bad = bad + 1; if (errs[542] <= 4) $display("  mismatch co[542] node 1056 at sample %0d", samples); end
        if (keep && co[543] !== (bytes[132] >> 1 & 1)) begin errs[543] = errs[543] + 1; bad = bad + 1; if (errs[543] <= 4) $display("  mismatch co[543] node 1057 at sample %0d", samples); end
        if (keep && co[544] !== (bytes[133] >> 1 & 1)) begin errs[544] = errs[544] + 1; bad = bad + 1; if (errs[544] <= 4) $display("  mismatch co[544] node 1065 at sample %0d", samples); end
        if (keep && co[545] !== (bytes[133] >> 3 & 1)) begin errs[545] = errs[545] + 1; bad = bad + 1; if (errs[545] <= 4) $display("  mismatch co[545] node 1067 at sample %0d", samples); end
        if (keep && co[546] !== (bytes[133] >> 5 & 1)) begin errs[546] = errs[546] + 1; bad = bad + 1; if (errs[546] <= 4) $display("  mismatch co[546] node 1069 at sample %0d", samples); end
        if (keep && co[547] !== (bytes[133] >> 6 & 1)) begin errs[547] = errs[547] + 1; bad = bad + 1; if (errs[547] <= 4) $display("  mismatch co[547] node 1070 at sample %0d", samples); end
        if (keep && co[548] !== (bytes[134] >> 1 & 1)) begin errs[548] = errs[548] + 1; bad = bad + 1; if (errs[548] <= 4) $display("  mismatch co[548] node 1073 at sample %0d", samples); end
        if (keep && co[549] !== (bytes[134] >> 2 & 1)) begin errs[549] = errs[549] + 1; bad = bad + 1; if (errs[549] <= 4) $display("  mismatch co[549] node 1074 at sample %0d", samples); end
        if (keep && co[550] !== (bytes[134] >> 3 & 1)) begin errs[550] = errs[550] + 1; bad = bad + 1; if (errs[550] <= 4) $display("  mismatch co[550] node 1075 at sample %0d", samples); end
        if (keep && co[551] !== (bytes[134] >> 5 & 1)) begin errs[551] = errs[551] + 1; bad = bad + 1; if (errs[551] <= 4) $display("  mismatch co[551] node 1077 at sample %0d", samples); end
        if (keep && co[552] !== (bytes[134] >> 7 & 1)) begin errs[552] = errs[552] + 1; bad = bad + 1; if (errs[552] <= 4) $display("  mismatch co[552] node 1079 at sample %0d", samples); end
        if (keep && co[553] !== (bytes[135] >> 1 & 1)) begin errs[553] = errs[553] + 1; bad = bad + 1; if (errs[553] <= 4) $display("  mismatch co[553] node 1081 at sample %0d", samples); end
        if (keep && co[554] !== (bytes[135] >> 2 & 1)) begin errs[554] = errs[554] + 1; bad = bad + 1; if (errs[554] <= 4) $display("  mismatch co[554] node 1082 at sample %0d", samples); end
        if (keep && co[555] !== (bytes[135] >> 3 & 1)) begin errs[555] = errs[555] + 1; bad = bad + 1; if (errs[555] <= 4) $display("  mismatch co[555] node 1083 at sample %0d", samples); end
        if (keep && co[556] !== (bytes[135] >> 5 & 1)) begin errs[556] = errs[556] + 1; bad = bad + 1; if (errs[556] <= 4) $display("  mismatch co[556] node 1085 at sample %0d", samples); end
        if (keep && co[557] !== (bytes[135] >> 6 & 1)) begin errs[557] = errs[557] + 1; bad = bad + 1; if (errs[557] <= 4) $display("  mismatch co[557] node 1086 at sample %0d", samples); end
        if (keep && co[558] !== (bytes[135] >> 7 & 1)) begin errs[558] = errs[558] + 1; bad = bad + 1; if (errs[558] <= 4) $display("  mismatch co[558] node 1087 at sample %0d", samples); end
        if (keep && co[559] !== (bytes[136] >> 0 & 1)) begin errs[559] = errs[559] + 1; bad = bad + 1; if (errs[559] <= 4) $display("  mismatch co[559] node 1088 at sample %0d", samples); end
        if (keep && co[560] !== (bytes[136] >> 1 & 1)) begin errs[560] = errs[560] + 1; bad = bad + 1; if (errs[560] <= 4) $display("  mismatch co[560] node 1089 at sample %0d", samples); end
        if (keep && co[561] !== (bytes[136] >> 2 & 1)) begin errs[561] = errs[561] + 1; bad = bad + 1; if (errs[561] <= 4) $display("  mismatch co[561] node 1090 at sample %0d", samples); end
        if (keep && co[562] !== (bytes[136] >> 3 & 1)) begin errs[562] = errs[562] + 1; bad = bad + 1; if (errs[562] <= 4) $display("  mismatch co[562] node 1091 at sample %0d", samples); end
        if (keep && co[563] !== (bytes[136] >> 5 & 1)) begin errs[563] = errs[563] + 1; bad = bad + 1; if (errs[563] <= 4) $display("  mismatch co[563] node 1093 at sample %0d", samples); end
        if (keep && co[564] !== (bytes[137] >> 0 & 1)) begin errs[564] = errs[564] + 1; bad = bad + 1; if (errs[564] <= 4) $display("  mismatch co[564] node 1096 at sample %0d", samples); end
        if (keep && co[565] !== (bytes[137] >> 1 & 1)) begin errs[565] = errs[565] + 1; bad = bad + 1; if (errs[565] <= 4) $display("  mismatch co[565] node 1097 at sample %0d", samples); end
        if (keep && co[566] !== (bytes[137] >> 3 & 1)) begin errs[566] = errs[566] + 1; bad = bad + 1; if (errs[566] <= 4) $display("  mismatch co[566] node 1099 at sample %0d", samples); end
        if (keep && co[567] !== (bytes[137] >> 5 & 1)) begin errs[567] = errs[567] + 1; bad = bad + 1; if (errs[567] <= 4) $display("  mismatch co[567] node 1101 at sample %0d", samples); end
        if (keep && co[568] !== (bytes[138] >> 2 & 1)) begin errs[568] = errs[568] + 1; bad = bad + 1; if (errs[568] <= 4) $display("  mismatch co[568] node 1106 at sample %0d", samples); end
        if (keep && co[569] !== (bytes[138] >> 3 & 1)) begin errs[569] = errs[569] + 1; bad = bad + 1; if (errs[569] <= 4) $display("  mismatch co[569] node 1107 at sample %0d", samples); end
        if (keep && co[570] !== (bytes[138] >> 5 & 1)) begin errs[570] = errs[570] + 1; bad = bad + 1; if (errs[570] <= 4) $display("  mismatch co[570] node 1109 at sample %0d", samples); end
        if (keep && co[571] !== (bytes[138] >> 6 & 1)) begin errs[571] = errs[571] + 1; bad = bad + 1; if (errs[571] <= 4) $display("  mismatch co[571] node 1110 at sample %0d", samples); end
        if (keep && co[572] !== (bytes[138] >> 7 & 1)) begin errs[572] = errs[572] + 1; bad = bad + 1; if (errs[572] <= 4) $display("  mismatch co[572] node 1111 at sample %0d", samples); end
        if (keep && co[573] !== (bytes[139] >> 0 & 1)) begin errs[573] = errs[573] + 1; bad = bad + 1; if (errs[573] <= 4) $display("  mismatch co[573] node 1112 at sample %0d", samples); end
        if (keep && co[574] !== (bytes[139] >> 2 & 1)) begin errs[574] = errs[574] + 1; bad = bad + 1; if (errs[574] <= 4) $display("  mismatch co[574] node 1114 at sample %0d", samples); end
        if (keep && co[575] !== (bytes[139] >> 3 & 1)) begin errs[575] = errs[575] + 1; bad = bad + 1; if (errs[575] <= 4) $display("  mismatch co[575] node 1115 at sample %0d", samples); end
        if (keep && co[576] !== (bytes[139] >> 5 & 1)) begin errs[576] = errs[576] + 1; bad = bad + 1; if (errs[576] <= 4) $display("  mismatch co[576] node 1117 at sample %0d", samples); end
        if (keep && co[577] !== (bytes[140] >> 0 & 1)) begin errs[577] = errs[577] + 1; bad = bad + 1; if (errs[577] <= 4) $display("  mismatch co[577] node 1120 at sample %0d", samples); end
        if (keep && co[578] !== (bytes[140] >> 2 & 1)) begin errs[578] = errs[578] + 1; bad = bad + 1; if (errs[578] <= 4) $display("  mismatch co[578] node 1122 at sample %0d", samples); end
        if (keep && co[579] !== (bytes[140] >> 5 & 1)) begin errs[579] = errs[579] + 1; bad = bad + 1; if (errs[579] <= 4) $display("  mismatch co[579] node 1125 at sample %0d", samples); end
        if (keep && co[580] !== (bytes[141] >> 1 & 1)) begin errs[580] = errs[580] + 1; bad = bad + 1; if (errs[580] <= 4) $display("  mismatch co[580] node 1129 at sample %0d", samples); end
        if (keep && co[581] !== (bytes[141] >> 2 & 1)) begin errs[581] = errs[581] + 1; bad = bad + 1; if (errs[581] <= 4) $display("  mismatch co[581] node 1130 at sample %0d", samples); end
        if (keep && co[582] !== (bytes[141] >> 5 & 1)) begin errs[582] = errs[582] + 1; bad = bad + 1; if (errs[582] <= 4) $display("  mismatch co[582] node 1133 at sample %0d", samples); end
        if (keep && co[583] !== (bytes[141] >> 6 & 1)) begin errs[583] = errs[583] + 1; bad = bad + 1; if (errs[583] <= 4) $display("  mismatch co[583] node 1134 at sample %0d", samples); end
        if (keep && co[584] !== (bytes[141] >> 7 & 1)) begin errs[584] = errs[584] + 1; bad = bad + 1; if (errs[584] <= 4) $display("  mismatch co[584] node 1135 at sample %0d", samples); end
        if (keep && co[585] !== (bytes[142] >> 1 & 1)) begin errs[585] = errs[585] + 1; bad = bad + 1; if (errs[585] <= 4) $display("  mismatch co[585] node 1137 at sample %0d", samples); end
        if (keep && co[586] !== (bytes[142] >> 2 & 1)) begin errs[586] = errs[586] + 1; bad = bad + 1; if (errs[586] <= 4) $display("  mismatch co[586] node 1138 at sample %0d", samples); end
        if (keep && co[587] !== (bytes[142] >> 5 & 1)) begin errs[587] = errs[587] + 1; bad = bad + 1; if (errs[587] <= 4) $display("  mismatch co[587] node 1141 at sample %0d", samples); end
        if (keep && co[588] !== (bytes[142] >> 7 & 1)) begin errs[588] = errs[588] + 1; bad = bad + 1; if (errs[588] <= 4) $display("  mismatch co[588] node 1143 at sample %0d", samples); end
        if (keep && co[589] !== (bytes[143] >> 0 & 1)) begin errs[589] = errs[589] + 1; bad = bad + 1; if (errs[589] <= 4) $display("  mismatch co[589] node 1144 at sample %0d", samples); end
        if (keep && co[590] !== (bytes[143] >> 1 & 1)) begin errs[590] = errs[590] + 1; bad = bad + 1; if (errs[590] <= 4) $display("  mismatch co[590] node 1145 at sample %0d", samples); end
        if (keep && co[591] !== (bytes[143] >> 2 & 1)) begin errs[591] = errs[591] + 1; bad = bad + 1; if (errs[591] <= 4) $display("  mismatch co[591] node 1146 at sample %0d", samples); end
        if (keep && co[592] !== (bytes[144] >> 1 & 1)) begin errs[592] = errs[592] + 1; bad = bad + 1; if (errs[592] <= 4) $display("  mismatch co[592] node 1153 at sample %0d", samples); end
        if (keep && co[593] !== (bytes[144] >> 2 & 1)) begin errs[593] = errs[593] + 1; bad = bad + 1; if (errs[593] <= 4) $display("  mismatch co[593] node 1154 at sample %0d", samples); end
        if (keep && co[594] !== (bytes[144] >> 3 & 1)) begin errs[594] = errs[594] + 1; bad = bad + 1; if (errs[594] <= 4) $display("  mismatch co[594] node 1155 at sample %0d", samples); end
        if (keep && co[595] !== (bytes[144] >> 5 & 1)) begin errs[595] = errs[595] + 1; bad = bad + 1; if (errs[595] <= 4) $display("  mismatch co[595] node 1157 at sample %0d", samples); end
        if (keep && co[596] !== (bytes[144] >> 7 & 1)) begin errs[596] = errs[596] + 1; bad = bad + 1; if (errs[596] <= 4) $display("  mismatch co[596] node 1159 at sample %0d", samples); end
        if (keep && co[597] !== (bytes[145] >> 4 & 1)) begin errs[597] = errs[597] + 1; bad = bad + 1; if (errs[597] <= 4) $display("  mismatch co[597] node 1164 at sample %0d", samples); end
        if (keep && co[598] !== (bytes[145] >> 5 & 1)) begin errs[598] = errs[598] + 1; bad = bad + 1; if (errs[598] <= 4) $display("  mismatch co[598] node 1165 at sample %0d", samples); end
        if (keep && co[599] !== (bytes[145] >> 6 & 1)) begin errs[599] = errs[599] + 1; bad = bad + 1; if (errs[599] <= 4) $display("  mismatch co[599] node 1166 at sample %0d", samples); end
        if (keep && co[600] !== (bytes[146] >> 0 & 1)) begin errs[600] = errs[600] + 1; bad = bad + 1; if (errs[600] <= 4) $display("  mismatch co[600] node 1168 at sample %0d", samples); end
        if (keep && co[601] !== (bytes[146] >> 2 & 1)) begin errs[601] = errs[601] + 1; bad = bad + 1; if (errs[601] <= 4) $display("  mismatch co[601] node 1170 at sample %0d", samples); end
        if (keep && co[602] !== (bytes[146] >> 5 & 1)) begin errs[602] = errs[602] + 1; bad = bad + 1; if (errs[602] <= 4) $display("  mismatch co[602] node 1173 at sample %0d", samples); end
        if (keep && co[603] !== (bytes[146] >> 6 & 1)) begin errs[603] = errs[603] + 1; bad = bad + 1; if (errs[603] <= 4) $display("  mismatch co[603] node 1174 at sample %0d", samples); end
        if (keep && co[604] !== (bytes[146] >> 7 & 1)) begin errs[604] = errs[604] + 1; bad = bad + 1; if (errs[604] <= 4) $display("  mismatch co[604] node 1175 at sample %0d", samples); end
        if (keep && co[605] !== (bytes[147] >> 2 & 1)) begin errs[605] = errs[605] + 1; bad = bad + 1; if (errs[605] <= 4) $display("  mismatch co[605] node 1178 at sample %0d", samples); end
        if (keep && co[606] !== (bytes[147] >> 3 & 1)) begin errs[606] = errs[606] + 1; bad = bad + 1; if (errs[606] <= 4) $display("  mismatch co[606] node 1179 at sample %0d", samples); end
        if (keep && co[607] !== (bytes[147] >> 4 & 1)) begin errs[607] = errs[607] + 1; bad = bad + 1; if (errs[607] <= 4) $display("  mismatch co[607] node 1180 at sample %0d", samples); end
        if (keep && co[608] !== (bytes[147] >> 5 & 1)) begin errs[608] = errs[608] + 1; bad = bad + 1; if (errs[608] <= 4) $display("  mismatch co[608] node 1181 at sample %0d", samples); end
        if (keep && co[609] !== (bytes[147] >> 6 & 1)) begin errs[609] = errs[609] + 1; bad = bad + 1; if (errs[609] <= 4) $display("  mismatch co[609] node 1182 at sample %0d", samples); end
        if (keep && co[610] !== (bytes[148] >> 0 & 1)) begin errs[610] = errs[610] + 1; bad = bad + 1; if (errs[610] <= 4) $display("  mismatch co[610] node 1184 at sample %0d", samples); end
        if (keep && co[611] !== (bytes[148] >> 1 & 1)) begin errs[611] = errs[611] + 1; bad = bad + 1; if (errs[611] <= 4) $display("  mismatch co[611] node 1185 at sample %0d", samples); end
        if (keep && co[612] !== (bytes[148] >> 3 & 1)) begin errs[612] = errs[612] + 1; bad = bad + 1; if (errs[612] <= 4) $display("  mismatch co[612] node 1187 at sample %0d", samples); end
        if (keep && co[613] !== (bytes[148] >> 6 & 1)) begin errs[613] = errs[613] + 1; bad = bad + 1; if (errs[613] <= 4) $display("  mismatch co[613] node 1190 at sample %0d", samples); end
        if (keep && co[614] !== (bytes[149] >> 0 & 1)) begin errs[614] = errs[614] + 1; bad = bad + 1; if (errs[614] <= 4) $display("  mismatch co[614] node 1192 at sample %0d", samples); end
        if (keep && co[615] !== (bytes[149] >> 1 & 1)) begin errs[615] = errs[615] + 1; bad = bad + 1; if (errs[615] <= 4) $display("  mismatch co[615] node 1193 at sample %0d", samples); end
        if (keep && co[616] !== (bytes[149] >> 2 & 1)) begin errs[616] = errs[616] + 1; bad = bad + 1; if (errs[616] <= 4) $display("  mismatch co[616] node 1194 at sample %0d", samples); end
        if (keep && co[617] !== (bytes[149] >> 3 & 1)) begin errs[617] = errs[617] + 1; bad = bad + 1; if (errs[617] <= 4) $display("  mismatch co[617] node 1195 at sample %0d", samples); end
        if (keep && co[618] !== (bytes[149] >> 4 & 1)) begin errs[618] = errs[618] + 1; bad = bad + 1; if (errs[618] <= 4) $display("  mismatch co[618] node 1196 at sample %0d", samples); end
        if (keep && co[619] !== (bytes[149] >> 7 & 1)) begin errs[619] = errs[619] + 1; bad = bad + 1; if (errs[619] <= 4) $display("  mismatch co[619] node 1199 at sample %0d", samples); end
        if (keep && co[620] !== (bytes[150] >> 0 & 1)) begin errs[620] = errs[620] + 1; bad = bad + 1; if (errs[620] <= 4) $display("  mismatch co[620] node 1200 at sample %0d", samples); end
        if (keep && co[621] !== (bytes[150] >> 2 & 1)) begin errs[621] = errs[621] + 1; bad = bad + 1; if (errs[621] <= 4) $display("  mismatch co[621] node 1202 at sample %0d", samples); end
        if (keep && co[622] !== (bytes[150] >> 4 & 1)) begin errs[622] = errs[622] + 1; bad = bad + 1; if (errs[622] <= 4) $display("  mismatch co[622] node 1204 at sample %0d", samples); end
        if (keep && co[623] !== (bytes[150] >> 5 & 1)) begin errs[623] = errs[623] + 1; bad = bad + 1; if (errs[623] <= 4) $display("  mismatch co[623] node 1205 at sample %0d", samples); end
        if (keep && co[624] !== (bytes[151] >> 1 & 1)) begin errs[624] = errs[624] + 1; bad = bad + 1; if (errs[624] <= 4) $display("  mismatch co[624] node 1209 at sample %0d", samples); end
        if (keep && co[625] !== (bytes[151] >> 2 & 1)) begin errs[625] = errs[625] + 1; bad = bad + 1; if (errs[625] <= 4) $display("  mismatch co[625] node 1210 at sample %0d", samples); end
        if (keep && co[626] !== (bytes[151] >> 3 & 1)) begin errs[626] = errs[626] + 1; bad = bad + 1; if (errs[626] <= 4) $display("  mismatch co[626] node 1211 at sample %0d", samples); end
        if (keep && co[627] !== (bytes[151] >> 5 & 1)) begin errs[627] = errs[627] + 1; bad = bad + 1; if (errs[627] <= 4) $display("  mismatch co[627] node 1213 at sample %0d", samples); end
        if (keep && co[628] !== (bytes[151] >> 6 & 1)) begin errs[628] = errs[628] + 1; bad = bad + 1; if (errs[628] <= 4) $display("  mismatch co[628] node 1214 at sample %0d", samples); end
        if (keep && co[629] !== (bytes[151] >> 7 & 1)) begin errs[629] = errs[629] + 1; bad = bad + 1; if (errs[629] <= 4) $display("  mismatch co[629] node 1215 at sample %0d", samples); end
        if (keep && co[630] !== (bytes[152] >> 1 & 1)) begin errs[630] = errs[630] + 1; bad = bad + 1; if (errs[630] <= 4) $display("  mismatch co[630] node 1217 at sample %0d", samples); end
        if (keep && co[631] !== (bytes[152] >> 2 & 1)) begin errs[631] = errs[631] + 1; bad = bad + 1; if (errs[631] <= 4) $display("  mismatch co[631] node 1218 at sample %0d", samples); end
        if (keep && co[632] !== (bytes[152] >> 3 & 1)) begin errs[632] = errs[632] + 1; bad = bad + 1; if (errs[632] <= 4) $display("  mismatch co[632] node 1219 at sample %0d", samples); end
        if (keep && co[633] !== (bytes[152] >> 4 & 1)) begin errs[633] = errs[633] + 1; bad = bad + 1; if (errs[633] <= 4) $display("  mismatch co[633] node 1220 at sample %0d", samples); end
        if (keep && co[634] !== (bytes[152] >> 6 & 1)) begin errs[634] = errs[634] + 1; bad = bad + 1; if (errs[634] <= 4) $display("  mismatch co[634] node 1222 at sample %0d", samples); end
        if (keep && co[635] !== (bytes[152] >> 7 & 1)) begin errs[635] = errs[635] + 1; bad = bad + 1; if (errs[635] <= 4) $display("  mismatch co[635] node 1223 at sample %0d", samples); end
        if (keep && co[636] !== (bytes[153] >> 0 & 1)) begin errs[636] = errs[636] + 1; bad = bad + 1; if (errs[636] <= 4) $display("  mismatch co[636] node 1224 at sample %0d", samples); end
        if (keep && co[637] !== (bytes[153] >> 1 & 1)) begin errs[637] = errs[637] + 1; bad = bad + 1; if (errs[637] <= 4) $display("  mismatch co[637] node 1225 at sample %0d", samples); end
        if (keep && co[638] !== (bytes[153] >> 2 & 1)) begin errs[638] = errs[638] + 1; bad = bad + 1; if (errs[638] <= 4) $display("  mismatch co[638] node 1226 at sample %0d", samples); end
        if (keep && co[639] !== (bytes[153] >> 3 & 1)) begin errs[639] = errs[639] + 1; bad = bad + 1; if (errs[639] <= 4) $display("  mismatch co[639] node 1227 at sample %0d", samples); end
        if (keep && co[640] !== (bytes[153] >> 4 & 1)) begin errs[640] = errs[640] + 1; bad = bad + 1; if (errs[640] <= 4) $display("  mismatch co[640] node 1228 at sample %0d", samples); end
        if (keep && co[641] !== (bytes[153] >> 5 & 1)) begin errs[641] = errs[641] + 1; bad = bad + 1; if (errs[641] <= 4) $display("  mismatch co[641] node 1229 at sample %0d", samples); end
        if (keep && co[642] !== (bytes[153] >> 6 & 1)) begin errs[642] = errs[642] + 1; bad = bad + 1; if (errs[642] <= 4) $display("  mismatch co[642] node 1230 at sample %0d", samples); end
        if (keep && co[643] !== (bytes[153] >> 7 & 1)) begin errs[643] = errs[643] + 1; bad = bad + 1; if (errs[643] <= 4) $display("  mismatch co[643] node 1231 at sample %0d", samples); end
        if (keep && co[644] !== (bytes[154] >> 0 & 1)) begin errs[644] = errs[644] + 1; bad = bad + 1; if (errs[644] <= 4) $display("  mismatch co[644] node 1232 at sample %0d", samples); end
        if (keep && co[645] !== (bytes[154] >> 1 & 1)) begin errs[645] = errs[645] + 1; bad = bad + 1; if (errs[645] <= 4) $display("  mismatch co[645] node 1233 at sample %0d", samples); end
        if (keep && co[646] !== (bytes[154] >> 4 & 1)) begin errs[646] = errs[646] + 1; bad = bad + 1; if (errs[646] <= 4) $display("  mismatch co[646] node 1236 at sample %0d", samples); end
        if (keep && co[647] !== (bytes[154] >> 6 & 1)) begin errs[647] = errs[647] + 1; bad = bad + 1; if (errs[647] <= 4) $display("  mismatch co[647] node 1238 at sample %0d", samples); end
        if (keep && co[648] !== (bytes[154] >> 7 & 1)) begin errs[648] = errs[648] + 1; bad = bad + 1; if (errs[648] <= 4) $display("  mismatch co[648] node 1239 at sample %0d", samples); end
        if (keep && co[649] !== (bytes[155] >> 0 & 1)) begin errs[649] = errs[649] + 1; bad = bad + 1; if (errs[649] <= 4) $display("  mismatch co[649] node 1240 at sample %0d", samples); end
        if (keep && co[650] !== (bytes[155] >> 1 & 1)) begin errs[650] = errs[650] + 1; bad = bad + 1; if (errs[650] <= 4) $display("  mismatch co[650] node 1241 at sample %0d", samples); end
        if (keep && co[651] !== (bytes[155] >> 3 & 1)) begin errs[651] = errs[651] + 1; bad = bad + 1; if (errs[651] <= 4) $display("  mismatch co[651] node 1243 at sample %0d", samples); end
        if (keep && co[652] !== (bytes[155] >> 4 & 1)) begin errs[652] = errs[652] + 1; bad = bad + 1; if (errs[652] <= 4) $display("  mismatch co[652] node 1244 at sample %0d", samples); end
        if (keep && co[653] !== (bytes[155] >> 5 & 1)) begin errs[653] = errs[653] + 1; bad = bad + 1; if (errs[653] <= 4) $display("  mismatch co[653] node 1245 at sample %0d", samples); end
        if (keep && co[654] !== (bytes[155] >> 6 & 1)) begin errs[654] = errs[654] + 1; bad = bad + 1; if (errs[654] <= 4) $display("  mismatch co[654] node 1246 at sample %0d", samples); end
        if (keep && co[655] !== (bytes[156] >> 2 & 1)) begin errs[655] = errs[655] + 1; bad = bad + 1; if (errs[655] <= 4) $display("  mismatch co[655] node 1250 at sample %0d", samples); end
        if (keep && co[656] !== (bytes[156] >> 5 & 1)) begin errs[656] = errs[656] + 1; bad = bad + 1; if (errs[656] <= 4) $display("  mismatch co[656] node 1253 at sample %0d", samples); end
        if (keep && co[657] !== (bytes[156] >> 7 & 1)) begin errs[657] = errs[657] + 1; bad = bad + 1; if (errs[657] <= 4) $display("  mismatch co[657] node 1255 at sample %0d", samples); end
        if (keep && co[658] !== (bytes[157] >> 0 & 1)) begin errs[658] = errs[658] + 1; bad = bad + 1; if (errs[658] <= 4) $display("  mismatch co[658] node 1256 at sample %0d", samples); end
        if (keep && co[659] !== (bytes[157] >> 1 & 1)) begin errs[659] = errs[659] + 1; bad = bad + 1; if (errs[659] <= 4) $display("  mismatch co[659] node 1257 at sample %0d", samples); end
        if (keep && co[660] !== (bytes[157] >> 2 & 1)) begin errs[660] = errs[660] + 1; bad = bad + 1; if (errs[660] <= 4) $display("  mismatch co[660] node 1258 at sample %0d", samples); end
        if (keep && co[661] !== (bytes[157] >> 3 & 1)) begin errs[661] = errs[661] + 1; bad = bad + 1; if (errs[661] <= 4) $display("  mismatch co[661] node 1259 at sample %0d", samples); end
        if (keep && co[662] !== (bytes[157] >> 4 & 1)) begin errs[662] = errs[662] + 1; bad = bad + 1; if (errs[662] <= 4) $display("  mismatch co[662] node 1260 at sample %0d", samples); end
        if (keep && co[663] !== (bytes[157] >> 6 & 1)) begin errs[663] = errs[663] + 1; bad = bad + 1; if (errs[663] <= 4) $display("  mismatch co[663] node 1262 at sample %0d", samples); end
        if (keep && co[664] !== (bytes[158] >> 1 & 1)) begin errs[664] = errs[664] + 1; bad = bad + 1; if (errs[664] <= 4) $display("  mismatch co[664] node 1265 at sample %0d", samples); end
        if (keep && co[665] !== (bytes[158] >> 4 & 1)) begin errs[665] = errs[665] + 1; bad = bad + 1; if (errs[665] <= 4) $display("  mismatch co[665] node 1268 at sample %0d", samples); end
        if (keep && co[666] !== (bytes[158] >> 6 & 1)) begin errs[666] = errs[666] + 1; bad = bad + 1; if (errs[666] <= 4) $display("  mismatch co[666] node 1270 at sample %0d", samples); end
        if (keep && co[667] !== (bytes[158] >> 7 & 1)) begin errs[667] = errs[667] + 1; bad = bad + 1; if (errs[667] <= 4) $display("  mismatch co[667] node 1271 at sample %0d", samples); end
        if (keep && co[668] !== (bytes[159] >> 1 & 1)) begin errs[668] = errs[668] + 1; bad = bad + 1; if (errs[668] <= 4) $display("  mismatch co[668] node 1273 at sample %0d", samples); end
        if (keep && co[669] !== (bytes[159] >> 3 & 1)) begin errs[669] = errs[669] + 1; bad = bad + 1; if (errs[669] <= 4) $display("  mismatch co[669] node 1275 at sample %0d", samples); end
        if (keep && co[670] !== (bytes[159] >> 5 & 1)) begin errs[670] = errs[670] + 1; bad = bad + 1; if (errs[670] <= 4) $display("  mismatch co[670] node 1277 at sample %0d", samples); end
        if (keep && co[671] !== (bytes[160] >> 1 & 1)) begin errs[671] = errs[671] + 1; bad = bad + 1; if (errs[671] <= 4) $display("  mismatch co[671] node 1281 at sample %0d", samples); end
        if (keep && co[672] !== (bytes[160] >> 5 & 1)) begin errs[672] = errs[672] + 1; bad = bad + 1; if (errs[672] <= 4) $display("  mismatch co[672] node 1285 at sample %0d", samples); end
        if (keep && co[673] !== (bytes[160] >> 6 & 1)) begin errs[673] = errs[673] + 1; bad = bad + 1; if (errs[673] <= 4) $display("  mismatch co[673] node 1286 at sample %0d", samples); end
        if (keep && co[674] !== (bytes[161] >> 1 & 1)) begin errs[674] = errs[674] + 1; bad = bad + 1; if (errs[674] <= 4) $display("  mismatch co[674] node 1289 at sample %0d", samples); end
        if (keep && co[675] !== (bytes[161] >> 2 & 1)) begin errs[675] = errs[675] + 1; bad = bad + 1; if (errs[675] <= 4) $display("  mismatch co[675] node 1290 at sample %0d", samples); end
        if (keep && co[676] !== (bytes[161] >> 4 & 1)) begin errs[676] = errs[676] + 1; bad = bad + 1; if (errs[676] <= 4) $display("  mismatch co[676] node 1292 at sample %0d", samples); end
        if (keep && co[677] !== (bytes[161] >> 5 & 1)) begin errs[677] = errs[677] + 1; bad = bad + 1; if (errs[677] <= 4) $display("  mismatch co[677] node 1293 at sample %0d", samples); end
        if (keep && co[678] !== (bytes[161] >> 6 & 1)) begin errs[678] = errs[678] + 1; bad = bad + 1; if (errs[678] <= 4) $display("  mismatch co[678] node 1294 at sample %0d", samples); end
        if (keep && co[679] !== (bytes[161] >> 7 & 1)) begin errs[679] = errs[679] + 1; bad = bad + 1; if (errs[679] <= 4) $display("  mismatch co[679] node 1295 at sample %0d", samples); end
        if (keep && co[680] !== (bytes[162] >> 7 & 1)) begin errs[680] = errs[680] + 1; bad = bad + 1; if (errs[680] <= 4) $display("  mismatch co[680] node 1303 at sample %0d", samples); end
        if (keep && co[681] !== (bytes[163] >> 0 & 1)) begin errs[681] = errs[681] + 1; bad = bad + 1; if (errs[681] <= 4) $display("  mismatch co[681] node 1304 at sample %0d", samples); end
        if (keep && co[682] !== (bytes[163] >> 1 & 1)) begin errs[682] = errs[682] + 1; bad = bad + 1; if (errs[682] <= 4) $display("  mismatch co[682] node 1305 at sample %0d", samples); end
        if (keep && co[683] !== (bytes[163] >> 4 & 1)) begin errs[683] = errs[683] + 1; bad = bad + 1; if (errs[683] <= 4) $display("  mismatch co[683] node 1308 at sample %0d", samples); end
        if (keep && co[684] !== (bytes[163] >> 5 & 1)) begin errs[684] = errs[684] + 1; bad = bad + 1; if (errs[684] <= 4) $display("  mismatch co[684] node 1309 at sample %0d", samples); end
        if (keep && co[685] !== (bytes[163] >> 7 & 1)) begin errs[685] = errs[685] + 1; bad = bad + 1; if (errs[685] <= 4) $display("  mismatch co[685] node 1311 at sample %0d", samples); end
        if (keep && co[686] !== (bytes[164] >> 0 & 1)) begin errs[686] = errs[686] + 1; bad = bad + 1; if (errs[686] <= 4) $display("  mismatch co[686] node 1312 at sample %0d", samples); end
        if (keep && co[687] !== (bytes[164] >> 1 & 1)) begin errs[687] = errs[687] + 1; bad = bad + 1; if (errs[687] <= 4) $display("  mismatch co[687] node 1313 at sample %0d", samples); end
        if (keep && co[688] !== (bytes[164] >> 2 & 1)) begin errs[688] = errs[688] + 1; bad = bad + 1; if (errs[688] <= 4) $display("  mismatch co[688] node 1314 at sample %0d", samples); end
        if (keep && co[689] !== (bytes[164] >> 3 & 1)) begin errs[689] = errs[689] + 1; bad = bad + 1; if (errs[689] <= 4) $display("  mismatch co[689] node 1315 at sample %0d", samples); end
        if (keep && co[690] !== (bytes[164] >> 4 & 1)) begin errs[690] = errs[690] + 1; bad = bad + 1; if (errs[690] <= 4) $display("  mismatch co[690] node 1316 at sample %0d", samples); end
        if (keep && co[691] !== (bytes[164] >> 7 & 1)) begin errs[691] = errs[691] + 1; bad = bad + 1; if (errs[691] <= 4) $display("  mismatch co[691] node 1319 at sample %0d", samples); end
        if (keep && co[692] !== (bytes[165] >> 0 & 1)) begin errs[692] = errs[692] + 1; bad = bad + 1; if (errs[692] <= 4) $display("  mismatch co[692] node 1320 at sample %0d", samples); end
        if (keep && co[693] !== (bytes[165] >> 3 & 1)) begin errs[693] = errs[693] + 1; bad = bad + 1; if (errs[693] <= 4) $display("  mismatch co[693] node 1323 at sample %0d", samples); end
        if (keep && co[694] !== (bytes[165] >> 4 & 1)) begin errs[694] = errs[694] + 1; bad = bad + 1; if (errs[694] <= 4) $display("  mismatch co[694] node 1324 at sample %0d", samples); end
        if (keep && co[695] !== (bytes[165] >> 7 & 1)) begin errs[695] = errs[695] + 1; bad = bad + 1; if (errs[695] <= 4) $display("  mismatch co[695] node 1327 at sample %0d", samples); end
        if (keep && co[696] !== (bytes[166] >> 0 & 1)) begin errs[696] = errs[696] + 1; bad = bad + 1; if (errs[696] <= 4) $display("  mismatch co[696] node 1328 at sample %0d", samples); end
        if (keep && co[697] !== (bytes[166] >> 1 & 1)) begin errs[697] = errs[697] + 1; bad = bad + 1; if (errs[697] <= 4) $display("  mismatch co[697] node 1329 at sample %0d", samples); end
        if (keep && co[698] !== (bytes[166] >> 6 & 1)) begin errs[698] = errs[698] + 1; bad = bad + 1; if (errs[698] <= 4) $display("  mismatch co[698] node 1334 at sample %0d", samples); end
        if (keep && co[699] !== (bytes[166] >> 7 & 1)) begin errs[699] = errs[699] + 1; bad = bad + 1; if (errs[699] <= 4) $display("  mismatch co[699] node 1335 at sample %0d", samples); end
        if (keep && co[700] !== (bytes[167] >> 1 & 1)) begin errs[700] = errs[700] + 1; bad = bad + 1; if (errs[700] <= 4) $display("  mismatch co[700] node 1337 at sample %0d", samples); end
        if (keep && co[701] !== (bytes[167] >> 3 & 1)) begin errs[701] = errs[701] + 1; bad = bad + 1; if (errs[701] <= 4) $display("  mismatch co[701] node 1339 at sample %0d", samples); end
        if (keep && co[702] !== (bytes[167] >> 6 & 1)) begin errs[702] = errs[702] + 1; bad = bad + 1; if (errs[702] <= 4) $display("  mismatch co[702] node 1342 at sample %0d", samples); end
        if (keep && co[703] !== (bytes[167] >> 7 & 1)) begin errs[703] = errs[703] + 1; bad = bad + 1; if (errs[703] <= 4) $display("  mismatch co[703] node 1343 at sample %0d", samples); end
        if (keep && co[704] !== (bytes[168] >> 1 & 1)) begin errs[704] = errs[704] + 1; bad = bad + 1; if (errs[704] <= 4) $display("  mismatch co[704] node 1345 at sample %0d", samples); end
        if (keep && co[705] !== (bytes[168] >> 2 & 1)) begin errs[705] = errs[705] + 1; bad = bad + 1; if (errs[705] <= 4) $display("  mismatch co[705] node 1346 at sample %0d", samples); end
        if (keep && co[706] !== (bytes[168] >> 3 & 1)) begin errs[706] = errs[706] + 1; bad = bad + 1; if (errs[706] <= 4) $display("  mismatch co[706] node 1347 at sample %0d", samples); end
        if (keep && co[707] !== (bytes[168] >> 6 & 1)) begin errs[707] = errs[707] + 1; bad = bad + 1; if (errs[707] <= 4) $display("  mismatch co[707] node 1350 at sample %0d", samples); end
        if (keep && co[708] !== (bytes[169] >> 0 & 1)) begin errs[708] = errs[708] + 1; bad = bad + 1; if (errs[708] <= 4) $display("  mismatch co[708] node 1352 at sample %0d", samples); end
        if (keep && co[709] !== (bytes[169] >> 3 & 1)) begin errs[709] = errs[709] + 1; bad = bad + 1; if (errs[709] <= 4) $display("  mismatch co[709] node 1355 at sample %0d", samples); end
        if (keep && co[710] !== (bytes[169] >> 4 & 1)) begin errs[710] = errs[710] + 1; bad = bad + 1; if (errs[710] <= 4) $display("  mismatch co[710] node 1356 at sample %0d", samples); end
        if (keep && co[711] !== (bytes[169] >> 5 & 1)) begin errs[711] = errs[711] + 1; bad = bad + 1; if (errs[711] <= 4) $display("  mismatch co[711] node 1357 at sample %0d", samples); end
        if (keep && co[712] !== (bytes[169] >> 6 & 1)) begin errs[712] = errs[712] + 1; bad = bad + 1; if (errs[712] <= 4) $display("  mismatch co[712] node 1358 at sample %0d", samples); end
        if (keep && co[713] !== (bytes[170] >> 4 & 1)) begin errs[713] = errs[713] + 1; bad = bad + 1; if (errs[713] <= 4) $display("  mismatch co[713] node 1364 at sample %0d", samples); end
        if (keep && co[714] !== (bytes[171] >> 0 & 1)) begin errs[714] = errs[714] + 1; bad = bad + 1; if (errs[714] <= 4) $display("  mismatch co[714] node 1368 at sample %0d", samples); end
        if (keep && co[715] !== (bytes[171] >> 1 & 1)) begin errs[715] = errs[715] + 1; bad = bad + 1; if (errs[715] <= 4) $display("  mismatch co[715] node 1369 at sample %0d", samples); end
        if (keep && co[716] !== (bytes[171] >> 3 & 1)) begin errs[716] = errs[716] + 1; bad = bad + 1; if (errs[716] <= 4) $display("  mismatch co[716] node 1371 at sample %0d", samples); end
        if (keep && co[717] !== (bytes[171] >> 4 & 1)) begin errs[717] = errs[717] + 1; bad = bad + 1; if (errs[717] <= 4) $display("  mismatch co[717] node 1372 at sample %0d", samples); end
        if (keep && co[718] !== (bytes[171] >> 6 & 1)) begin errs[718] = errs[718] + 1; bad = bad + 1; if (errs[718] <= 4) $display("  mismatch co[718] node 1374 at sample %0d", samples); end
        if (keep && co[719] !== (bytes[171] >> 7 & 1)) begin errs[719] = errs[719] + 1; bad = bad + 1; if (errs[719] <= 4) $display("  mismatch co[719] node 1375 at sample %0d", samples); end
        if (keep && co[720] !== (bytes[172] >> 0 & 1)) begin errs[720] = errs[720] + 1; bad = bad + 1; if (errs[720] <= 4) $display("  mismatch co[720] node 1376 at sample %0d", samples); end
        if (keep && co[721] !== (bytes[172] >> 1 & 1)) begin errs[721] = errs[721] + 1; bad = bad + 1; if (errs[721] <= 4) $display("  mismatch co[721] node 1377 at sample %0d", samples); end
        if (keep && co[722] !== (bytes[172] >> 3 & 1)) begin errs[722] = errs[722] + 1; bad = bad + 1; if (errs[722] <= 4) $display("  mismatch co[722] node 1379 at sample %0d", samples); end
        if (keep && co[723] !== (bytes[172] >> 4 & 1)) begin errs[723] = errs[723] + 1; bad = bad + 1; if (errs[723] <= 4) $display("  mismatch co[723] node 1380 at sample %0d", samples); end
        if (keep && co[724] !== (bytes[172] >> 5 & 1)) begin errs[724] = errs[724] + 1; bad = bad + 1; if (errs[724] <= 4) $display("  mismatch co[724] node 1381 at sample %0d", samples); end
        if (keep && co[725] !== (bytes[172] >> 6 & 1)) begin errs[725] = errs[725] + 1; bad = bad + 1; if (errs[725] <= 4) $display("  mismatch co[725] node 1382 at sample %0d", samples); end
        if (keep && co[726] !== (bytes[173] >> 0 & 1)) begin errs[726] = errs[726] + 1; bad = bad + 1; if (errs[726] <= 4) $display("  mismatch co[726] node 1384 at sample %0d", samples); end
        if (keep && co[727] !== (bytes[173] >> 1 & 1)) begin errs[727] = errs[727] + 1; bad = bad + 1; if (errs[727] <= 4) $display("  mismatch co[727] node 1385 at sample %0d", samples); end
        if (keep && co[728] !== (bytes[173] >> 2 & 1)) begin errs[728] = errs[728] + 1; bad = bad + 1; if (errs[728] <= 4) $display("  mismatch co[728] node 1386 at sample %0d", samples); end
        if (keep && co[729] !== (bytes[173] >> 7 & 1)) begin errs[729] = errs[729] + 1; bad = bad + 1; if (errs[729] <= 4) $display("  mismatch co[729] node 1391 at sample %0d", samples); end
        if (keep && co[730] !== (bytes[174] >> 0 & 1)) begin errs[730] = errs[730] + 1; bad = bad + 1; if (errs[730] <= 4) $display("  mismatch co[730] node 1392 at sample %0d", samples); end
        if (keep && co[731] !== (bytes[174] >> 2 & 1)) begin errs[731] = errs[731] + 1; bad = bad + 1; if (errs[731] <= 4) $display("  mismatch co[731] node 1394 at sample %0d", samples); end
        if (keep && co[732] !== (bytes[174] >> 4 & 1)) begin errs[732] = errs[732] + 1; bad = bad + 1; if (errs[732] <= 4) $display("  mismatch co[732] node 1396 at sample %0d", samples); end
        if (keep && co[733] !== (bytes[174] >> 7 & 1)) begin errs[733] = errs[733] + 1; bad = bad + 1; if (errs[733] <= 4) $display("  mismatch co[733] node 1399 at sample %0d", samples); end
        if (keep && co[734] !== (bytes[175] >> 0 & 1)) begin errs[734] = errs[734] + 1; bad = bad + 1; if (errs[734] <= 4) $display("  mismatch co[734] node 1400 at sample %0d", samples); end
        if (keep && co[735] !== (bytes[175] >> 1 & 1)) begin errs[735] = errs[735] + 1; bad = bad + 1; if (errs[735] <= 4) $display("  mismatch co[735] node 1401 at sample %0d", samples); end
        if (keep && co[736] !== (bytes[175] >> 2 & 1)) begin errs[736] = errs[736] + 1; bad = bad + 1; if (errs[736] <= 4) $display("  mismatch co[736] node 1402 at sample %0d", samples); end
        if (keep && co[737] !== (bytes[176] >> 0 & 1)) begin errs[737] = errs[737] + 1; bad = bad + 1; if (errs[737] <= 4) $display("  mismatch co[737] node 1408 at sample %0d", samples); end
        if (keep && co[738] !== (bytes[176] >> 2 & 1)) begin errs[738] = errs[738] + 1; bad = bad + 1; if (errs[738] <= 4) $display("  mismatch co[738] node 1410 at sample %0d", samples); end
        if (keep && co[739] !== (bytes[176] >> 4 & 1)) begin errs[739] = errs[739] + 1; bad = bad + 1; if (errs[739] <= 4) $display("  mismatch co[739] node 1412 at sample %0d", samples); end
        if (keep && co[740] !== (bytes[176] >> 5 & 1)) begin errs[740] = errs[740] + 1; bad = bad + 1; if (errs[740] <= 4) $display("  mismatch co[740] node 1413 at sample %0d", samples); end
        if (keep && co[741] !== (bytes[176] >> 7 & 1)) begin errs[741] = errs[741] + 1; bad = bad + 1; if (errs[741] <= 4) $display("  mismatch co[741] node 1415 at sample %0d", samples); end
        if (keep && co[742] !== (bytes[177] >> 0 & 1)) begin errs[742] = errs[742] + 1; bad = bad + 1; if (errs[742] <= 4) $display("  mismatch co[742] node 1416 at sample %0d", samples); end
        if (keep && co[743] !== (bytes[177] >> 3 & 1)) begin errs[743] = errs[743] + 1; bad = bad + 1; if (errs[743] <= 4) $display("  mismatch co[743] node 1419 at sample %0d", samples); end
        if (keep && co[744] !== (bytes[177] >> 4 & 1)) begin errs[744] = errs[744] + 1; bad = bad + 1; if (errs[744] <= 4) $display("  mismatch co[744] node 1420 at sample %0d", samples); end
        if (keep && co[745] !== (bytes[177] >> 7 & 1)) begin errs[745] = errs[745] + 1; bad = bad + 1; if (errs[745] <= 4) $display("  mismatch co[745] node 1423 at sample %0d", samples); end
        if (keep && co[746] !== (bytes[178] >> 1 & 1)) begin errs[746] = errs[746] + 1; bad = bad + 1; if (errs[746] <= 4) $display("  mismatch co[746] node 1425 at sample %0d", samples); end
        if (keep && co[747] !== (bytes[178] >> 3 & 1)) begin errs[747] = errs[747] + 1; bad = bad + 1; if (errs[747] <= 4) $display("  mismatch co[747] node 1427 at sample %0d", samples); end
        if (keep && co[748] !== (bytes[178] >> 4 & 1)) begin errs[748] = errs[748] + 1; bad = bad + 1; if (errs[748] <= 4) $display("  mismatch co[748] node 1428 at sample %0d", samples); end
        if (keep && co[749] !== (bytes[178] >> 5 & 1)) begin errs[749] = errs[749] + 1; bad = bad + 1; if (errs[749] <= 4) $display("  mismatch co[749] node 1429 at sample %0d", samples); end
        if (keep && co[750] !== (bytes[178] >> 6 & 1)) begin errs[750] = errs[750] + 1; bad = bad + 1; if (errs[750] <= 4) $display("  mismatch co[750] node 1430 at sample %0d", samples); end
        if (keep && co[751] !== (bytes[179] >> 1 & 1)) begin errs[751] = errs[751] + 1; bad = bad + 1; if (errs[751] <= 4) $display("  mismatch co[751] node 1433 at sample %0d", samples); end
        if (keep && co[752] !== (bytes[179] >> 2 & 1)) begin errs[752] = errs[752] + 1; bad = bad + 1; if (errs[752] <= 4) $display("  mismatch co[752] node 1434 at sample %0d", samples); end
        if (keep && co[753] !== (bytes[179] >> 7 & 1)) begin errs[753] = errs[753] + 1; bad = bad + 1; if (errs[753] <= 4) $display("  mismatch co[753] node 1439 at sample %0d", samples); end
        if (keep && co[754] !== (bytes[180] >> 0 & 1)) begin errs[754] = errs[754] + 1; bad = bad + 1; if (errs[754] <= 4) $display("  mismatch co[754] node 1440 at sample %0d", samples); end
        if (keep && co[755] !== (bytes[180] >> 1 & 1)) begin errs[755] = errs[755] + 1; bad = bad + 1; if (errs[755] <= 4) $display("  mismatch co[755] node 1441 at sample %0d", samples); end
        if (keep && co[756] !== (bytes[180] >> 6 & 1)) begin errs[756] = errs[756] + 1; bad = bad + 1; if (errs[756] <= 4) $display("  mismatch co[756] node 1446 at sample %0d", samples); end
        if (keep && co[757] !== (bytes[181] >> 0 & 1)) begin errs[757] = errs[757] + 1; bad = bad + 1; if (errs[757] <= 4) $display("  mismatch co[757] node 1448 at sample %0d", samples); end
        if (keep && co[758] !== (bytes[181] >> 1 & 1)) begin errs[758] = errs[758] + 1; bad = bad + 1; if (errs[758] <= 4) $display("  mismatch co[758] node 1449 at sample %0d", samples); end
        if (keep && co[759] !== (bytes[181] >> 5 & 1)) begin errs[759] = errs[759] + 1; bad = bad + 1; if (errs[759] <= 4) $display("  mismatch co[759] node 1453 at sample %0d", samples); end
        if (keep && co[760] !== (bytes[181] >> 7 & 1)) begin errs[760] = errs[760] + 1; bad = bad + 1; if (errs[760] <= 4) $display("  mismatch co[760] node 1455 at sample %0d", samples); end
        if (keep && co[761] !== (bytes[182] >> 1 & 1)) begin errs[761] = errs[761] + 1; bad = bad + 1; if (errs[761] <= 4) $display("  mismatch co[761] node 1457 at sample %0d", samples); end
        if (keep && co[762] !== (bytes[182] >> 4 & 1)) begin errs[762] = errs[762] + 1; bad = bad + 1; if (errs[762] <= 4) $display("  mismatch co[762] node 1460 at sample %0d", samples); end
        if (keep && co[763] !== (bytes[182] >> 6 & 1)) begin errs[763] = errs[763] + 1; bad = bad + 1; if (errs[763] <= 4) $display("  mismatch co[763] node 1462 at sample %0d", samples); end
        if (keep && co[764] !== (bytes[182] >> 7 & 1)) begin errs[764] = errs[764] + 1; bad = bad + 1; if (errs[764] <= 4) $display("  mismatch co[764] node 1463 at sample %0d", samples); end
        if (keep && co[765] !== (bytes[183] >> 0 & 1)) begin errs[765] = errs[765] + 1; bad = bad + 1; if (errs[765] <= 4) $display("  mismatch co[765] node 1464 at sample %0d", samples); end
        if (keep && co[766] !== (bytes[183] >> 1 & 1)) begin errs[766] = errs[766] + 1; bad = bad + 1; if (errs[766] <= 4) $display("  mismatch co[766] node 1465 at sample %0d", samples); end
        if (keep && co[767] !== (bytes[183] >> 2 & 1)) begin errs[767] = errs[767] + 1; bad = bad + 1; if (errs[767] <= 4) $display("  mismatch co[767] node 1466 at sample %0d", samples); end
        if (keep && co[768] !== (bytes[183] >> 7 & 1)) begin errs[768] = errs[768] + 1; bad = bad + 1; if (errs[768] <= 4) $display("  mismatch co[768] node 1471 at sample %0d", samples); end
        if (keep && co[769] !== (bytes[184] >> 2 & 1)) begin errs[769] = errs[769] + 1; bad = bad + 1; if (errs[769] <= 4) $display("  mismatch co[769] node 1474 at sample %0d", samples); end
        if (keep && co[770] !== (bytes[184] >> 4 & 1)) begin errs[770] = errs[770] + 1; bad = bad + 1; if (errs[770] <= 4) $display("  mismatch co[770] node 1476 at sample %0d", samples); end
        if (keep && co[771] !== (bytes[184] >> 6 & 1)) begin errs[771] = errs[771] + 1; bad = bad + 1; if (errs[771] <= 4) $display("  mismatch co[771] node 1478 at sample %0d", samples); end
        if (keep && co[772] !== (bytes[185] >> 1 & 1)) begin errs[772] = errs[772] + 1; bad = bad + 1; if (errs[772] <= 4) $display("  mismatch co[772] node 1481 at sample %0d", samples); end
        if (keep && co[773] !== (bytes[185] >> 2 & 1)) begin errs[773] = errs[773] + 1; bad = bad + 1; if (errs[773] <= 4) $display("  mismatch co[773] node 1482 at sample %0d", samples); end
        if (keep && co[774] !== (bytes[185] >> 4 & 1)) begin errs[774] = errs[774] + 1; bad = bad + 1; if (errs[774] <= 4) $display("  mismatch co[774] node 1484 at sample %0d", samples); end
        if (keep && co[775] !== (bytes[185] >> 6 & 1)) begin errs[775] = errs[775] + 1; bad = bad + 1; if (errs[775] <= 4) $display("  mismatch co[775] node 1486 at sample %0d", samples); end
        if (keep && co[776] !== (bytes[185] >> 7 & 1)) begin errs[776] = errs[776] + 1; bad = bad + 1; if (errs[776] <= 4) $display("  mismatch co[776] node 1487 at sample %0d", samples); end
        if (keep && co[777] !== (bytes[186] >> 0 & 1)) begin errs[777] = errs[777] + 1; bad = bad + 1; if (errs[777] <= 4) $display("  mismatch co[777] node 1488 at sample %0d", samples); end
        if (keep && co[778] !== (bytes[186] >> 4 & 1)) begin errs[778] = errs[778] + 1; bad = bad + 1; if (errs[778] <= 4) $display("  mismatch co[778] node 1492 at sample %0d", samples); end
        if (keep && co[779] !== (bytes[186] >> 7 & 1)) begin errs[779] = errs[779] + 1; bad = bad + 1; if (errs[779] <= 4) $display("  mismatch co[779] node 1495 at sample %0d", samples); end
        if (keep && co[780] !== (bytes[187] >> 1 & 1)) begin errs[780] = errs[780] + 1; bad = bad + 1; if (errs[780] <= 4) $display("  mismatch co[780] node 1497 at sample %0d", samples); end
        if (keep && co[781] !== (bytes[187] >> 3 & 1)) begin errs[781] = errs[781] + 1; bad = bad + 1; if (errs[781] <= 4) $display("  mismatch co[781] node 1499 at sample %0d", samples); end
        if (keep && co[782] !== (bytes[187] >> 4 & 1)) begin errs[782] = errs[782] + 1; bad = bad + 1; if (errs[782] <= 4) $display("  mismatch co[782] node 1500 at sample %0d", samples); end
        if (keep && co[783] !== (bytes[187] >> 6 & 1)) begin errs[783] = errs[783] + 1; bad = bad + 1; if (errs[783] <= 4) $display("  mismatch co[783] node 1502 at sample %0d", samples); end
        if (keep && co[784] !== (bytes[188] >> 0 & 1)) begin errs[784] = errs[784] + 1; bad = bad + 1; if (errs[784] <= 4) $display("  mismatch co[784] node 1504 at sample %0d", samples); end
        if (keep && co[785] !== (bytes[188] >> 2 & 1)) begin errs[785] = errs[785] + 1; bad = bad + 1; if (errs[785] <= 4) $display("  mismatch co[785] node 1506 at sample %0d", samples); end
        if (keep && co[786] !== (bytes[188] >> 7 & 1)) begin errs[786] = errs[786] + 1; bad = bad + 1; if (errs[786] <= 4) $display("  mismatch co[786] node 1511 at sample %0d", samples); end
        if (keep && co[787] !== (bytes[189] >> 0 & 1)) begin errs[787] = errs[787] + 1; bad = bad + 1; if (errs[787] <= 4) $display("  mismatch co[787] node 1512 at sample %0d", samples); end
        if (keep && co[788] !== (bytes[189] >> 5 & 1)) begin errs[788] = errs[788] + 1; bad = bad + 1; if (errs[788] <= 4) $display("  mismatch co[788] node 1517 at sample %0d", samples); end
        if (keep && co[789] !== (bytes[189] >> 6 & 1)) begin errs[789] = errs[789] + 1; bad = bad + 1; if (errs[789] <= 4) $display("  mismatch co[789] node 1518 at sample %0d", samples); end
        if (keep && co[790] !== (bytes[190] >> 0 & 1)) begin errs[790] = errs[790] + 1; bad = bad + 1; if (errs[790] <= 4) $display("  mismatch co[790] node 1520 at sample %0d", samples); end
        if (keep && co[791] !== (bytes[190] >> 1 & 1)) begin errs[791] = errs[791] + 1; bad = bad + 1; if (errs[791] <= 4) $display("  mismatch co[791] node 1521 at sample %0d", samples); end
        if (keep && co[792] !== (bytes[190] >> 3 & 1)) begin errs[792] = errs[792] + 1; bad = bad + 1; if (errs[792] <= 4) $display("  mismatch co[792] node 1523 at sample %0d", samples); end
        if (keep && co[793] !== (bytes[190] >> 4 & 1)) begin errs[793] = errs[793] + 1; bad = bad + 1; if (errs[793] <= 4) $display("  mismatch co[793] node 1524 at sample %0d", samples); end
        if (keep && co[794] !== (bytes[190] >> 6 & 1)) begin errs[794] = errs[794] + 1; bad = bad + 1; if (errs[794] <= 4) $display("  mismatch co[794] node 1526 at sample %0d", samples); end
        if (keep && co[795] !== (bytes[191] >> 6 & 1)) begin errs[795] = errs[795] + 1; bad = bad + 1; if (errs[795] <= 4) $display("  mismatch co[795] node 1534 at sample %0d", samples); end
        if (keep && co[796] !== (bytes[192] >> 4 & 1)) begin errs[796] = errs[796] + 1; bad = bad + 1; if (errs[796] <= 4) $display("  mismatch co[796] node 1540 at sample %0d", samples); end
        if (keep && co[797] !== (bytes[192] >> 5 & 1)) begin errs[797] = errs[797] + 1; bad = bad + 1; if (errs[797] <= 4) $display("  mismatch co[797] node 1541 at sample %0d", samples); end
        if (keep && co[798] !== (bytes[192] >> 6 & 1)) begin errs[798] = errs[798] + 1; bad = bad + 1; if (errs[798] <= 4) $display("  mismatch co[798] node 1542 at sample %0d", samples); end
        if (keep && co[799] !== (bytes[192] >> 7 & 1)) begin errs[799] = errs[799] + 1; bad = bad + 1; if (errs[799] <= 4) $display("  mismatch co[799] node 1543 at sample %0d", samples); end
        if (keep && co[800] !== (bytes[193] >> 0 & 1)) begin errs[800] = errs[800] + 1; bad = bad + 1; if (errs[800] <= 4) $display("  mismatch co[800] node 1544 at sample %0d", samples); end
        if (keep && co[801] !== (bytes[193] >> 5 & 1)) begin errs[801] = errs[801] + 1; bad = bad + 1; if (errs[801] <= 4) $display("  mismatch co[801] node 1549 at sample %0d", samples); end
        if (keep && co[802] !== (bytes[194] >> 0 & 1)) begin errs[802] = errs[802] + 1; bad = bad + 1; if (errs[802] <= 4) $display("  mismatch co[802] node 1552 at sample %0d", samples); end
        if (keep && co[803] !== (bytes[194] >> 5 & 1)) begin errs[803] = errs[803] + 1; bad = bad + 1; if (errs[803] <= 4) $display("  mismatch co[803] node 1557 at sample %0d", samples); end
        if (keep && co[804] !== (bytes[195] >> 0 & 1)) begin errs[804] = errs[804] + 1; bad = bad + 1; if (errs[804] <= 4) $display("  mismatch co[804] node 1560 at sample %0d", samples); end
        if (keep && co[805] !== (bytes[195] >> 1 & 1)) begin errs[805] = errs[805] + 1; bad = bad + 1; if (errs[805] <= 4) $display("  mismatch co[805] node 1561 at sample %0d", samples); end
        if (keep && co[806] !== (bytes[195] >> 2 & 1)) begin errs[806] = errs[806] + 1; bad = bad + 1; if (errs[806] <= 4) $display("  mismatch co[806] node 1562 at sample %0d", samples); end
        if (keep && co[807] !== (bytes[195] >> 6 & 1)) begin errs[807] = errs[807] + 1; bad = bad + 1; if (errs[807] <= 4) $display("  mismatch co[807] node 1566 at sample %0d", samples); end
        if (keep && co[808] !== (bytes[195] >> 7 & 1)) begin errs[808] = errs[808] + 1; bad = bad + 1; if (errs[808] <= 4) $display("  mismatch co[808] node 1567 at sample %0d", samples); end
        if (keep && co[809] !== (bytes[196] >> 1 & 1)) begin errs[809] = errs[809] + 1; bad = bad + 1; if (errs[809] <= 4) $display("  mismatch co[809] node 1569 at sample %0d", samples); end
        if (keep && co[810] !== (bytes[196] >> 3 & 1)) begin errs[810] = errs[810] + 1; bad = bad + 1; if (errs[810] <= 4) $display("  mismatch co[810] node 1571 at sample %0d", samples); end
        if (keep && co[811] !== (bytes[196] >> 5 & 1)) begin errs[811] = errs[811] + 1; bad = bad + 1; if (errs[811] <= 4) $display("  mismatch co[811] node 1573 at sample %0d", samples); end
        if (keep && co[812] !== (bytes[196] >> 7 & 1)) begin errs[812] = errs[812] + 1; bad = bad + 1; if (errs[812] <= 4) $display("  mismatch co[812] node 1575 at sample %0d", samples); end
        if (keep && co[813] !== (bytes[197] >> 0 & 1)) begin errs[813] = errs[813] + 1; bad = bad + 1; if (errs[813] <= 4) $display("  mismatch co[813] node 1576 at sample %0d", samples); end
        if (keep && co[814] !== (bytes[197] >> 2 & 1)) begin errs[814] = errs[814] + 1; bad = bad + 1; if (errs[814] <= 4) $display("  mismatch co[814] node 1578 at sample %0d", samples); end
        if (keep && co[815] !== (bytes[197] >> 4 & 1)) begin errs[815] = errs[815] + 1; bad = bad + 1; if (errs[815] <= 4) $display("  mismatch co[815] node 1580 at sample %0d", samples); end
        if (keep && co[816] !== (bytes[197] >> 6 & 1)) begin errs[816] = errs[816] + 1; bad = bad + 1; if (errs[816] <= 4) $display("  mismatch co[816] node 1582 at sample %0d", samples); end
        if (keep && co[817] !== (bytes[198] >> 1 & 1)) begin errs[817] = errs[817] + 1; bad = bad + 1; if (errs[817] <= 4) $display("  mismatch co[817] node 1585 at sample %0d", samples); end
        if (keep && co[818] !== (bytes[198] >> 2 & 1)) begin errs[818] = errs[818] + 1; bad = bad + 1; if (errs[818] <= 4) $display("  mismatch co[818] node 1586 at sample %0d", samples); end
        if (keep && co[819] !== (bytes[198] >> 3 & 1)) begin errs[819] = errs[819] + 1; bad = bad + 1; if (errs[819] <= 4) $display("  mismatch co[819] node 1587 at sample %0d", samples); end
        if (keep && co[820] !== (bytes[198] >> 4 & 1)) begin errs[820] = errs[820] + 1; bad = bad + 1; if (errs[820] <= 4) $display("  mismatch co[820] node 1588 at sample %0d", samples); end
        if (keep && co[821] !== (bytes[198] >> 5 & 1)) begin errs[821] = errs[821] + 1; bad = bad + 1; if (errs[821] <= 4) $display("  mismatch co[821] node 1589 at sample %0d", samples); end
        if (keep && co[822] !== (bytes[199] >> 1 & 1)) begin errs[822] = errs[822] + 1; bad = bad + 1; if (errs[822] <= 4) $display("  mismatch co[822] node 1593 at sample %0d", samples); end
        if (keep && co[823] !== (bytes[199] >> 2 & 1)) begin errs[823] = errs[823] + 1; bad = bad + 1; if (errs[823] <= 4) $display("  mismatch co[823] node 1594 at sample %0d", samples); end
        if (keep && co[824] !== (bytes[199] >> 3 & 1)) begin errs[824] = errs[824] + 1; bad = bad + 1; if (errs[824] <= 4) $display("  mismatch co[824] node 1595 at sample %0d", samples); end
        if (keep && co[825] !== (bytes[199] >> 4 & 1)) begin errs[825] = errs[825] + 1; bad = bad + 1; if (errs[825] <= 4) $display("  mismatch co[825] node 1596 at sample %0d", samples); end
        if (keep && co[826] !== (bytes[199] >> 7 & 1)) begin errs[826] = errs[826] + 1; bad = bad + 1; if (errs[826] <= 4) $display("  mismatch co[826] node 1599 at sample %0d", samples); end
        if (keep && co[827] !== (bytes[200] >> 0 & 1)) begin errs[827] = errs[827] + 1; bad = bad + 1; if (errs[827] <= 4) $display("  mismatch co[827] node 1600 at sample %0d", samples); end
        if (keep && co[828] !== (bytes[200] >> 1 & 1)) begin errs[828] = errs[828] + 1; bad = bad + 1; if (errs[828] <= 4) $display("  mismatch co[828] node 1601 at sample %0d", samples); end
        if (keep && co[829] !== (bytes[200] >> 5 & 1)) begin errs[829] = errs[829] + 1; bad = bad + 1; if (errs[829] <= 4) $display("  mismatch co[829] node 1605 at sample %0d", samples); end
        if (keep && co[830] !== (bytes[201] >> 2 & 1)) begin errs[830] = errs[830] + 1; bad = bad + 1; if (errs[830] <= 4) $display("  mismatch co[830] node 1610 at sample %0d", samples); end
        if (keep && co[831] !== (bytes[201] >> 4 & 1)) begin errs[831] = errs[831] + 1; bad = bad + 1; if (errs[831] <= 4) $display("  mismatch co[831] node 1612 at sample %0d", samples); end
        if (keep && co[832] !== (bytes[201] >> 5 & 1)) begin errs[832] = errs[832] + 1; bad = bad + 1; if (errs[832] <= 4) $display("  mismatch co[832] node 1613 at sample %0d", samples); end
        if (keep && co[833] !== (bytes[201] >> 6 & 1)) begin errs[833] = errs[833] + 1; bad = bad + 1; if (errs[833] <= 4) $display("  mismatch co[833] node 1614 at sample %0d", samples); end
        if (keep && co[834] !== (bytes[202] >> 3 & 1)) begin errs[834] = errs[834] + 1; bad = bad + 1; if (errs[834] <= 4) $display("  mismatch co[834] node 1619 at sample %0d", samples); end
        if (keep && co[835] !== (bytes[202] >> 6 & 1)) begin errs[835] = errs[835] + 1; bad = bad + 1; if (errs[835] <= 4) $display("  mismatch co[835] node 1622 at sample %0d", samples); end
        if (keep && co[836] !== (bytes[202] >> 7 & 1)) begin errs[836] = errs[836] + 1; bad = bad + 1; if (errs[836] <= 4) $display("  mismatch co[836] node 1623 at sample %0d", samples); end
        if (keep && co[837] !== (bytes[203] >> 2 & 1)) begin errs[837] = errs[837] + 1; bad = bad + 1; if (errs[837] <= 4) $display("  mismatch co[837] node 1626 at sample %0d", samples); end
        if (keep && co[838] !== (bytes[203] >> 5 & 1)) begin errs[838] = errs[838] + 1; bad = bad + 1; if (errs[838] <= 4) $display("  mismatch co[838] node 1629 at sample %0d", samples); end
        if (keep && co[839] !== (bytes[203] >> 7 & 1)) begin errs[839] = errs[839] + 1; bad = bad + 1; if (errs[839] <= 4) $display("  mismatch co[839] node 1631 at sample %0d", samples); end
        if (keep && co[840] !== (bytes[204] >> 2 & 1)) begin errs[840] = errs[840] + 1; bad = bad + 1; if (errs[840] <= 4) $display("  mismatch co[840] node 1634 at sample %0d", samples); end
        if (keep && co[841] !== (bytes[204] >> 3 & 1)) begin errs[841] = errs[841] + 1; bad = bad + 1; if (errs[841] <= 4) $display("  mismatch co[841] node 1635 at sample %0d", samples); end
        if (keep && co[842] !== (bytes[204] >> 6 & 1)) begin errs[842] = errs[842] + 1; bad = bad + 1; if (errs[842] <= 4) $display("  mismatch co[842] node 1638 at sample %0d", samples); end
        if (keep && co[843] !== (bytes[205] >> 0 & 1)) begin errs[843] = errs[843] + 1; bad = bad + 1; if (errs[843] <= 4) $display("  mismatch co[843] node 1640 at sample %0d", samples); end
        if (keep && co[844] !== (bytes[205] >> 1 & 1)) begin errs[844] = errs[844] + 1; bad = bad + 1; if (errs[844] <= 4) $display("  mismatch co[844] node 1641 at sample %0d", samples); end
        if (keep && co[845] !== (bytes[205] >> 2 & 1)) begin errs[845] = errs[845] + 1; bad = bad + 1; if (errs[845] <= 4) $display("  mismatch co[845] node 1642 at sample %0d", samples); end
        if (keep && co[846] !== (bytes[205] >> 3 & 1)) begin errs[846] = errs[846] + 1; bad = bad + 1; if (errs[846] <= 4) $display("  mismatch co[846] node 1643 at sample %0d", samples); end
        if (keep && co[847] !== (bytes[205] >> 6 & 1)) begin errs[847] = errs[847] + 1; bad = bad + 1; if (errs[847] <= 4) $display("  mismatch co[847] node 1646 at sample %0d", samples); end
        if (keep && co[848] !== (bytes[206] >> 1 & 1)) begin errs[848] = errs[848] + 1; bad = bad + 1; if (errs[848] <= 4) $display("  mismatch co[848] node 1649 at sample %0d", samples); end
        if (keep && co[849] !== (bytes[206] >> 2 & 1)) begin errs[849] = errs[849] + 1; bad = bad + 1; if (errs[849] <= 4) $display("  mismatch co[849] node 1650 at sample %0d", samples); end
        if (keep && co[850] !== (bytes[206] >> 7 & 1)) begin errs[850] = errs[850] + 1; bad = bad + 1; if (errs[850] <= 4) $display("  mismatch co[850] node 1655 at sample %0d", samples); end
        if (keep && co[851] !== (bytes[207] >> 1 & 1)) begin errs[851] = errs[851] + 1; bad = bad + 1; if (errs[851] <= 4) $display("  mismatch co[851] node 1657 at sample %0d", samples); end
        if (keep && co[852] !== (bytes[207] >> 2 & 1)) begin errs[852] = errs[852] + 1; bad = bad + 1; if (errs[852] <= 4) $display("  mismatch co[852] node 1658 at sample %0d", samples); end
        if (keep && co[853] !== (bytes[207] >> 4 & 1)) begin errs[853] = errs[853] + 1; bad = bad + 1; if (errs[853] <= 4) $display("  mismatch co[853] node 1660 at sample %0d", samples); end
        if (keep && co[854] !== (bytes[207] >> 6 & 1)) begin errs[854] = errs[854] + 1; bad = bad + 1; if (errs[854] <= 4) $display("  mismatch co[854] node 1662 at sample %0d", samples); end
        if (keep && co[855] !== (bytes[208] >> 0 & 1)) begin errs[855] = errs[855] + 1; bad = bad + 1; if (errs[855] <= 4) $display("  mismatch co[855] node 1664 at sample %0d", samples); end
        if (keep && co[856] !== (bytes[208] >> 1 & 1)) begin errs[856] = errs[856] + 1; bad = bad + 1; if (errs[856] <= 4) $display("  mismatch co[856] node 1665 at sample %0d", samples); end
        if (keep && co[857] !== (bytes[208] >> 7 & 1)) begin errs[857] = errs[857] + 1; bad = bad + 1; if (errs[857] <= 4) $display("  mismatch co[857] node 1671 at sample %0d", samples); end
        if (keep && co[858] !== (bytes[209] >> 4 & 1)) begin errs[858] = errs[858] + 1; bad = bad + 1; if (errs[858] <= 4) $display("  mismatch co[858] node 1676 at sample %0d", samples); end
        if (keep && co[859] !== (bytes[209] >> 5 & 1)) begin errs[859] = errs[859] + 1; bad = bad + 1; if (errs[859] <= 4) $display("  mismatch co[859] node 1677 at sample %0d", samples); end
        if (keep && co[860] !== (bytes[210] >> 2 & 1)) begin errs[860] = errs[860] + 1; bad = bad + 1; if (errs[860] <= 4) $display("  mismatch co[860] node 1682 at sample %0d", samples); end
        if (keep && co[861] !== (bytes[210] >> 4 & 1)) begin errs[861] = errs[861] + 1; bad = bad + 1; if (errs[861] <= 4) $display("  mismatch co[861] node 1684 at sample %0d", samples); end
        if (keep && co[862] !== (bytes[210] >> 7 & 1)) begin errs[862] = errs[862] + 1; bad = bad + 1; if (errs[862] <= 4) $display("  mismatch co[862] node 1687 at sample %0d", samples); end
        if (keep && co[863] !== (bytes[211] >> 0 & 1)) begin errs[863] = errs[863] + 1; bad = bad + 1; if (errs[863] <= 4) $display("  mismatch co[863] node 1688 at sample %0d", samples); end
        if (keep && co[864] !== (bytes[211] >> 1 & 1)) begin errs[864] = errs[864] + 1; bad = bad + 1; if (errs[864] <= 4) $display("  mismatch co[864] node 1689 at sample %0d", samples); end
        if (keep && co[865] !== (bytes[212] >> 1 & 1)) begin errs[865] = errs[865] + 1; bad = bad + 1; if (errs[865] <= 4) $display("  mismatch co[865] node 1697 at sample %0d", samples); end
        if (keep && co[866] !== (bytes[213] >> 0 & 1)) begin errs[866] = errs[866] + 1; bad = bad + 1; if (errs[866] <= 4) $display("  mismatch co[866] node 1704 at sample %0d", samples); end
        if (keep && co[867] !== (bytes[213] >> 1 & 1)) begin errs[867] = errs[867] + 1; bad = bad + 1; if (errs[867] <= 4) $display("  mismatch co[867] node 1705 at sample %0d", samples); end
        if (keep && co[868] !== (bytes[213] >> 4 & 1)) begin errs[868] = errs[868] + 1; bad = bad + 1; if (errs[868] <= 4) $display("  mismatch co[868] node 1708 at sample %0d", samples); end
        if (keep && co[869] !== (bytes[213] >> 6 & 1)) begin errs[869] = errs[869] + 1; bad = bad + 1; if (errs[869] <= 4) $display("  mismatch co[869] node 1710 at sample %0d", samples); end
        if (keep && co[870] !== (bytes[213] >> 7 & 1)) begin errs[870] = errs[870] + 1; bad = bad + 1; if (errs[870] <= 4) $display("  mismatch co[870] node 1711 at sample %0d", samples); end
        if (keep && co[871] !== (bytes[214] >> 0 & 1)) begin errs[871] = errs[871] + 1; bad = bad + 1; if (errs[871] <= 4) $display("  mismatch co[871] node 1712 at sample %0d", samples); end
        if (keep && co[872] !== (bytes[214] >> 2 & 1)) begin errs[872] = errs[872] + 1; bad = bad + 1; if (errs[872] <= 4) $display("  mismatch co[872] node 1714 at sample %0d", samples); end
        if (keep && co[873] !== (bytes[214] >> 3 & 1)) begin errs[873] = errs[873] + 1; bad = bad + 1; if (errs[873] <= 4) $display("  mismatch co[873] node 1715 at sample %0d", samples); end
        if (keep && co[874] !== (bytes[214] >> 4 & 1)) begin errs[874] = errs[874] + 1; bad = bad + 1; if (errs[874] <= 4) $display("  mismatch co[874] node 1716 at sample %0d", samples); end
        if (keep && co[875] !== (bytes[214] >> 5 & 1)) begin errs[875] = errs[875] + 1; bad = bad + 1; if (errs[875] <= 4) $display("  mismatch co[875] node 1717 at sample %0d", samples); end
        if (keep && co[876] !== (bytes[214] >> 6 & 1)) begin errs[876] = errs[876] + 1; bad = bad + 1; if (errs[876] <= 4) $display("  mismatch co[876] node 1718 at sample %0d", samples); end
        if (keep && co[877] !== (bytes[214] >> 7 & 1)) begin errs[877] = errs[877] + 1; bad = bad + 1; if (errs[877] <= 4) $display("  mismatch co[877] node 1719 at sample %0d", samples); end
        if (keep && co[878] !== (bytes[215] >> 0 & 1)) begin errs[878] = errs[878] + 1; bad = bad + 1; if (errs[878] <= 4) $display("  mismatch co[878] node 1720 at sample %0d", samples); end
        if (keep && co[879] !== (bytes[215] >> 1 & 1)) begin errs[879] = errs[879] + 1; bad = bad + 1; if (errs[879] <= 4) $display("  mismatch co[879] node 1721 at sample %0d", samples); end
        if (keep && co[880] !== (bytes[3] >> 6 & 1)) begin errs[880] = errs[880] + 1; bad = bad + 1; if (errs[880] <= 4) $display("  mismatch co[880] node 30 at sample %0d", samples); end
        if (keep && co[881] !== (bytes[11] >> 1 & 1)) begin errs[881] = errs[881] + 1; bad = bad + 1; if (errs[881] <= 4) $display("  mismatch co[881] node 89 at sample %0d", samples); end
        if (keep && co[882] !== (bytes[18] >> 0 & 1)) begin errs[882] = errs[882] + 1; bad = bad + 1; if (errs[882] <= 4) $display("  mismatch co[882] node 144 at sample %0d", samples); end
        if (keep && co[883] !== (bytes[21] >> 5 & 1)) begin errs[883] = errs[883] + 1; bad = bad + 1; if (errs[883] <= 4) $display("  mismatch co[883] node 173 at sample %0d", samples); end
        if (keep && co[884] !== (bytes[36] >> 2 & 1)) begin errs[884] = errs[884] + 1; bad = bad + 1; if (errs[884] <= 4) $display("  mismatch co[884] node 290 at sample %0d", samples); end
        if (keep && co[885] !== (bytes[51] >> 3 & 1)) begin errs[885] = errs[885] + 1; bad = bad + 1; if (errs[885] <= 4) $display("  mismatch co[885] node 411 at sample %0d", samples); end
        if (keep && co[886] !== (bytes[62] >> 1 & 1)) begin errs[886] = errs[886] + 1; bad = bad + 1; if (errs[886] <= 4) $display("  mismatch co[886] node 497 at sample %0d", samples); end
        if (keep && co[887] !== (bytes[67] >> 6 & 1)) begin errs[887] = errs[887] + 1; bad = bad + 1; if (errs[887] <= 4) $display("  mismatch co[887] node 542 at sample %0d", samples); end
        if (keep && co[888] !== (bytes[70] >> 3 & 1)) begin errs[888] = errs[888] + 1; bad = bad + 1; if (errs[888] <= 4) $display("  mismatch co[888] node 563 at sample %0d", samples); end
        if (keep && co[889] !== (bytes[93] >> 5 & 1)) begin errs[889] = errs[889] + 1; bad = bad + 1; if (errs[889] <= 4) $display("  mismatch co[889] node 749 at sample %0d", samples); end
        if (keep && co[890] !== (bytes[113] >> 4 & 1)) begin errs[890] = errs[890] + 1; bad = bad + 1; if (errs[890] <= 4) $display("  mismatch co[890] node 908 at sample %0d", samples); end
        if (keep && co[891] !== (bytes[114] >> 3 & 1)) begin errs[891] = errs[891] + 1; bad = bad + 1; if (errs[891] <= 4) $display("  mismatch co[891] node 915 at sample %0d", samples); end
        if (keep && co[892] !== (bytes[140] >> 7 & 1)) begin errs[892] = errs[892] + 1; bad = bad + 1; if (errs[892] <= 4) $display("  mismatch co[892] node 1127 at sample %0d", samples); end
        if (keep && co[893] !== (bytes[150] >> 7 & 1)) begin errs[893] = errs[893] + 1; bad = bad + 1; if (errs[893] <= 4) $display("  mismatch co[893] node 1207 at sample %0d", samples); end
        if (keep && co[894] !== (bytes[151] >> 0 & 1)) begin errs[894] = errs[894] + 1; bad = bad + 1; if (errs[894] <= 4) $display("  mismatch co[894] node 1208 at sample %0d", samples); end
        if (keep && co[895] !== (bytes[157] >> 5 & 1)) begin errs[895] = errs[895] + 1; bad = bad + 1; if (errs[895] <= 4) $display("  mismatch co[895] node 1261 at sample %0d", samples); end
        if (keep && co[896] !== (bytes[164] >> 5 & 1)) begin errs[896] = errs[896] + 1; bad = bad + 1; if (errs[896] <= 4) $display("  mismatch co[896] node 1317 at sample %0d", samples); end
        if (keep && co[897] !== (bytes[170] >> 1 & 1)) begin errs[897] = errs[897] + 1; bad = bad + 1; if (errs[897] <= 4) $display("  mismatch co[897] node 1361 at sample %0d", samples); end
        if (keep && co[898] !== (bytes[170] >> 3 & 1)) begin errs[898] = errs[898] + 1; bad = bad + 1; if (errs[898] <= 4) $display("  mismatch co[898] node 1363 at sample %0d", samples); end
        if (keep && co[899] !== (bytes[182] >> 5 & 1)) begin errs[899] = errs[899] + 1; bad = bad + 1; if (errs[899] <= 4) $display("  mismatch co[899] node 1461 at sample %0d", samples); end
        if (keep && co[900] !== (bytes[207] >> 7 & 1)) begin errs[900] = errs[900] + 1; bad = bad + 1; if (errs[900] <= 4) $display("  mismatch co[900] node 1663 at sample %0d", samples); end
        if (keep && co[901] !== (bytes[212] >> 5 & 1)) begin errs[901] = errs[901] + 1; bad = bad + 1; if (errs[901] <= 4) $display("  mismatch co[901] node 1701 at sample %0d", samples); end
        if (keep && co[902] !== (bytes[39] >> 2 & 1)) begin errs[902] = errs[902] + 1; bad = bad + 1; if (errs[902] <= 4) $display("  mismatch co[902] node 314 at sample %0d", samples); end
        if (keep && co[903] !== (bytes[41] >> 3 & 1)) begin errs[903] = errs[903] + 1; bad = bad + 1; if (errs[903] <= 4) $display("  mismatch co[903] node 331 at sample %0d", samples); end
        if (keep && co[904] !== (bytes[50] >> 1 & 1)) begin errs[904] = errs[904] + 1; bad = bad + 1; if (errs[904] <= 4) $display("  mismatch co[904] node 401 at sample %0d", samples); end
        if (keep && co[905] !== (bytes[75] >> 6 & 1)) begin errs[905] = errs[905] + 1; bad = bad + 1; if (errs[905] <= 4) $display("  mismatch co[905] node 606 at sample %0d", samples); end
        if (keep && co[906] !== (bytes[95] >> 5 & 1)) begin errs[906] = errs[906] + 1; bad = bad + 1; if (errs[906] <= 4) $display("  mismatch co[906] node 765 at sample %0d", samples); end
        if (keep && co[907] !== (bytes[109] >> 0 & 1)) begin errs[907] = errs[907] + 1; bad = bad + 1; if (errs[907] <= 4) $display("  mismatch co[907] node 872 at sample %0d", samples); end
        if (keep && co[908] !== (bytes[176] >> 6 & 1)) begin errs[908] = errs[908] + 1; bad = bad + 1; if (errs[908] <= 4) $display("  mismatch co[908] node 1414 at sample %0d", samples); end
        if (keep && co[909] !== (bytes[204] >> 5 & 1)) begin errs[909] = errs[909] + 1; bad = bad + 1; if (errs[909] <= 4) $display("  mismatch co[909] node 1637 at sample %0d", samples); end
        if (keep && co[910] !== (bytes[15] >> 3 & 1)) begin errs[910] = errs[910] + 1; bad = bad + 1; if (errs[910] <= 4) $display("  mismatch co[910] node 123 at sample %0d", samples); end
        if (keep && co[911] !== (bytes[21] >> 0 & 1)) begin errs[911] = errs[911] + 1; bad = bad + 1; if (errs[911] <= 4) $display("  mismatch co[911] node 168 at sample %0d", samples); end
        if (keep && co[912] !== (bytes[26] >> 4 & 1)) begin errs[912] = errs[912] + 1; bad = bad + 1; if (errs[912] <= 4) $display("  mismatch co[912] node 212 at sample %0d", samples); end
        if (keep && co[913] !== (bytes[30] >> 0 & 1)) begin errs[913] = errs[913] + 1; bad = bad + 1; if (errs[913] <= 4) $display("  mismatch co[913] node 240 at sample %0d", samples); end
        if (keep && co[914] !== (bytes[31] >> 6 & 1)) begin errs[914] = errs[914] + 1; bad = bad + 1; if (errs[914] <= 4) $display("  mismatch co[914] node 254 at sample %0d", samples); end
        if (keep && co[915] !== (bytes[48] >> 7 & 1)) begin errs[915] = errs[915] + 1; bad = bad + 1; if (errs[915] <= 4) $display("  mismatch co[915] node 391 at sample %0d", samples); end
        if (keep && co[916] !== (bytes[58] >> 0 & 1)) begin errs[916] = errs[916] + 1; bad = bad + 1; if (errs[916] <= 4) $display("  mismatch co[916] node 464 at sample %0d", samples); end
        if (keep && co[917] !== (bytes[61] >> 6 & 1)) begin errs[917] = errs[917] + 1; bad = bad + 1; if (errs[917] <= 4) $display("  mismatch co[917] node 494 at sample %0d", samples); end
        if (keep && co[918] !== (bytes[108] >> 6 & 1)) begin errs[918] = errs[918] + 1; bad = bad + 1; if (errs[918] <= 4) $display("  mismatch co[918] node 870 at sample %0d", samples); end
        if (keep && co[919] !== (bytes[110] >> 0 & 1)) begin errs[919] = errs[919] + 1; bad = bad + 1; if (errs[919] <= 4) $display("  mismatch co[919] node 880 at sample %0d", samples); end
        if (keep && co[920] !== (bytes[110] >> 3 & 1)) begin errs[920] = errs[920] + 1; bad = bad + 1; if (errs[920] <= 4) $display("  mismatch co[920] node 883 at sample %0d", samples); end
        if (keep && co[921] !== (bytes[116] >> 7 & 1)) begin errs[921] = errs[921] + 1; bad = bad + 1; if (errs[921] <= 4) $display("  mismatch co[921] node 935 at sample %0d", samples); end
        if (keep && co[922] !== (bytes[127] >> 0 & 1)) begin errs[922] = errs[922] + 1; bad = bad + 1; if (errs[922] <= 4) $display("  mismatch co[922] node 1016 at sample %0d", samples); end
        if (keep && co[923] !== (bytes[130] >> 6 & 1)) begin errs[923] = errs[923] + 1; bad = bad + 1; if (errs[923] <= 4) $display("  mismatch co[923] node 1046 at sample %0d", samples); end
        if (keep && co[924] !== (bytes[133] >> 2 & 1)) begin errs[924] = errs[924] + 1; bad = bad + 1; if (errs[924] <= 4) $display("  mismatch co[924] node 1066 at sample %0d", samples); end
        if (keep && co[925] !== (bytes[136] >> 6 & 1)) begin errs[925] = errs[925] + 1; bad = bad + 1; if (errs[925] <= 4) $display("  mismatch co[925] node 1094 at sample %0d", samples); end
        if (keep && co[926] !== (bytes[139] >> 4 & 1)) begin errs[926] = errs[926] + 1; bad = bad + 1; if (errs[926] <= 4) $display("  mismatch co[926] node 1116 at sample %0d", samples); end
        if (keep && co[927] !== (bytes[158] >> 3 & 1)) begin errs[927] = errs[927] + 1; bad = bad + 1; if (errs[927] <= 4) $display("  mismatch co[927] node 1267 at sample %0d", samples); end
        if (keep && co[928] !== (bytes[163] >> 2 & 1)) begin errs[928] = errs[928] + 1; bad = bad + 1; if (errs[928] <= 4) $display("  mismatch co[928] node 1306 at sample %0d", samples); end
        if (keep && co[929] !== (bytes[188] >> 3 & 1)) begin errs[929] = errs[929] + 1; bad = bad + 1; if (errs[929] <= 4) $display("  mismatch co[929] node 1507 at sample %0d", samples); end
        if (keep && co[930] !== (bytes[189] >> 7 & 1)) begin errs[930] = errs[930] + 1; bad = bad + 1; if (errs[930] <= 4) $display("  mismatch co[930] node 1519 at sample %0d", samples); end
        if (keep && co[931] !== (bytes[193] >> 4 & 1)) begin errs[931] = errs[931] + 1; bad = bad + 1; if (errs[931] <= 4) $display("  mismatch co[931] node 1548 at sample %0d", samples); end
        if (keep && co[932] !== (bytes[199] >> 5 & 1)) begin errs[932] = errs[932] + 1; bad = bad + 1; if (errs[932] <= 4) $display("  mismatch co[932] node 1597 at sample %0d", samples); end
        if (keep && co[933] !== (bytes[208] >> 4 & 1)) begin errs[933] = errs[933] + 1; bad = bad + 1; if (errs[933] <= 4) $display("  mismatch co[933] node 1668 at sample %0d", samples); end
        if (keep && co[934] !== (bytes[17] >> 7 & 1)) begin errs[934] = errs[934] + 1; bad = bad + 1; if (errs[934] <= 4) $display("  mismatch co[934] node 143 at sample %0d", samples); end
        if (keep && co[935] !== (bytes[19] >> 3 & 1)) begin errs[935] = errs[935] + 1; bad = bad + 1; if (errs[935] <= 4) $display("  mismatch co[935] node 155 at sample %0d", samples); end
        if (keep && co[936] !== (bytes[42] >> 0 & 1)) begin errs[936] = errs[936] + 1; bad = bad + 1; if (errs[936] <= 4) $display("  mismatch co[936] node 336 at sample %0d", samples); end
        if (keep && co[937] !== (bytes[43] >> 6 & 1)) begin errs[937] = errs[937] + 1; bad = bad + 1; if (errs[937] <= 4) $display("  mismatch co[937] node 350 at sample %0d", samples); end
        if (keep && co[938] !== (bytes[50] >> 4 & 1)) begin errs[938] = errs[938] + 1; bad = bad + 1; if (errs[938] <= 4) $display("  mismatch co[938] node 404 at sample %0d", samples); end
        if (keep && co[939] !== (bytes[81] >> 1 & 1)) begin errs[939] = errs[939] + 1; bad = bad + 1; if (errs[939] <= 4) $display("  mismatch co[939] node 649 at sample %0d", samples); end
        if (keep && co[940] !== (bytes[85] >> 1 & 1)) begin errs[940] = errs[940] + 1; bad = bad + 1; if (errs[940] <= 4) $display("  mismatch co[940] node 681 at sample %0d", samples); end
        if (keep && co[941] !== (bytes[105] >> 1 & 1)) begin errs[941] = errs[941] + 1; bad = bad + 1; if (errs[941] <= 4) $display("  mismatch co[941] node 841 at sample %0d", samples); end
        if (keep && co[942] !== (bytes[132] >> 7 & 1)) begin errs[942] = errs[942] + 1; bad = bad + 1; if (errs[942] <= 4) $display("  mismatch co[942] node 1063 at sample %0d", samples); end
        if (keep && co[943] !== (bytes[135] >> 4 & 1)) begin errs[943] = errs[943] + 1; bad = bad + 1; if (errs[943] <= 4) $display("  mismatch co[943] node 1084 at sample %0d", samples); end
        if (keep && co[944] !== (bytes[164] >> 6 & 1)) begin errs[944] = errs[944] + 1; bad = bad + 1; if (errs[944] <= 4) $display("  mismatch co[944] node 1318 at sample %0d", samples); end
        if (keep && co[945] !== (bytes[174] >> 6 & 1)) begin errs[945] = errs[945] + 1; bad = bad + 1; if (errs[945] <= 4) $display("  mismatch co[945] node 1398 at sample %0d", samples); end
        if (keep && co[946] !== (bytes[203] >> 4 & 1)) begin errs[946] = errs[946] + 1; bad = bad + 1; if (errs[946] <= 4) $display("  mismatch co[946] node 1628 at sample %0d", samples); end
        if (keep && co[947] !== (bytes[204] >> 0 & 1)) begin errs[947] = errs[947] + 1; bad = bad + 1; if (errs[947] <= 4) $display("  mismatch co[947] node 1632 at sample %0d", samples); end
        if (keep && co[948] !== (bytes[211] >> 3 & 1)) begin errs[948] = errs[948] + 1; bad = bad + 1; if (errs[948] <= 4) $display("  mismatch co[948] node 1691 at sample %0d", samples); end
        if (keep && co[949] !== (bytes[85] >> 7 & 1)) begin errs[949] = errs[949] + 1; bad = bad + 1; if (errs[949] <= 4) $display("  mismatch co[949] node 687 at sample %0d", samples); end
        if (keep && co[950] !== (bytes[9] >> 5 & 1)) begin errs[950] = errs[950] + 1; bad = bad + 1; if (errs[950] <= 4) $display("  mismatch co[950] node 77 at sample %0d", samples); end
        if (keep && co[951] !== (bytes[180] >> 4 & 1)) begin errs[951] = errs[951] + 1; bad = bad + 1; if (errs[951] <= 4) $display("  mismatch co[951] node 1444 at sample %0d", samples); end
        if (keep && co[952] !== (bytes[177] >> 5 & 1)) begin errs[952] = errs[952] + 1; bad = bad + 1; if (errs[952] <= 4) $display("  mismatch co[952] node 1421 at sample %0d", samples); end
        if (keep && co[953] !== (bytes[32] >> 7 & 1)) begin errs[953] = errs[953] + 1; bad = bad + 1; if (errs[953] <= 4) $display("  mismatch co[953] node 263 at sample %0d", samples); end
        if (keep && co[954] !== (bytes[56] >> 2 & 1)) begin errs[954] = errs[954] + 1; bad = bad + 1; if (errs[954] <= 4) $display("  mismatch co[954] node 450 at sample %0d", samples); end
        if (keep && co[955] !== (bytes[84] >> 7 & 1)) begin errs[955] = errs[955] + 1; bad = bad + 1; if (errs[955] <= 4) $display("  mismatch co[955] node 679 at sample %0d", samples); end
        if (keep && co[956] !== (bytes[126] >> 1 & 1)) begin errs[956] = errs[956] + 1; bad = bad + 1; if (errs[956] <= 4) $display("  mismatch co[956] node 1009 at sample %0d", samples); end
        if (keep && co[957] !== (bytes[184] >> 3 & 1)) begin errs[957] = errs[957] + 1; bad = bad + 1; if (errs[957] <= 4) $display("  mismatch co[957] node 1475 at sample %0d", samples); end
        if (keep && co[958] !== (bytes[186] >> 6 & 1)) begin errs[958] = errs[958] + 1; bad = bad + 1; if (errs[958] <= 4) $display("  mismatch co[958] node 1494 at sample %0d", samples); end
        if (keep && co[959] !== (bytes[3] >> 3 & 1)) begin errs[959] = errs[959] + 1; bad = bad + 1; if (errs[959] <= 4) $display("  mismatch co[959] node 27 at sample %0d", samples); end
        if (keep && co[960] !== (bytes[17] >> 5 & 1)) begin errs[960] = errs[960] + 1; bad = bad + 1; if (errs[960] <= 4) $display("  mismatch co[960] node 141 at sample %0d", samples); end
        if (keep && co[961] !== (bytes[26] >> 1 & 1)) begin errs[961] = errs[961] + 1; bad = bad + 1; if (errs[961] <= 4) $display("  mismatch co[961] node 209 at sample %0d", samples); end
        if (keep && co[962] !== (bytes[81] >> 4 & 1)) begin errs[962] = errs[962] + 1; bad = bad + 1; if (errs[962] <= 4) $display("  mismatch co[962] node 652 at sample %0d", samples); end
        if (keep && co[963] !== (bytes[150] >> 6 & 1)) begin errs[963] = errs[963] + 1; bad = bad + 1; if (errs[963] <= 4) $display("  mismatch co[963] node 1206 at sample %0d", samples); end
        if (keep && co[964] !== (bytes[162] >> 5 & 1)) begin errs[964] = errs[964] + 1; bad = bad + 1; if (errs[964] <= 4) $display("  mismatch co[964] node 1301 at sample %0d", samples); end
        if (keep && co[965] !== (bytes[187] >> 0 & 1)) begin errs[965] = errs[965] + 1; bad = bad + 1; if (errs[965] <= 4) $display("  mismatch co[965] node 1496 at sample %0d", samples); end
        if (keep && co[966] !== (bytes[215] >> 2 & 1)) begin errs[966] = errs[966] + 1; bad = bad + 1; if (errs[966] <= 4) $display("  mismatch co[966] node 1722 at sample %0d", samples); end
        if (keep && co[967] !== (bytes[0] >> 3 & 1)) begin errs[967] = errs[967] + 1; bad = bad + 1; if (errs[967] <= 4) $display("  mismatch co[967] node 3 at sample %0d", samples); end
        if (keep && co[968] !== (bytes[35] >> 0 & 1)) begin errs[968] = errs[968] + 1; bad = bad + 1; if (errs[968] <= 4) $display("  mismatch co[968] node 280 at sample %0d", samples); end
        if (keep && co[969] !== (bytes[41] >> 4 & 1)) begin errs[969] = errs[969] + 1; bad = bad + 1; if (errs[969] <= 4) $display("  mismatch co[969] node 332 at sample %0d", samples); end
        if (keep && co[970] !== (bytes[77] >> 2 & 1)) begin errs[970] = errs[970] + 1; bad = bad + 1; if (errs[970] <= 4) $display("  mismatch co[970] node 618 at sample %0d", samples); end
        if (keep && co[971] !== (bytes[86] >> 6 & 1)) begin errs[971] = errs[971] + 1; bad = bad + 1; if (errs[971] <= 4) $display("  mismatch co[971] node 694 at sample %0d", samples); end
        if (keep && co[972] !== (bytes[90] >> 1 & 1)) begin errs[972] = errs[972] + 1; bad = bad + 1; if (errs[972] <= 4) $display("  mismatch co[972] node 721 at sample %0d", samples); end
        if (keep && co[973] !== (bytes[124] >> 6 & 1)) begin errs[973] = errs[973] + 1; bad = bad + 1; if (errs[973] <= 4) $display("  mismatch co[973] node 998 at sample %0d", samples); end
        if (keep && co[974] !== (bytes[173] >> 5 & 1)) begin errs[974] = errs[974] + 1; bad = bad + 1; if (errs[974] <= 4) $display("  mismatch co[974] node 1389 at sample %0d", samples); end
        if (keep && co[975] !== (bytes[9] >> 0 & 1)) begin errs[975] = errs[975] + 1; bad = bad + 1; if (errs[975] <= 4) $display("  mismatch co[975] node 72 at sample %0d", samples); end
        if (keep && co[976] !== (bytes[26] >> 0 & 1)) begin errs[976] = errs[976] + 1; bad = bad + 1; if (errs[976] <= 4) $display("  mismatch co[976] node 208 at sample %0d", samples); end
        if (keep && co[977] !== (bytes[60] >> 1 & 1)) begin errs[977] = errs[977] + 1; bad = bad + 1; if (errs[977] <= 4) $display("  mismatch co[977] node 481 at sample %0d", samples); end
        if (keep && co[978] !== (bytes[61] >> 0 & 1)) begin errs[978] = errs[978] + 1; bad = bad + 1; if (errs[978] <= 4) $display("  mismatch co[978] node 488 at sample %0d", samples); end
        if (keep && co[979] !== (bytes[90] >> 3 & 1)) begin errs[979] = errs[979] + 1; bad = bad + 1; if (errs[979] <= 4) $display("  mismatch co[979] node 723 at sample %0d", samples); end
        if (keep && co[980] !== (bytes[122] >> 0 & 1)) begin errs[980] = errs[980] + 1; bad = bad + 1; if (errs[980] <= 4) $display("  mismatch co[980] node 976 at sample %0d", samples); end
        if (keep && co[981] !== (bytes[182] >> 2 & 1)) begin errs[981] = errs[981] + 1; bad = bad + 1; if (errs[981] <= 4) $display("  mismatch co[981] node 1458 at sample %0d", samples); end
        if (keep && co[982] !== (bytes[205] >> 7 & 1)) begin errs[982] = errs[982] + 1; bad = bad + 1; if (errs[982] <= 4) $display("  mismatch co[982] node 1647 at sample %0d", samples); end
        if (keep && co[983] !== (bytes[171] >> 2 & 1)) begin errs[983] = errs[983] + 1; bad = bad + 1; if (errs[983] <= 4) $display("  mismatch co[983] node 1370 at sample %0d", samples); end
        if (keep && co[984] !== (bytes[43] >> 7 & 1)) begin errs[984] = errs[984] + 1; bad = bad + 1; if (errs[984] <= 4) $display("  mismatch co[984] node 351 at sample %0d", samples); end
        if (keep && co[985] !== (bytes[52] >> 7 & 1)) begin errs[985] = errs[985] + 1; bad = bad + 1; if (errs[985] <= 4) $display("  mismatch co[985] node 423 at sample %0d", samples); end
        if (keep && co[986] !== (bytes[57] >> 2 & 1)) begin errs[986] = errs[986] + 1; bad = bad + 1; if (errs[986] <= 4) $display("  mismatch co[986] node 458 at sample %0d", samples); end
        if (keep && co[987] !== (bytes[59] >> 6 & 1)) begin errs[987] = errs[987] + 1; bad = bad + 1; if (errs[987] <= 4) $display("  mismatch co[987] node 478 at sample %0d", samples); end
        if (keep && co[988] !== (bytes[72] >> 7 & 1)) begin errs[988] = errs[988] + 1; bad = bad + 1; if (errs[988] <= 4) $display("  mismatch co[988] node 583 at sample %0d", samples); end
        if (keep && co[989] !== (bytes[78] >> 0 & 1)) begin errs[989] = errs[989] + 1; bad = bad + 1; if (errs[989] <= 4) $display("  mismatch co[989] node 624 at sample %0d", samples); end
        if (keep && co[990] !== (bytes[172] >> 7 & 1)) begin errs[990] = errs[990] + 1; bad = bad + 1; if (errs[990] <= 4) $display("  mismatch co[990] node 1383 at sample %0d", samples); end
        if (keep && co[991] !== (bytes[202] >> 5 & 1)) begin errs[991] = errs[991] + 1; bad = bad + 1; if (errs[991] <= 4) $display("  mismatch co[991] node 1621 at sample %0d", samples); end
        if (keep && co[992] !== (bytes[54] >> 7 & 1)) begin errs[992] = errs[992] + 1; bad = bad + 1; if (errs[992] <= 4) $display("  mismatch co[992] node 439 at sample %0d", samples); end
        if (keep && co[993] !== (bytes[190] >> 5 & 1)) begin errs[993] = errs[993] + 1; bad = bad + 1; if (errs[993] <= 4) $display("  mismatch co[993] node 1525 at sample %0d", samples); end
        if (keep && co[994] !== (bytes[38] >> 4 & 1)) begin errs[994] = errs[994] + 1; bad = bad + 1; if (errs[994] <= 4) $display("  mismatch co[994] node 308 at sample %0d", samples); end
        if (keep && co[995] !== (bytes[182] >> 3 & 1)) begin errs[995] = errs[995] + 1; bad = bad + 1; if (errs[995] <= 4) $display("  mismatch co[995] node 1459 at sample %0d", samples); end
        if (keep && co[996] !== (bytes[87] >> 5 & 1)) begin errs[996] = errs[996] + 1; bad = bad + 1; if (errs[996] <= 4) $display("  mismatch co[996] node 701 at sample %0d", samples); end
        if (keep && co[997] !== (bytes[139] >> 7 & 1)) begin errs[997] = errs[997] + 1; bad = bad + 1; if (errs[997] <= 4) $display("  mismatch co[997] node 1119 at sample %0d", samples); end
        if (keep && co[998] !== (bytes[30] >> 2 & 1)) begin errs[998] = errs[998] + 1; bad = bad + 1; if (errs[998] <= 4) $display("  mismatch co[998] node 242 at sample %0d", samples); end
        if (keep && co[999] !== (bytes[54] >> 4 & 1)) begin errs[999] = errs[999] + 1; bad = bad + 1; if (errs[999] <= 4) $display("  mismatch co[999] node 436 at sample %0d", samples); end
        if (keep && co[1000] !== (bytes[72] >> 2 & 1)) begin errs[1000] = errs[1000] + 1; bad = bad + 1; if (errs[1000] <= 4) $display("  mismatch co[1000] node 578 at sample %0d", samples); end
        if (keep && co[1001] !== (bytes[108] >> 7 & 1)) begin errs[1001] = errs[1001] + 1; bad = bad + 1; if (errs[1001] <= 4) $display("  mismatch co[1001] node 871 at sample %0d", samples); end
        if (keep && co[1002] !== (bytes[146] >> 1 & 1)) begin errs[1002] = errs[1002] + 1; bad = bad + 1; if (errs[1002] <= 4) $display("  mismatch co[1002] node 1169 at sample %0d", samples); end
        if (keep && co[1003] !== (bytes[211] >> 6 & 1)) begin errs[1003] = errs[1003] + 1; bad = bad + 1; if (errs[1003] <= 4) $display("  mismatch co[1003] node 1694 at sample %0d", samples); end
        if (keep && co[1004] !== (bytes[213] >> 5 & 1)) begin errs[1004] = errs[1004] + 1; bad = bad + 1; if (errs[1004] <= 4) $display("  mismatch co[1004] node 1709 at sample %0d", samples); end
        if (keep && co[1005] !== (bytes[215] >> 4 & 1)) begin errs[1005] = errs[1005] + 1; bad = bad + 1; if (errs[1005] <= 4) $display("  mismatch co[1005] node 1724 at sample %0d", samples); end
        if (keep && co[1006] !== (bytes[64] >> 6 & 1)) begin errs[1006] = errs[1006] + 1; bad = bad + 1; if (errs[1006] <= 4) $display("  mismatch co[1006] node 518 at sample %0d", samples); end
        if (keep && co[1007] !== (bytes[70] >> 4 & 1)) begin errs[1007] = errs[1007] + 1; bad = bad + 1; if (errs[1007] <= 4) $display("  mismatch co[1007] node 564 at sample %0d", samples); end
        if (keep && co[1008] !== (bytes[82] >> 2 & 1)) begin errs[1008] = errs[1008] + 1; bad = bad + 1; if (errs[1008] <= 4) $display("  mismatch co[1008] node 658 at sample %0d", samples); end
        if (keep && co[1009] !== (bytes[91] >> 5 & 1)) begin errs[1009] = errs[1009] + 1; bad = bad + 1; if (errs[1009] <= 4) $display("  mismatch co[1009] node 733 at sample %0d", samples); end
        if (keep && co[1010] !== (bytes[95] >> 7 & 1)) begin errs[1010] = errs[1010] + 1; bad = bad + 1; if (errs[1010] <= 4) $display("  mismatch co[1010] node 767 at sample %0d", samples); end
        if (keep && co[1011] !== (bytes[156] >> 3 & 1)) begin errs[1011] = errs[1011] + 1; bad = bad + 1; if (errs[1011] <= 4) $display("  mismatch co[1011] node 1251 at sample %0d", samples); end
        if (keep && co[1012] !== (bytes[186] >> 3 & 1)) begin errs[1012] = errs[1012] + 1; bad = bad + 1; if (errs[1012] <= 4) $display("  mismatch co[1012] node 1491 at sample %0d", samples); end
        if (keep && co[1013] !== (bytes[191] >> 3 & 1)) begin errs[1013] = errs[1013] + 1; bad = bad + 1; if (errs[1013] <= 4) $display("  mismatch co[1013] node 1531 at sample %0d", samples); end
        if (keep && co[1014] !== (bytes[110] >> 4 & 1)) begin errs[1014] = errs[1014] + 1; bad = bad + 1; if (errs[1014] <= 4) $display("  mismatch co[1014] node 884 at sample %0d", samples); end
        if (keep && co[1015] !== (bytes[183] >> 5 & 1)) begin errs[1015] = errs[1015] + 1; bad = bad + 1; if (errs[1015] <= 4) $display("  mismatch co[1015] node 1469 at sample %0d", samples); end
        if (keep && co[1016] !== (bytes[18] >> 2 & 1)) begin errs[1016] = errs[1016] + 1; bad = bad + 1; if (errs[1016] <= 4) $display("  mismatch co[1016] node 146 at sample %0d", samples); end
        if (keep && co[1017] !== (bytes[40] >> 6 & 1)) begin errs[1017] = errs[1017] + 1; bad = bad + 1; if (errs[1017] <= 4) $display("  mismatch co[1017] node 326 at sample %0d", samples); end
        if (keep && co[1018] !== (bytes[103] >> 7 & 1)) begin errs[1018] = errs[1018] + 1; bad = bad + 1; if (errs[1018] <= 4) $display("  mismatch co[1018] node 831 at sample %0d", samples); end
        if (keep && co[1019] !== (bytes[116] >> 1 & 1)) begin errs[1019] = errs[1019] + 1; bad = bad + 1; if (errs[1019] <= 4) $display("  mismatch co[1019] node 929 at sample %0d", samples); end
        if (keep && co[1020] !== (bytes[168] >> 0 & 1)) begin errs[1020] = errs[1020] + 1; bad = bad + 1; if (errs[1020] <= 4) $display("  mismatch co[1020] node 1344 at sample %0d", samples); end
        if (keep && co[1021] !== (bytes[199] >> 0 & 1)) begin errs[1021] = errs[1021] + 1; bad = bad + 1; if (errs[1021] <= 4) $display("  mismatch co[1021] node 1592 at sample %0d", samples); end
        if (keep && co[1022] !== (bytes[202] >> 2 & 1)) begin errs[1022] = errs[1022] + 1; bad = bad + 1; if (errs[1022] <= 4) $display("  mismatch co[1022] node 1618 at sample %0d", samples); end
        if (keep && co[1023] !== (bytes[206] >> 6 & 1)) begin errs[1023] = errs[1023] + 1; bad = bad + 1; if (errs[1023] <= 4) $display("  mismatch co[1023] node 1654 at sample %0d", samples); end
        if (keep && co[1024] !== (bytes[119] >> 1 & 1)) begin errs[1024] = errs[1024] + 1; bad = bad + 1; if (errs[1024] <= 4) $display("  mismatch co[1024] node 953 at sample %0d", samples); end
        if (keep && co[1025] !== (bytes[22] >> 1 & 1)) begin errs[1025] = errs[1025] + 1; bad = bad + 1; if (errs[1025] <= 4) $display("  mismatch co[1025] node 177 at sample %0d", samples); end
        if (keep && co[1026] !== (bytes[46] >> 3 & 1)) begin errs[1026] = errs[1026] + 1; bad = bad + 1; if (errs[1026] <= 4) $display("  mismatch co[1026] node 371 at sample %0d", samples); end
        if (keep && co[1027] !== (bytes[120] >> 5 & 1)) begin errs[1027] = errs[1027] + 1; bad = bad + 1; if (errs[1027] <= 4) $display("  mismatch co[1027] node 965 at sample %0d", samples); end
        if (keep && co[1028] !== (bytes[2] >> 6 & 1)) begin errs[1028] = errs[1028] + 1; bad = bad + 1; if (errs[1028] <= 4) $display("  mismatch co[1028] node 22 at sample %0d", samples); end
        if (keep && co[1029] !== (bytes[34] >> 2 & 1)) begin errs[1029] = errs[1029] + 1; bad = bad + 1; if (errs[1029] <= 4) $display("  mismatch co[1029] node 274 at sample %0d", samples); end
        if (keep && co[1030] !== (bytes[81] >> 3 & 1)) begin errs[1030] = errs[1030] + 1; bad = bad + 1; if (errs[1030] <= 4) $display("  mismatch co[1030] node 651 at sample %0d", samples); end
        if (keep && co[1031] !== (bytes[60] >> 6 & 1)) begin errs[1031] = errs[1031] + 1; bad = bad + 1; if (errs[1031] <= 4) $display("  mismatch co[1031] node 486 at sample %0d", samples); end
        if (keep && co[1032] !== (bytes[149] >> 5 & 1)) begin errs[1032] = errs[1032] + 1; bad = bad + 1; if (errs[1032] <= 4) $display("  mismatch co[1032] node 1197 at sample %0d", samples); end
        if (keep && co[1033] !== (bytes[66] >> 4 & 1)) begin errs[1033] = errs[1033] + 1; bad = bad + 1; if (errs[1033] <= 4) $display("  mismatch co[1033] node 532 at sample %0d", samples); end
        if (keep && co[1034] !== (bytes[5] >> 1 & 1)) begin errs[1034] = errs[1034] + 1; bad = bad + 1; if (errs[1034] <= 4) $display("  mismatch co[1034] node 41 at sample %0d", samples); end
        if (keep && co[1035] !== (bytes[7] >> 1 & 1)) begin errs[1035] = errs[1035] + 1; bad = bad + 1; if (errs[1035] <= 4) $display("  mismatch co[1035] node 57 at sample %0d", samples); end
        if (keep && co[1036] !== (bytes[7] >> 3 & 1)) begin errs[1036] = errs[1036] + 1; bad = bad + 1; if (errs[1036] <= 4) $display("  mismatch co[1036] node 59 at sample %0d", samples); end
        if (keep && co[1037] !== (bytes[12] >> 6 & 1)) begin errs[1037] = errs[1037] + 1; bad = bad + 1; if (errs[1037] <= 4) $display("  mismatch co[1037] node 102 at sample %0d", samples); end
        if (keep && co[1038] !== (bytes[16] >> 1 & 1)) begin errs[1038] = errs[1038] + 1; bad = bad + 1; if (errs[1038] <= 4) $display("  mismatch co[1038] node 129 at sample %0d", samples); end
        if (keep && co[1039] !== (bytes[18] >> 4 & 1)) begin errs[1039] = errs[1039] + 1; bad = bad + 1; if (errs[1039] <= 4) $display("  mismatch co[1039] node 148 at sample %0d", samples); end
        if (keep && co[1040] !== (bytes[24] >> 3 & 1)) begin errs[1040] = errs[1040] + 1; bad = bad + 1; if (errs[1040] <= 4) $display("  mismatch co[1040] node 195 at sample %0d", samples); end
        if (keep && co[1041] !== (bytes[26] >> 3 & 1)) begin errs[1041] = errs[1041] + 1; bad = bad + 1; if (errs[1041] <= 4) $display("  mismatch co[1041] node 211 at sample %0d", samples); end
        if (keep && co[1042] !== (bytes[29] >> 7 & 1)) begin errs[1042] = errs[1042] + 1; bad = bad + 1; if (errs[1042] <= 4) $display("  mismatch co[1042] node 239 at sample %0d", samples); end
        if (keep && co[1043] !== (bytes[30] >> 7 & 1)) begin errs[1043] = errs[1043] + 1; bad = bad + 1; if (errs[1043] <= 4) $display("  mismatch co[1043] node 247 at sample %0d", samples); end
        if (keep && co[1044] !== (bytes[33] >> 4 & 1)) begin errs[1044] = errs[1044] + 1; bad = bad + 1; if (errs[1044] <= 4) $display("  mismatch co[1044] node 268 at sample %0d", samples); end
        if (keep && co[1045] !== (bytes[35] >> 3 & 1)) begin errs[1045] = errs[1045] + 1; bad = bad + 1; if (errs[1045] <= 4) $display("  mismatch co[1045] node 283 at sample %0d", samples); end
        if (keep && co[1046] !== (bytes[45] >> 3 & 1)) begin errs[1046] = errs[1046] + 1; bad = bad + 1; if (errs[1046] <= 4) $display("  mismatch co[1046] node 363 at sample %0d", samples); end
        if (keep && co[1047] !== (bytes[52] >> 1 & 1)) begin errs[1047] = errs[1047] + 1; bad = bad + 1; if (errs[1047] <= 4) $display("  mismatch co[1047] node 417 at sample %0d", samples); end
        if (keep && co[1048] !== (bytes[54] >> 3 & 1)) begin errs[1048] = errs[1048] + 1; bad = bad + 1; if (errs[1048] <= 4) $display("  mismatch co[1048] node 435 at sample %0d", samples); end
        if (keep && co[1049] !== (bytes[54] >> 6 & 1)) begin errs[1049] = errs[1049] + 1; bad = bad + 1; if (errs[1049] <= 4) $display("  mismatch co[1049] node 438 at sample %0d", samples); end
        if (keep && co[1050] !== (bytes[56] >> 3 & 1)) begin errs[1050] = errs[1050] + 1; bad = bad + 1; if (errs[1050] <= 4) $display("  mismatch co[1050] node 451 at sample %0d", samples); end
        if (keep && co[1051] !== (bytes[58] >> 7 & 1)) begin errs[1051] = errs[1051] + 1; bad = bad + 1; if (errs[1051] <= 4) $display("  mismatch co[1051] node 471 at sample %0d", samples); end
        if (keep && co[1052] !== (bytes[60] >> 2 & 1)) begin errs[1052] = errs[1052] + 1; bad = bad + 1; if (errs[1052] <= 4) $display("  mismatch co[1052] node 482 at sample %0d", samples); end
        if (keep && co[1053] !== (bytes[71] >> 6 & 1)) begin errs[1053] = errs[1053] + 1; bad = bad + 1; if (errs[1053] <= 4) $display("  mismatch co[1053] node 574 at sample %0d", samples); end
        if (keep && co[1054] !== (bytes[75] >> 5 & 1)) begin errs[1054] = errs[1054] + 1; bad = bad + 1; if (errs[1054] <= 4) $display("  mismatch co[1054] node 605 at sample %0d", samples); end
        if (keep && co[1055] !== (bytes[79] >> 7 & 1)) begin errs[1055] = errs[1055] + 1; bad = bad + 1; if (errs[1055] <= 4) $display("  mismatch co[1055] node 639 at sample %0d", samples); end
        if (keep && co[1056] !== (bytes[84] >> 4 & 1)) begin errs[1056] = errs[1056] + 1; bad = bad + 1; if (errs[1056] <= 4) $display("  mismatch co[1056] node 676 at sample %0d", samples); end
        if (keep && co[1057] !== (bytes[92] >> 0 & 1)) begin errs[1057] = errs[1057] + 1; bad = bad + 1; if (errs[1057] <= 4) $display("  mismatch co[1057] node 736 at sample %0d", samples); end
        if (keep && co[1058] !== (bytes[99] >> 2 & 1)) begin errs[1058] = errs[1058] + 1; bad = bad + 1; if (errs[1058] <= 4) $display("  mismatch co[1058] node 794 at sample %0d", samples); end
        if (keep && co[1059] !== (bytes[102] >> 5 & 1)) begin errs[1059] = errs[1059] + 1; bad = bad + 1; if (errs[1059] <= 4) $display("  mismatch co[1059] node 821 at sample %0d", samples); end
        if (keep && co[1060] !== (bytes[115] >> 1 & 1)) begin errs[1060] = errs[1060] + 1; bad = bad + 1; if (errs[1060] <= 4) $display("  mismatch co[1060] node 921 at sample %0d", samples); end
        if (keep && co[1061] !== (bytes[117] >> 5 & 1)) begin errs[1061] = errs[1061] + 1; bad = bad + 1; if (errs[1061] <= 4) $display("  mismatch co[1061] node 941 at sample %0d", samples); end
        if (keep && co[1062] !== (bytes[125] >> 4 & 1)) begin errs[1062] = errs[1062] + 1; bad = bad + 1; if (errs[1062] <= 4) $display("  mismatch co[1062] node 1004 at sample %0d", samples); end
        if (keep && co[1063] !== (bytes[126] >> 7 & 1)) begin errs[1063] = errs[1063] + 1; bad = bad + 1; if (errs[1063] <= 4) $display("  mismatch co[1063] node 1015 at sample %0d", samples); end
        if (keep && co[1064] !== (bytes[130] >> 0 & 1)) begin errs[1064] = errs[1064] + 1; bad = bad + 1; if (errs[1064] <= 4) $display("  mismatch co[1064] node 1040 at sample %0d", samples); end
        if (keep && co[1065] !== (bytes[132] >> 2 & 1)) begin errs[1065] = errs[1065] + 1; bad = bad + 1; if (errs[1065] <= 4) $display("  mismatch co[1065] node 1058 at sample %0d", samples); end
        if (keep && co[1066] !== (bytes[132] >> 4 & 1)) begin errs[1066] = errs[1066] + 1; bad = bad + 1; if (errs[1066] <= 4) $display("  mismatch co[1066] node 1060 at sample %0d", samples); end
        if (keep && co[1067] !== (bytes[134] >> 0 & 1)) begin errs[1067] = errs[1067] + 1; bad = bad + 1; if (errs[1067] <= 4) $display("  mismatch co[1067] node 1072 at sample %0d", samples); end
        if (keep && co[1068] !== (bytes[142] >> 4 & 1)) begin errs[1068] = errs[1068] + 1; bad = bad + 1; if (errs[1068] <= 4) $display("  mismatch co[1068] node 1140 at sample %0d", samples); end
        if (keep && co[1069] !== (bytes[144] >> 0 & 1)) begin errs[1069] = errs[1069] + 1; bad = bad + 1; if (errs[1069] <= 4) $display("  mismatch co[1069] node 1152 at sample %0d", samples); end
        if (keep && co[1070] !== (bytes[144] >> 4 & 1)) begin errs[1070] = errs[1070] + 1; bad = bad + 1; if (errs[1070] <= 4) $display("  mismatch co[1070] node 1156 at sample %0d", samples); end
        if (keep && co[1071] !== (bytes[146] >> 4 & 1)) begin errs[1071] = errs[1071] + 1; bad = bad + 1; if (errs[1071] <= 4) $display("  mismatch co[1071] node 1172 at sample %0d", samples); end
        if (keep && co[1072] !== (bytes[150] >> 3 & 1)) begin errs[1072] = errs[1072] + 1; bad = bad + 1; if (errs[1072] <= 4) $display("  mismatch co[1072] node 1203 at sample %0d", samples); end
        if (keep && co[1073] !== (bytes[165] >> 2 & 1)) begin errs[1073] = errs[1073] + 1; bad = bad + 1; if (errs[1073] <= 4) $display("  mismatch co[1073] node 1322 at sample %0d", samples); end
        if (keep && co[1074] !== (bytes[167] >> 4 & 1)) begin errs[1074] = errs[1074] + 1; bad = bad + 1; if (errs[1074] <= 4) $display("  mismatch co[1074] node 1340 at sample %0d", samples); end
        if (keep && co[1075] !== (bytes[168] >> 4 & 1)) begin errs[1075] = errs[1075] + 1; bad = bad + 1; if (errs[1075] <= 4) $display("  mismatch co[1075] node 1348 at sample %0d", samples); end
        if (keep && co[1076] !== (bytes[170] >> 6 & 1)) begin errs[1076] = errs[1076] + 1; bad = bad + 1; if (errs[1076] <= 4) $display("  mismatch co[1076] node 1366 at sample %0d", samples); end
        if (keep && co[1077] !== (bytes[170] >> 7 & 1)) begin errs[1077] = errs[1077] + 1; bad = bad + 1; if (errs[1077] <= 4) $display("  mismatch co[1077] node 1367 at sample %0d", samples); end
        if (keep && co[1078] !== (bytes[175] >> 7 & 1)) begin errs[1078] = errs[1078] + 1; bad = bad + 1; if (errs[1078] <= 4) $display("  mismatch co[1078] node 1407 at sample %0d", samples); end
        if (keep && co[1079] !== (bytes[177] >> 6 & 1)) begin errs[1079] = errs[1079] + 1; bad = bad + 1; if (errs[1079] <= 4) $display("  mismatch co[1079] node 1422 at sample %0d", samples); end
        if (keep && co[1080] !== (bytes[180] >> 3 & 1)) begin errs[1080] = errs[1080] + 1; bad = bad + 1; if (errs[1080] <= 4) $display("  mismatch co[1080] node 1443 at sample %0d", samples); end
        if (keep && co[1081] !== (bytes[181] >> 6 & 1)) begin errs[1081] = errs[1081] + 1; bad = bad + 1; if (errs[1081] <= 4) $display("  mismatch co[1081] node 1454 at sample %0d", samples); end
        if (keep && co[1082] !== (bytes[183] >> 4 & 1)) begin errs[1082] = errs[1082] + 1; bad = bad + 1; if (errs[1082] <= 4) $display("  mismatch co[1082] node 1468 at sample %0d", samples); end
        if (keep && co[1083] !== (bytes[184] >> 7 & 1)) begin errs[1083] = errs[1083] + 1; bad = bad + 1; if (errs[1083] <= 4) $display("  mismatch co[1083] node 1479 at sample %0d", samples); end
        if (keep && co[1084] !== (bytes[192] >> 0 & 1)) begin errs[1084] = errs[1084] + 1; bad = bad + 1; if (errs[1084] <= 4) $display("  mismatch co[1084] node 1536 at sample %0d", samples); end
        if (keep && co[1085] !== (bytes[193] >> 3 & 1)) begin errs[1085] = errs[1085] + 1; bad = bad + 1; if (errs[1085] <= 4) $display("  mismatch co[1085] node 1547 at sample %0d", samples); end
        if (keep && co[1086] !== (bytes[194] >> 2 & 1)) begin errs[1086] = errs[1086] + 1; bad = bad + 1; if (errs[1086] <= 4) $display("  mismatch co[1086] node 1554 at sample %0d", samples); end
        if (keep && co[1087] !== (bytes[194] >> 6 & 1)) begin errs[1087] = errs[1087] + 1; bad = bad + 1; if (errs[1087] <= 4) $display("  mismatch co[1087] node 1558 at sample %0d", samples); end
        if (keep && co[1088] !== (bytes[195] >> 4 & 1)) begin errs[1088] = errs[1088] + 1; bad = bad + 1; if (errs[1088] <= 4) $display("  mismatch co[1088] node 1564 at sample %0d", samples); end
        if (keep && co[1089] !== (bytes[197] >> 7 & 1)) begin errs[1089] = errs[1089] + 1; bad = bad + 1; if (errs[1089] <= 4) $display("  mismatch co[1089] node 1583 at sample %0d", samples); end
        if (keep && co[1090] !== (bytes[207] >> 0 & 1)) begin errs[1090] = errs[1090] + 1; bad = bad + 1; if (errs[1090] <= 4) $display("  mismatch co[1090] node 1656 at sample %0d", samples); end
        if (keep && co[1091] !== (bytes[208] >> 2 & 1)) begin errs[1091] = errs[1091] + 1; bad = bad + 1; if (errs[1091] <= 4) $display("  mismatch co[1091] node 1666 at sample %0d", samples); end
        if (keep && co[1092] !== (bytes[210] >> 6 & 1)) begin errs[1092] = errs[1092] + 1; bad = bad + 1; if (errs[1092] <= 4) $display("  mismatch co[1092] node 1686 at sample %0d", samples); end
        if (keep && co[1093] !== (bytes[212] >> 0 & 1)) begin errs[1093] = errs[1093] + 1; bad = bad + 1; if (errs[1093] <= 4) $display("  mismatch co[1093] node 1696 at sample %0d", samples); end
        if (keep && co[1094] !== (bytes[212] >> 4 & 1)) begin errs[1094] = errs[1094] + 1; bad = bad + 1; if (errs[1094] <= 4) $display("  mismatch co[1094] node 1700 at sample %0d", samples); end
        if (keep && co[1095] !== (bytes[212] >> 7 & 1)) begin errs[1095] = errs[1095] + 1; bad = bad + 1; if (errs[1095] <= 4) $display("  mismatch co[1095] node 1703 at sample %0d", samples); end
        if (samples - skip >= limit) done = 1;
      end
    end
    for (i = 0; i < 1096; i = i + 1) if (errs[i] != 0) nodes_bad = nodes_bad + 1;
    $display("cloud: samples=%0d (checked %0d) nodes=1096 nodes_bad=%0d errors=%0d", samples, samples - skip, nodes_bad, bad);
    nbad = 0;
    for (i = 0; i < 1096; i = i + 1)
      if (errs[i] != 0 && nbad < 15) begin nbad = nbad + 1; $display("  co[%%0d] errs=%%0d", i, errs[i]); end
    $finish;
  end
endmodule
