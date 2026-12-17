// main state block: 385 latches (charge nodes of the 6502 netlist)
// nx = en ? (~down & up) : q     (0 dominance on the data side)
module nl_state_main(input [518:0] gin, input [384:0] q, output [384:0] nx);

  // n_2 (2): 2 paths
  wire en0 = nx[37] | gin[69];
  wire dn0 = nx[37] | (gin[69] & ~gin[305]);
  wire up0 = (gin[69] & gin[305]);
  assign nx[0] = en0 ? (~dn0 & up0) : q[0];

  // n_7 (7): 3 paths
  wire en1 = nx[80] | gin[137] | gin[420];
  wire dn1 = nx[80] | gin[137];
  wire up1 = gin[420];
  assign nx[1] = en1 ? (~dn1 & up1) : q[1];

  // n_12 (12): 2 paths
  wire en2 = gin[11] | gin[69];
  wire dn2 = gin[11] | (gin[69] & ~gin[327]);
  wire up2 = (gin[69] & gin[327]);
  assign nx[2] = en2 ? (~dn2 & up2) : q[2];

  // adh6 (13): 6 paths
  wire en3 = gin[12] | gin[15] | nx[34] | nx[49] | gin[274] | nx[269];
  wire dn3 = (gin[12] & ~gin[295]) | (gin[15] & ~nx[345]) | (nx[34] & ~nx[294]) | nx[49] | (nx[269] & ~gin[187]);
  wire up3 = (gin[12] & gin[295]) | (gin[15] & nx[345]) | (nx[34] & nx[294]) | gin[274] | (nx[269] & gin[187]);
  assign nx[3] = en3 ? (~dn3 & up3) : q[3];

  // n_18 (18): 1 paths
  wire en4 = gin[202];
  wire dn4 = (gin[202] & ~gin[138]);
  wire up4 = (gin[202] & gin[138]);
  assign nx[4] = en4 ? (~dn4 & up4) : q[4];

  // n_24 (24): 1 paths
  wire en5 = gin[202];
  wire dn5 = (gin[202] & ~gin[305]);
  wire up5 = (gin[202] & gin[305]);
  assign nx[5] = en5 ? (~dn5 & up5) : q[5];

  // #ABL7 (28): 2 paths
  wire en6 = gin[183] | gin[274];
  wire dn6 = (gin[183] & ~nx[131]) | (gin[274] & ~nx[43]);
  wire up6 = (gin[183] & nx[131]) | (gin[274] & nx[43]);
  assign nx[6] = en6 ? (~dn6 & up6) : q[6];

  // p0 (32): 1 paths
  wire en7 = gin[202];
  wire dn7 = (gin[202] & ~gin[319]);
  wire up7 = (gin[202] & gin[319]);
  assign nx[7] = en7 ? (~dn7 & up7) : q[7];

  // n_37 (37): 3 paths
  wire en8 = gin[60] | nx[80] | gin[479];
  wire dn8 = nx[80] | gin[479];
  wire up8 = gin[60];
  assign nx[8] = en8 ? (~dn8 & up8) : q[8];

  // n_42 (42): 3 paths
  wire en9 = nx[80] | gin[131] | gin[472];
  wire dn9 = nx[80] | gin[472];
  wire up9 = gin[131];
  assign nx[9] = en9 ? (~dn9 & up9) : q[9];

  // n_43 (43): 3 paths
  wire en10 = gin[202] | gin[202] | gin[235];
  wire dn10 = gin[202] | gin[202];
  wire up10 = gin[235];
  assign nx[10] = en10 ? (~dn10 & up10) : q[10];

  // pipeVectorA2 (45): 1 paths
  wire en11 = gin[274];
  wire dn11 = (gin[274] & ~gin[512]);
  wire up11 = (gin[274] & gin[512]);
  assign nx[11] = en11 ? (~dn11 & up11) : q[11];

  // n_47 (47): 1 paths
  wire en12 = gin[202];
  wire dn12 = (gin[202] & ~gin[122]);
  wire up12 = (gin[202] & gin[122]);
  assign nx[12] = en12 ? (~dn12 & up12) : q[12];

  // pch5 (49): 2 paths
  wire en13 = gin[15] | gin[214];
  wire dn13 = (gin[15] & ~nx[115]) | (gin[214] & ~gin[388]);
  wire up13 = (gin[15] & nx[115]) | (gin[214] & gin[388]);
  assign nx[13] = en13 ? (~dn13 & up13) : q[13];

  // n_50 (50): 1 paths
  wire en14 = gin[202];
  wire dn14 = (gin[202] & ~gin[400]);
  wire up14 = (gin[202] & gin[400]);
  assign nx[14] = en14 ? (~dn14 & up14) : q[14];

  // adh1 (52): 6 paths
  wire en15 = gin[12] | gin[15] | nx[34] | nx[49] | gin[274] | nx[269];
  wire dn15 = (gin[12] & ~gin[26]) | (gin[15] & ~nx[63]) | (nx[34] & ~nx[260]) | nx[49] | (nx[269] & ~gin[57]);
  wire up15 = (gin[12] & gin[26]) | (gin[15] & nx[63]) | (nx[34] & nx[260]) | gin[274] | (nx[269] & gin[57]);
  assign nx[15] = en15 ? (~dn15 & up15) : q[15];

  // n_55 (55): 1 paths
  wire en16 = gin[274];
  wire dn16 = (gin[274] & ~gin[3]);
  wire up16 = (gin[274] & gin[3]);
  assign nx[16] = en16 ? (~dn16 & up16) : q[16];

  // pipeUNK34 (56): 1 paths
  wire en17 = gin[274];
  wire dn17 = (gin[274] & ~gin[232]);
  wire up17 = (gin[274] & gin[232]);
  assign nx[17] = en17 ? (~dn17 & up17) : q[17];

  // n_66 (66): 3 paths
  wire en18 = gin[108] | gin[237] | gin[274];
  wire dn18 = gin[108] | (gin[274] & ~nx[29]);
  wire up18 = gin[237] | (gin[274] & nx[29]);
  assign nx[18] = en18 ? (~dn18 & up18) : q[18];

  // p7 (69): 1 paths
  wire en19 = gin[202];
  wire dn19 = (gin[202] & ~gin[356]);
  wire up19 = (gin[202] & gin[356]);
  assign nx[19] = en19 ? (~dn19 & up19) : q[19];

  // pipeUNK27 (73): 1 paths
  wire en20 = gin[274];
  wire dn20 = (gin[274] & ~gin[271]);
  wire up20 = (gin[274] & gin[271]);
  assign nx[20] = en20 ? (~dn20 & up20) : q[20];

  // n_74 (74): 2 paths
  wire en21 = gin[202] | gin[249];
  wire dn21 = (gin[202] & ~gin[390]) | (gin[249] & ~gin[496]);
  wire up21 = (gin[202] & gin[390]) | (gin[249] & gin[496]);
  assign nx[21] = en21 ? (~dn21 & up21) : q[21];

  // n_86 (86): 3 paths
  wire en22 = gin[274] | gin[370] | gin[497];
  wire dn22 = (gin[274] & ~nx[84]) | gin[370];
  wire up22 = (gin[274] & nx[84]) | gin[497];
  assign nx[22] = en22 ? (~dn22 & up22) : q[22];

  // n_88 (88): 1 paths
  wire en23 = gin[274];
  wire dn23 = (gin[274] & ~gin[154]);
  wire up23 = (gin[274] & gin[154]);
  assign nx[23] = en23 ? (~dn23 & up23) : q[23];

  // #ABH3 (92): 2 paths
  wire en24 = gin[231] | gin[274];
  wire dn24 = (gin[231] & ~nx[373]) | (gin[274] & ~nx[82]);
  wire up24 = (gin[231] & nx[373]) | (gin[274] & nx[82]);
  assign nx[24] = en24 ? (~dn24 & up24) : q[24];

  // n_94 (94): 1 paths
  wire en25 = gin[202];
  wire dn25 = (gin[202] & ~gin[489]);
  wire up25 = (gin[202] & gin[489]);
  assign nx[25] = en25 ? (~dn25 & up25) : q[25];

  // n_95 (95): 1 paths
  wire en26 = gin[202];
  wire dn26 = (gin[202] & ~gin[407]);
  wire up26 = (gin[202] & gin[407]);
  assign nx[26] = en26 ? (~dn26 & up26) : q[26];

  // n_100 (100): 2 paths
  wire en27 = gin[229] | gin[298];
  wire dn27 = (gin[229] & ~gin[364]) | gin[298];
  wire up27 = (gin[229] & gin[364]);
  assign nx[27] = en27 ? (~dn27 & up27) : q[27];

  // n_101 (101): 1 paths
  wire en28 = gin[202];
  wire dn28 = (gin[202] & ~gin[344]);
  wire up28 = (gin[202] & gin[344]);
  assign nx[28] = en28 ? (~dn28 & up28) : q[28];

  // #ABL1 (107): 2 paths
  wire en29 = gin[183] | gin[274];
  wire dn29 = (gin[183] & ~nx[100]) | (gin[274] & ~nx[18]);
  wire up29 = (gin[183] & nx[100]) | (gin[274] & nx[18]);
  assign nx[29] = en29 ? (~dn29 & up29) : q[29];

  // notidl0 (116): 1 paths
  wire en30 = gin[274];
  wire dn30 = (gin[274] & ~gin[205]);
  wire up30 = (gin[274] & gin[205]);
  assign nx[30] = en30 ? (~dn30 & up30) : q[30];

  // adl6 (121): 7 paths
  wire en31 = gin[120] | gin[127] | gin[128] | gin[274] | gin[296] | gin[437] | gin[459];
  wire dn31 = (gin[120] & ~nx[87]) | (gin[127] & ~gin[66]) | (gin[128] & ~gin[433]) | (gin[296] & ~gin[98]) | (gin[437] & ~gin[177]) | (gin[459] & ~gin[295]);
  wire up31 = (gin[120] & nx[87]) | (gin[127] & gin[66]) | (gin[128] & gin[433]) | gin[274] | (gin[296] & gin[98]) | (gin[437] & gin[177]) | (gin[459] & gin[295]);
  assign nx[31] = en31 ? (~dn31 & up31) : q[31];

  // n_135 (135): 2 paths
  wire en32 = gin[36] | gin[153];
  wire dn32 = gin[36];
  wire up32 = gin[153];
  assign nx[32] = en32 ? (~dn32 & up32) : q[32];

  // n_138 (138): 3 paths
  wire en33 = gin[274] | gin[291] | gin[374];
  wire dn33 = (gin[274] & ~nx[194]) | gin[374];
  wire up33 = (gin[274] & nx[194]) | gin[291];
  assign nx[33] = en33 ? (~dn33 & up33) : q[33];

  // dpc27_SBADH (140): 2 paths
  wire en34 = gin[382] | gin[466];
  wire dn34 = gin[382];
  wire up34 = gin[466];
  assign nx[34] = en34 ? (~dn34 & up34) : q[34];

  // n_147 (147): 3 paths
  wire en35 = nx[80] | gin[324] | gin[435];
  wire dn35 = nx[80] | gin[324];
  wire up35 = gin[435];
  assign nx[35] = en35 ? (~dn35 & up35) : q[35];

  // n_150 (150): 2 paths
  wire en36 = gin[2] | gin[500];
  wire dn36 = gin[2] | (gin[500] & ~gin[174]);
  wire up36 = (gin[500] & gin[174]);
  assign nx[36] = en36 ? (~dn36 & up36) : q[36];

  // pipeUNK39 (151): 1 paths
  wire en37 = gin[274];
  wire dn37 = (gin[274] & ~gin[130]);
  wire up37 = (gin[274] & gin[130]);
  assign nx[37] = en37 ? (~dn37 & up37) : q[37];

  // #ABL0 (153): 2 paths
  wire en38 = gin[183] | gin[274];
  wire dn38 = (gin[183] & ~nx[59]) | (gin[274] & ~nx[246]);
  wire up38 = (gin[183] & nx[59]) | (gin[274] & nx[246]);
  assign nx[38] = en38 ? (~dn38 & up38) : q[38];

  // notdor7 (158): 1 paths
  wire en39 = gin[202];
  wire dn39 = (gin[202] & ~gin[225]);
  wire up39 = (gin[202] & gin[225]);
  assign nx[39] = en39 ? (~dn39 & up39) : q[39];

  // DC78.phi2 (164): 1 paths
  wire en40 = gin[274];
  wire dn40 = (gin[274] & ~gin[100]);
  wire up40 = (gin[274] & gin[100]);
  assign nx[40] = en40 ? (~dn40 & up40) : q[40];

  // sb5 (166): 12 paths
  wire en41 = gin[37] | nx[34] | gin[95] | gin[160] | gin[228] | gin[247] | gin[274] | gin[310] | gin[358] | gin[379] | gin[507] | gin[508];
  wire dn41 = (gin[37] & ~gin[92]) | (nx[34] & ~nx[115]) | (gin[95] & ~gin[175]) | (gin[160] & ~nx[124]) | (gin[228] & ~gin[212]) | (gin[247] & ~nx[245]) | (gin[310] & ~nx[330]) | (gin[358] & ~gin[169]) | (gin[379] & ~gin[168]) | (gin[507] & ~gin[234]) | (gin[508] & ~gin[83]);
  wire up41 = (gin[37] & gin[92]) | (nx[34] & nx[115]) | (gin[95] & gin[175]) | (gin[160] & nx[124]) | (gin[228] & gin[212]) | (gin[247] & nx[245]) | gin[274] | (gin[310] & nx[330]) | (gin[358] & gin[169]) | (gin[379] & gin[168]) | (gin[507] & gin[234]) | (gin[508] & gin[83]);
  assign nx[41] = en41 ? (~dn41 & up41) : q[41];

  // pipeVectorA1 (170): 1 paths
  wire en42 = gin[274];
  wire dn42 = (gin[274] & ~gin[337]);
  wire up42 = (gin[274] & gin[337]);
  assign nx[42] = en42 ? (~dn42 & up42) : q[42];

  // n_171 (171): 3 paths
  wire en43 = gin[163] | gin[274] | gin[301];
  wire dn43 = gin[163] | (gin[274] & ~nx[6]);
  wire up43 = (gin[274] & nx[6]) | gin[301];
  assign nx[43] = en43 ? (~dn43 & up43) : q[43];

  // s1 (183): 2 paths
  wire en44 = gin[188] | gin[247];
  wire dn44 = (gin[188] & ~gin[196]) | (gin[247] & ~nx[260]);
  wire up44 = (gin[188] & gin[196]) | (gin[247] & nx[260]);
  assign nx[44] = en44 ? (~dn44 & up44) : q[44];

  // n_190 (190): 1 paths
  wire en45 = gin[274];
  wire dn45 = (gin[274] & ~gin[332]);
  wire up45 = (gin[274] & gin[332]);
  assign nx[45] = en45 ? (~dn45 & up45) : q[45];

  // pipeUNK37 (197): 1 paths
  wire en46 = gin[274];
  wire dn46 = (gin[274] & ~gin[275]);
  wire up46 = (gin[274] & gin[275]);
  assign nx[46] = en46 ? (~dn46 & up46) : q[46];

  // pipeUNK09 (199): 1 paths
  wire en47 = gin[274];
  wire dn47 = (gin[274] & ~gin[97]);
  wire up47 = (gin[274] & gin[97]);
  assign nx[47] = en47 ? (~dn47 & up47) : q[47];

  // n_202 (202): 3 paths
  wire en48 = gin[142] | gin[185] | gin[285];
  wire dn48 = (gin[142] & ~gin[180]) | gin[185] | gin[285];
  wire up48 = (gin[142] & gin[180]);
  assign nx[48] = en48 ? (~dn48 & up48) : q[48];

  // dpc29_0ADH17 (203): 2 paths
  wire en49 = gin[284] | gin[480];
  wire dn49 = gin[480];
  wire up49 = gin[284];
  assign nx[49] = en49 ? (~dn49 & up49) : q[49];

  // pch7 (205): 2 paths
  wire en50 = gin[15] | gin[214];
  wire dn50 = (gin[15] & ~nx[343]) | (gin[214] & ~gin[365]);
  wire up50 = (gin[15] & nx[343]) | (gin[214] & gin[365]);
  assign nx[50] = en50 ? (~dn50 & up50) : q[50];

  // n_210 (210): 3 paths
  wire en51 = gin[46] | gin[65] | gin[274];
  wire dn51 = gin[65] | (gin[274] & ~nx[334]);
  wire up51 = gin[46] | (gin[274] & nx[334]);
  assign nx[51] = en51 ? (~dn51 & up51) : q[51];

  // dpc19_ADDSB7 (214): 2 paths
  wire en52 = gin[203] | gin[260];
  wire dn52 = gin[260];
  wire up52 = gin[203];
  assign nx[52] = en52 ? (~dn52 & up52) : q[52];

  // pipeUNK07 (215): 1 paths
  wire en53 = gin[274];
  wire dn53 = (gin[274] & ~gin[409]);
  wire up53 = (gin[274] & gin[409]);
  assign nx[53] = en53 ? (~dn53 & up53) : q[53];

  // notdor0 (222): 1 paths
  wire en54 = gin[202];
  wire dn54 = (gin[202] & ~gin[502]);
  wire up54 = (gin[202] & gin[502]);
  assign nx[54] = en54 ? (~dn54 & up54) : q[54];

  // n_223 (223): 1 paths
  wire en55 = gin[202];
  wire dn55 = (gin[202] & ~gin[366]);
  wire up55 = (gin[202] & gin[366]);
  assign nx[55] = en55 ? (~dn55 & up55) : q[55];

  // n_226 (226): 1 paths
  wire en56 = gin[202];
  wire dn56 = (gin[202] & ~gin[328]);
  wire up56 = (gin[202] & gin[328]);
  assign nx[56] = en56 ? (~dn56 & up56) : q[56];

  // ab8 (230): 4 paths
  wire en57 = nx[89] | nx[89] | nx[195] | nx[195];
  wire dn57 = nx[89] | nx[89];
  wire up57 = nx[195] | nx[195];
  assign nx[57] = en57 ? (~dn57 & up57) : q[57];

  // n_237 (237): 2 paths
  wire en58 = gin[202] | gin[249];
  wire dn58 = (gin[202] & ~gin[482]) | (gin[249] & ~gin[34]);
  wire up58 = (gin[202] & gin[482]) | (gin[249] & gin[34]);
  assign nx[58] = en58 ? (~dn58 & up58) : q[58];

  // n_246 (246): 2 paths
  wire en59 = gin[183] | gin[202];
  wire dn59 = (gin[183] & ~nx[38]) | (gin[202] & ~gin[35]);
  wire up59 = (gin[183] & nx[38]) | (gin[202] & gin[35]);
  assign nx[59] = en59 ? (~dn59 & up59) : q[59];

  // #aluresult1 (250): 6 paths
  wire en60 = gin[17] | nx[83] | gin[167] | gin[265] | gin[274] | gin[494];
  wire dn60 = (gin[17] & ~gin[41]) | (nx[83] & ~gin[192]) | (gin[167] & ~gin[236]) | (gin[265] & ~gin[283]) | (gin[274] & ~gin[198]) | (gin[494] & ~gin[278]);
  wire up60 = (gin[17] & gin[41]) | (nx[83] & gin[192]) | (gin[167] & gin[236]) | (gin[265] & gin[283]) | (gin[274] & gin[198]) | (gin[494] & gin[278]);
  assign nx[60] = en60 ? (~dn60 & up60) : q[60];

  // n_266 (266): 1 paths
  wire en61 = gin[274];
  wire dn61 = (gin[274] & ~gin[304]);
  wire up61 = (gin[274] & gin[304]);
  assign nx[61] = en61 ? (~dn61 & up61) : q[61];

  // #ABH6 (289): 2 paths
  wire en62 = gin[231] | gin[274];
  wire dn62 = (gin[231] & ~nx[335]) | (gin[274] & ~nx[147]);
  wire up62 = (gin[231] & nx[335]) | (gin[274] & nx[147]);
  assign nx[62] = en62 ? (~dn62 & up62) : q[62];

  // pch1 (292): 2 paths
  wire en63 = gin[15] | gin[214];
  wire dn63 = (gin[15] & ~nx[15]) | (gin[214] & ~gin[57]);
  wire up63 = (gin[15] & nx[15]) | (gin[214] & gin[57]);
  assign nx[63] = en63 ? (~dn63 & up63) : q[63];

  // pipeUNK20 (294): 1 paths
  wire en64 = gin[274];
  wire dn64 = (gin[274] & ~gin[4]);
  wire up64 = (gin[274] & gin[4]);
  assign nx[64] = en64 ? (~dn64 & up64) : q[64];

  // #NMIP (297): 2 paths
  wire en65 = nx[236] | gin[416];
  wire dn65 = nx[236] | (gin[416] & ~nx[77]);
  wire up65 = (gin[416] & nx[77]);
  assign nx[65] = en65 ? (~dn65 & up65) : q[65];

  // n_298 (298): 3 paths
  wire en66 = gin[8] | gin[18] | nx[80];
  wire dn66 = gin[8] | nx[80];
  wire up66 = gin[18];
  assign nx[66] = en66 ? (~dn66 & up66) : q[66];

  // #aluresult7 (304): 6 paths
  wire en67 = gin[17] | nx[83] | gin[167] | gin[265] | gin[274] | gin[494];
  wire dn67 = (gin[17] & ~gin[417]) | (gin[167] & ~gin[393]) | (gin[265] & ~gin[155]) | (gin[274] & ~gin[340]) | (gin[494] & ~gin[47]);
  wire up67 = (gin[17] & gin[417]) | nx[83] | (gin[167] & gin[393]) | (gin[265] & gin[155]) | (gin[274] & gin[340]) | (gin[494] & gin[47]);
  assign nx[67] = en67 ? (~dn67 & up67) : q[67];

  // n_310 (310): 2 paths
  wire en68 = gin[249] | gin[274];
  wire dn68 = (gin[249] & ~nx[173]) | (gin[274] & ~gin[52]);
  wire up68 = (gin[249] & nx[173]) | (gin[274] & gin[52]);
  assign nx[68] = en68 ? (~dn68 & up68) : q[68];

  // adh3 (315): 6 paths
  wire en69 = gin[12] | gin[15] | nx[34] | nx[49] | gin[274] | nx[269];
  wire dn69 = (gin[12] & ~gin[492]) | (gin[15] & ~nx[134]) | (nx[34] & ~nx[265]) | nx[49] | (nx[269] & ~gin[38]);
  wire up69 = (gin[12] & gin[492]) | (gin[15] & nx[134]) | (nx[34] & nx[265]) | gin[274] | (nx[269] & gin[38]);
  assign nx[69] = en69 ? (~dn69 & up69) : q[69];

  // n_316 (316): 2 paths
  wire en70 = gin[287] | gin[351];
  wire dn70 = (gin[287] & ~gin[477]) | gin[351];
  wire up70 = (gin[287] & gin[477]);
  assign nx[70] = en70 ? (~dn70 & up70) : q[70];

  // n_322 (322): 2 paths
  wire en71 = gin[163] | gin[301];
  wire dn71 = gin[301];
  wire up71 = gin[163];
  assign nx[71] = en71 ? (~dn71 & up71) : q[71];

  // n_323 (323): 1 paths
  wire en72 = gin[202];
  wire dn72 = (gin[202] & ~gin[281]);
  wire up72 = (gin[202] & gin[281]);
  assign nx[72] = en72 ? (~dn72 & up72) : q[72];

  // n_330 (330): 3 paths
  wire en73 = gin[158] | gin[202] | nx[191];
  wire dn73 = (gin[158] & ~gin[251]) | (gin[202] & ~nx[160]) | nx[191];
  wire up73 = (gin[158] & gin[251]) | (gin[202] & nx[160]);
  assign nx[73] = en73 ? (~dn73 & up73) : q[73];

  // pipeUNK08 (338): 1 paths
  wire en74 = gin[274];
  wire dn74 = (gin[274] & ~gin[71]);
  wire up74 = (gin[274] & gin[71]);
  assign nx[74] = en74 ? (~dn74 & up74) : q[74];

  // n_339 (339): 1 paths
  wire en75 = gin[274];
  wire dn75 = (gin[274] & ~gin[181]);
  wire up75 = (gin[274] & gin[181]);
  assign nx[75] = en75 ? (~dn75 & up75) : q[75];

  // n_343 (343): 2 paths
  wire en76 = gin[202] | gin[249];
  wire dn76 = (gin[202] & ~gin[165]) | (gin[249] & ~gin[387]);
  wire up76 = (gin[202] & gin[165]) | (gin[249] & gin[387]);
  assign nx[76] = en76 ? (~dn76 & up76) : q[76];

  // n_346 (346): 2 paths
  wire en77 = gin[274] | gin[416];
  wire dn77 = gin[274] | (gin[416] & ~nx[65]);
  wire up77 = (gin[416] & nx[65]);
  assign nx[77] = en77 ? (~dn77 & up77) : q[77];

  // p3 (348): 1 paths
  wire en78 = gin[202];
  wire dn78 = (gin[202] & ~gin[443]);
  wire up78 = (gin[202] & gin[443]);
  assign nx[78] = en78 ? (~dn78 & up78) : q[78];

  // ab13 (349): 4 paths
  wire en79 = nx[205] | nx[205] | nx[360] | nx[360];
  wire dn79 = nx[205] | nx[205];
  wire up79 = nx[360] | nx[360];
  assign nx[79] = en79 ? (~dn79 & up79) : q[79];

  // RnWstretched (353): 3 paths
  wire en80 = gin[70] | gin[70] | gin[302];
  wire dn80 = gin[70] | gin[70];
  wire up80 = gin[302];
  assign nx[80] = en80 ? (~dn80 & up80) : q[80];

  // pipeVectorA0 (357): 1 paths
  wire en81 = gin[274];
  wire dn81 = (gin[274] & ~gin[211]);
  wire up81 = (gin[274] & gin[211]);
  assign nx[81] = en81 ? (~dn81 & up81) : q[81];

  // n_359 (359): 3 paths
  wire en82 = gin[123] | gin[274] | gin[399];
  wire dn82 = gin[123] | (gin[274] & ~nx[24]);
  wire up82 = (gin[274] & nx[24]) | gin[399];
  assign nx[82] = en82 ? (~dn82 & up82) : q[82];

  // dpc14_SRS (362): 2 paths
  wire en83 = gin[458] | gin[463];
  wire dn83 = gin[458];
  wire up83 = gin[463];
  assign nx[83] = en83 ? (~dn83 & up83) : q[83];

  // #ABL4 (364): 2 paths
  wire en84 = gin[183] | gin[274];
  wire dn84 = (gin[183] & ~nx[175]) | (gin[274] & ~nx[22]);
  wire up84 = (gin[183] & nx[175]) | (gin[274] & nx[22]);
  assign nx[84] = en84 ? (~dn84 & up84) : q[84];

  // n_367 (367): 2 paths
  wire en85 = gin[55] | gin[279];
  wire dn85 = (gin[55] & ~gin[319]) | gin[279];
  wire up85 = (gin[55] & gin[319]);
  assign nx[85] = en85 ? (~dn85 & up85) : q[85];

  // n_373 (373): 3 paths
  wire en86 = nx[80] | gin[430] | gin[516];
  wire dn86 = nx[80] | gin[516];
  wire up86 = gin[430];
  assign nx[86] = en86 ? (~dn86 & up86) : q[86];

  // pcl6 (377): 2 paths
  wire en87 = gin[120] | gin[258];
  wire dn87 = (gin[120] & ~nx[31]) | (gin[258] & ~gin[433]);
  wire up87 = (gin[120] & nx[31]) | (gin[258] & gin[433]);
  assign nx[87] = en87 ? (~dn87 & up87) : q[87];

  // n_380 (380): 2 paths
  wire en88 = gin[233] | gin[249];
  wire dn88 = gin[233] | (gin[249] & ~gin[316]);
  wire up88 = (gin[249] & gin[316]);
  assign nx[88] = en88 ? (~dn88 & up88) : q[88];

  // n_381 (381): 3 paths
  wire en89 = gin[274] | gin[391] | gin[425];
  wire dn89 = (gin[274] & ~nx[241]) | gin[425];
  wire up89 = (gin[274] & nx[241]) | gin[391];
  assign nx[89] = en89 ? (~dn89 & up89) : q[89];

  // n_393 (393): 1 paths
  wire en90 = gin[274];
  wire dn90 = (gin[274] & ~gin[354]);
  wire up90 = (gin[274] & gin[354]);
  assign nx[90] = en90 ? (~dn90 & up90) : q[90];

  // notalu0 (394): 1 paths
  wire en91 = gin[274];
  wire dn91 = (gin[274] & ~nx[221]);
  wire up91 = (gin[274] & nx[221]);
  assign nx[91] = en91 ? (~dn91 & up91) : q[91];

  // n_395 (395): 2 paths
  wire en92 = gin[69] | nx[302];
  wire dn92 = (gin[69] & ~gin[139]) | nx[302];
  wire up92 = (gin[69] & gin[139]);
  assign nx[92] = en92 ? (~dn92 & up92) : q[92];

  // n_398 (398): 1 paths
  wire en93 = gin[274];
  wire dn93 = (gin[274] & ~gin[232]);
  wire up93 = (gin[274] & gin[232]);
  assign nx[93] = en93 ? (~dn93 & up93) : q[93];

  // ab11 (399): 4 paths
  wire en94 = nx[82] | nx[82] | nx[289] | nx[289];
  wire dn94 = nx[82] | nx[82];
  wire up94 = nx[289] | nx[289];
  assign nx[94] = en94 ? (~dn94 & up94) : q[94];

  // n_402 (402): 1 paths
  wire en95 = gin[202];
  wire dn95 = (gin[202] & ~gin[49]);
  wire up95 = (gin[202] & gin[49]);
  assign nx[95] = en95 ? (~dn95 & up95) : q[95];

  // adh0 (407): 6 paths
  wire en96 = gin[12] | gin[15] | nx[34] | gin[62] | gin[274] | nx[269];
  wire dn96 = (gin[12] & ~gin[206]) | (gin[15] & ~nx[374]) | (nx[34] & ~gin[16]) | gin[62] | (nx[269] & ~gin[517]);
  wire up96 = (gin[12] & gin[206]) | (gin[15] & nx[374]) | (nx[34] & gin[16]) | gin[274] | (nx[269] & gin[517]);
  assign nx[96] = en96 ? (~dn96 & up96) : q[96];

  // n_408 (408): 1 paths
  wire en97 = gin[274];
  wire dn97 = (gin[274] & ~gin[389]);
  wire up97 = (gin[274] & gin[389]);
  assign nx[97] = en97 ? (~dn97 & up97) : q[97];

  // adl0 (413): 8 paths
  wire en98 = gin[59] | gin[120] | gin[127] | gin[128] | gin[274] | gin[296] | gin[437] | gin[459];
  wire dn98 = gin[59] | (gin[120] & ~nx[258]) | (gin[127] & ~gin[287]) | (gin[128] & ~gin[145]) | (gin[296] & ~gin[117]) | (gin[437] & ~gin[99]) | (gin[459] & ~gin[206]);
  wire up98 = (gin[120] & nx[258]) | (gin[127] & gin[287]) | (gin[128] & gin[145]) | gin[274] | (gin[296] & gin[117]) | (gin[437] & gin[99]) | (gin[459] & gin[206]);
  assign nx[98] = en98 ? (~dn98 & up98) : q[98];

  // n_415 (415): 1 paths
  wire en99 = gin[274];
  wire dn99 = (gin[274] & ~gin[361]);
  wire up99 = (gin[274] & gin[361]);
  assign nx[99] = en99 ? (~dn99 & up99) : q[99];

  // n_416 (416): 2 paths
  wire en100 = gin[183] | gin[202];
  wire dn100 = (gin[183] & ~nx[29]) | (gin[202] & ~gin[297]);
  wire up100 = (gin[183] & nx[29]) | (gin[202] & gin[297]);
  assign nx[100] = en100 ? (~dn100 & up100) : q[100];

  // n_426 (426): 2 paths
  wire en101 = gin[204] | gin[392];
  wire dn101 = gin[204] | (gin[392] & ~gin[412]);
  wire up101 = (gin[392] & gin[412]);
  assign nx[101] = en101 ? (~dn101 & up101) : q[101];

  // #ABH7 (429): 2 paths
  wire en102 = gin[231] | gin[274];
  wire dn102 = (gin[231] & ~nx[119]) | (gin[274] & ~nx[154]);
  wire up102 = (gin[231] & nx[119]) | (gin[274] & nx[154]);
  assign nx[102] = en102 ? (~dn102 & up102) : q[102];

  // short-circuit-branch-add (430): 4 paths
  wire en103 = gin[202] | gin[220] | gin[241] | gin[429];
  wire dn103 = (gin[202] & ~nx[350]) | (gin[220] & ~gin[136]) | gin[241] | (gin[429] & ~gin[55]);
  wire up103 = (gin[202] & nx[350]) | (gin[220] & gin[136]) | (gin[429] & gin[55]);
  assign nx[103] = en103 ? (~dn103 & up103) : q[103];

  // n_431 (431): 2 paths
  wire en104 = gin[274] | gin[467];
  wire dn104 = gin[274] | (gin[467] & ~nx[191]);
  wire up104 = (gin[467] & nx[191]);
  assign nx[104] = en104 ? (~dn104 & up104) : q[104];

  // pipeUNK06 (443): 1 paths
  wire en105 = gin[274];
  wire dn105 = (gin[274] & ~gin[151]);
  wire up105 = (gin[274] & gin[151]);
  assign nx[105] = en105 ? (~dn105 & up105) : q[105];

  // pipephi2Reset0 (449): 1 paths
  wire en106 = gin[274];
  wire dn106 = (gin[274] & ~gin[19]);
  wire up106 = (gin[274] & gin[19]);
  assign nx[106] = en106 ? (~dn106 & up106) : q[106];

  // n_452 (452): 2 paths
  wire en107 = gin[201] | gin[395];
  wire dn107 = (gin[201] & ~gin[192]) | gin[395];
  wire up107 = (gin[201] & gin[192]);
  assign nx[107] = en107 ? (~dn107 & up107) : q[107];

  // n_454 (454): 2 paths
  wire en108 = gin[176] | gin[239];
  wire dn108 = gin[176] | (gin[239] & ~gin[276]);
  wire up108 = (gin[239] & gin[276]);
  assign nx[108] = en108 ? (~dn108 & up108) : q[108];

  // n_455 (455): 2 paths
  wire en109 = gin[82] | gin[308];
  wire dn109 = gin[82] | (gin[308] & ~gin[319]);
  wire up109 = (gin[308] & gin[319]);
  assign nx[109] = en109 ? (~dn109 & up109) : q[109];

  // pipeUNK40 (456): 1 paths
  wire en110 = gin[274];
  wire dn110 = (gin[274] & ~gin[51]);
  wire up110 = (gin[274] & gin[51]);
  assign nx[110] = en110 ? (~dn110 & up110) : q[110];

  // n_459 (459): 1 paths
  wire en111 = gin[274];
  wire dn111 = (gin[274] & ~gin[239]);
  wire up111 = (gin[274] & gin[239]);
  assign nx[111] = en111 ? (~dn111 & up111) : q[111];

  // n_460 (460): 1 paths
  wire en112 = gin[274];
  wire dn112 = (gin[274] & ~gin[176]);
  wire up112 = (gin[274] & gin[176]);
  assign nx[112] = en112 ? (~dn112 & up112) : q[112];

  // n_463 (463): 2 paths
  wire en113 = gin[183] | gin[202];
  wire dn113 = (gin[183] & ~nx[334]) | (gin[202] & ~gin[329]);
  wire up113 = (gin[183] & nx[334]) | (gin[202] & gin[329]);
  assign nx[113] = en113 ? (~dn113 & up113) : q[113];

  // n_475 (475): 2 paths
  wire en114 = gin[346] | gin[498];
  wire dn114 = gin[498];
  wire up114 = gin[346];
  assign nx[114] = en114 ? (~dn114 & up114) : q[114];

  // adh5 (483): 6 paths
  wire en115 = gin[12] | gin[15] | nx[34] | nx[49] | gin[274] | nx[269];
  wire dn115 = (gin[12] & ~gin[413]) | (gin[15] & ~nx[13]) | (nx[34] & ~nx[41]) | nx[49] | (nx[269] & ~gin[388]);
  wire up115 = (gin[12] & gin[413]) | (gin[15] & nx[13]) | (nx[34] & nx[41]) | gin[274] | (nx[269] & gin[388]);
  assign nx[115] = en115 ? (~dn115 & up115) : q[115];

  // idb7 (493): 8 paths
  wire en116 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[306] | gin[310] | gin[394];
  wire dn116 = (gin[68] & ~gin[365]) | (gin[84] & ~gin[487]) | (gin[243] & ~gin[455]) | (nx[202] & ~gin[347]) | (gin[306] & ~gin[404]) | (gin[310] & ~nx[232]) | (gin[394] & ~gin[462]);
  wire up116 = (gin[68] & gin[365]) | (gin[84] & gin[487]) | (gin[243] & gin[455]) | (nx[202] & gin[347]) | gin[274] | (gin[306] & gin[404]) | (gin[310] & nx[232]) | (gin[394] & gin[462]);
  assign nx[116] = en116 ? (~dn116 & up116) : q[116];

  // pch2 (502): 2 paths
  wire en117 = gin[15] | gin[214];
  wire dn117 = (gin[15] & ~nx[371]) | (gin[214] & ~gin[444]);
  wire up117 = (gin[15] & nx[371]) | (gin[214] & gin[444]);
  assign nx[117] = en117 ? (~dn117 & up117) : q[117];

  // n_511 (511): 2 paths
  wire en118 = gin[161] | gin[317];
  wire dn118 = (gin[161] & ~gin[240]) | gin[317];
  wire up118 = (gin[161] & gin[240]);
  assign nx[118] = en118 ? (~dn118 & up118) : q[118];

  // n_514 (514): 2 paths
  wire en119 = gin[202] | gin[231];
  wire dn119 = (gin[202] & ~gin[147]) | (gin[231] & ~nx[102]);
  wire up119 = (gin[202] & gin[147]) | (gin[231] & nx[102]);
  assign nx[119] = en119 ? (~dn119 & up119) : q[119];

  // n_520 (520): 3 paths
  wire en120 = gin[60] | nx[80] | gin[479];
  wire dn120 = gin[60] | nx[80];
  wire up120 = gin[479];
  assign nx[120] = en120 ? (~dn120 & up120) : q[120];

  // n_521 (521): 1 paths
  wire en121 = gin[274];
  wire dn121 = (gin[274] & ~gin[402]);
  wire up121 = (gin[274] & gin[402]);
  assign nx[121] = en121 ? (~dn121 & up121) : q[121];

  // n_524 (524): 2 paths
  wire en122 = gin[183] | gin[202];
  wire dn122 = (gin[183] & ~nx[293]) | (gin[202] & ~gin[457]);
  wire up122 = (gin[183] & nx[293]) | (gin[202] & gin[457]);
  assign nx[122] = en122 ? (~dn122 & up122) : q[122];

  // notdor1 (527): 1 paths
  wire en123 = gin[202];
  wire dn123 = (gin[202] & ~gin[438]);
  wire up123 = (gin[202] & gin[438]);
  assign nx[123] = en123 ? (~dn123 & up123) : q[123];

  // alua5 (530): 2 paths
  wire en124 = gin[160] | gin[288];
  wire dn124 = (gin[160] & ~nx[41]) | gin[288];
  wire up124 = (gin[160] & nx[41]);
  assign nx[124] = en124 ? (~dn124 & up124) : q[124];

  // sync (539): 4 paths
  wire en125 = gin[121] | gin[121] | gin[132] | gin[132];
  wire dn125 = gin[132] | gin[132];
  wire up125 = gin[121] | gin[121];
  assign nx[125] = en125 ? (~dn125 & up125) : q[125];

  // n_557 (557): 3 paths
  wire en126 = gin[103] | gin[114] | gin[119];
  wire dn126 = (gin[103] & ~gin[315]) | gin[114] | gin[119];
  wire up126 = (gin[103] & gin[315]);
  assign nx[126] = en126 ? (~dn126 & up126) : q[126];

  // #notRdy0.delay (559): 1 paths
  wire en127 = gin[274];
  wire dn127 = (gin[274] & ~gin[173]);
  wire up127 = (gin[274] & gin[173]);
  assign nx[127] = en127 ? (~dn127 & up127) : q[127];

  // pipeUNK22 (561): 1 paths
  wire en128 = gin[274];
  wire dn128 = (gin[274] & ~gin[10]);
  wire up128 = (gin[274] & gin[10]);
  assign nx[128] = en128 ? (~dn128 & up128) : q[128];

  // n_562 (562): 1 paths
  wire en129 = gin[202];
  wire dn129 = (gin[202] & ~gin[184]);
  wire up129 = (gin[202] & gin[184]);
  assign nx[129] = en129 ? (~dn129 & up129) : q[129];

  // n_569 (569): 2 paths
  wire en130 = gin[64] | gin[377];
  wire dn130 = (gin[64] & ~gin[364]) | gin[377];
  wire up130 = (gin[64] & gin[364]);
  assign nx[130] = en130 ? (~dn130 & up130) : q[130];

  // n_577 (577): 2 paths
  wire en131 = gin[183] | gin[202];
  wire dn131 = (gin[183] & ~nx[6]) | (gin[202] & ~gin[307]);
  wire up131 = (gin[183] & nx[6]) | (gin[202] & gin[307]);
  assign nx[131] = en131 ? (~dn131 & up131) : q[131];

  // n_580 (580): 2 paths
  wire en132 = gin[215] | gin[381];
  wire dn132 = (gin[215] & ~gin[162]) | gin[381];
  wire up132 = (gin[215] & gin[162]);
  assign nx[132] = en132 ? (~dn132 & up132) : q[132];

  // n_581 (581): 1 paths
  wire en133 = gin[274];
  wire dn133 = (gin[274] & ~gin[89]);
  wire up133 = (gin[274] & gin[89]);
  assign nx[133] = en133 ? (~dn133 & up133) : q[133];

  // pch3 (584): 2 paths
  wire en134 = gin[15] | gin[214];
  wire dn134 = (gin[15] & ~nx[69]) | (gin[214] & ~gin[38]);
  wire up134 = (gin[15] & nx[69]) | (gin[214] & gin[38]);
  assign nx[134] = en134 ? (~dn134 & up134) : q[134];

  // n_585 (585): 2 paths
  wire en135 = gin[63] | gin[103];
  wire dn135 = gin[63] | (gin[103] & ~gin[6]);
  wire up135 = (gin[103] & gin[6]);
  assign nx[135] = en135 ? (~dn135 & up135) : q[135];

  // n_590 (590): 1 paths
  wire en136 = gin[202];
  wire dn136 = (gin[202] & ~gin[353]);
  wire up136 = (gin[202] & gin[353]);
  assign nx[136] = en136 ? (~dn136 & up136) : q[136];

  // n_597 (597): 1 paths
  wire en137 = gin[202];
  wire dn137 = (gin[202] & ~gin[396]);
  wire up137 = (gin[202] & gin[396]);
  assign nx[137] = en137 ? (~dn137 & up137) : q[137];

  // n_599 (599): 1 paths
  wire en138 = gin[202];
  wire dn138 = (gin[202] & ~gin[156]);
  wire up138 = (gin[202] & gin[156]);
  assign nx[138] = en138 ? (~dn138 & up138) : q[138];

  // n_612 (612): 3 paths
  wire en139 = nx[80] | gin[430] | gin[516];
  wire dn139 = nx[80] | gin[430];
  wire up139 = gin[516];
  assign nx[139] = en139 ? (~dn139 & up139) : q[139];

  // pipeUNK31 (614): 1 paths
  wire en140 = gin[274];
  wire dn140 = (gin[274] & ~gin[113]);
  wire up140 = (gin[274] & gin[113]);
  assign nx[140] = en140 ? (~dn140 & up140) : q[140];

  // n_619 (619): 2 paths
  wire en141 = gin[23] | gin[199];
  wire dn141 = (gin[23] & ~gin[197]) | gin[199];
  wire up141 = (gin[23] & gin[197]);
  assign nx[141] = en141 ? (~dn141 & up141) : q[141];

  // n_621 (621): 1 paths
  wire en142 = gin[274];
  wire dn142 = (gin[274] & ~gin[461]);
  wire up142 = (gin[274] & gin[461]);
  assign nx[142] = en142 ? (~dn142 & up142) : q[142];

  // pcl5 (622): 2 paths
  wire en143 = gin[120] | gin[258];
  wire dn143 = (gin[120] & ~nx[366]) | (gin[258] & ~gin[21]);
  wire up143 = (gin[120] & nx[366]) | (gin[258] & gin[21]);
  assign nx[143] = en143 ? (~dn143 & up143) : q[143];

  // p1 (627): 1 paths
  wire en144 = gin[202];
  wire dn144 = (gin[202] & ~gin[162]);
  wire up144 = (gin[202] & gin[162]);
  assign nx[144] = en144 ? (~dn144 & up144) : q[144];

  // n_633 (633): 1 paths
  wire en145 = gin[274];
  wire dn145 = (gin[274] & ~nx[240]);
  wire up145 = (gin[274] & nx[240]);
  assign nx[145] = en145 ? (~dn145 & up145) : q[145];

  // n_634 (634): 2 paths
  wire en146 = gin[370] | gin[497];
  wire dn146 = gin[497];
  wire up146 = gin[370];
  assign nx[146] = en146 ? (~dn146 & up146) : q[146];

  // n_635 (635): 3 paths
  wire en147 = gin[274] | gin[293] | gin[451];
  wire dn147 = (gin[274] & ~nx[62]) | gin[293];
  wire up147 = (gin[274] & nx[62]) | gin[451];
  assign nx[147] = en147 ? (~dn147 & up147) : q[147];

  // n_642 (642): 3 paths
  wire en148 = gin[274] | gin[277] | gin[447];
  wire dn148 = (gin[274] & ~nx[169]) | gin[447];
  wire up148 = (gin[274] & nx[169]) | gin[277];
  assign nx[148] = en148 ? (~dn148 & up148) : q[148];

  // n_643 (643): 3 paths
  wire en149 = nx[80] | gin[131] | gin[472];
  wire dn149 = nx[80] | gin[131];
  wire up149 = gin[472];
  assign nx[149] = en149 ? (~dn149 & up149) : q[149];

  // n_644 (644): 1 paths
  wire en150 = gin[202];
  wire dn150 = (gin[202] & ~gin[125]);
  wire up150 = (gin[202] & gin[125]);
  assign nx[150] = en150 ? (~dn150 & up150) : q[150];

  // n_653 (653): 1 paths
  wire en151 = gin[202];
  wire dn151 = (gin[202] & ~gin[445]);
  wire up151 = (gin[202] & gin[445]);
  assign nx[151] = en151 ? (~dn151 & up151) : q[151];

  // pcl2 (655): 2 paths
  wire en152 = gin[120] | gin[258];
  wire dn152 = (gin[120] & ~nx[271]) | (gin[258] & ~gin[143]);
  wire up152 = (gin[120] & nx[271]) | (gin[258] & gin[143]);
  assign nx[152] = en152 ? (~dn152 & up152) : q[152];

  // n_656 (656): 2 paths
  wire en153 = gin[171] | gin[224];
  wire dn153 = gin[171] | (gin[224] & ~gin[464]);
  wire up153 = (gin[224] & gin[464]);
  assign nx[153] = en153 ? (~dn153 & up153) : q[153];

  // n_659 (659): 3 paths
  wire en154 = gin[146] | gin[274] | gin[349];
  wire dn154 = gin[146] | (gin[274] & ~nx[102]);
  wire up154 = (gin[274] & nx[102]) | gin[349];
  assign nx[154] = en154 ? (~dn154 & up154) : q[154];

  // n_661 (661): 2 paths
  wire en155 = gin[352] | gin[469];
  wire dn155 = (gin[352] & ~gin[162]) | gin[469];
  wire up155 = (gin[352] & gin[162]);
  assign nx[155] = en155 ? (~dn155 & up155) : q[155];

  // n_666 (666): 1 paths
  wire en156 = gin[202];
  wire dn156 = (gin[202] & ~gin[410]);
  wire up156 = (gin[202] & gin[410]);
  assign nx[156] = en156 ? (~dn156 & up156) : q[156];

  // #ABH4 (668): 2 paths
  wire en157 = gin[231] | gin[274];
  wire dn157 = (gin[231] & ~nx[318]) | (gin[274] & ~nx[231]);
  wire up157 = (gin[231] & nx[318]) | (gin[274] & nx[231]);
  assign nx[157] = en157 ? (~dn157 & up157) : q[157];

  // n_671 (671): 1 paths
  wire en158 = gin[202];
  wire dn158 = (gin[202] & ~gin[515]);
  wire up158 = (gin[202] & gin[515]);
  assign nx[158] = en158 ? (~dn158 & up158) : q[158];

  // ab14 (672): 4 paths
  wire en159 = nx[147] | nx[147] | nx[223] | nx[223];
  wire dn159 = nx[147] | nx[147];
  wire up159 = nx[223] | nx[223];
  assign nx[159] = en159 ? (~dn159 & up159) : q[159];

  // IRQP (675): 1 paths
  wire en160 = gin[202];
  wire dn160 = (gin[202] & ~nx[73]);
  wire up160 = (gin[202] & nx[73]);
  assign nx[160] = en160 ? (~dn160 & up160) : q[160];

  // n_680 (680): 1 paths
  wire en161 = gin[274];
  wire dn161 = (gin[274] & ~gin[503]);
  wire up161 = (gin[274] & gin[503]);
  assign nx[161] = en161 ? (~dn161 & up161) : q[161];

  // pipedpc28 (683): 1 paths
  wire en162 = gin[274];
  wire dn162 = (gin[274] & ~gin[367]);
  wire up162 = (gin[274] & gin[367]);
  assign nx[162] = en162 ? (~dn162 & up162) : q[162];

  // adl3 (684): 7 paths
  wire en163 = gin[120] | gin[127] | gin[128] | gin[274] | gin[296] | gin[437] | gin[459];
  wire dn163 = (gin[120] & ~nx[298]) | (gin[127] & ~gin[28]) | (gin[128] & ~gin[209]) | (gin[296] & ~gin[419]) | (gin[437] & ~gin[294]) | (gin[459] & ~gin[492]);
  wire up163 = (gin[120] & nx[298]) | (gin[127] & gin[28]) | (gin[128] & gin[209]) | gin[274] | (gin[296] & gin[419]) | (gin[437] & gin[294]) | (gin[459] & gin[492]);
  assign nx[163] = en163 ? (~dn163 & up163) : q[163];

  // n_688 (688): 1 paths
  wire en164 = gin[274];
  wire dn164 = (gin[274] & ~gin[464]);
  wire up164 = (gin[274] & gin[464]);
  assign nx[164] = en164 ? (~dn164 & up164) : q[164];

  // n_698 (698): 1 paths
  wire en165 = gin[202];
  wire dn165 = (gin[202] & ~gin[386]);
  wire up165 = (gin[202] & gin[386]);
  assign nx[165] = en165 ? (~dn165 & up165) : q[165];

  // n_703 (703): 2 paths
  wire en166 = gin[202] | gin[249];
  wire dn166 = (gin[202] & ~gin[61]) | (gin[249] & ~gin[267]);
  wire up166 = (gin[202] & gin[61]) | (gin[249] & gin[267]);
  assign nx[166] = en166 ? (~dn166 & up166) : q[166];

  // n_705 (705): 2 paths
  wire en167 = gin[202] | gin[231];
  wire dn167 = (gin[202] & ~gin[495]) | (gin[231] & ~nx[241]);
  wire up167 = (gin[202] & gin[495]) | (gin[231] & nx[241]);
  assign nx[167] = en167 ? (~dn167 & up167) : q[167];

  // pipeT3out (706): 1 paths
  wire en168 = gin[274];
  wire dn168 = (gin[274] & ~gin[191]);
  wire up168 = (gin[274] & gin[191]);
  assign nx[168] = en168 ? (~dn168 & up168) : q[168];

  // #ABL2 (707): 2 paths
  wire en169 = gin[183] | gin[274];
  wire dn169 = (gin[183] & ~nx[368]) | (gin[274] & ~nx[148]);
  wire up169 = (gin[183] & nx[368]) | (gin[274] & nx[148]);
  assign nx[169] = en169 ? (~dn169 & up169) : q[169];

  // n_711 (711): 2 paths
  wire en170 = gin[217] | gin[377];
  wire dn170 = (gin[217] & ~gin[213]) | gin[377];
  wire up170 = (gin[217] & gin[213]);
  assign nx[170] = en170 ? (~dn170 & up170) : q[170];

  // n_716 (716): 2 paths
  wire en171 = gin[32] | gin[192];
  wire dn171 = (gin[32] & ~gin[200]) | gin[192];
  wire up171 = (gin[32] & gin[200]);
  assign nx[171] = en171 ? (~dn171 & up171) : q[171];

  // #aluresult6 (722): 6 paths
  wire en172 = gin[17] | nx[83] | gin[167] | gin[265] | gin[274] | gin[494];
  wire dn172 = (gin[17] & ~gin[321]) | (nx[83] & ~gin[393]) | (gin[167] & ~gin[101]) | (gin[265] & ~gin[362]) | (gin[274] & ~gin[20]) | (gin[494] & ~gin[434]);
  wire up172 = (gin[17] & gin[321]) | (nx[83] & gin[393]) | (gin[167] & gin[101]) | (gin[265] & gin[362]) | (gin[274] & gin[20]) | (gin[494] & gin[434]);
  assign nx[172] = en172 ? (~dn172 & up172) : q[172];

  // n_724 (724): 2 paths
  wire en173 = gin[202] | gin[249];
  wire dn173 = (gin[202] & ~gin[118]) | (gin[249] & ~nx[68]);
  wire up173 = (gin[202] & gin[118]) | (gin[249] & nx[68]);
  assign nx[173] = en173 ? (~dn173 & up173) : q[173];

  // pipeUNK36 (729): 1 paths
  wire en174 = gin[274];
  wire dn174 = (gin[274] & ~gin[75]);
  wire up174 = (gin[274] & gin[75]);
  assign nx[174] = en174 ? (~dn174 & up174) : q[174];

  // n_738 (738): 2 paths
  wire en175 = gin[183] | gin[202];
  wire dn175 = (gin[183] & ~nx[84]) | (gin[202] & ~gin[450]);
  wire up175 = (gin[183] & nx[84]) | (gin[202] & gin[450]);
  assign nx[175] = en175 ? (~dn175 & up175) : q[175];

  // #aluresult2 (740): 6 paths
  wire en176 = gin[17] | nx[83] | gin[167] | gin[265] | gin[274] | gin[494];
  wire dn176 = (gin[17] & ~gin[505]) | (nx[83] & ~gin[105]) | (gin[167] & ~gin[192]) | (gin[265] & ~gin[7]) | (gin[274] & ~gin[81]) | (gin[494] & ~gin[200]);
  wire up176 = (gin[17] & gin[505]) | (nx[83] & gin[105]) | (gin[167] & gin[192]) | (gin[265] & gin[7]) | (gin[274] & gin[81]) | (gin[494] & gin[200]);
  assign nx[176] = en176 ? (~dn176 & up176) : q[176];

  // n_742 (742): 2 paths
  wire en177 = gin[91] | gin[274];
  wire dn177 = (gin[91] & ~nx[199]) | gin[274];
  wire up177 = (gin[91] & nx[199]);
  assign nx[177] = en177 ? (~dn177 & up177) : q[177];

  // n_756 (756): 1 paths
  wire en178 = gin[202];
  wire dn178 = (gin[202] & ~gin[179]);
  wire up178 = (gin[202] & gin[179]);
  assign nx[178] = en178 ? (~dn178 & up178) : q[178];

  // pd0 (758): 1 paths
  wire en179 = gin[274];
  wire dn179 = (gin[274] & ~gin[27]);
  wire up179 = (gin[274] & gin[27]);
  assign nx[179] = en179 ? (~dn179 & up179) : q[179];

  // n_759 (759): 1 paths
  wire en180 = gin[202];
  wire dn180 = (gin[202] & ~gin[49]);
  wire up180 = (gin[202] & gin[49]);
  assign nx[180] = en180 ? (~dn180 & up180) : q[180];

  // n_760 (760): 1 paths
  wire en181 = gin[274];
  wire dn181 = (gin[274] & ~gin[180]);
  wire up181 = (gin[274] & gin[180]);
  assign nx[181] = en181 ? (~dn181 & up181) : q[181];

  // n_766 (766): 2 paths
  wire en182 = gin[357] | gin[484];
  wire dn182 = (gin[357] & ~gin[141]) | gin[484];
  wire up182 = (gin[357] & gin[141]);
  assign nx[182] = en182 ? (~dn182 & up182) : q[182];

  // #ABH2 (768): 2 paths
  wire en183 = gin[231] | gin[274];
  wire dn183 = (gin[231] & ~nx[197]) | (gin[274] & ~nx[230]);
  wire up183 = (gin[231] & nx[197]) | (gin[274] & nx[230]);
  assign nx[183] = en183 ? (~dn183 & up183) : q[183];

  // #pchp0 (780): 1 paths
  wire en184 = gin[274];
  wire dn184 = (gin[274] & ~gin[369]);
  wire up184 = (gin[274] & gin[369]);
  assign nx[184] = en184 ? (~dn184 & up184) : q[184];

  // n_785 (785): 1 paths
  wire en185 = gin[202];
  wire dn185 = (gin[202] & ~gin[264]);
  wire up185 = (gin[202] & gin[264]);
  assign nx[185] = en185 ? (~dn185 & up185) : q[185];

  // #TWOCYCLE.phi1 (792): 1 paths
  wire en186 = gin[202];
  wire dn186 = (gin[202] & ~gin[242]);
  wire up186 = (gin[202] & gin[242]);
  assign nx[186] = en186 ? (~dn186 & up186) : q[186];

  // n_793 (793): 2 paths
  wire en187 = gin[427] | gin[465];
  wire dn187 = gin[427] | (gin[465] & ~gin[356]);
  wire up187 = (gin[465] & gin[356]);
  assign nx[187] = en187 ? (~dn187 & up187) : q[187];

  // n_796 (796): 1 paths
  wire en188 = gin[274];
  wire dn188 = (gin[274] & ~gin[115]);
  wire up188 = (gin[274] & gin[115]);
  assign nx[188] = en188 ? (~dn188 & up188) : q[188];

  // n_799 (799): 1 paths
  wire en189 = gin[274];
  wire dn189 = (gin[274] & ~gin[77]);
  wire up189 = (gin[274] & gin[77]);
  assign nx[189] = en189 ? (~dn189 & up189) : q[189];

  // n_805 (805): 1 paths
  wire en190 = gin[274];
  wire dn190 = (gin[274] & ~gin[224]);
  wire up190 = (gin[274] & gin[224]);
  assign nx[190] = en190 ? (~dn190 & up190) : q[190];

  // n_807 (807): 2 paths
  wire en191 = nx[73] | gin[467];
  wire dn191 = nx[73] | (gin[467] & ~nx[104]);
  wire up191 = (gin[467] & nx[104]);
  assign nx[191] = en191 ? (~dn191 & up191) : q[191];

  // n_816 (816): 2 paths
  wire en192 = gin[226] | gin[266];
  wire dn192 = (gin[226] & ~gin[343]) | gin[266];
  wire up192 = (gin[226] & gin[343]);
  assign nx[192] = en192 ? (~dn192 & up192) : q[192];

  // notdor3 (823): 1 paths
  wire en193 = gin[202];
  wire dn193 = (gin[202] & ~gin[134]);
  wire up193 = (gin[202] & gin[134]);
  assign nx[193] = en193 ? (~dn193 & up193) : q[193];

  // #ABL3 (825): 2 paths
  wire en194 = gin[183] | gin[274];
  wire dn194 = (gin[183] & ~nx[203]) | (gin[274] & ~nx[33]);
  wire up194 = (gin[183] & nx[203]) | (gin[274] & nx[33]);
  assign nx[194] = en194 ? (~dn194 & up194) : q[194];

  // n_826 (826): 2 paths
  wire en195 = gin[391] | gin[425];
  wire dn195 = gin[391];
  wire up195 = gin[425];
  assign nx[195] = en195 ? (~dn195 & up195) : q[195];

  // idb6 (833): 8 paths
  wire en196 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[306] | gin[310] | gin[394];
  wire dn196 = (gin[68] & ~gin[187]) | (gin[84] & ~gin[433]) | (gin[243] & ~gin[66]) | (nx[202] & ~gin[295]) | (gin[306] & ~gin[22]) | (gin[310] & ~nx[294]) | (gin[394] & ~gin[96]);
  wire up196 = (gin[68] & gin[187]) | (gin[84] & gin[433]) | (gin[243] & gin[66]) | (nx[202] & gin[295]) | gin[274] | (gin[306] & gin[22]) | (gin[310] & nx[294]) | (gin[394] & gin[96]);
  assign nx[196] = en196 ? (~dn196 & up196) : q[196];

  // n_836 (836): 2 paths
  wire en197 = gin[202] | gin[231];
  wire dn197 = (gin[202] & ~gin[44]) | (gin[231] & ~nx[183]);
  wire up197 = (gin[202] & gin[44]) | (gin[231] & nx[183]);
  assign nx[197] = en197 ? (~dn197 & up197) : q[197];

  // pipeUNK33 (848): 1 paths
  wire en198 = gin[274];
  wire dn198 = (gin[274] & ~gin[140]);
  wire up198 = (gin[274] & gin[140]);
  assign nx[198] = en198 ? (~dn198 & up198) : q[198];

  // n_854 (854): 3 paths
  wire en199 = gin[91] | gin[202] | nx[227];
  wire dn199 = (gin[91] & ~nx[177]) | (gin[202] & ~nx[304]) | nx[227];
  wire up199 = (gin[91] & nx[177]) | (gin[202] & nx[304]);
  assign nx[199] = en199 ? (~dn199 & up199) : q[199];

  // n_855 (855): 2 paths
  wire en200 = gin[331] | gin[491];
  wire dn200 = gin[491];
  wire up200 = gin[331];
  assign nx[200] = en200 ? (~dn200 & up200) : q[200];

  // n_856 (856): 2 paths
  wire en201 = gin[90] | gin[510];
  wire dn201 = gin[90] | (gin[510] & ~gin[263]);
  wire up201 = (gin[510] & gin[263]);
  assign nx[201] = en201 ? (~dn201 & up201) : q[201];

  // dpc43_DL/DB (863): 2 paths
  wire en202 = gin[371] | gin[460];
  wire dn202 = gin[371];
  wire up202 = gin[460];
  assign nx[202] = en202 ? (~dn202 & up202) : q[202];

  // n_864 (864): 2 paths
  wire en203 = gin[183] | gin[202];
  wire dn203 = (gin[183] & ~nx[194]) | (gin[202] & ~gin[448]);
  wire up203 = (gin[183] & nx[194]) | (gin[202] & gin[448]);
  assign nx[203] = en203 ? (~dn203 & up203) : q[203];

  // n_865 (865): 1 paths
  wire en204 = gin[274];
  wire dn204 = (gin[274] & ~gin[280]);
  wire up204 = (gin[274] & gin[280]);
  assign nx[204] = en204 ? (~dn204 & up204) : q[204];

  // n_869 (869): 3 paths
  wire en205 = gin[222] | gin[274] | gin[423];
  wire dn205 = gin[222] | (gin[274] & ~nx[255]);
  wire up205 = (gin[274] & nx[255]) | gin[423];
  assign nx[205] = en205 ? (~dn205 & up205) : q[205];

  // notdor4 (873): 1 paths
  wire en206 = gin[202];
  wire dn206 = (gin[202] & ~gin[227]);
  wire up206 = (gin[202] & gin[227]);
  assign nx[206] = en206 ? (~dn206 & up206) : q[206];

  // n_878 (878): 1 paths
  wire en207 = gin[274];
  wire dn207 = (gin[274] & ~gin[135]);
  wire up207 = (gin[274] & gin[135]);
  assign nx[207] = en207 ? (~dn207 & up207) : q[207];

  // ab6 (887): 3 paths
  wire en208 = nx[267] | nx[275] | nx[275];
  wire dn208 = nx[275] | nx[275];
  wire up208 = nx[267];
  assign nx[208] = en208 ? (~dn208 & up208) : q[208];

  // idb4 (892): 8 paths
  wire en209 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[306] | gin[310] | gin[394];
  wire dn209 = (gin[68] & ~gin[9]) | (gin[84] & ~gin[56]) | (gin[243] & ~gin[485]) | (nx[202] & ~gin[330]) | (gin[306] & ~gin[338]) | (gin[310] & ~nx[306]) | (gin[394] & ~gin[398]);
  wire up209 = (gin[68] & gin[9]) | (gin[84] & gin[56]) | (gin[243] & gin[485]) | (nx[202] & gin[330]) | gin[274] | (gin[306] & gin[338]) | (gin[310] & nx[306]) | (gin[394] & gin[398]);
  assign nx[209] = en209 ? (~dn209 & up209) : q[209];

  // pd3 (894): 1 paths
  wire en210 = gin[274];
  wire dn210 = (gin[274] & ~gin[384]);
  wire up210 = (gin[274] & gin[384]);
  assign nx[210] = en210 ? (~dn210 & up210) : q[210];

  // pipeUNK18 (899): 1 paths
  wire en211 = gin[274];
  wire dn211 = (gin[274] & ~gin[5]);
  wire up211 = (gin[274] & gin[5]);
  assign nx[211] = en211 ? (~dn211 & up211) : q[211];

  // pcl4 (900): 2 paths
  wire en212 = gin[120] | gin[258];
  wire dn212 = (gin[120] & ~nx[313]) | (gin[258] & ~gin[56]);
  wire up212 = (gin[120] & nx[313]) | (gin[258] & gin[56]);
  assign nx[212] = en212 ? (~dn212 & up212) : q[212];

  // n_902 (902): 6 paths
  wire en213 = (gin[202] & gin[53]) | (gin[202] & gin[124]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]);
  wire dn213 = (gin[202] & gin[53]) | ((gin[202] & gin[202]) & ~nx[278]) | ((gin[202] & gin[202]) & ~nx[280]) | ((gin[202] & gin[202]) & ~nx[377]) | ((gin[202] & gin[202]) & ~nx[364]);
  wire up213 = (gin[202] & gin[124]) | ((gin[202] & gin[202]) & nx[278]) | ((gin[202] & gin[202]) & nx[280]) | ((gin[202] & gin[202]) & nx[377]) | ((gin[202] & gin[202]) & nx[364]);
  assign nx[213] = en213 ? (~dn213 & up213) : q[213];

  // n_903 (903): 3 paths
  wire en214 = gin[43] | gin[357] | gin[376];
  wire dn214 = gin[43] | (gin[357] & ~gin[478]) | gin[376];
  wire up214 = (gin[357] & gin[478]);
  assign nx[214] = en214 ? (~dn214 & up214) : q[214];

  // #ABH1 (907): 2 paths
  wire en215 = gin[231] | gin[274];
  wire dn215 = (gin[231] & ~nx[290]) | (gin[274] & ~gin[190]);
  wire up215 = (gin[231] & nx[290]) | (gin[274] & gin[190]);
  assign nx[215] = en215 ? (~dn215 & up215) : q[215];

  // n_912 (912): 2 paths
  wire en216 = gin[69] | gin[439];
  wire dn216 = (gin[69] & ~gin[386]) | gin[439];
  wire up216 = (gin[69] & gin[386]);
  assign nx[216] = en216 ? (~dn216 & up216) : q[216];

  // n_914 (914): 3 paths
  wire en217 = gin[204] | gin[392] | gin[412];
  wire dn217 = gin[204] | gin[392] | (gin[412] & ~gin[144]);
  wire up217 = (gin[412] & gin[144]);
  assign nx[217] = en217 ? (~dn217 & up217) : q[217];

  // n_922 (922): 2 paths
  wire en218 = gin[79] | gin[178];
  wire dn218 = (gin[79] & ~gin[456]) | gin[178];
  wire up218 = (gin[79] & gin[456]);
  assign nx[218] = en218 ? (~dn218 & up218) : q[218];

  // pipeT5out (940): 1 paths
  wire en219 = gin[274];
  wire dn219 = (gin[274] & ~gin[109]);
  wire up219 = (gin[274] & gin[109]);
  assign nx[219] = en219 ? (~dn219 & up219) : q[219];

  // pch4 (948): 2 paths
  wire en220 = gin[15] | gin[214];
  wire dn220 = (gin[15] & ~nx[261]) | (gin[214] & ~gin[9]);
  wire up220 = (gin[15] & nx[261]) | (gin[214] & gin[9]);
  assign nx[220] = en220 ? (~dn220 & up220) : q[220];

  // #aluresult0 (957): 6 paths
  wire en221 = gin[17] | nx[83] | gin[167] | gin[265] | gin[274] | gin[494];
  wire dn221 = (gin[17] & ~gin[39]) | (nx[83] & ~gin[236]) | (gin[167] & ~gin[477]) | (gin[265] & ~gin[107]) | (gin[274] & ~nx[91]) | (gin[494] & ~gin[452]);
  wire up221 = (gin[17] & gin[39]) | (nx[83] & gin[236]) | (gin[167] & gin[477]) | (gin[265] & gin[107]) | (gin[274] & nx[91]) | (gin[494] & gin[452]);
  assign nx[221] = en221 ? (~dn221 & up221) : q[221];

  // pipeUNK32 (960): 1 paths
  wire en222 = gin[274];
  wire dn222 = (gin[274] & ~gin[318]);
  wire up222 = (gin[274] & gin[318]);
  assign nx[222] = en222 ? (~dn222 & up222) : q[222];

  // n_963 (963): 2 paths
  wire en223 = gin[293] | gin[451];
  wire dn223 = gin[451];
  wire up223 = gin[293];
  assign nx[223] = en223 ? (~dn223 & up223) : q[223];

  // n_968 (968): 1 paths
  wire en224 = gin[274];
  wire dn224 = (gin[274] & ~gin[271]);
  wire up224 = (gin[274] & gin[271]);
  assign nx[224] = en224 ? (~dn224 & up224) : q[224];

  // n_972 (972): 4 paths
  wire en225 = gin[93] | gin[112] | gin[471] | gin[505];
  wire dn225 = gin[93] | (gin[112] & ~gin[405]) | (gin[471] & ~gin[405]) | gin[505];
  wire up225 = (gin[112] & gin[405]) | (gin[471] & gin[405]);
  assign nx[225] = en225 ? (~dn225 & up225) : q[225];

  // pipeUNK02 (974): 1 paths
  wire en226 = gin[274];
  wire dn226 = (gin[274] & ~gin[221]);
  wire up226 = (gin[274] & gin[221]);
  assign nx[226] = en226 ? (~dn226 & up226) : q[226];

  // n_975 (975): 2 paths
  wire en227 = nx[199] | gin[292];
  wire dn227 = nx[199] | (gin[292] & ~gin[254]);
  wire up227 = (gin[292] & gin[254]);
  assign nx[227] = en227 ? (~dn227 & up227) : q[227];

  // n_982 (982): 1 paths
  wire en228 = gin[274];
  wire dn228 = (gin[274] & ~gin[504]);
  wire up228 = (gin[274] & gin[504]);
  assign nx[228] = en228 ? (~dn228 & up228) : q[228];

  // idb1 (991): 8 paths
  wire en229 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[306] | gin[310] | gin[394];
  wire dn229 = (gin[68] & ~gin[57]) | (gin[84] & ~gin[286]) | (gin[243] & ~gin[426]) | (nx[202] & ~gin[26]) | (gin[306] & ~gin[428]) | (gin[310] & ~nx[260]) | (gin[394] & ~gin[269]);
  wire up229 = (gin[68] & gin[57]) | (gin[84] & gin[286]) | (gin[243] & gin[426]) | (nx[202] & gin[26]) | gin[274] | (gin[306] & gin[428]) | (gin[310] & nx[260]) | (gin[394] & gin[269]);
  assign nx[229] = en229 ? (~dn229 & up229) : q[229];

  // n_994 (994): 3 paths
  wire en230 = gin[86] | gin[274] | gin[303];
  wire dn230 = gin[86] | (gin[274] & ~nx[183]);
  wire up230 = (gin[274] & nx[183]) | gin[303];
  assign nx[230] = en230 ? (~dn230 & up230) : q[230];

  // n_999 (999): 3 paths
  wire en231 = gin[274] | gin[346] | gin[498];
  wire dn231 = (gin[274] & ~nx[157]) | gin[346];
  wire up231 = (gin[274] & nx[157]) | gin[498];
  assign nx[231] = en231 ? (~dn231 & up231) : q[231];

  // sb7 (1001): 12 paths
  wire en232 = nx[34] | nx[52] | gin[95] | gin[160] | gin[228] | gin[247] | gin[274] | gin[310] | gin[358] | gin[379] | gin[507] | gin[508];
  wire dn232 = (nx[34] & ~nx[343]) | (nx[52] & ~gin[218]) | (gin[95] & ~gin[238]) | (gin[160] & ~nx[336]) | (gin[228] & ~gin[375]) | (gin[247] & ~nx[311]) | (gin[310] & ~nx[116]) | (gin[358] & ~gin[223]) | (gin[379] & ~gin[245]) | (gin[507] & ~gin[462]) | (gin[508] & ~gin[208]);
  wire up232 = (nx[34] & nx[343]) | (nx[52] & gin[218]) | (gin[95] & gin[238]) | (gin[160] & nx[336]) | (gin[228] & gin[375]) | (gin[247] & nx[311]) | gin[274] | (gin[310] & nx[116]) | (gin[358] & gin[223]) | (gin[379] & gin[245]) | (gin[507] & gin[462]) | (gin[508] & gin[208]);
  assign nx[232] = en232 ? (~dn232 & up232) : q[232];

  // pipeUNK29 (1008): 1 paths
  wire en233 = gin[274];
  wire dn233 = (gin[274] & ~gin[45]);
  wire up233 = (gin[274] & gin[45]);
  assign nx[233] = en233 ? (~dn233 & up233) : q[233];

  // pcl1 (1022): 2 paths
  wire en234 = gin[120] | gin[258];
  wire dn234 = (gin[120] & ~nx[283]) | (gin[258] & ~gin[286]);
  wire up234 = (gin[120] & nx[283]) | (gin[258] & gin[286]);
  assign nx[234] = en234 ? (~dn234 & up234) : q[234];

  // n_1030 (1030): 4 paths
  wire en235 = gin[78] | gin[164] | gin[216] | gin[434];
  wire dn235 = (gin[78] & ~gin[100]) | (gin[164] & ~gin[100]) | gin[216] | gin[434];
  wire up235 = (gin[78] & gin[100]) | (gin[164] & gin[100]);
  assign nx[235] = en235 ? (~dn235 & up235) : q[235];

  // NMIP (1032): 2 paths
  wire en236 = gin[85] | nx[65];
  wire dn236 = (gin[85] & ~gin[256]) | nx[65];
  wire up236 = (gin[85] & gin[256]);
  assign nx[236] = en236 ? (~dn236 & up236) : q[236];

  // pipephi2Reset0x (1036): 1 paths
  wire en237 = gin[274];
  wire dn237 = (gin[274] & ~gin[19]);
  wire up237 = (gin[274] & gin[19]);
  assign nx[237] = en237 ? (~dn237 & up237) : q[237];

  // n_1041 (1041): 2 paths
  wire en238 = gin[291] | gin[374];
  wire dn238 = gin[291];
  wire up238 = gin[374];
  assign nx[238] = en238 ? (~dn238 & up238) : q[238];

  // n_1049 (1049): 1 paths
  wire en239 = gin[274];
  wire dn239 = (gin[274] & ~gin[42]);
  wire up239 = (gin[274] & gin[42]);
  assign nx[239] = en239 ? (~dn239 & up239) : q[239];

  // n_1059 (1059): 1 paths
  wire en240 = gin[274];
  wire dn240 = (gin[274] & ~nx[145]);
  wire up240 = (gin[274] & nx[145]);
  assign nx[240] = en240 ? (~dn240 & up240) : q[240];

  // #ABH0 (1062): 2 paths
  wire en241 = gin[231] | gin[274];
  wire dn241 = (gin[231] & ~nx[167]) | (gin[274] & ~nx[89]);
  wire up241 = (gin[231] & nx[167]) | (gin[274] & nx[89]);
  assign nx[241] = en241 ? (~dn241 & up241) : q[241];

  // #aluresult3 (1071): 6 paths
  wire en242 = gin[17] | nx[83] | gin[167] | gin[265] | gin[274] | gin[494];
  wire dn242 = (gin[17] & ~gin[186]) | (nx[83] & ~gin[311]) | (gin[167] & ~gin[105]) | (gin[265] & ~gin[80]) | (gin[274] & ~gin[148]) | (gin[494] & ~gin[253]);
  wire up242 = (gin[17] & gin[186]) | (nx[83] & gin[311]) | (gin[167] & gin[105]) | (gin[265] & gin[80]) | (gin[274] & gin[148]) | (gin[494] & gin[253]);
  assign nx[242] = en242 ? (~dn242 & up242) : q[242];

  // n_1076 (1076): 3 paths
  wire en243 = nx[80] | gin[324] | gin[435];
  wire dn243 = nx[80] | gin[435];
  wire up243 = gin[324];
  assign nx[243] = en243 ? (~dn243 & up243) : q[243];

  // n_1080 (1080): 2 paths
  wire en244 = gin[229] | gin[309];
  wire dn244 = gin[229] | (gin[309] & ~gin[213]);
  wire up244 = (gin[309] & gin[213]);
  assign nx[244] = en244 ? (~dn244 & up244) : q[244];

  // s5 (1098): 2 paths
  wire en245 = gin[188] | gin[247];
  wire dn245 = (gin[188] & ~gin[83]) | (gin[247] & ~nx[41]);
  wire up245 = (gin[188] & gin[83]) | (gin[247] & nx[41]);
  assign nx[245] = en245 ? (~dn245 & up245) : q[245];

  // n_1100 (1100): 3 paths
  wire en246 = gin[274] | gin[331] | gin[491];
  wire dn246 = (gin[274] & ~nx[38]) | gin[331];
  wire up246 = (gin[274] & nx[38]) | gin[491];
  assign nx[246] = en246 ? (~dn246 & up246) : q[246];

  // n_1103 (1103): 2 paths
  wire en247 = gin[74] | gin[372];
  wire dn247 = (gin[74] & ~gin[333]) | gin[372];
  wire up247 = (gin[74] & gin[333]);
  assign nx[247] = en247 ? (~dn247 & up247) : q[247];

  // pipeUNK42 (1104): 1 paths
  wire en248 = gin[274];
  wire dn248 = (gin[274] & ~gin[255]);
  wire up248 = (gin[274] & gin[255]);
  assign nx[248] = en248 ? (~dn248 & up248) : q[248];

  // idb0 (1108): 8 paths
  wire en249 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[306] | gin[310] | gin[394];
  wire dn249 = (gin[68] & ~gin[517]) | (gin[84] & ~gin[145]) | (gin[243] & ~gin[287]) | (nx[202] & ~gin[206]) | (gin[306] & ~gin[195]) | (gin[310] & ~gin[16]) | (gin[394] & ~gin[40]);
  wire up249 = (gin[68] & gin[517]) | (gin[84] & gin[145]) | (gin[243] & gin[287]) | (nx[202] & gin[206]) | gin[274] | (gin[306] & gin[195]) | (gin[310] & gin[16]) | (gin[394] & gin[40]);
  assign nx[249] = en249 ? (~dn249 & up249) : q[249];

  // n_1113 (1113): 1 paths
  wire en250 = gin[274];
  wire dn250 = (gin[274] & ~gin[514]);
  wire up250 = (gin[274] & gin[514]);
  assign nx[250] = en250 ? (~dn250 & up250) : q[250];

  // n_1118 (1118): 2 paths
  wire en251 = gin[54] | gin[182];
  wire dn251 = gin[54] | (gin[182] & ~gin[171]);
  wire up251 = (gin[182] & gin[171]);
  assign nx[251] = en251 ? (~dn251 & up251) : q[251];

  // n_1121 (1121): 1 paths
  wire en252 = gin[274];
  wire dn252 = (gin[274] & ~gin[367]);
  wire up252 = (gin[274] & gin[367]);
  assign nx[252] = en252 ? (~dn252 & up252) : q[252];

  // n_1124 (1124): 1 paths
  wire en253 = gin[274];
  wire dn253 = (gin[274] & ~gin[312]);
  wire up253 = (gin[274] & gin[312]);
  assign nx[253] = en253 ? (~dn253 & up253) : q[253];

  // n_1126 (1126): 1 paths
  wire en254 = gin[274];
  wire dn254 = (gin[274] & ~gin[436]);
  wire up254 = (gin[274] & gin[436]);
  assign nx[254] = en254 ? (~dn254 & up254) : q[254];

  // #ABH5 (1128): 2 paths
  wire en255 = gin[231] | gin[274];
  wire dn255 = (gin[231] & ~nx[297]) | (gin[274] & ~nx[205]);
  wire up255 = (gin[231] & nx[297]) | (gin[274] & nx[205]);
  assign nx[255] = en255 ? (~dn255 & up255) : q[255];

  // pipe#WR.phi2 (1131): 1 paths
  wire en256 = gin[274];
  wire dn256 = (gin[274] & ~gin[401]);
  wire up256 = (gin[274] & gin[401]);
  assign nx[256] = en256 ? (~dn256 & up256) : q[256];

  // n_1132 (1132): 1 paths
  wire en257 = gin[202];
  wire dn257 = (gin[202] & ~gin[323]);
  wire up257 = (gin[202] & gin[323]);
  assign nx[257] = en257 ? (~dn257 & up257) : q[257];

  // pcl0 (1139): 2 paths
  wire en258 = gin[120] | gin[258];
  wire dn258 = (gin[120] & ~nx[98]) | (gin[258] & ~gin[145]);
  wire up258 = (gin[120] & nx[98]) | (gin[258] & gin[145]);
  assign nx[258] = en258 ? (~dn258 & up258) : q[258];

  // n_1149 (1149): 1 paths
  wire en259 = gin[202];
  wire dn259 = (gin[202] & ~gin[403]);
  wire up259 = (gin[202] & gin[403]);
  assign nx[259] = en259 ? (~dn259 & up259) : q[259];

  // sb1 (1150): 12 paths
  wire en260 = gin[37] | nx[34] | gin[95] | gin[160] | gin[228] | gin[247] | gin[274] | gin[310] | gin[358] | gin[379] | gin[507] | gin[508];
  wire dn260 = (gin[37] & ~gin[246]) | (nx[34] & ~nx[15]) | (gin[95] & ~gin[348]) | (gin[160] & ~nx[272]) | (gin[228] & ~gin[219]) | (gin[247] & ~nx[44]) | (gin[310] & ~nx[229]) | (gin[358] & ~gin[29]) | (gin[379] & ~gin[511]) | (gin[507] & ~gin[269]) | (gin[508] & ~gin[196]);
  wire up260 = (gin[37] & gin[246]) | (nx[34] & nx[15]) | (gin[95] & gin[348]) | (gin[160] & nx[272]) | (gin[228] & gin[219]) | (gin[247] & nx[44]) | gin[274] | (gin[310] & nx[229]) | (gin[358] & gin[29]) | (gin[379] & gin[511]) | (gin[507] & gin[269]) | (gin[508] & gin[196]);
  assign nx[260] = en260 ? (~dn260 & up260) : q[260];

  // adh4 (1160): 6 paths
  wire en261 = gin[12] | gin[15] | nx[34] | nx[49] | gin[274] | nx[269];
  wire dn261 = (gin[12] & ~gin[330]) | (gin[15] & ~nx[220]) | (nx[34] & ~nx[306]) | nx[49] | (nx[269] & ~gin[9]);
  wire up261 = (gin[12] & gin[330]) | (gin[15] & nx[220]) | (nx[34] & nx[306]) | gin[274] | (nx[269] & gin[9]);
  assign nx[261] = en261 ? (~dn261 & up261) : q[261];

  // n_1161 (1161): 1 paths
  wire en262 = gin[202];
  wire dn262 = (gin[202] & ~gin[31]);
  wire up262 = (gin[202] & gin[31]);
  assign nx[262] = en262 ? (~dn262 & up262) : q[262];

  // n_1177 (1177): 1 paths
  wire en263 = gin[274];
  wire dn263 = (gin[274] & ~gin[313]);
  wire up263 = (gin[274] & gin[313]);
  assign nx[263] = en263 ? (~dn263 & up263) : q[263];

  // n_1183 (1183): 2 paths
  wire en264 = gin[202] | gin[249];
  wire dn264 = (gin[202] & ~gin[468]) | (gin[249] & ~gin[159]);
  wire up264 = (gin[202] & gin[468]) | (gin[249] & gin[159]);
  assign nx[264] = en264 ? (~dn264 & up264) : q[264];

  // sb3 (1188): 12 paths
  wire en265 = gin[37] | nx[34] | gin[95] | gin[160] | gin[228] | gin[247] | gin[274] | gin[310] | gin[358] | gin[379] | gin[507] | gin[508];
  wire dn265 = (gin[37] & ~gin[419]) | (nx[34] & ~nx[69]) | (gin[95] & ~gin[88]) | (gin[160] & ~nx[378]) | (gin[228] & ~gin[454]) | (gin[247] & ~nx[340]) | (gin[310] & ~nx[292]) | (gin[358] & ~gin[488]) | (gin[379] & ~gin[67]) | (gin[507] & ~gin[490]) | (gin[508] & ~gin[294]);
  wire up265 = (gin[37] & gin[419]) | (nx[34] & nx[69]) | (gin[95] & gin[88]) | (gin[160] & nx[378]) | (gin[228] & gin[454]) | (gin[247] & nx[340]) | gin[274] | (gin[310] & nx[292]) | (gin[358] & gin[488]) | (gin[379] & gin[67]) | (gin[507] & gin[490]) | (gin[508] & gin[294]);
  assign nx[265] = en265 ? (~dn265 & up265) : q[265];

  // n_1189 (1189): 2 paths
  wire en266 = nx[233] | gin[513];
  wire dn266 = nx[233] | (gin[513] & ~gin[76]);
  wire up266 = (gin[513] & gin[76]);
  assign nx[266] = en266 ? (~dn266 & up266) : q[266];

  // n_1191 (1191): 2 paths
  wire en267 = gin[48] | gin[360];
  wire dn267 = gin[360];
  wire up267 = gin[48];
  assign nx[267] = en267 ? (~dn267 & up267) : q[267];

  // s6 (1212): 2 paths
  wire en268 = gin[188] | gin[247];
  wire dn268 = (gin[188] & ~gin[177]) | (gin[247] & ~nx[294]);
  wire up268 = (gin[188] & gin[177]) | (gin[247] & nx[294]);
  assign nx[268] = en268 ? (~dn268 & up268) : q[268];

  // dpc32_PCHADH (1235): 2 paths
  wire en269 = gin[378] | gin[418];
  wire dn269 = gin[418];
  wire up269 = gin[378];
  assign nx[269] = en269 ? (~dn269 & up269) : q[269];

  // ab12 (1237): 3 paths
  wire en270 = nx[114] | nx[231] | nx[231];
  wire dn270 = nx[231] | nx[231];
  wire up270 = nx[114];
  assign nx[270] = en270 ? (~dn270 & up270) : q[270];

  // adl2 (1242): 8 paths
  wire en271 = gin[120] | gin[127] | gin[128] | gin[274] | gin[296] | gin[359] | gin[437] | gin[459];
  wire dn271 = (gin[120] & ~nx[152]) | (gin[127] & ~gin[201]) | (gin[128] & ~gin[143]) | (gin[296] & ~gin[481]) | gin[359] | (gin[437] & ~gin[414]) | (gin[459] & ~gin[424]);
  wire up271 = (gin[120] & nx[152]) | (gin[127] & gin[201]) | (gin[128] & gin[143]) | gin[274] | (gin[296] & gin[481]) | (gin[437] & gin[414]) | (gin[459] & gin[424]);
  assign nx[271] = en271 ? (~dn271 & up271) : q[271];

  // alua1 (1248): 2 paths
  wire en272 = gin[160] | gin[288];
  wire dn272 = (gin[160] & ~nx[260]) | gin[288];
  wire up272 = (gin[160] & nx[260]);
  assign nx[272] = en272 ? (~dn272 & up272) : q[272];

  // n_1249 (1249): 2 paths
  wire en273 = gin[363] | nx[277];
  wire dn273 = (gin[363] & ~gin[179]) | nx[277];
  wire up273 = (gin[363] & gin[179]);
  assign nx[273] = en273 ? (~dn273 & up273) : q[273];

  // n_1252 (1252): 1 paths
  wire en274 = gin[274];
  wire dn274 = (gin[274] & ~gin[406]);
  wire up274 = (gin[274] & gin[406]);
  assign nx[274] = en274 ? (~dn274 & up274) : q[274];

  // n_1254 (1254): 3 paths
  wire en275 = gin[48] | gin[274] | gin[360];
  wire dn275 = gin[48] | (gin[274] & ~nx[293]);
  wire up275 = (gin[274] & nx[293]) | gin[360];
  assign nx[275] = en275 ? (~dn275 & up275) : q[275];

  // notdor5 (1266): 1 paths
  wire en276 = gin[202];
  wire dn276 = (gin[202] & ~gin[282]);
  wire up276 = (gin[202] & gin[282]);
  assign nx[276] = en276 ? (~dn276 & up276) : q[276];

  // n_1269 (1269): 1 paths
  wire en277 = gin[274];
  wire dn277 = (gin[274] & ~gin[285]);
  wire up277 = (gin[274] & gin[285]);
  assign nx[277] = en277 ? (~dn277 & up277) : q[277];

  // notRdy0.phi1 (1272): 6 paths
  wire en278 = (gin[202] & gin[53]) | (gin[202] & gin[124]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]);
  wire dn278 = (gin[202] & gin[53]) | ((gin[202] & gin[202]) & ~nx[213]) | ((gin[202] & gin[202]) & ~nx[280]) | ((gin[202] & gin[202]) & ~nx[377]) | ((gin[202] & gin[202]) & ~nx[364]);
  wire up278 = (gin[202] & gin[124]) | ((gin[202] & gin[202]) & nx[213]) | ((gin[202] & gin[202]) & nx[280]) | ((gin[202] & gin[202]) & nx[377]) | ((gin[202] & gin[202]) & nx[364]);
  assign nx[278] = en278 ? (~dn278 & up278) : q[278];

  // n_1274 (1274): 1 paths
  wire en279 = gin[202];
  wire dn279 = (gin[202] & ~gin[261]);
  wire up279 = (gin[202] & gin[261]);
  assign nx[279] = en279 ? (~dn279 & up279) : q[279];

  // n_1276 (1276): 6 paths
  wire en280 = (gin[202] & gin[53]) | (gin[202] & gin[124]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]);
  wire dn280 = (gin[202] & gin[53]) | ((gin[202] & gin[202]) & ~nx[213]) | ((gin[202] & gin[202]) & ~nx[278]) | ((gin[202] & gin[202]) & ~nx[377]) | ((gin[202] & gin[202]) & ~nx[364]);
  wire up280 = (gin[202] & gin[124]) | ((gin[202] & gin[202]) & nx[213]) | ((gin[202] & gin[202]) & nx[278]) | ((gin[202] & gin[202]) & nx[377]) | ((gin[202] & gin[202]) & nx[364]);
  assign nx[280] = en280 ? (~dn280 & up280) : q[280];

  // n_1278 (1278): 2 paths
  wire en281 = gin[135] | gin[232];
  wire dn281 = gin[135] | (gin[232] & ~gin[483]);
  wire up281 = (gin[232] & gin[483]);
  assign nx[281] = en281 ? (~dn281 & up281) : q[281];

  // n_1279 (1279): 2 paths
  wire en282 = gin[170] | gin[289];
  wire dn282 = gin[170] | (gin[289] & ~gin[104]);
  wire up282 = (gin[289] & gin[104]);
  assign nx[282] = en282 ? (~dn282 & up282) : q[282];

  // adl1 (1282): 8 paths
  wire en283 = gin[120] | gin[127] | gin[128] | gin[194] | gin[274] | gin[296] | gin[437] | gin[459];
  wire dn283 = (gin[120] & ~nx[234]) | (gin[127] & ~gin[426]) | (gin[128] & ~gin[286]) | gin[194] | (gin[296] & ~gin[246]) | (gin[437] & ~gin[196]) | (gin[459] & ~gin[26]);
  wire up283 = (gin[120] & nx[234]) | (gin[127] & gin[426]) | (gin[128] & gin[286]) | gin[274] | (gin[296] & gin[246]) | (gin[437] & gin[196]) | (gin[459] & gin[26]);
  assign nx[283] = en283 ? (~dn283 & up283) : q[283];

  // pipeUNK12 (1283): 1 paths
  wire en284 = gin[274];
  wire dn284 = (gin[274] & ~gin[102]);
  wire up284 = (gin[274] & gin[102]);
  assign nx[284] = en284 ? (~dn284 & up284) : q[284];

  // notidl3 (1284): 1 paths
  wire en285 = gin[274];
  wire dn285 = (gin[274] & ~gin[257]);
  wire up285 = (gin[274] & gin[257]);
  assign nx[285] = en285 ? (~dn285 & up285) : q[285];

  // sb2 (1287): 12 paths
  wire en286 = gin[37] | nx[34] | gin[95] | gin[160] | gin[228] | gin[247] | gin[274] | gin[310] | gin[358] | gin[379] | gin[507] | gin[508];
  wire dn286 = (gin[37] & ~gin[481]) | (nx[34] & ~nx[371]) | (gin[95] & ~gin[166]) | (gin[160] & ~gin[395]) | (gin[228] & ~gin[441]) | (gin[247] & ~gin[24]) | (gin[310] & ~nx[324]) | (gin[358] & ~gin[0]) | (gin[379] & ~gin[506]) | (gin[507] & ~gin[474]) | (gin[508] & ~gin[414]);
  wire up286 = (gin[37] & gin[481]) | (nx[34] & nx[371]) | (gin[95] & gin[166]) | (gin[160] & gin[395]) | (gin[228] & gin[441]) | (gin[247] & gin[24]) | gin[274] | (gin[310] & nx[324]) | (gin[358] & gin[0]) | (gin[379] & gin[506]) | (gin[507] & gin[474]) | (gin[508] & gin[414]);
  assign nx[286] = en286 ? (~dn286 & up286) : q[286];

  // notdor2 (1288): 1 paths
  wire en287 = gin[202];
  wire dn287 = (gin[202] & ~gin[408]);
  wire up287 = (gin[202] & gin[408]);
  assign nx[287] = en287 ? (~dn287 & up287) : q[287];

  // n_1291 (1291): 1 paths
  wire en288 = gin[202];
  wire dn288 = (gin[202] & ~gin[411]);
  wire up288 = (gin[202] & gin[411]);
  assign nx[288] = en288 ? (~dn288 & up288) : q[288];

  // n_1296 (1296): 2 paths
  wire en289 = gin[123] | gin[399];
  wire dn289 = gin[399];
  wire up289 = gin[123];
  assign nx[289] = en289 ? (~dn289 & up289) : q[289];

  // n_1298 (1298): 2 paths
  wire en290 = gin[202] | gin[231];
  wire dn290 = (gin[202] & ~gin[380]) | (gin[231] & ~nx[215]);
  wire up290 = (gin[202] & gin[380]) | (gin[231] & nx[215]);
  assign nx[290] = en290 ? (~dn290 & up290) : q[290];

  // adl7 (1299): 7 paths
  wire en291 = gin[120] | gin[127] | gin[128] | gin[274] | gin[296] | gin[437] | gin[459];
  wire dn291 = (gin[120] & ~nx[361]) | (gin[127] & ~gin[455]) | (gin[128] & ~gin[487]) | (gin[296] & ~gin[218]) | (gin[437] & ~gin[208]) | (gin[459] & ~gin[347]);
  wire up291 = (gin[120] & nx[361]) | (gin[127] & gin[455]) | (gin[128] & gin[487]) | gin[274] | (gin[296] & gin[218]) | (gin[437] & gin[208]) | (gin[459] & gin[347]);
  assign nx[291] = en291 ? (~dn291 & up291) : q[291];

  // idb3 (1302): 8 paths
  wire en292 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[306] | gin[310] | gin[394];
  wire dn292 = (gin[68] & ~gin[38]) | (gin[84] & ~gin[209]) | (gin[243] & ~gin[28]) | (nx[202] & ~gin[492]) | (gin[306] & ~gin[129]) | (gin[310] & ~nx[265]) | (gin[394] & ~gin[490]);
  wire up292 = (gin[68] & gin[38]) | (gin[84] & gin[209]) | (gin[243] & gin[28]) | (nx[202] & gin[492]) | gin[274] | (gin[306] & gin[129]) | (gin[310] & nx[265]) | (gin[394] & gin[490]);
  assign nx[292] = en292 ? (~dn292 & up292) : q[292];

  // #ABL6 (1307): 2 paths
  wire en293 = gin[183] | gin[274];
  wire dn293 = (gin[183] & ~nx[122]) | (gin[274] & ~nx[275]);
  wire up293 = (gin[183] & nx[122]) | (gin[274] & nx[275]);
  assign nx[293] = en293 ? (~dn293 & up293) : q[293];

  // sb6 (1336): 12 paths
  wire en294 = gin[37] | nx[34] | gin[95] | gin[160] | gin[228] | gin[247] | gin[274] | gin[310] | gin[358] | gin[379] | gin[507] | gin[508];
  wire dn294 = (gin[37] & ~gin[98]) | (nx[34] & ~nx[3]) | (gin[95] & ~gin[33]) | (gin[160] & ~gin[476]) | (gin[228] & ~gin[152]) | (gin[247] & ~nx[268]) | (gin[310] & ~nx[196]) | (gin[358] & ~gin[133]) | (gin[379] & ~gin[518]) | (gin[507] & ~gin[96]) | (gin[508] & ~gin[177]);
  wire up294 = (gin[37] & gin[98]) | (nx[34] & nx[3]) | (gin[95] & gin[33]) | (gin[160] & gin[476]) | (gin[228] & gin[152]) | (gin[247] & nx[268]) | gin[274] | (gin[310] & nx[196]) | (gin[358] & gin[133]) | (gin[379] & gin[518]) | (gin[507] & gin[96]) | (gin[508] & gin[177]);
  assign nx[294] = en294 ? (~dn294 & up294) : q[294];

  // n_1338 (1338): 1 paths
  wire en295 = gin[202];
  wire dn295 = (gin[202] & ~gin[207]);
  wire up295 = (gin[202] & gin[207]);
  assign nx[295] = en295 ? (~dn295 & up295) : q[295];

  // n_1341 (1341): 1 paths
  wire en296 = gin[274];
  wire dn296 = (gin[274] & ~gin[197]);
  wire up296 = (gin[274] & gin[197]);
  assign nx[296] = en296 ? (~dn296 & up296) : q[296];

  // n_1353 (1353): 2 paths
  wire en297 = gin[202] | gin[231];
  wire dn297 = (gin[202] & ~gin[73]) | (gin[231] & ~nx[255]);
  wire up297 = (gin[202] & gin[73]) | (gin[231] & nx[255]);
  assign nx[297] = en297 ? (~dn297 & up297) : q[297];

  // pcl3 (1359): 2 paths
  wire en298 = gin[120] | gin[258];
  wire dn298 = (gin[120] & ~nx[163]) | (gin[258] & ~gin[209]);
  wire up298 = (gin[120] & nx[163]) | (gin[258] & gin[209]);
  assign nx[298] = en298 ? (~dn298 & up298) : q[298];

  // n_1360 (1360): 1 paths
  wire en299 = gin[202];
  wire dn299 = (gin[202] & ~gin[327]);
  wire up299 = (gin[202] & gin[327]);
  assign nx[299] = en299 ? (~dn299 & up299) : q[299];

  // n_1362 (1362): 2 paths
  wire en300 = gin[170] | gin[259];
  wire dn300 = (gin[170] & ~gin[174]) | gin[259];
  wire up300 = (gin[170] & gin[174]);
  assign nx[300] = en300 ? (~dn300 & up300) : q[300];

  // n_1365 (1365): 2 paths
  wire en301 = gin[69] | gin[244];
  wire dn301 = (gin[69] & ~gin[322]) | gin[244];
  wire up301 = (gin[69] & gin[322]);
  assign nx[301] = en301 ? (~dn301 & up301) : q[301];

  // pipeT4out (1373): 1 paths
  wire en302 = gin[274];
  wire dn302 = (gin[274] & ~gin[50]);
  wire up302 = (gin[274] & gin[50]);
  assign nx[302] = en302 ? (~dn302 & up302) : q[302];

  // n_1378 (1378): 2 paths
  wire en303 = gin[202] | gin[249];
  wire dn303 = (gin[202] & ~gin[268]) | (gin[249] & ~gin[470]);
  wire up303 = (gin[202] & gin[268]) | (gin[249] & gin[470]);
  assign nx[303] = en303 ? (~dn303 & up303) : q[303];

  // n_1395 (1395): 1 paths
  wire en304 = gin[202];
  wire dn304 = (gin[202] & ~nx[199]);
  wire up304 = (gin[202] & nx[199]);
  assign nx[304] = en304 ? (~dn304 & up304) : q[304];

  // n_1404 (1404): 1 paths
  wire en305 = gin[274];
  wire dn305 = (gin[274] & ~gin[333]);
  wire up305 = (gin[274] & gin[333]);
  assign nx[305] = en305 ? (~dn305 & up305) : q[305];

  // sb4 (1405): 13 paths
  wire en306 = gin[37] | nx[34] | gin[95] | gin[157] | gin[160] | gin[228] | gin[247] | gin[274] | gin[310] | gin[358] | gin[379] | gin[507] | gin[508];
  wire dn306 = (gin[37] & ~gin[172]) | (nx[34] & ~nx[261]) | (gin[95] & ~gin[290]) | (gin[157] & ~gin[210]) | (gin[160] & ~gin[345]) | (gin[228] & ~gin[189]) | (gin[247] & ~gin[509]) | (gin[310] & ~nx[209]) | (gin[358] & ~gin[25]) | (gin[379] & ~gin[126]) | (gin[507] & ~gin[398]) | (gin[508] & ~gin[1]);
  wire up306 = (gin[37] & gin[172]) | (nx[34] & nx[261]) | (gin[95] & gin[290]) | (gin[157] & gin[210]) | (gin[160] & gin[345]) | (gin[228] & gin[189]) | (gin[247] & gin[509]) | gin[274] | (gin[310] & nx[209]) | (gin[358] & gin[25]) | (gin[379] & gin[126]) | (gin[507] & gin[398]) | (gin[508] & gin[1]);
  assign nx[306] = en306 ? (~dn306 & up306) : q[306];

  // n_1409 (1409): 1 paths
  wire en307 = gin[202];
  wire dn307 = (gin[202] & ~gin[262]);
  wire up307 = (gin[202] & gin[262]);
  assign nx[307] = en307 ? (~dn307 & up307) : q[307];

  // notdor6 (1418): 1 paths
  wire en308 = gin[202];
  wire dn308 = (gin[202] & ~gin[501]);
  wire up308 = (gin[202] & gin[501]);
  assign nx[308] = en308 ? (~dn308 & up308) : q[308];

  // n_1426 (1426): 2 paths
  wire en309 = gin[79] | gin[493];
  wire dn309 = gin[79] | (gin[493] & ~gin[240]);
  wire up309 = (gin[493] & gin[240]);
  assign nx[309] = en309 ? (~dn309 & up309) : q[309];

  // pipe#VEC (1431): 1 paths
  wire en310 = gin[274];
  wire dn310 = (gin[274] & ~gin[342]);
  wire up310 = (gin[274] & gin[342]);
  assign nx[310] = en310 ? (~dn310 & up310) : q[310];

  // s7 (1435): 2 paths
  wire en311 = gin[188] | gin[247];
  wire dn311 = (gin[188] & ~gin[208]) | (gin[247] & ~nx[232]);
  wire up311 = (gin[188] & gin[208]) | (gin[247] & nx[232]);
  assign nx[311] = en311 ? (~dn311 & up311) : q[311];

  // pipeUNK03 (1436): 1 paths
  wire en312 = gin[274];
  wire dn312 = (gin[274] & ~gin[350]);
  wire up312 = (gin[274] & gin[350]);
  assign nx[312] = en312 ? (~dn312 & up312) : q[312];

  // adl4 (1437): 7 paths
  wire en313 = gin[120] | gin[127] | gin[128] | gin[274] | gin[296] | gin[437] | gin[459];
  wire dn313 = (gin[120] & ~nx[212]) | (gin[127] & ~gin[485]) | (gin[128] & ~gin[56]) | (gin[296] & ~gin[172]) | (gin[437] & ~gin[1]) | (gin[459] & ~gin[330]);
  wire up313 = (gin[120] & nx[212]) | (gin[127] & gin[485]) | (gin[128] & gin[56]) | gin[274] | (gin[296] & gin[172]) | (gin[437] & gin[1]) | (gin[459] & gin[330]);
  assign nx[313] = en313 ? (~dn313 & up313) : q[313];

  // pipeUNK41 (1438): 1 paths
  wire en314 = gin[274];
  wire dn314 = (gin[274] & ~gin[149]);
  wire up314 = (gin[274] & gin[149]);
  assign nx[314] = en314 ? (~dn314 & up314) : q[314];

  // n_1445 (1445): 2 paths
  wire en315 = gin[79] | gin[442];
  wire dn315 = (gin[79] & ~gin[443]) | gin[442];
  wire up315 = (gin[79] & gin[443]);
  assign nx[315] = en315 ? (~dn315 & up315) : q[315];

  // n_1447 (1447): 1 paths
  wire en316 = gin[202];
  wire dn316 = (gin[202] & ~gin[76]);
  wire up316 = (gin[202] & gin[76]);
  assign nx[316] = en316 ? (~dn316 & up316) : q[316];

  // n_1450 (1450): 1 paths
  wire en317 = gin[202];
  wire dn317 = (gin[202] & ~gin[453]);
  wire up317 = (gin[202] & gin[453]);
  assign nx[317] = en317 ? (~dn317 & up317) : q[317];

  // n_1451 (1451): 2 paths
  wire en318 = gin[202] | gin[231];
  wire dn318 = (gin[202] & ~gin[58]) | (gin[231] & ~nx[157]);
  wire up318 = (gin[202] & gin[58]) | (gin[231] & nx[157]);
  assign nx[318] = en318 ? (~dn318 & up318) : q[318];

  // n_1452 (1452): 1 paths
  wire en319 = gin[274];
  wire dn319 = (gin[274] & ~gin[439]);
  wire up319 = (gin[274] & gin[439]);
  assign nx[319] = en319 ? (~dn319 & up319) : q[319];

  // n_1456 (1456): 2 paths
  wire en320 = gin[69] | nx[168];
  wire dn320 = (gin[69] & ~gin[125]) | nx[168];
  wire up320 = (gin[69] & gin[125]);
  assign nx[320] = en320 ? (~dn320 & up320) : q[320];

  // n_1467 (1467): 2 paths
  wire en321 = gin[106] | gin[341];
  wire dn321 = gin[341];
  wire up321 = gin[106];
  assign nx[321] = en321 ? (~dn321 & up321) : q[321];

  // n_1470 (1470): 2 paths
  wire en322 = gin[336] | gin[421];
  wire dn322 = gin[336] | (gin[421] & ~gin[87]);
  wire up322 = (gin[421] & gin[87]);
  assign nx[322] = en322 ? (~dn322 & up322) : q[322];

  // n_1472 (1472): 1 paths
  wire en323 = gin[202];
  wire dn323 = (gin[202] & ~gin[233]);
  wire up323 = (gin[202] & gin[233]);
  assign nx[323] = en323 ? (~dn323 & up323) : q[323];

  // idb2 (1473): 8 paths
  wire en324 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[306] | gin[310] | gin[394];
  wire dn324 = (gin[68] & ~gin[444]) | (gin[84] & ~gin[143]) | (gin[243] & ~gin[201]) | (nx[202] & ~gin[424]) | (gin[306] & ~gin[422]) | (gin[310] & ~nx[286]) | (gin[394] & ~gin[474]);
  wire up324 = (gin[68] & gin[444]) | (gin[84] & gin[143]) | (gin[243] & gin[201]) | (nx[202] & gin[424]) | gin[274] | (gin[306] & gin[422]) | (gin[310] & nx[286]) | (gin[394] & gin[474]);
  assign nx[324] = en324 ? (~dn324 & up324) : q[324];

  // n_1477 (1477): 1 paths
  wire en325 = gin[274];
  wire dn325 = (gin[274] & ~gin[171]);
  wire up325 = (gin[274] & gin[171]);
  assign nx[325] = en325 ? (~dn325 & up325) : q[325];

  // n_1480 (1480): 3 paths
  wire en326 = nx[323] | nx[350] | nx[354];
  wire dn326 = nx[323] | (nx[350] & ~gin[110]) | (nx[354] & ~gin[110]);
  wire up326 = (nx[350] & gin[110]) | (nx[354] & gin[110]);
  assign nx[326] = en326 ? (~dn326 & up326) : q[326];

  // n_1483 (1483): 2 paths
  wire en327 = gin[66] | gin[476];
  wire dn327 = (gin[66] & ~gin[101]) | gin[476];
  wire up327 = (gin[66] & gin[101]);
  assign nx[327] = en327 ? (~dn327 & up327) : q[327];

  // ab7 (1493): 3 paths
  wire en328 = nx[43] | nx[71] | nx[71];
  wire dn328 = nx[43];
  wire up328 = nx[71] | nx[71];
  assign nx[328] = en328 ? (~dn328 & up328) : q[328];

  // n_1501 (1501): 3 paths
  wire en329 = gin[8] | gin[18] | nx[80];
  wire dn329 = gin[18] | nx[80];
  wire up329 = gin[8];
  assign nx[329] = en329 ? (~dn329 & up329) : q[329];

  // idb5 (1503): 7 paths
  wire en330 = gin[68] | gin[84] | gin[243] | nx[202] | gin[274] | gin[310] | gin[394];
  wire dn330 = (gin[68] & ~gin[388]) | (gin[84] & ~gin[21]) | (gin[243] & ~gin[499]) | (nx[202] & ~gin[413]) | (gin[310] & ~nx[41]) | (gin[394] & ~gin[234]);
  wire up330 = (gin[68] & gin[388]) | (gin[84] & gin[21]) | (gin[243] & gin[499]) | (nx[202] & gin[413]) | gin[274] | (gin[310] & nx[41]) | (gin[394] & gin[234]);
  assign nx[330] = en330 ? (~dn330 & up330) : q[330];

  // n_1505 (1505): 1 paths
  wire en331 = gin[274];
  wire dn331 = (gin[274] & ~gin[431]);
  wire up331 = (gin[274] & gin[431]);
  assign nx[331] = en331 ? (~dn331 & up331) : q[331];

  // n_1508 (1508): 2 paths
  wire en332 = gin[14] | gin[230];
  wire dn332 = gin[14] | (gin[230] & ~gin[332]);
  wire up332 = (gin[230] & gin[332]);
  assign nx[332] = en332 ? (~dn332 & up332) : q[332];

  // n_1510 (1510): 2 paths
  wire en333 = gin[299] | gin[385];
  wire dn333 = gin[299] | (gin[385] & ~gin[339]);
  wire up333 = (gin[385] & gin[339]);
  assign nx[333] = en333 ? (~dn333 & up333) : q[333];

  // #ABL5 (1513): 2 paths
  wire en334 = gin[183] | gin[274];
  wire dn334 = (gin[183] & ~nx[113]) | (gin[274] & ~nx[51]);
  wire up334 = (gin[183] & nx[113]) | (gin[274] & nx[51]);
  assign nx[334] = en334 ? (~dn334 & up334) : q[334];

  // n_1514 (1514): 2 paths
  wire en335 = gin[202] | gin[231];
  wire dn335 = (gin[202] & ~gin[250]) | (gin[231] & ~nx[62]);
  wire up335 = (gin[202] & gin[250]) | (gin[231] & nx[62]);
  assign nx[335] = en335 ? (~dn335 & up335) : q[335];

  // alua7 (1522): 2 paths
  wire en336 = gin[160] | gin[288];
  wire dn336 = (gin[160] & ~nx[232]) | gin[288];
  wire up336 = (gin[160] & nx[232]);
  assign nx[336] = en336 ? (~dn336 & up336) : q[336];

  // n_1528 (1528): 1 paths
  wire en337 = gin[202];
  wire dn337 = (gin[202] & ~gin[366]);
  wire up337 = (gin[202] & gin[366]);
  assign nx[337] = en337 ? (~dn337 & up337) : q[337];

  // n_1529 (1529): 1 paths
  wire en338 = gin[202];
  wire dn338 = (gin[202] & ~gin[325]);
  wire up338 = (gin[202] & gin[325]);
  assign nx[338] = en338 ? (~dn338 & up338) : q[338];

  // pipeUNK01 (1530): 1 paths
  wire en339 = gin[274];
  wire dn339 = (gin[274] & ~gin[335]);
  wire up339 = (gin[274] & gin[335]);
  assign nx[339] = en339 ? (~dn339 & up339) : q[339];

  // s3 (1532): 2 paths
  wire en340 = gin[188] | gin[247];
  wire dn340 = (gin[188] & ~gin[294]) | (gin[247] & ~nx[265]);
  wire up340 = (gin[188] & gin[294]) | (gin[247] & nx[265]);
  assign nx[340] = en340 ? (~dn340 & up340) : q[340];

  // n_1533 (1533): 1 paths
  wire en341 = gin[202];
  wire dn341 = (gin[202] & ~gin[355]);
  wire up341 = (gin[202] & gin[355]);
  assign nx[341] = en341 ? (~dn341 & up341) : q[341];

  // n_1538 (1538): 2 paths
  wire en342 = gin[263] | gin[314];
  wire dn342 = (gin[263] & ~gin[440]) | gin[314];
  wire up342 = (gin[263] & gin[440]);
  assign nx[342] = en342 ? (~dn342 & up342) : q[342];

  // adh7 (1539): 6 paths
  wire en343 = gin[12] | gin[15] | nx[34] | nx[49] | gin[274] | nx[269];
  wire dn343 = (gin[12] & ~gin[347]) | (gin[15] & ~nx[50]) | (nx[34] & ~nx[232]) | nx[49] | (nx[269] & ~gin[365]);
  wire up343 = (gin[12] & gin[347]) | (gin[15] & nx[50]) | (nx[34] & nx[232]) | gin[274] | (nx[269] & gin[365]);
  assign nx[343] = en343 ? (~dn343 & up343) : q[343];

  // n_1545 (1545): 2 paths
  wire en344 = gin[86] | gin[303];
  wire dn344 = gin[303];
  wire up344 = gin[86];
  assign nx[344] = en344 ? (~dn344 & up344) : q[344];

  // pch6 (1551): 2 paths
  wire en345 = gin[15] | gin[214];
  wire dn345 = (gin[15] & ~nx[3]) | (gin[214] & ~gin[187]);
  wire up345 = (gin[15] & nx[3]) | (gin[214] & gin[187]);
  assign nx[345] = en345 ? (~dn345 & up345) : q[345];

  // p2 (1553): 1 paths
  wire en346 = gin[202];
  wire dn346 = (gin[202] & ~gin[240]);
  wire up346 = (gin[202] & gin[240]);
  assign nx[346] = en346 ? (~dn346 & up346) : q[346];

  // n_1555 (1555): 2 paths
  wire en347 = gin[94] | gin[130];
  wire dn347 = (gin[94] & ~gin[334]) | gin[130];
  wire up347 = (gin[94] & gin[334]);
  assign nx[347] = en347 ? (~dn347 & up347) : q[347];

  // n_1563 (1563): 2 paths
  wire en348 = gin[116] | gin[397];
  wire dn348 = (gin[116] & ~gin[3]) | gin[397];
  wire up348 = (gin[116] & gin[3]);
  assign nx[348] = en348 ? (~dn348 & up348) : q[348];

  // n_1565 (1565): 1 paths
  wire en349 = gin[274];
  wire dn349 = (gin[274] & ~gin[199]);
  wire up349 = (gin[274] & gin[199]);
  assign nx[349] = en349 ? (~dn349 & up349) : q[349];

  // n_1570 (1570): 1 paths
  wire en350 = gin[202];
  wire dn350 = (gin[202] & ~nx[103]);
  wire up350 = (gin[202] & nx[103]);
  assign nx[350] = en350 ? (~dn350 & up350) : q[350];

  // n_1574 (1574): 1 paths
  wire en351 = gin[274];
  wire dn351 = (gin[274] & ~gin[368]);
  wire up351 = (gin[274] & gin[368]);
  assign nx[351] = en351 ? (~dn351 & up351) : q[351];

  // pipeUNK15 (1577): 1 paths
  wire en352 = gin[274];
  wire dn352 = (gin[274] & ~gin[415]);
  wire up352 = (gin[274] & gin[415]);
  assign nx[352] = en352 ? (~dn352 & up352) : q[352];

  // n_1579 (1579): 1 paths
  wire en353 = gin[202];
  wire dn353 = (gin[202] & ~gin[49]);
  wire up353 = (gin[202] & gin[49]);
  assign nx[353] = en353 ? (~dn353 & up353) : q[353];

  // n_1581 (1581): 1 paths
  wire en354 = gin[202];
  wire dn354 = (gin[202] & ~gin[383]);
  wire up354 = (gin[202] & gin[383]);
  assign nx[354] = en354 ? (~dn354 & up354) : q[354];

  // n_1584 (1584): 2 paths
  wire en355 = gin[2] | gin[248];
  wire dn355 = (gin[2] & ~gin[104]) | gin[248];
  wire up355 = (gin[2] & gin[104]);
  assign nx[355] = en355 ? (~dn355 & up355) : q[355];

  // n_1590 (1590): 2 paths
  wire en356 = gin[202] | gin[249];
  wire dn356 = (gin[202] & ~gin[320]) | (gin[249] & ~gin[475]);
  wire up356 = (gin[202] & gin[320]) | (gin[249] & gin[475]);
  assign nx[356] = en356 ? (~dn356 & up356) : q[356];

  // n_1598 (1598): 2 paths
  wire en357 = gin[193] | gin[449];
  wire dn357 = gin[193] | (gin[449] & ~gin[76]);
  wire up357 = (gin[449] & gin[76]);
  assign nx[357] = en357 ? (~dn357 & up357) : q[357];

  // n_1602 (1602): 1 paths
  wire en358 = gin[274];
  wire dn358 = (gin[274] & ~gin[150]);
  wire up358 = (gin[274] & gin[150]);
  assign nx[358] = en358 ? (~dn358 & up358) : q[358];

  // n_1606 (1606): 1 paths
  wire en359 = gin[202];
  wire dn359 = (gin[202] & ~gin[139]);
  wire up359 = (gin[202] & gin[139]);
  assign nx[359] = en359 ? (~dn359 & up359) : q[359];

  // n_1608 (1608): 2 paths
  wire en360 = gin[222] | gin[423];
  wire dn360 = gin[423];
  wire up360 = gin[222];
  assign nx[360] = en360 ? (~dn360 & up360) : q[360];

  // pcl7 (1611): 2 paths
  wire en361 = gin[120] | gin[258];
  wire dn361 = (gin[120] & ~nx[291]) | (gin[258] & ~gin[487]);
  wire up361 = (gin[120] & nx[291]) | (gin[258] & gin[487]);
  assign nx[361] = en361 ? (~dn361 & up361) : q[361];

  // n_1615 (1615): 2 paths
  wire en362 = gin[69] | nx[219];
  wire dn362 = (gin[69] & ~gin[138]) | nx[219];
  wire up362 = (gin[69] & gin[138]);
  assign nx[362] = en362 ? (~dn362 & up362) : q[362];

  // n_1616 (1616): 2 paths
  wire en363 = gin[13] | gin[473];
  wire dn363 = gin[13] | (gin[473] & ~gin[87]);
  wire up363 = (gin[473] & gin[87]);
  assign nx[363] = en363 ? (~dn363 & up363) : q[363];

  // n_1624 (1624): 6 paths
  wire en364 = (gin[202] & gin[53]) | (gin[202] & gin[124]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]);
  wire dn364 = (gin[202] & gin[53]) | ((gin[202] & gin[202]) & ~nx[213]) | ((gin[202] & gin[202]) & ~nx[278]) | ((gin[202] & gin[202]) & ~nx[280]) | ((gin[202] & gin[202]) & ~nx[377]);
  wire up364 = (gin[202] & gin[124]) | ((gin[202] & gin[202]) & nx[213]) | ((gin[202] & gin[202]) & nx[278]) | ((gin[202] & gin[202]) & nx[280]) | ((gin[202] & gin[202]) & nx[377]);
  assign nx[364] = en364 ? (~dn364 & up364) : q[364];

  // p6 (1625): 1 paths
  wire en365 = gin[202];
  wire dn365 = (gin[202] & ~gin[87]);
  wire up365 = (gin[202] & gin[87]);
  assign nx[365] = en365 ? (~dn365 & up365) : q[365];

  // adl5 (1630): 7 paths
  wire en366 = gin[120] | gin[127] | gin[128] | gin[274] | gin[296] | gin[437] | gin[459];
  wire dn366 = (gin[120] & ~nx[143]) | (gin[127] & ~gin[499]) | (gin[128] & ~gin[21]) | (gin[296] & ~gin[92]) | (gin[437] & ~gin[83]) | (gin[459] & ~gin[413]);
  wire up366 = (gin[120] & nx[143]) | (gin[127] & gin[499]) | (gin[128] & gin[21]) | gin[274] | (gin[296] & gin[92]) | (gin[437] & gin[83]) | (gin[459] & gin[413]);
  assign nx[366] = en366 ? (~dn366 & up366) : q[366];

  // n_1633 (1633): 2 paths
  wire en367 = gin[46] | gin[65];
  wire dn367 = gin[46];
  wire up367 = gin[65];
  assign nx[367] = en367 ? (~dn367 & up367) : q[367];

  // n_1636 (1636): 2 paths
  wire en368 = gin[183] | gin[202];
  wire dn368 = (gin[183] & ~nx[169]) | (gin[202] & ~gin[272]);
  wire up368 = (gin[183] & nx[169]) | (gin[202] & gin[272]);
  assign nx[368] = en368 ? (~dn368 & up368) : q[368];

  // n_1639 (1639): 2 paths
  wire en369 = gin[146] | gin[349];
  wire dn369 = gin[349];
  wire up369 = gin[146];
  assign nx[369] = en369 ? (~dn369 & up369) : q[369];

  // n_1644 (1644): 2 paths
  wire en370 = gin[30] | gin[432];
  wire dn370 = gin[30] | (gin[432] & ~gin[443]);
  wire up370 = (gin[432] & gin[443]);
  assign nx[370] = en370 ? (~dn370 & up370) : q[370];

  // adh2 (1651): 6 paths
  wire en371 = gin[12] | gin[15] | nx[34] | nx[49] | gin[274] | nx[269];
  wire dn371 = (gin[12] & ~gin[424]) | (gin[15] & ~nx[117]) | (nx[34] & ~nx[286]) | nx[49] | (nx[269] & ~gin[444]);
  wire up371 = (gin[12] & gin[424]) | (gin[15] & nx[117]) | (nx[34] & nx[286]) | gin[274] | (nx[269] & gin[444]);
  assign nx[371] = en371 ? (~dn371 & up371) : q[371];

  // pipeUNK30 (1652): 1 paths
  wire en372 = gin[274];
  wire dn372 = (gin[274] & ~gin[111]);
  wire up372 = (gin[274] & gin[111]);
  assign nx[372] = en372 ? (~dn372 & up372) : q[372];

  // n_1667 (1667): 2 paths
  wire en373 = gin[202] | gin[231];
  wire dn373 = (gin[202] & ~gin[252]) | (gin[231] & ~nx[24]);
  wire up373 = (gin[202] & gin[252]) | (gin[231] & nx[24]);
  assign nx[373] = en373 ? (~dn373 & up373) : q[373];

  // pch0 (1670): 2 paths
  wire en374 = gin[15] | gin[214];
  wire dn374 = (gin[15] & ~nx[96]) | (gin[214] & ~gin[517]);
  wire up374 = (gin[15] & nx[96]) | (gin[214] & gin[517]);
  assign nx[374] = en374 ? (~dn374 & up374) : q[374];

  // n_1673 (1673): 1 paths
  wire en375 = gin[274];
  wire dn375 = (gin[274] & ~gin[486]);
  wire up375 = (gin[274] & gin[486]);
  assign nx[375] = en375 ? (~dn375 & up375) : q[375];

  // n_1674 (1674): 1 paths
  wire en376 = gin[202];
  wire dn376 = (gin[202] & ~gin[270]);
  wire up376 = (gin[202] & gin[270]);
  assign nx[376] = en376 ? (~dn376 & up376) : q[376];

  // n_1679 (1679): 6 paths
  wire en377 = (gin[202] & gin[53]) | (gin[202] & gin[124]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]) | (gin[202] & gin[202]);
  wire dn377 = (gin[202] & gin[53]) | ((gin[202] & gin[202]) & ~nx[213]) | ((gin[202] & gin[202]) & ~nx[278]) | ((gin[202] & gin[202]) & ~nx[280]) | ((gin[202] & gin[202]) & ~nx[364]);
  wire up377 = (gin[202] & gin[124]) | ((gin[202] & gin[202]) & nx[213]) | ((gin[202] & gin[202]) & nx[278]) | ((gin[202] & gin[202]) & nx[280]) | ((gin[202] & gin[202]) & nx[364]);
  assign nx[377] = en377 ? (~dn377 & up377) : q[377];

  // alua3 (1680): 2 paths
  wire en378 = gin[160] | gin[288];
  wire dn378 = (gin[160] & ~nx[265]) | gin[288];
  wire up378 = (gin[160] & nx[265]);
  assign nx[378] = en378 ? (~dn378 & up378) : q[378];

  // n_1683 (1683): 1 paths
  wire en379 = gin[274];
  wire dn379 = (gin[274] & ~gin[326]);
  wire up379 = (gin[274] & gin[326]);
  assign nx[379] = en379 ? (~dn379 & up379) : q[379];

  // n_1692 (1692): 2 paths
  wire en380 = gin[72] | gin[79];
  wire dn380 = gin[72] | (gin[79] & ~gin[319]);
  wire up380 = (gin[79] & gin[319]);
  assign nx[380] = en380 ? (~dn380 & up380) : q[380];

  // n_1693 (1693): 1 paths
  wire en381 = gin[274];
  wire dn381 = (gin[274] & ~gin[77]);
  wire up381 = (gin[274] & gin[77]);
  assign nx[381] = en381 ? (~dn381 & up381) : q[381];

  // n_1699 (1699): 1 paths
  wire en382 = gin[274];
  wire dn382 = (gin[274] & ~gin[300]);
  wire up382 = (gin[274] & gin[300]);
  assign nx[382] = en382 ? (~dn382 & up382) : q[382];

  // n_1706 (1706): 2 paths
  wire en383 = gin[110] | gin[273];
  wire dn383 = (gin[110] & ~gin[446]) | gin[273];
  wire up383 = (gin[110] & gin[446]);
  assign nx[383] = en383 ? (~dn383 & up383) : q[383];

  // n_1723 (1723): 2 paths
  wire en384 = gin[373] | nx[312];
  wire dn384 = (gin[373] & ~gin[87]) | nx[312];
  wire up384 = (gin[373] & gin[87]);
  assign nx[384] = en384 ? (~dn384 & up384) : q[384];
endmodule
