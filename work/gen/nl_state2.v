// path-model latch block: 132 gap nodes (dpc decoders, clock gen,
// dynamic nodes).  nx = en ? (~down & up) : q
module nl_state2(input [286:0] gin, input [131:0] q, output [131:0] nx);

  // n_2 (2): 2 paths
  wire en0 = gin[19] | gin[34];
  wire dn0 = gin[19] | (gin[34] & ~gin[167]);
  wire up0 = (gin[34] & gin[167]);
  assign nx[0] = en0 ? (~dn0 & up0) : q[0];

  // n_7 (7): 3 paths
  wire en1 = gin[58] | gin[74] | gin[231];
  wire dn1 = gin[58] | gin[74];
  wire up1 = gin[231];
  assign nx[1] = en1 ? (~dn1 & up1) : q[1];

  // n_9 (9): 1 paths
  wire en2 = gin[136];
  wire dn2 = 1'b0;
  wire up2 = gin[136];
  assign nx[2] = en2 ? (~dn2 & up2) : q[2];

  // n_12 (12): 2 paths
  wire en3 = gin[6] | gin[34];
  wire dn3 = gin[6] | (gin[34] & ~gin[179]);
  wire up3 = (gin[34] & gin[179]);
  assign nx[3] = en3 ? (~dn3 & up3) : q[3];

  // n_37 (37): 3 paths
  wire en4 = gin[28] | gin[58] | gin[269];
  wire dn4 = gin[58] | gin[269];
  wire up4 = gin[28];
  assign nx[4] = en4 ? (~dn4 & up4) : q[4];

  // n_42 (42): 3 paths
  wire en5 = gin[58] | gin[70] | gin[265];
  wire dn5 = gin[58] | gin[265];
  wire up5 = gin[70];
  assign nx[5] = en5 ? (~dn5 & up5) : q[5];

  // n_74 (74): 2 paths
  wire en6 = gin[111] | gin[140];
  wire dn6 = (gin[111] & ~gin[217]) | (gin[140] & ~gin[277]);
  wire up6 = (gin[111] & gin[217]) | (gin[140] & gin[277]);
  assign nx[6] = en6 ? (~dn6 & up6) : q[6];

  // n_100 (100): 2 paths
  wire en7 = gin[127] | gin[162];
  wire dn7 = (gin[127] & ~gin[199]) | gin[162];
  wire up7 = (gin[127] & gin[199]);
  assign nx[7] = en7 ? (~dn7 & up7) : q[7];

  // n_106 (106): 2 paths
  wire en8 = gin[125] | gin[250];
  wire dn8 = (gin[125] & ~gin[113]) | gin[250];
  wire up8 = (gin[125] & gin[113]);
  assign nx[8] = en8 ? (~dn8 & up8) : q[8];

  // n_135 (135): 2 paths
  wire en9 = gin[18] | gin[84];
  wire dn9 = gin[18];
  wire up9 = gin[84];
  assign nx[9] = en9 ? (~dn9 & up9) : q[9];

  // n_137 (137): 2 paths
  wire en10 = gin[69] | gin[186];
  wire dn10 = (gin[69] & ~gin[83]) | gin[186];
  wire up10 = (gin[69] & gin[83]);
  assign nx[10] = en10 ? (~dn10 & up10) : q[10];

  // dpc27_SBADH (140): 2 paths
  wire en11 = gin[212] | gin[259];
  wire dn11 = gin[212];
  wire up11 = gin[259];
  assign nx[11] = en11 ? (~dn11 & up11) : q[11];

  // n_147 (147): 3 paths
  wire en12 = gin[58] | gin[178] | gin[240];
  wire dn12 = gin[58] | gin[178];
  wire up12 = gin[240];
  assign nx[12] = en12 ? (~dn12 & up12) : q[12];

  // n_150 (150): 2 paths
  wire en13 = gin[0] | gin[281];
  wire dn13 = gin[0] | (gin[281] & ~gin[97]);
  wire up13 = (gin[281] & gin[97]);
  assign nx[13] = en13 ? (~dn13 & up13) : q[13];

  // n_171 (171): 3 paths
  wire en14 = gin[91] | gin[151] | gin[164];
  wire dn14 = gin[91] | (gin[151] & ~gin[4]);
  wire up14 = (gin[151] & gin[4]) | gin[164];
  assign nx[14] = en14 ? (~dn14 & up14) : q[14];

  // n_202 (202): 3 paths
  wire en15 = gin[79] | gin[103] | gin[155];
  wire dn15 = (gin[79] & ~gin[101]) | gin[103] | gin[155];
  wire up15 = (gin[79] & gin[101]);
  assign nx[15] = en15 ? (~dn15 & up15) : q[15];

  // dpc29_0ADH17 (203): 2 paths
  wire en16 = gin[154] | gin[270];
  wire dn16 = gin[270];
  wire up16 = gin[154];
  assign nx[16] = en16 ? (~dn16 & up16) : q[16];

  // n_237 (237): 2 paths
  wire en17 = gin[111] | gin[140];
  wire dn17 = (gin[111] & ~gin[271]) | (gin[140] & ~gin[17]);
  wire up17 = (gin[111] & gin[271]) | (gin[140] & gin[17]);
  assign nx[17] = en17 ? (~dn17 & up17) : q[17];

  // n_298 (298): 3 paths
  wire en18 = gin[3] | gin[9] | gin[58];
  wire dn18 = gin[3] | gin[58];
  wire up18 = gin[9];
  assign nx[18] = en18 ? (~dn18 & up18) : q[18];

  // n_322 (322): 2 paths
  wire en19 = gin[91] | gin[164];
  wire dn19 = gin[164];
  wire up19 = gin[91];
  assign nx[19] = en19 ? (~dn19 & up19) : q[19];

  // n_343 (343): 2 paths
  wire en20 = gin[111] | gin[140];
  wire dn20 = (gin[111] & ~gin[93]) | (gin[140] & ~gin[215]);
  wire up20 = (gin[111] & gin[93]) | (gin[140] & gin[215]);
  assign nx[20] = en20 ? (~dn20 & up20) : q[20];

  // n_346 (346): 2 paths
  wire en21 = gin[151] | gin[228];
  wire dn21 = gin[151] | (gin[228] & ~gin[47]);
  wire up21 = (gin[228] & gin[47]);
  assign nx[21] = en21 ? (~dn21 & up21) : q[21];

  // n_356 (356): 2 paths
  wire en22 = gin[46] | gin[145];
  wire dn22 = (gin[46] & ~gin[27]) | gin[145];
  wire up22 = (gin[46] & gin[27]);
  assign nx[22] = en22 ? (~dn22 & up22) : q[22];

  // n_359 (359): 3 paths
  wire en23 = gin[67] | gin[151] | gin[224];
  wire dn23 = gin[67] | (gin[151] & ~gin[13]);
  wire up23 = (gin[151] & gin[13]) | gin[224];
  assign nx[23] = en23 ? (~dn23 & up23) : q[23];

  // n_367 (367): 2 paths
  wire en24 = gin[26] | gin[153];
  wire dn24 = (gin[26] & ~gin[175]) | gin[153];
  wire up24 = (gin[26] & gin[175]);
  assign nx[24] = en24 ? (~dn24 & up24) : q[24];

  // n_373 (373): 3 paths
  wire en25 = gin[58] | gin[237] | gin[286];
  wire dn25 = gin[58] | gin[286];
  wire up25 = gin[237];
  assign nx[25] = en25 ? (~dn25 & up25) : q[25];

  // n_380 (380): 2 paths
  wire en26 = gin[130] | gin[140];
  wire dn26 = gin[130] | (gin[140] & ~gin[173]);
  wire up26 = (gin[140] & gin[173]);
  assign nx[26] = en26 ? (~dn26 & up26) : q[26];

  // n_381 (381): 3 paths
  wire en27 = gin[151] | gin[218] | gin[234];
  wire dn27 = (gin[151] & ~gin[170]) | gin[234];
  wire up27 = (gin[151] & gin[170]) | gin[218];
  assign nx[27] = en27 ? (~dn27 & up27) : q[27];

  // n_387 (387): 2 paths
  wire en28 = gin[26] | gin[133];
  wire dn28 = (gin[26] & ~gin[143]) | gin[133];
  wire up28 = (gin[26] & gin[143]);
  assign nx[28] = en28 ? (~dn28 & up28) : q[28];

  // n_395 (395): 2 paths
  wire en29 = gin[34] | gin[226];
  wire dn29 = (gin[34] & ~gin[76]) | gin[226];
  wire up29 = (gin[34] & gin[76]);
  assign nx[29] = en29 ? (~dn29 & up29) : q[29];

  // n_426 (426): 2 paths
  wire en30 = gin[112] | gin[219];
  wire dn30 = gin[112] | (gin[219] & ~gin[227]);
  wire up30 = (gin[219] & gin[227]);
  assign nx[30] = en30 ? (~dn30 & up30) : q[30];

  // n_431 (431): 2 paths
  wire en31 = gin[151] | gin[260];
  wire dn31 = gin[151] | (gin[260] & ~gin[126]);
  wire up31 = (gin[260] & gin[126]);
  assign nx[31] = en31 ? (~dn31 & up31) : q[31];

  // n_454 (454): 2 paths
  wire en32 = gin[98] | gin[131];
  wire dn32 = gin[98] | (gin[131] & ~gin[152]);
  wire up32 = (gin[131] & gin[152]);
  assign nx[32] = en32 ? (~dn32 & up32) : q[32];

  // n_455 (455): 2 paths
  wire en33 = gin[41] | gin[168];
  wire dn33 = gin[41] | (gin[168] & ~gin[175]);
  wire up33 = (gin[168] & gin[175]);
  assign nx[33] = en33 ? (~dn33 & up33) : q[33];

  // n_475 (475): 2 paths
  wire en34 = gin[191] | gin[279];
  wire dn34 = gin[279];
  wire up34 = gin[191];
  assign nx[34] = en34 ? (~dn34 & up34) : q[34];

  // n_511 (511): 2 paths
  wire en35 = gin[89] | gin[174];
  wire dn35 = (gin[89] & ~gin[132]) | gin[174];
  wire up35 = (gin[89] & gin[132]);
  assign nx[35] = en35 ? (~dn35 & up35) : q[35];

  // n_520 (520): 3 paths
  wire en36 = gin[28] | gin[58] | gin[269];
  wire dn36 = gin[28] | gin[58];
  wire up36 = gin[269];
  assign nx[36] = en36 ? (~dn36 & up36) : q[36];

  // sync (539): 4 paths
  wire en37 = gin[66] | gin[66] | gin[71] | gin[71];
  wire dn37 = gin[71] | gin[71];
  wire up37 = gin[66] | gin[66];
  assign nx[37] = en37 ? (~dn37 & up37) : q[37];

  // n_545 (545): 2 paths
  wire en38 = gin[115] | gin[244];
  wire dn38 = (gin[115] & ~gin[96]) | gin[244];
  wire up38 = (gin[115] & gin[96]);
  assign nx[38] = en38 ? (~dn38 & up38) : q[38];

  // n_557 (557): 3 paths
  wire en39 = gin[56] | gin[62] | gin[65];
  wire dn39 = (gin[56] & ~gin[172]) | gin[62] | gin[65];
  wire up39 = (gin[56] & gin[172]);
  assign nx[39] = en39 ? (~dn39 & up39) : q[39];

  // n_569 (569): 2 paths
  wire en40 = gin[31] | gin[208];
  wire dn40 = (gin[31] & ~gin[199]) | gin[208];
  wire up40 = (gin[31] & gin[199]);
  assign nx[40] = en40 ? (~dn40 & up40) : q[40];

  // n_580 (580): 2 paths
  wire en41 = gin[118] | gin[210];
  wire dn41 = (gin[118] & ~gin[90]) | gin[210];
  wire up41 = (gin[118] & gin[90]);
  assign nx[41] = en41 ? (~dn41 & up41) : q[41];

  // n_585 (585): 2 paths
  wire en42 = gin[30] | gin[56];
  wire dn42 = gin[30] | (gin[56] & ~gin[2]);
  wire up42 = (gin[56] & gin[2]);
  assign nx[42] = en42 ? (~dn42 & up42) : q[42];

  // n_612 (612): 3 paths
  wire en43 = gin[58] | gin[237] | gin[286];
  wire dn43 = gin[58] | gin[237];
  wire up43 = gin[286];
  assign nx[43] = en43 ? (~dn43 & up43) : q[43];

  // n_619 (619): 2 paths
  wire en44 = gin[10] | gin[109];
  wire dn44 = (gin[10] & ~gin[107]) | gin[109];
  wire up44 = (gin[10] & gin[107]);
  assign nx[44] = en44 ? (~dn44 & up44) : q[44];

  // n_633 (633): 1 paths
  wire en45 = gin[151];
  wire dn45 = (gin[151] & ~q[78]);
  wire up45 = (gin[151] & q[78]);
  assign nx[45] = en45 ? (~dn45 & up45) : q[45];

  // n_634 (634): 2 paths
  wire en46 = gin[202] | gin[278];
  wire dn46 = gin[278];
  wire up46 = gin[202];
  assign nx[46] = en46 ? (~dn46 & up46) : q[46];

  // n_635 (635): 3 paths
  wire en47 = gin[151] | gin[160] | gin[249];
  wire dn47 = (gin[151] & ~gin[45]) | gin[160];
  wire up47 = (gin[151] & gin[45]) | gin[249];
  assign nx[47] = en47 ? (~dn47 & up47) : q[47];

  // n_643 (643): 3 paths
  wire en48 = gin[58] | gin[70] | gin[265];
  wire dn48 = gin[58] | gin[70];
  wire up48 = gin[265];
  assign nx[48] = en48 ? (~dn48 & up48) : q[48];

  // n_656 (656): 2 paths
  wire en49 = gin[95] | gin[123];
  wire dn49 = gin[95] | (gin[123] & ~gin[257]);
  wire up49 = (gin[123] & gin[257]);
  assign nx[49] = en49 ? (~dn49 & up49) : q[49];

  // n_661 (661): 2 paths
  wire en50 = gin[194] | gin[262];
  wire dn50 = (gin[194] & ~gin[90]) | gin[262];
  wire up50 = (gin[194] & gin[90]);
  assign nx[50] = en50 ? (~dn50 & up50) : q[50];

  // n_703 (703): 2 paths
  wire en51 = gin[111] | gin[140];
  wire dn51 = (gin[111] & ~gin[29]) | (gin[140] & ~gin[147]);
  wire up51 = (gin[111] & gin[29]) | (gin[140] & gin[147]);
  assign nx[51] = en51 ? (~dn51 & up51) : q[51];

  // n_711 (711): 2 paths
  wire en52 = gin[120] | gin[208];
  wire dn52 = (gin[120] & ~gin[114]) | gin[208];
  wire up52 = (gin[120] & gin[114]);
  assign nx[52] = en52 ? (~dn52 & up52) : q[52];

  // n_724 (724): 2 paths
  wire en53 = gin[111] | gin[140];
  wire dn53 = (gin[111] & ~gin[64]) | (gin[140] & ~gin[49]);
  wire up53 = (gin[111] & gin[64]) | (gin[140] & gin[49]);
  assign nx[53] = en53 ? (~dn53 & up53) : q[53];

  // n_742 (742): 2 paths
  wire en54 = gin[51] | gin[151];
  wire dn54 = (gin[51] & ~gin[134]) | gin[151];
  wire up54 = (gin[51] & gin[134]);
  assign nx[54] = en54 ? (~dn54 & up54) : q[54];

  // n_766 (766): 2 paths
  wire en55 = gin[196] | gin[273];
  wire dn55 = (gin[196] & ~gin[77]) | gin[273];
  wire up55 = (gin[196] & gin[77]);
  assign nx[55] = en55 ? (~dn55 & up55) : q[55];

  // n_793 (793): 2 paths
  wire en56 = gin[236] | gin[258];
  wire dn56 = gin[236] | (gin[258] & ~gin[195]);
  wire up56 = (gin[258] & gin[195]);
  assign nx[56] = en56 ? (~dn56 & up56) : q[56];

  // n_798 (798): 3 paths
  wire en57 = gin[44] | gin[58] | gin[116];
  wire dn57 = gin[44] | gin[58];
  wire up57 = gin[116];
  assign nx[57] = en57 ? (~dn57 & up57) : q[57];

  // n_816 (816): 2 paths
  wire en58 = gin[124] | gin[146];
  wire dn58 = (gin[124] & ~gin[190]) | gin[146];
  wire up58 = (gin[124] & gin[190]);
  assign nx[58] = en58 ? (~dn58 & up58) : q[58];

  // n_826 (826): 2 paths
  wire en59 = gin[218] | gin[234];
  wire dn59 = gin[218];
  wire up59 = gin[234];
  assign nx[59] = en59 ? (~dn59 & up59) : q[59];

  // n_835 (835): 3 paths
  wire en60 = gin[50] | gin[144] | gin[283];
  wire dn60 = gin[50] | (gin[144] & ~gin[201]) | gin[283];
  wire up60 = (gin[144] & gin[201]);
  assign nx[60] = en60 ? (~dn60 & up60) : q[60];

  // n_856 (856): 2 paths
  wire en61 = gin[50] | gin[283];
  wire dn61 = gin[50] | (gin[283] & ~gin[144]);
  wire up61 = (gin[283] & gin[144]);
  assign nx[61] = en61 ? (~dn61 & up61) : q[61];

  // dpc43_DL/DB (863): 2 paths
  wire en62 = gin[203] | gin[254];
  wire dn62 = gin[203];
  wire up62 = gin[254];
  assign nx[62] = en62 ? (~dn62 & up62) : q[62];

  // n_869 (869): 3 paths
  wire en63 = gin[122] | gin[151] | gin[233];
  wire dn63 = gin[122] | (gin[151] & ~gin[188]);
  wire up63 = (gin[151] & gin[188]) | gin[233];
  assign nx[63] = en63 ? (~dn63 & up63) : q[63];

  // n_881 (881): 2 paths
  wire en64 = gin[87] | gin[151];
  wire dn64 = (gin[87] & ~gin[54]) | gin[151];
  wire up64 = (gin[87] & gin[54]);
  assign nx[64] = en64 ? (~dn64 & up64) : q[64];

  // n_886 (886): 2 paths
  wire en65 = gin[151] | gin[159];
  wire dn65 = gin[151] | (gin[159] & ~gin[156]);
  wire up65 = (gin[159] & gin[156]);
  assign nx[65] = en65 ? (~dn65 & up65) : q[65];

  // n_891 (891): 2 paths
  wire en66 = gin[42] | gin[151];
  wire dn66 = (gin[42] & ~gin[165]) | gin[151];
  wire up66 = (gin[42] & gin[165]);
  assign nx[66] = en66 ? (~dn66 & up66) : q[66];

  // n_903 (903): 3 paths
  wire en67 = gin[21] | gin[196] | gin[207];
  wire dn67 = gin[21] | (gin[196] & ~gin[268]) | gin[207];
  wire up67 = (gin[196] & gin[268]);
  assign nx[67] = en67 ? (~dn67 & up67) : q[67];

  // n_911 (911): 3 paths
  wire en68 = gin[11] | gin[139] | gin[222];
  wire dn68 = (gin[11] & ~gin[108]) | gin[139] | gin[222];
  wire up68 = (gin[11] & gin[108]);
  assign nx[68] = en68 ? (~dn68 & up68) : q[68];

  // n_912 (912): 2 paths
  wire en69 = gin[34] | gin[242];
  wire dn69 = (gin[34] & ~gin[214]) | gin[242];
  wire up69 = (gin[34] & gin[214]);
  assign nx[69] = en69 ? (~dn69 & up69) : q[69];

  // n_914 (914): 3 paths
  wire en70 = gin[112] | gin[219] | gin[227];
  wire dn70 = gin[112] | gin[219] | (gin[227] & ~gin[80]);
  wire up70 = (gin[227] & gin[80]);
  assign nx[70] = en70 ? (~dn70 & up70) : q[70];

  // n_922 (922): 2 paths
  wire en71 = gin[40] | gin[99];
  wire dn71 = (gin[40] & ~gin[253]) | gin[99];
  wire up71 = (gin[40] & gin[253]);
  assign nx[71] = en71 ? (~dn71 & up71) : q[71];

  // n_949 (949): 2 paths
  wire en72 = gin[12] | gin[220];
  wire dn72 = (gin[12] & ~gin[85]) | gin[220];
  wire up72 = (gin[12] & gin[85]);
  assign nx[72] = en72 ? (~dn72 & up72) : q[72];

  // n_963 (963): 2 paths
  wire en73 = gin[160] | gin[249];
  wire dn73 = gin[249];
  wire up73 = gin[160];
  assign nx[73] = en73 ? (~dn73 & up73) : q[73];

  // n_972 (972): 4 paths
  wire en74 = gin[52] | gin[61] | gin[264] | gin[282];
  wire dn74 = gin[52] | (gin[61] & ~gin[225]) | (gin[264] & ~gin[225]) | gin[282];
  wire up74 = (gin[61] & gin[225]) | (gin[264] & gin[225]);
  assign nx[74] = en74 ? (~dn74 & up74) : q[74];

  // n_999 (999): 3 paths
  wire en75 = gin[151] | gin[191] | gin[279];
  wire dn75 = (gin[151] & ~gin[104]) | gin[191];
  wire up75 = (gin[151] & gin[104]) | gin[279];
  assign nx[75] = en75 ? (~dn75 & up75) : q[75];

  // n_1030 (1030): 4 paths
  wire en76 = gin[39] | gin[92] | gin[119] | gin[239];
  wire dn76 = (gin[39] & ~gin[55]) | (gin[92] & ~gin[55]) | gin[119] | gin[239];
  wire up76 = (gin[39] & gin[55]) | (gin[92] & gin[55]);
  assign nx[76] = en76 ? (~dn76 & up76) : q[76];

  // n_1041 (1041): 2 paths
  wire en77 = gin[158] | gin[206];
  wire dn77 = gin[158];
  wire up77 = gin[206];
  assign nx[77] = en77 ? (~dn77 & up77) : q[77];

  // n_1059 (1059): 1 paths
  wire en78 = gin[151];
  wire dn78 = (gin[151] & ~q[45]);
  wire up78 = (gin[151] & q[45]);
  assign nx[78] = en78 ? (~dn78 & up78) : q[78];

  // n_1076 (1076): 3 paths
  wire en79 = gin[58] | gin[178] | gin[240];
  wire dn79 = gin[58] | gin[240];
  wire up79 = gin[178];
  assign nx[79] = en79 ? (~dn79 & up79) : q[79];

  // n_1080 (1080): 2 paths
  wire en80 = gin[127] | gin[169];
  wire dn80 = gin[127] | (gin[169] & ~gin[114]);
  wire up80 = (gin[169] & gin[114]);
  assign nx[80] = en80 ? (~dn80 & up80) : q[80];

  // n_1092 (1092): 3 paths
  wire en81 = gin[16] | gin[38] | gin[141];
  wire dn81 = gin[16] | (gin[38] & ~gin[79]) | gin[141];
  wire up81 = (gin[38] & gin[79]);
  assign nx[81] = en81 ? (~dn81 & up81) : q[81];

  // n_1100 (1100): 3 paths
  wire en82 = gin[151] | gin[180] | gin[275];
  wire dn82 = (gin[151] & ~gin[20]) | gin[180];
  wire up82 = (gin[151] & gin[20]) | gin[275];
  assign nx[82] = en82 ? (~dn82 & up82) : q[82];

  // n_1103 (1103): 2 paths
  wire en83 = gin[36] | gin[204];
  wire dn83 = (gin[36] & ~gin[183]) | gin[204];
  wire up83 = (gin[36] & gin[183]);
  assign nx[83] = en83 ? (~dn83 & up83) : q[83];

  // n_1105 (1105): 2 paths
  wire en84 = gin[229] | gin[285];
  wire dn84 = gin[229];
  wire up84 = gin[285];
  assign nx[84] = en84 ? (~dn84 & up84) : q[84];

  // n_1118 (1118): 2 paths
  wire en85 = gin[25] | gin[102];
  wire dn85 = gin[25] | (gin[102] & ~gin[95]);
  wire up85 = (gin[102] & gin[95]);
  assign nx[85] = en85 ? (~dn85 & up85) : q[85];

  // n_1151 (1151): 2 paths
  wire en86 = gin[33] | gin[209];
  wire dn86 = (gin[33] & ~gin[24]) | gin[209];
  wire up86 = (gin[33] & gin[24]);
  assign nx[86] = en86 ? (~dn86 & up86) : q[86];

  // n_1183 (1183): 2 paths
  wire en87 = gin[111] | gin[140];
  wire dn87 = (gin[111] & ~gin[261]) | (gin[140] & ~gin[88]);
  wire up87 = (gin[111] & gin[261]) | (gin[140] & gin[88]);
  assign nx[87] = en87 ? (~dn87 & up87) : q[87];

  // n_1189 (1189): 2 paths
  wire en88 = gin[161] | gin[284];
  wire dn88 = gin[161] | (gin[284] & ~gin[37]);
  wire up88 = (gin[284] & gin[37]);
  assign nx[88] = en88 ? (~dn88 & up88) : q[88];

  // n_1191 (1191): 2 paths
  wire en89 = gin[23] | gin[197];
  wire dn89 = gin[197];
  wire up89 = gin[23];
  assign nx[89] = en89 ? (~dn89 & up89) : q[89];

  // n_1198 (1198): 2 paths
  wire en90 = gin[230] | gin[251];
  wire dn90 = (gin[230] & ~gin[100]) | gin[251];
  wire up90 = (gin[230] & gin[100]);
  assign nx[90] = en90 ? (~dn90 & up90) : q[90];

  // n_1247 (1247): 3 paths
  wire en91 = gin[5] | gin[111] | gin[111];
  wire dn91 = gin[111] | gin[111];
  wire up91 = gin[5];
  assign nx[91] = en91 ? (~dn91 & up91) : q[91];

  // n_1249 (1249): 2 paths
  wire en92 = gin[198] | gin[211];
  wire dn92 = (gin[198] & ~gin[100]) | gin[211];
  wire up92 = (gin[198] & gin[100]);
  assign nx[92] = en92 ? (~dn92 & up92) : q[92];

  // n_1254 (1254): 3 paths
  wire en93 = gin[23] | gin[151] | gin[197];
  wire dn93 = gin[23] | (gin[151] & ~gin[216]);
  wire up93 = (gin[151] & gin[216]) | gin[197];
  assign nx[93] = en93 ? (~dn93 & up93) : q[93];

  // n_1264 (1264): 2 paths
  wire en94 = gin[72] | gin[96];
  wire dn94 = gin[72] | (gin[96] & ~gin[200]);
  wire up94 = (gin[96] & gin[200]);
  assign nx[94] = en94 ? (~dn94 & up94) : q[94];

  // n_1278 (1278): 2 paths
  wire en95 = gin[73] | gin[129];
  wire dn95 = gin[73] | (gin[129] & ~gin[272]);
  wire up95 = (gin[129] & gin[272]);
  assign nx[95] = en95 ? (~dn95 & up95) : q[95];

  // n_1279 (1279): 2 paths
  wire en96 = gin[94] | gin[157];
  wire dn96 = gin[94] | (gin[157] & ~gin[57]);
  wire up96 = (gin[157] & gin[57]);
  assign nx[96] = en96 ? (~dn96 & up96) : q[96];

  // n_1296 (1296): 2 paths
  wire en97 = gin[67] | gin[224];
  wire dn97 = gin[224];
  wire up97 = gin[67];
  assign nx[97] = en97 ? (~dn97 & up97) : q[97];

  // n_1325 (1325): 3 paths
  wire en98 = gin[14] | gin[58] | gin[121];
  wire dn98 = gin[58] | gin[121];
  wire up98 = gin[14];
  assign nx[98] = en98 ? (~dn98 & up98) : q[98];

  // n_1362 (1362): 2 paths
  wire en99 = gin[94] | gin[142];
  wire dn99 = (gin[94] & ~gin[97]) | gin[142];
  wire up99 = (gin[94] & gin[97]);
  assign nx[99] = en99 ? (~dn99 & up99) : q[99];

  // n_1365 (1365): 2 paths
  wire en100 = gin[34] | gin[135];
  wire dn100 = (gin[34] & ~gin[177]) | gin[135];
  wire up100 = (gin[34] & gin[177]);
  assign nx[100] = en100 ? (~dn100 & up100) : q[100];

  // n_1378 (1378): 2 paths
  wire en101 = gin[111] | gin[140];
  wire dn101 = (gin[111] & ~gin[148]) | (gin[140] & ~gin[263]);
  wire up101 = (gin[111] & gin[148]) | (gin[140] & gin[263]);
  assign nx[101] = en101 ? (~dn101 & up101) : q[101];

  // n_1406 (1406): 3 paths
  wire en102 = gin[12] | gin[85] | gin[220];
  wire dn102 = gin[12] | (gin[85] & ~gin[274]) | gin[220];
  wire up102 = (gin[85] & gin[274]);
  assign nx[102] = en102 ? (~dn102 & up102) : q[102];

  // n_1417 (1417): 2 paths
  wire en103 = gin[105] | gin[117];
  wire dn103 = gin[117];
  wire up103 = gin[105];
  assign nx[103] = en103 ? (~dn103 & up103) : q[103];

  // n_1426 (1426): 2 paths
  wire en104 = gin[40] | gin[276];
  wire dn104 = gin[40] | (gin[276] & ~gin[132]);
  wire up104 = (gin[276] & gin[132]);
  assign nx[104] = en104 ? (~dn104 & up104) : q[104];

  // n_1445 (1445): 2 paths
  wire en105 = gin[40] | gin[245];
  wire dn105 = (gin[40] & ~gin[246]) | gin[245];
  wire up105 = (gin[40] & gin[246]);
  assign nx[105] = en105 ? (~dn105 & up105) : q[105];

  // n_1456 (1456): 2 paths
  wire en106 = gin[34] | gin[110];
  wire dn106 = (gin[34] & ~gin[68]) | gin[110];
  wire up106 = (gin[34] & gin[68]);
  assign nx[106] = en106 ? (~dn106 & up106) : q[106];

  // n_1467 (1467): 2 paths
  wire en107 = gin[59] | gin[189];
  wire dn107 = gin[189];
  wire up107 = gin[59];
  assign nx[107] = en107 ? (~dn107 & up107) : q[107];

  // n_1470 (1470): 2 paths
  wire en108 = gin[185] | gin[232];
  wire dn108 = gin[185] | (gin[232] & ~gin[48]);
  wire up108 = (gin[232] & gin[48]);
  assign nx[108] = en108 ? (~dn108 & up108) : q[108];

  // n_1480 (1480): 3 paths
  wire en109 = gin[241] | gin[255] | gin[256];
  wire dn109 = gin[241] | (gin[255] & ~gin[60]) | (gin[256] & ~gin[60]);
  wire up109 = (gin[255] & gin[60]) | (gin[256] & gin[60]);
  assign nx[109] = en109 ? (~dn109 & up109) : q[109];

  // n_1501 (1501): 3 paths
  wire en110 = gin[3] | gin[9] | gin[58];
  wire dn110 = gin[9] | gin[58];
  wire up110 = gin[3];
  assign nx[110] = en110 ? (~dn110 & up110) : q[110];

  // n_1508 (1508): 2 paths
  wire en111 = gin[8] | gin[128];
  wire dn111 = gin[8] | (gin[128] & ~gin[182]);
  wire up111 = (gin[128] & gin[182]);
  assign nx[111] = en111 ? (~dn111 & up111) : q[111];

  // n_1510 (1510): 2 paths
  wire en112 = gin[163] | gin[213];
  wire dn112 = gin[163] | (gin[213] & ~gin[187]);
  wire up112 = (gin[213] & gin[187]);
  assign nx[112] = en112 ? (~dn112 & up112) : q[112];

  // n_1538 (1538): 2 paths
  wire en113 = gin[144] | gin[171];
  wire dn113 = (gin[144] & ~gin[243]) | gin[171];
  wire up113 = (gin[144] & gin[243]);
  assign nx[113] = en113 ? (~dn113 & up113) : q[113];

  // n_1545 (1545): 2 paths
  wire en114 = gin[43] | gin[166];
  wire dn114 = gin[166];
  wire up114 = gin[43];
  assign nx[114] = en114 ? (~dn114 & up114) : q[114];

  // n_1555 (1555): 2 paths
  wire en115 = gin[53] | gin[69];
  wire dn115 = (gin[53] & ~gin[184]) | gin[69];
  wire up115 = (gin[53] & gin[184]);
  assign nx[115] = en115 ? (~dn115 & up115) : q[115];

  // n_1559 (1559): 2 paths
  wire en116 = gin[86] | gin[280];
  wire dn116 = gin[86] | (gin[280] & ~gin[78]);
  wire up116 = (gin[280] & gin[78]);
  assign nx[116] = en116 ? (~dn116 & up116) : q[116];

  // n_1563 (1563): 2 paths
  wire en117 = gin[63] | gin[221];
  wire dn117 = (gin[63] & ~gin[1]) | gin[221];
  wire up117 = (gin[63] & gin[1]);
  assign nx[117] = en117 ? (~dn117 & up117) : q[117];

  // n_1568 (1568): 3 paths
  wire en118 = gin[193] | gin[223] | gin[252];
  wire dn118 = gin[193] | gin[223] | (gin[252] & ~gin[181]);
  wire up118 = (gin[252] & gin[181]);
  assign nx[118] = en118 ? (~dn118 & up118) : q[118];

  // n_1584 (1584): 2 paths
  wire en119 = gin[0] | gin[138];
  wire dn119 = (gin[0] & ~gin[57]) | gin[138];
  wire up119 = (gin[0] & gin[57]);
  assign nx[119] = en119 ? (~dn119 & up119) : q[119];

  // n_1590 (1590): 2 paths
  wire en120 = gin[111] | gin[140];
  wire dn120 = (gin[111] & ~gin[176]) | (gin[140] & ~gin[267]);
  wire up120 = (gin[111] & gin[176]) | (gin[140] & gin[267]);
  assign nx[120] = en120 ? (~dn120 & up120) : q[120];

  // n_1598 (1598): 2 paths
  wire en121 = gin[106] | gin[248];
  wire dn121 = gin[106] | (gin[248] & ~gin[37]);
  wire up121 = (gin[248] & gin[37]);
  assign nx[121] = en121 ? (~dn121 & up121) : q[121];

  // n_1608 (1608): 2 paths
  wire en122 = gin[122] | gin[233];
  wire dn122 = gin[233];
  wire up122 = gin[122];
  assign nx[122] = en122 ? (~dn122 & up122) : q[122];

  // n_1615 (1615): 2 paths
  wire en123 = gin[34] | gin[150];
  wire dn123 = (gin[34] & ~gin[75]) | gin[150];
  wire up123 = (gin[34] & gin[75]);
  assign nx[123] = en123 ? (~dn123 & up123) : q[123];

  // n_1616 (1616): 2 paths
  wire en124 = gin[7] | gin[266];
  wire dn124 = gin[7] | (gin[266] & ~gin[48]);
  wire up124 = (gin[266] & gin[48]);
  assign nx[124] = en124 ? (~dn124 & up124) : q[124];

  // n_1633 (1633): 2 paths
  wire en125 = gin[22] | gin[32];
  wire dn125 = gin[22];
  wire up125 = gin[32];
  assign nx[125] = en125 ? (~dn125 & up125) : q[125];

  // n_1639 (1639): 2 paths
  wire en126 = gin[81] | gin[192];
  wire dn126 = gin[192];
  wire up126 = gin[81];
  assign nx[126] = en126 ? (~dn126 & up126) : q[126];

  // n_1644 (1644): 2 paths
  wire en127 = gin[15] | gin[238];
  wire dn127 = gin[15] | (gin[238] & ~gin[246]);
  wire up127 = (gin[238] & gin[246]);
  assign nx[127] = en127 ? (~dn127 & up127) : q[127];

  // n_1659 (1659): 2 paths
  wire en128 = gin[82] | gin[85];
  wire dn128 = gin[82] | (gin[85] & ~gin[137]);
  wire up128 = (gin[85] & gin[137]);
  assign nx[128] = en128 ? (~dn128 & up128) : q[128];

  // n_1692 (1692): 2 paths
  wire en129 = gin[35] | gin[40];
  wire dn129 = gin[35] | (gin[40] & ~gin[175]);
  wire up129 = (gin[40] & gin[175]);
  assign nx[129] = en129 ? (~dn129 & up129) : q[129];

  // n_1706 (1706): 2 paths
  wire en130 = gin[60] | gin[149];
  wire dn130 = (gin[60] & ~gin[247]) | gin[149];
  wire up130 = (gin[60] & gin[247]);
  assign nx[130] = en130 ? (~dn130 & up130) : q[130];

  // n_1723 (1723): 2 paths
  wire en131 = gin[205] | gin[235];
  wire dn131 = (gin[205] & ~gin[48]) | gin[235];
  wire up131 = (gin[205] & gin[48]);
  assign nx[131] = en131 ? (~dn131 & up131) : q[131];
endmodule
