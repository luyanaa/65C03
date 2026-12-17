// main state block: 253 latches (charge nodes of the 6502 netlist)
// nx = en ? (~down & up) : q     (0 dominance on the data side)
module nl_state_main(input [313:0] gin, input [252:0] q, output [252:0] nx);

  // n_2 (2): 2 paths  [q-edges: pipeUNK39]
  wire en0 = q[25] | gin[32];
  wire dn0 = q[25] | (gin[32] & ~gin[185]);
  wire up0 = (gin[32] & gin[185]);
  assign nx[0] = en0 ? (~dn0 & up0) : q[0];

  // n_12 (12): 2 paths
  wire en1 = gin[7] | gin[32];
  wire dn1 = gin[7] | (gin[32] & ~gin[200]);
  wire up1 = (gin[32] & gin[200]);
  assign nx[1] = en1 ? (~dn1 & up1) : q[1];

  // n_18 (18): 1 paths
  wire en2 = gin[118];
  wire dn2 = (gin[118] & ~gin[80]);
  wire up2 = (gin[118] & gin[80]);
  assign nx[2] = en2 ? (~dn2 & up2) : q[2];

  // n_24 (24): 1 paths
  wire en3 = gin[118];
  wire dn3 = (gin[118] & ~gin[185]);
  wire up3 = (gin[118] & gin[185]);
  assign nx[3] = en3 ? (~dn3 & up3) : q[3];

  // p0 (32): 1 paths
  wire en4 = gin[118];
  wire dn4 = (gin[118] & ~gin[195]);
  wire up4 = (gin[118] & gin[195]);
  assign nx[4] = en4 ? (~dn4 & up4) : q[4];

  // n_43 (43): 3 paths
  wire en5 = gin[118] | gin[118] | gin[140];
  wire dn5 = gin[118] | gin[118];
  wire up5 = gin[140];
  assign nx[5] = en5 ? (~dn5 & up5) : q[5];

  // pipeVectorA2 (45): 1 paths
  wire en6 = gin[164];
  wire dn6 = (gin[164] & ~gin[310]);
  wire up6 = (gin[164] & gin[310]);
  assign nx[6] = en6 ? (~dn6 & up6) : q[6];

  // n_47 (47): 1 paths
  wire en7 = gin[118];
  wire dn7 = (gin[118] & ~gin[70]);
  wire up7 = (gin[118] & gin[70]);
  assign nx[7] = en7 ? (~dn7 & up7) : q[7];

  // n_50 (50): 1 paths
  wire en8 = gin[118];
  wire dn8 = (gin[118] & ~gin[252]);
  wire up8 = (gin[118] & gin[252]);
  assign nx[8] = en8 ? (~dn8 & up8) : q[8];

  // n_55 (55): 1 paths
  wire en9 = gin[164];
  wire dn9 = (gin[164] & ~gin[1]);
  wire up9 = (gin[164] & gin[1]);
  assign nx[9] = en9 ? (~dn9 & up9) : q[9];

  // pipeUNK34 (56): 1 paths
  wire en10 = gin[164];
  wire dn10 = (gin[164] & ~gin[137]);
  wire up10 = (gin[164] & gin[137]);
  assign nx[10] = en10 ? (~dn10 & up10) : q[10];

  // n_66 (66): 3 paths
  wire en11 = gin[59] | gin[141] | gin[164];
  wire dn11 = gin[59] | (gin[164] & ~gin[13]);
  wire up11 = gin[141] | (gin[164] & gin[13]);
  assign nx[11] = en11 ? (~dn11 & up11) : q[11];

  // p7 (69): 1 paths
  wire en12 = gin[118];
  wire dn12 = (gin[118] & ~gin[221]);
  wire up12 = (gin[118] & gin[221]);
  assign nx[12] = en12 ? (~dn12 & up12) : q[12];

  // pipeUNK27 (73): 1 paths
  wire en13 = gin[164];
  wire dn13 = (gin[164] & ~gin[162]);
  wire up13 = (gin[164] & gin[162]);
  assign nx[13] = en13 ? (~dn13 & up13) : q[13];

  // n_86 (86): 3 paths
  wire en14 = gin[164] | gin[231] | gin[301];
  wire dn14 = (gin[164] & ~gin[58]) | gin[231];
  wire up14 = (gin[164] & gin[58]) | gin[301];
  assign nx[14] = en14 ? (~dn14 & up14) : q[14];

  // n_88 (88): 1 paths
  wire en15 = gin[164];
  wire dn15 = (gin[164] & ~gin[91]);
  wire up15 = (gin[164] & gin[91]);
  assign nx[15] = en15 ? (~dn15 & up15) : q[15];

  // n_94 (94): 1 paths
  wire en16 = gin[118];
  wire dn16 = (gin[118] & ~gin[298]);
  wire up16 = (gin[118] & gin[298]);
  assign nx[16] = en16 ? (~dn16 & up16) : q[16];

  // n_95 (95): 1 paths
  wire en17 = gin[118];
  wire dn17 = (gin[118] & ~gin[258]);
  wire up17 = (gin[118] & gin[258]);
  assign nx[17] = en17 ? (~dn17 & up17) : q[17];

  // n_100 (100): 2 paths
  wire en18 = gin[135] | gin[178];
  wire dn18 = (gin[135] & ~gin[226]) | gin[178];
  wire up18 = (gin[135] & gin[226]);
  assign nx[18] = en18 ? (~dn18 & up18) : q[18];

  // n_101 (101): 1 paths
  wire en19 = gin[118];
  wire dn19 = (gin[118] & ~gin[214]);
  wire up19 = (gin[118] & gin[214]);
  assign nx[19] = en19 ? (~dn19 & up19) : q[19];

  // notidl0 (116): 1 paths
  wire en20 = gin[164];
  wire dn20 = (gin[164] & ~gin[121]);
  wire up20 = (gin[164] & gin[121]);
  assign nx[20] = en20 ? (~dn20 & up20) : q[20];

  // n_135 (135): 2 paths
  wire en21 = gin[16] | gin[90];
  wire dn21 = gin[16];
  wire up21 = gin[90];
  assign nx[21] = en21 ? (~dn21 & up21) : q[21];

  // n_138 (138): 3 paths
  wire en22 = gin[164] | gin[175] | gin[234];
  wire dn22 = (gin[164] & ~gin[138]) | gin[234];
  wire up22 = (gin[164] & gin[138]) | gin[175];
  assign nx[22] = en22 ? (~dn22 & up22) : q[22];

  // dpc27_SBADH (140): 2 paths
  wire en23 = gin[239] | gin[290];
  wire dn23 = gin[239];
  wire up23 = gin[290];
  assign nx[23] = en23 ? (~dn23 & up23) : q[23];

  // n_150 (150): 2 paths
  wire en24 = gin[0] | gin[303];
  wire dn24 = gin[0] | (gin[303] & ~gin[100]);
  wire up24 = (gin[303] & gin[100]);
  assign nx[24] = en24 ? (~dn24 & up24) : q[24];

  // pipeUNK39 (151): 1 paths
  wire en25 = gin[164];
  wire dn25 = (gin[164] & ~gin[76]);
  wire up25 = (gin[164] & gin[76]);
  assign nx[25] = en25 ? (~dn25 & up25) : q[25];

  // notdor7 (158): 1 paths
  wire en26 = gin[118];
  wire dn26 = (gin[118] & ~gin[132]);
  wire up26 = (gin[118] & gin[132]);
  assign nx[26] = en26 ? (~dn26 & up26) : q[26];

  // DC78.phi2 (164): 1 paths
  wire en27 = gin[164];
  wire dn27 = (gin[164] & ~gin[53]);
  wire up27 = (gin[164] & gin[53]);
  assign nx[27] = en27 ? (~dn27 & up27) : q[27];

  // pipeVectorA1 (170): 1 paths
  wire en28 = gin[164];
  wire dn28 = (gin[164] & ~gin[208]);
  wire up28 = (gin[164] & gin[208]);
  assign nx[28] = en28 ? (~dn28 & up28) : q[28];

  // n_171 (171): 3 paths
  wire en29 = gin[95] | gin[164] | gin[181];
  wire dn29 = gin[95] | (gin[164] & ~gin[5]);
  wire up29 = (gin[164] & gin[5]) | gin[181];
  assign nx[29] = en29 ? (~dn29 & up29) : q[29];

  // n_190 (190): 1 paths
  wire en30 = gin[164];
  wire dn30 = (gin[164] & ~gin[203]);
  wire up30 = (gin[164] & gin[203]);
  assign nx[30] = en30 ? (~dn30 & up30) : q[30];

  // pipeUNK37 (197): 1 paths
  wire en31 = gin[164];
  wire dn31 = (gin[164] & ~gin[165]);
  wire up31 = (gin[164] & gin[165]);
  assign nx[31] = en31 ? (~dn31 & up31) : q[31];

  // pipeUNK09 (199): 1 paths
  wire en32 = gin[164];
  wire dn32 = (gin[164] & ~gin[52]);
  wire up32 = (gin[164] & gin[52]);
  assign nx[32] = en32 ? (~dn32 & up32) : q[32];

  // n_202 (202): 3 paths
  wire en33 = gin[84] | gin[109] | gin[173];
  wire dn33 = (gin[84] & ~gin[105]) | gin[109] | gin[173];
  wire up33 = (gin[84] & gin[105]);
  assign nx[33] = en33 ? (~dn33 & up33) : q[33];

  // dpc29_0ADH17 (203): 2 paths
  wire en34 = gin[172] | gin[294];
  wire dn34 = gin[294];
  wire up34 = gin[172];
  assign nx[34] = en34 ? (~dn34 & up34) : q[34];

  // n_210 (210): 3 paths
  wire en35 = gin[21] | gin[31] | gin[164];
  wire dn35 = gin[31] | (gin[164] & ~gin[281]);
  wire up35 = gin[21] | (gin[164] & gin[281]);
  assign nx[35] = en35 ? (~dn35 & up35) : q[35];

  // dpc19_ADDSB7 (214): 2 paths
  wire en36 = gin[119] | gin[155];
  wire dn36 = gin[155];
  wire up36 = gin[119];
  assign nx[36] = en36 ? (~dn36 & up36) : q[36];

  // pipeUNK07 (215): 1 paths
  wire en37 = gin[164];
  wire dn37 = (gin[164] & ~gin[260]);
  wire up37 = (gin[164] & gin[260]);
  assign nx[37] = en37 ? (~dn37 & up37) : q[37];

  // notdor0 (222): 1 paths
  wire en38 = gin[118];
  wire dn38 = (gin[118] & ~gin[305]);
  wire up38 = (gin[118] & gin[305]);
  assign nx[38] = en38 ? (~dn38 & up38) : q[38];

  // n_223 (223): 1 paths
  wire en39 = gin[118];
  wire dn39 = (gin[118] & ~gin[227]);
  wire up39 = (gin[118] & gin[227]);
  assign nx[39] = en39 ? (~dn39 & up39) : q[39];

  // n_226 (226): 1 paths
  wire en40 = gin[118];
  wire dn40 = (gin[118] & ~gin[201]);
  wire up40 = (gin[118] & gin[201]);
  assign nx[40] = en40 ? (~dn40 & up40) : q[40];

  // n_266 (266): 1 paths
  wire en41 = gin[164];
  wire dn41 = (gin[164] & ~gin[184]);
  wire up41 = (gin[164] & gin[184]);
  assign nx[41] = en41 ? (~dn41 & up41) : q[41];

  // pipeUNK20 (294): 1 paths
  wire en42 = gin[164];
  wire dn42 = (gin[164] & ~gin[2]);
  wire up42 = (gin[164] & gin[2]);
  assign nx[42] = en42 ? (~dn42 & up42) : q[42];

  // #NMIP (297): 2 paths  [q-edges: n_346 NMIP]
  wire en43 = q[155] | gin[265];
  wire dn43 = q[155] | (gin[265] & ~q[49]);
  wire up43 = (gin[265] & q[49]);
  assign nx[43] = en43 ? (~dn43 & up43) : q[43];

  // n_322 (322): 2 paths
  wire en44 = gin[95] | gin[181];
  wire dn44 = gin[181];
  wire up44 = gin[95];
  assign nx[44] = en44 ? (~dn44 & up44) : q[44];

  // n_323 (323): 1 paths
  wire en45 = gin[118];
  wire dn45 = (gin[118] & ~gin[170]);
  wire up45 = (gin[118] & gin[170]);
  assign nx[45] = en45 ? (~dn45 & up45) : q[45];

  // n_330 (330): 3 paths  [q-edges: IRQP n_807]
  wire en46 = gin[93] | gin[118] | q[123];
  wire dn46 = (gin[93] & ~gin[149]) | (gin[118] & ~q[102]) | q[123];
  wire up46 = (gin[93] & gin[149]) | (gin[118] & q[102]);
  assign nx[46] = en46 ? (~dn46 & up46) : q[46];

  // pipeUNK08 (338): 1 paths
  wire en47 = gin[164];
  wire dn47 = (gin[164] & ~gin[34]);
  wire up47 = (gin[164] & gin[34]);
  assign nx[47] = en47 ? (~dn47 & up47) : q[47];

  // n_339 (339): 1 paths
  wire en48 = gin[164];
  wire dn48 = (gin[164] & ~gin[106]);
  wire up48 = (gin[164] & gin[106]);
  assign nx[48] = en48 ? (~dn48 & up48) : q[48];

  // n_346 (346): 2 paths  [q-edges: #NMIP]
  wire en49 = gin[164] | gin[265];
  wire dn49 = gin[164] | (gin[265] & ~q[43]);
  wire up49 = (gin[265] & q[43]);
  assign nx[49] = en49 ? (~dn49 & up49) : q[49];

  // p3 (348): 1 paths
  wire en50 = gin[118];
  wire dn50 = (gin[118] & ~gin[277]);
  wire up50 = (gin[118] & gin[277]);
  assign nx[50] = en50 ? (~dn50 & up50) : q[50];

  // RnWstretched (353): 3 paths
  wire en51 = gin[33] | gin[33] | gin[182];
  wire dn51 = gin[33] | gin[33];
  wire up51 = gin[182];
  assign nx[51] = en51 ? (~dn51 & up51) : q[51];

  // pipeVectorA0 (357): 1 paths
  wire en52 = gin[164];
  wire dn52 = (gin[164] & ~gin[123]);
  wire up52 = (gin[164] & gin[123]);
  assign nx[52] = en52 ? (~dn52 & up52) : q[52];

  // n_359 (359): 3 paths
  wire en53 = gin[71] | gin[164] | gin[251];
  wire dn53 = gin[71] | (gin[164] & ~gin[11]);
  wire up53 = (gin[164] & gin[11]) | gin[251];
  assign nx[53] = en53 ? (~dn53 & up53) : q[53];

  // dpc14_SRS (362): 2 paths
  wire en54 = gin[285] | gin[288];
  wire dn54 = gin[285];
  wire up54 = gin[288];
  assign nx[54] = en54 ? (~dn54 & up54) : q[54];

  // n_367 (367): 2 paths
  wire en55 = gin[28] | gin[168];
  wire dn55 = (gin[28] & ~gin[195]) | gin[168];
  wire up55 = (gin[28] & gin[195]);
  assign nx[55] = en55 ? (~dn55 & up55) : q[55];

  // n_380 (380): 2 paths
  wire en56 = gin[139] | gin[148];
  wire dn56 = gin[139] | (gin[148] & ~gin[193]);
  wire up56 = (gin[148] & gin[193]);
  assign nx[56] = en56 ? (~dn56 & up56) : q[56];

  // n_381 (381): 3 paths
  wire en57 = gin[164] | gin[246] | gin[269];
  wire dn57 = (gin[164] & ~gin[188]) | gin[269];
  wire up57 = (gin[164] & gin[188]) | gin[246];
  assign nx[57] = en57 ? (~dn57 & up57) : q[57];

  // n_393 (393): 1 paths
  wire en58 = gin[164];
  wire dn58 = (gin[164] & ~gin[219]);
  wire up58 = (gin[164] & gin[219]);
  assign nx[58] = en58 ? (~dn58 & up58) : q[58];

  // n_395 (395): 2 paths  [q-edges: pipeT4out]
  wire en59 = gin[32] | q[198];
  wire dn59 = (gin[32] & ~gin[81]) | q[198];
  wire up59 = (gin[32] & gin[81]);
  assign nx[59] = en59 ? (~dn59 & up59) : q[59];

  // n_398 (398): 1 paths
  wire en60 = gin[164];
  wire dn60 = (gin[164] & ~gin[137]);
  wire up60 = (gin[164] & gin[137]);
  assign nx[60] = en60 ? (~dn60 & up60) : q[60];

  // n_402 (402): 1 paths
  wire en61 = gin[118];
  wire dn61 = (gin[118] & ~gin[23]);
  wire up61 = (gin[118] & gin[23]);
  assign nx[61] = en61 ? (~dn61 & up61) : q[61];

  // n_408 (408): 1 paths
  wire en62 = gin[164];
  wire dn62 = (gin[164] & ~gin[245]);
  wire up62 = (gin[164] & gin[245]);
  assign nx[62] = en62 ? (~dn62 & up62) : q[62];

  // n_415 (415): 1 paths
  wire en63 = gin[164];
  wire dn63 = (gin[164] & ~gin[224]);
  wire up63 = (gin[164] & gin[224]);
  assign nx[63] = en63 ? (~dn63 & up63) : q[63];

  // n_426 (426): 2 paths
  wire en64 = gin[120] | gin[247];
  wire dn64 = gin[120] | (gin[247] & ~gin[263]);
  wire up64 = (gin[247] & gin[263]);
  assign nx[64] = en64 ? (~dn64 & up64) : q[64];

  // n_431 (431): 2 paths  [q-edges: n_807]
  wire en65 = gin[164] | gin[291];
  wire dn65 = gin[164] | (gin[291] & ~q[123]);
  wire up65 = (gin[291] & q[123]);
  assign nx[65] = en65 ? (~dn65 & up65) : q[65];

  // pipeUNK06 (443): 1 paths
  wire en66 = gin[164];
  wire dn66 = (gin[164] & ~gin[89]);
  wire up66 = (gin[164] & gin[89]);
  assign nx[66] = en66 ? (~dn66 & up66) : q[66];

  // pipephi2Reset0 (449): 1 paths
  wire en67 = gin[164];
  wire dn67 = (gin[164] & ~gin[9]);
  wire up67 = (gin[164] & gin[9]);
  assign nx[67] = en67 ? (~dn67 & up67) : q[67];

  // n_454 (454): 2 paths
  wire en68 = gin[101] | gin[142];
  wire dn68 = gin[101] | (gin[142] & ~gin[166]);
  wire up68 = (gin[142] & gin[166]);
  assign nx[68] = en68 ? (~dn68 & up68) : q[68];

  // n_455 (455): 2 paths
  wire en69 = gin[42] | gin[186];
  wire dn69 = gin[42] | (gin[186] & ~gin[195]);
  wire up69 = (gin[186] & gin[195]);
  assign nx[69] = en69 ? (~dn69 & up69) : q[69];

  // pipeUNK40 (456): 1 paths
  wire en70 = gin[164];
  wire dn70 = (gin[164] & ~gin[25]);
  wire up70 = (gin[164] & gin[25]);
  assign nx[70] = en70 ? (~dn70 & up70) : q[70];

  // n_459 (459): 1 paths
  wire en71 = gin[164];
  wire dn71 = (gin[164] & ~gin[142]);
  wire up71 = (gin[164] & gin[142]);
  assign nx[71] = en71 ? (~dn71 & up71) : q[71];

  // n_460 (460): 1 paths
  wire en72 = gin[164];
  wire dn72 = (gin[164] & ~gin[101]);
  wire up72 = (gin[164] & gin[101]);
  assign nx[72] = en72 ? (~dn72 & up72) : q[72];

  // n_475 (475): 2 paths
  wire en73 = gin[215] | gin[302];
  wire dn73 = gin[302];
  wire up73 = gin[215];
  assign nx[73] = en73 ? (~dn73 & up73) : q[73];

  // n_521 (521): 1 paths
  wire en74 = gin[164];
  wire dn74 = (gin[164] & ~gin[254]);
  wire up74 = (gin[164] & gin[254]);
  assign nx[74] = en74 ? (~dn74 & up74) : q[74];

  // notdor1 (527): 1 paths
  wire en75 = gin[118];
  wire dn75 = (gin[118] & ~gin[273]);
  wire up75 = (gin[118] & gin[273]);
  assign nx[75] = en75 ? (~dn75 & up75) : q[75];

  // sync (539): 4 paths
  wire en76 = gin[69] | gin[69] | gin[77] | gin[77];
  wire dn76 = gin[77] | gin[77];
  wire up76 = gin[69] | gin[69];
  assign nx[76] = en76 ? (~dn76 & up76) : q[76];

  // n_557 (557): 3 paths
  wire en77 = gin[55] | gin[65] | gin[68];
  wire dn77 = (gin[55] & ~gin[192]) | gin[65] | gin[68];
  wire up77 = (gin[55] & gin[192]);
  assign nx[77] = en77 ? (~dn77 & up77) : q[77];

  // #notRdy0.delay (559): 1 paths
  wire en78 = gin[164];
  wire dn78 = (gin[164] & ~gin[99]);
  wire up78 = (gin[164] & gin[99]);
  assign nx[78] = en78 ? (~dn78 & up78) : q[78];

  // pipeUNK22 (561): 1 paths
  wire en79 = gin[164];
  wire dn79 = (gin[164] & ~gin[6]);
  wire up79 = (gin[164] & gin[6]);
  assign nx[79] = en79 ? (~dn79 & up79) : q[79];

  // n_562 (562): 1 paths
  wire en80 = gin[118];
  wire dn80 = (gin[118] & ~gin[108]);
  wire up80 = (gin[118] & gin[108]);
  assign nx[80] = en80 ? (~dn80 & up80) : q[80];

  // n_569 (569): 2 paths
  wire en81 = gin[30] | gin[236];
  wire dn81 = (gin[30] & ~gin[226]) | gin[236];
  wire up81 = (gin[30] & gin[226]);
  assign nx[81] = en81 ? (~dn81 & up81) : q[81];

  // n_580 (580): 2 paths
  wire en82 = gin[125] | gin[238];
  wire dn82 = (gin[125] & ~gin[94]) | gin[238];
  wire up82 = (gin[125] & gin[94]);
  assign nx[82] = en82 ? (~dn82 & up82) : q[82];

  // n_581 (581): 1 paths
  wire en83 = gin[164];
  wire dn83 = (gin[164] & ~gin[47]);
  wire up83 = (gin[164] & gin[47]);
  assign nx[83] = en83 ? (~dn83 & up83) : q[83];

  // n_585 (585): 2 paths
  wire en84 = gin[29] | gin[55];
  wire dn84 = gin[29] | (gin[55] & ~gin[4]);
  wire up84 = (gin[55] & gin[4]);
  assign nx[84] = en84 ? (~dn84 & up84) : q[84];

  // n_590 (590): 1 paths
  wire en85 = gin[118];
  wire dn85 = (gin[118] & ~gin[218]);
  wire up85 = (gin[118] & gin[218]);
  assign nx[85] = en85 ? (~dn85 & up85) : q[85];

  // n_597 (597): 1 paths
  wire en86 = gin[118];
  wire dn86 = (gin[118] & ~gin[249]);
  wire up86 = (gin[118] & gin[249]);
  assign nx[86] = en86 ? (~dn86 & up86) : q[86];

  // n_599 (599): 1 paths
  wire en87 = gin[118];
  wire dn87 = (gin[118] & ~gin[92]);
  wire up87 = (gin[118] & gin[92]);
  assign nx[87] = en87 ? (~dn87 & up87) : q[87];

  // pipeUNK31 (614): 1 paths
  wire en88 = gin[164];
  wire dn88 = (gin[164] & ~gin[64]);
  wire up88 = (gin[164] & gin[64]);
  assign nx[88] = en88 ? (~dn88 & up88) : q[88];

  // n_619 (619): 2 paths
  wire en89 = gin[10] | gin[115];
  wire dn89 = (gin[10] & ~gin[114]) | gin[115];
  wire up89 = (gin[10] & gin[114]);
  assign nx[89] = en89 ? (~dn89 & up89) : q[89];

  // n_621 (621): 1 paths
  wire en90 = gin[164];
  wire dn90 = (gin[164] & ~gin[287]);
  wire up90 = (gin[164] & gin[287]);
  assign nx[90] = en90 ? (~dn90 & up90) : q[90];

  // p1 (627): 1 paths
  wire en91 = gin[118];
  wire dn91 = (gin[118] & ~gin[94]);
  wire up91 = (gin[118] & gin[94]);
  assign nx[91] = en91 ? (~dn91 & up91) : q[91];

  // n_633 (633): 1 paths  [q-edges: n_1059]
  wire en92 = gin[164];
  wire dn92 = (gin[164] & ~q[159]);
  wire up92 = (gin[164] & q[159]);
  assign nx[92] = en92 ? (~dn92 & up92) : q[92];

  // n_634 (634): 2 paths
  wire en93 = gin[231] | gin[301];
  wire dn93 = gin[301];
  wire up93 = gin[231];
  assign nx[93] = en93 ? (~dn93 & up93) : q[93];

  // n_635 (635): 3 paths
  wire en94 = gin[164] | gin[177] | gin[282];
  wire dn94 = (gin[164] & ~gin[45]) | gin[177];
  wire up94 = (gin[164] & gin[45]) | gin[282];
  assign nx[94] = en94 ? (~dn94 & up94) : q[94];

  // n_642 (642): 3 paths
  wire en95 = gin[164] | gin[167] | gin[280];
  wire dn95 = (gin[164] & ~gin[117]) | gin[280];
  wire up95 = (gin[164] & gin[117]) | gin[167];
  assign nx[95] = en95 ? (~dn95 & up95) : q[95];

  // n_644 (644): 1 paths
  wire en96 = gin[118];
  wire dn96 = (gin[118] & ~gin[73]);
  wire up96 = (gin[118] & gin[73]);
  assign nx[96] = en96 ? (~dn96 & up96) : q[96];

  // n_653 (653): 1 paths
  wire en97 = gin[118];
  wire dn97 = (gin[118] & ~gin[278]);
  wire up97 = (gin[118] & gin[278]);
  assign nx[97] = en97 ? (~dn97 & up97) : q[97];

  // n_656 (656): 2 paths
  wire en98 = gin[98] | gin[131];
  wire dn98 = gin[98] | (gin[131] & ~gin[289]);
  wire up98 = (gin[131] & gin[289]);
  assign nx[98] = en98 ? (~dn98 & up98) : q[98];

  // n_659 (659): 3 paths
  wire en99 = gin[86] | gin[164] | gin[216];
  wire dn99 = gin[86] | (gin[164] & ~gin[74]);
  wire up99 = (gin[164] & gin[74]) | gin[216];
  assign nx[99] = en99 ? (~dn99 & up99) : q[99];

  // n_666 (666): 1 paths
  wire en100 = gin[118];
  wire dn100 = (gin[118] & ~gin[261]);
  wire up100 = (gin[118] & gin[261]);
  assign nx[100] = en100 ? (~dn100 & up100) : q[100];

  // n_671 (671): 1 paths
  wire en101 = gin[118];
  wire dn101 = (gin[118] & ~gin[313]);
  wire up101 = (gin[118] & gin[313]);
  assign nx[101] = en101 ? (~dn101 & up101) : q[101];

  // IRQP (675): 1 paths  [q-edges: n_330]
  wire en102 = gin[118];
  wire dn102 = (gin[118] & ~q[46]);
  wire up102 = (gin[118] & q[46]);
  assign nx[102] = en102 ? (~dn102 & up102) : q[102];

  // n_680 (680): 1 paths
  wire en103 = gin[164];
  wire dn103 = (gin[164] & ~gin[306]);
  wire up103 = (gin[164] & gin[306]);
  assign nx[103] = en103 ? (~dn103 & up103) : q[103];

  // pipedpc28 (683): 1 paths
  wire en104 = gin[164];
  wire dn104 = (gin[164] & ~gin[228]);
  wire up104 = (gin[164] & gin[228]);
  assign nx[104] = en104 ? (~dn104 & up104) : q[104];

  // n_688 (688): 1 paths
  wire en105 = gin[164];
  wire dn105 = (gin[164] & ~gin[289]);
  wire up105 = (gin[164] & gin[289]);
  assign nx[105] = en105 ? (~dn105 & up105) : q[105];

  // n_698 (698): 1 paths
  wire en106 = gin[118];
  wire dn106 = (gin[118] & ~gin[243]);
  wire up106 = (gin[118] & gin[243]);
  assign nx[106] = en106 ? (~dn106 & up106) : q[106];

  // pipeT3out (706): 1 paths
  wire en107 = gin[164];
  wire dn107 = (gin[164] & ~gin[112]);
  wire up107 = (gin[164] & gin[112]);
  assign nx[107] = en107 ? (~dn107 & up107) : q[107];

  // n_711 (711): 2 paths
  wire en108 = gin[127] | gin[236];
  wire dn108 = (gin[127] & ~gin[124]) | gin[236];
  wire up108 = (gin[127] & gin[124]);
  assign nx[108] = en108 ? (~dn108 & up108) : q[108];

  // n_716 (716): 2 paths
  wire en109 = gin[15] | gin[113];
  wire dn109 = (gin[15] & ~gin[116]) | gin[113];
  wire up109 = (gin[15] & gin[116]);
  assign nx[109] = en109 ? (~dn109 & up109) : q[109];

  // pipeUNK36 (729): 1 paths
  wire en110 = gin[164];
  wire dn110 = (gin[164] & ~gin[37]);
  wire up110 = (gin[164] & gin[37]);
  assign nx[110] = en110 ? (~dn110 & up110) : q[110];

  // n_742 (742): 2 paths  [q-edges: n_854]
  wire en111 = gin[49] | gin[164];
  wire dn111 = (gin[49] & ~q[128]) | gin[164];
  wire up111 = (gin[49] & q[128]);
  assign nx[111] = en111 ? (~dn111 & up111) : q[111];

  // n_756 (756): 1 paths
  wire en112 = gin[118];
  wire dn112 = (gin[118] & ~gin[104]);
  wire up112 = (gin[118] & gin[104]);
  assign nx[112] = en112 ? (~dn112 & up112) : q[112];

  // pd0 (758): 1 paths
  wire en113 = gin[164];
  wire dn113 = (gin[164] & ~gin[12]);
  wire up113 = (gin[164] & gin[12]);
  assign nx[113] = en113 ? (~dn113 & up113) : q[113];

  // n_759 (759): 1 paths
  wire en114 = gin[118];
  wire dn114 = (gin[118] & ~gin[23]);
  wire up114 = (gin[118] & gin[23]);
  assign nx[114] = en114 ? (~dn114 & up114) : q[114];

  // n_760 (760): 1 paths
  wire en115 = gin[164];
  wire dn115 = (gin[164] & ~gin[105]);
  wire up115 = (gin[164] & gin[105]);
  assign nx[115] = en115 ? (~dn115 & up115) : q[115];

  // n_766 (766): 2 paths
  wire en116 = gin[222] | gin[296];
  wire dn116 = (gin[222] & ~gin[83]) | gin[296];
  wire up116 = (gin[222] & gin[83]);
  assign nx[116] = en116 ? (~dn116 & up116) : q[116];

  // #pchp0 (780): 1 paths
  wire en117 = gin[164];
  wire dn117 = (gin[164] & ~gin[230]);
  wire up117 = (gin[164] & gin[230]);
  assign nx[117] = en117 ? (~dn117 & up117) : q[117];

  // n_785 (785): 1 paths
  wire en118 = gin[118];
  wire dn118 = (gin[118] & ~gin[159]);
  wire up118 = (gin[118] & gin[159]);
  assign nx[118] = en118 ? (~dn118 & up118) : q[118];

  // #TWOCYCLE.phi1 (792): 1 paths
  wire en119 = gin[118];
  wire dn119 = (gin[118] & ~gin[144]);
  wire up119 = (gin[118] & gin[144]);
  assign nx[119] = en119 ? (~dn119 & up119) : q[119];

  // n_796 (796): 1 paths
  wire en120 = gin[164];
  wire dn120 = (gin[164] & ~gin[66]);
  wire up120 = (gin[164] & gin[66]);
  assign nx[120] = en120 ? (~dn120 & up120) : q[120];

  // n_799 (799): 1 paths
  wire en121 = gin[164];
  wire dn121 = (gin[164] & ~gin[39]);
  wire up121 = (gin[164] & gin[39]);
  assign nx[121] = en121 ? (~dn121 & up121) : q[121];

  // n_805 (805): 1 paths
  wire en122 = gin[164];
  wire dn122 = (gin[164] & ~gin[131]);
  wire up122 = (gin[164] & gin[131]);
  assign nx[122] = en122 ? (~dn122 & up122) : q[122];

  // n_807 (807): 2 paths  [q-edges: n_330 n_431]
  wire en123 = q[46] | gin[291];
  wire dn123 = q[46] | (gin[291] & ~q[65]);
  wire up123 = (gin[291] & q[65]);
  assign nx[123] = en123 ? (~dn123 & up123) : q[123];

  // n_816 (816): 2 paths
  wire en124 = gin[133] | gin[160];
  wire dn124 = (gin[133] & ~gin[213]) | gin[160];
  wire up124 = (gin[133] & gin[213]);
  assign nx[124] = en124 ? (~dn124 & up124) : q[124];

  // notdor3 (823): 1 paths
  wire en125 = gin[118];
  wire dn125 = (gin[118] & ~gin[78]);
  wire up125 = (gin[118] & gin[78]);
  assign nx[125] = en125 ? (~dn125 & up125) : q[125];

  // n_826 (826): 2 paths
  wire en126 = gin[246] | gin[269];
  wire dn126 = gin[246];
  wire up126 = gin[269];
  assign nx[126] = en126 ? (~dn126 & up126) : q[126];

  // pipeUNK33 (848): 1 paths
  wire en127 = gin[164];
  wire dn127 = (gin[164] & ~gin[82]);
  wire up127 = (gin[164] & gin[82]);
  assign nx[127] = en127 ? (~dn127 & up127) : q[127];

  // n_854 (854): 3 paths  [q-edges: n_742 n_975 n_1395]
  wire en128 = gin[49] | gin[118] | q[149];
  wire dn128 = (gin[49] & ~q[111]) | (gin[118] & ~q[199]) | q[149];
  wire up128 = (gin[49] & q[111]) | (gin[118] & q[199]);
  assign nx[128] = en128 ? (~dn128 & up128) : q[128];

  // n_855 (855): 2 paths
  wire en129 = gin[202] | gin[299];
  wire dn129 = gin[299];
  wire up129 = gin[202];
  assign nx[129] = en129 ? (~dn129 & up129) : q[129];

  // n_856 (856): 2 paths
  wire en130 = gin[48] | gin[309];
  wire dn130 = gin[48] | (gin[309] & ~gin[158]);
  wire up130 = (gin[309] & gin[158]);
  assign nx[130] = en130 ? (~dn130 & up130) : q[130];

  // dpc43_DL/DB (863): 2 paths
  wire en131 = gin[232] | gin[286];
  wire dn131 = gin[232];
  wire up131 = gin[286];
  assign nx[131] = en131 ? (~dn131 & up131) : q[131];

  // n_865 (865): 1 paths
  wire en132 = gin[164];
  wire dn132 = (gin[164] & ~gin[169]);
  wire up132 = (gin[164] & gin[169]);
  assign nx[132] = en132 ? (~dn132 & up132) : q[132];

  // n_869 (869): 3 paths
  wire en133 = gin[130] | gin[164] | gin[268];
  wire dn133 = gin[130] | (gin[164] & ~gin[210]);
  wire up133 = (gin[164] & gin[210]) | gin[268];
  assign nx[133] = en133 ? (~dn133 & up133) : q[133];

  // notdor4 (873): 1 paths
  wire en134 = gin[118];
  wire dn134 = (gin[118] & ~gin[134]);
  wire up134 = (gin[118] & gin[134]);
  assign nx[134] = en134 ? (~dn134 & up134) : q[134];

  // n_878 (878): 1 paths
  wire en135 = gin[164];
  wire dn135 = (gin[164] & ~gin[79]);
  wire up135 = (gin[164] & gin[79]);
  assign nx[135] = en135 ? (~dn135 & up135) : q[135];

  // pd3 (894): 1 paths
  wire en136 = gin[164];
  wire dn136 = (gin[164] & ~gin[241]);
  wire up136 = (gin[164] & gin[241]);
  assign nx[136] = en136 ? (~dn136 & up136) : q[136];

  // pipeUNK18 (899): 1 paths
  wire en137 = gin[164];
  wire dn137 = (gin[164] & ~gin[3]);
  wire up137 = (gin[164] & gin[3]);
  assign nx[137] = en137 ? (~dn137 & up137) : q[137];

  // n_902 (902): 6 paths  [q-edges: notRdy0.phi1 n_1276 n_1624 n_1679]
  wire en138 = (gin[118] & gin[26]) | (gin[118] & gin[72]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]);
  wire dn138 = (gin[118] & gin[26]) | ((gin[118] & gin[118]) & ~q[183]) | ((gin[118] & gin[118]) & ~q[185]) | ((gin[118] & gin[118]) & ~q[247]) | ((gin[118] & gin[118]) & ~q[240]);
  wire up138 = (gin[118] & gin[72]) | ((gin[118] & gin[118]) & q[183]) | ((gin[118] & gin[118]) & q[185]) | ((gin[118] & gin[118]) & q[247]) | ((gin[118] & gin[118]) & q[240]);
  assign nx[138] = en138 ? (~dn138 & up138) : q[138];

  // n_903 (903): 3 paths
  wire en139 = gin[19] | gin[222] | gin[235];
  wire dn139 = gin[19] | (gin[222] & ~gin[293]) | gin[235];
  wire up139 = (gin[222] & gin[293]);
  assign nx[139] = en139 ? (~dn139 & up139) : q[139];

  // n_912 (912): 2 paths
  wire en140 = gin[32] | gin[274];
  wire dn140 = (gin[32] & ~gin[243]) | gin[274];
  wire up140 = (gin[32] & gin[243]);
  assign nx[140] = en140 ? (~dn140 & up140) : q[140];

  // n_914 (914): 3 paths
  wire en141 = gin[120] | gin[247] | gin[263];
  wire dn141 = gin[120] | gin[247] | (gin[263] & ~gin[85]);
  wire up141 = (gin[263] & gin[85]);
  assign nx[141] = en141 ? (~dn141 & up141) : q[141];

  // n_922 (922): 2 paths
  wire en142 = gin[41] | gin[103];
  wire dn142 = (gin[41] & ~gin[284]) | gin[103];
  wire up142 = (gin[41] & gin[284]);
  assign nx[142] = en142 ? (~dn142 & up142) : q[142];

  // pipeT5out (940): 1 paths
  wire en143 = gin[164];
  wire dn143 = (gin[164] & ~gin[60]);
  wire up143 = (gin[164] & gin[60]);
  assign nx[143] = en143 ? (~dn143 & up143) : q[143];

  // pipeUNK32 (960): 1 paths
  wire en144 = gin[164];
  wire dn144 = (gin[164] & ~gin[194]);
  wire up144 = (gin[164] & gin[194]);
  assign nx[144] = en144 ? (~dn144 & up144) : q[144];

  // n_963 (963): 2 paths
  wire en145 = gin[177] | gin[282];
  wire dn145 = gin[282];
  wire up145 = gin[177];
  assign nx[145] = en145 ? (~dn145 & up145) : q[145];

  // n_968 (968): 1 paths
  wire en146 = gin[164];
  wire dn146 = (gin[164] & ~gin[162]);
  wire up146 = (gin[164] & gin[162]);
  assign nx[146] = en146 ? (~dn146 & up146) : q[146];

  // n_972 (972): 4 paths
  wire en147 = gin[50] | gin[63] | gin[292] | gin[308];
  wire dn147 = gin[50] | (gin[63] & ~gin[256]) | (gin[292] & ~gin[256]) | gin[308];
  wire up147 = (gin[63] & gin[256]) | (gin[292] & gin[256]);
  assign nx[147] = en147 ? (~dn147 & up147) : q[147];

  // pipeUNK02 (974): 1 paths
  wire en148 = gin[164];
  wire dn148 = (gin[164] & ~gin[129]);
  wire up148 = (gin[164] & gin[129]);
  assign nx[148] = en148 ? (~dn148 & up148) : q[148];

  // n_975 (975): 2 paths  [q-edges: n_854]
  wire en149 = q[128] | gin[176];
  wire dn149 = q[128] | (gin[176] & ~gin[150]);
  wire up149 = (gin[176] & gin[150]);
  assign nx[149] = en149 ? (~dn149 & up149) : q[149];

  // n_982 (982): 1 paths
  wire en150 = gin[164];
  wire dn150 = (gin[164] & ~gin[307]);
  wire up150 = (gin[164] & gin[307]);
  assign nx[150] = en150 ? (~dn150 & up150) : q[150];

  // n_994 (994): 3 paths
  wire en151 = gin[44] | gin[164] | gin[183];
  wire dn151 = gin[44] | (gin[164] & ~gin[128]);
  wire up151 = (gin[164] & gin[128]) | gin[183];
  assign nx[151] = en151 ? (~dn151 & up151) : q[151];

  // n_999 (999): 3 paths
  wire en152 = gin[164] | gin[215] | gin[302];
  wire dn152 = (gin[164] & ~gin[111]) | gin[215];
  wire up152 = (gin[164] & gin[111]) | gin[302];
  assign nx[152] = en152 ? (~dn152 & up152) : q[152];

  // pipeUNK29 (1008): 1 paths
  wire en153 = gin[164];
  wire dn153 = (gin[164] & ~gin[20]);
  wire up153 = (gin[164] & gin[20]);
  assign nx[153] = en153 ? (~dn153 & up153) : q[153];

  // n_1030 (1030): 4 paths
  wire en154 = gin[40] | gin[96] | gin[126] | gin[271];
  wire dn154 = (gin[40] & ~gin[53]) | (gin[96] & ~gin[53]) | gin[126] | gin[271];
  wire up154 = (gin[40] & gin[53]) | (gin[96] & gin[53]);
  assign nx[154] = en154 ? (~dn154 & up154) : q[154];

  // NMIP (1032): 2 paths  [q-edges: #NMIP]
  wire en155 = gin[43] | q[43];
  wire dn155 = (gin[43] & ~gin[152]) | q[43];
  wire up155 = (gin[43] & gin[152]);
  assign nx[155] = en155 ? (~dn155 & up155) : q[155];

  // pipephi2Reset0x (1036): 1 paths
  wire en156 = gin[164];
  wire dn156 = (gin[164] & ~gin[9]);
  wire up156 = (gin[164] & gin[9]);
  assign nx[156] = en156 ? (~dn156 & up156) : q[156];

  // n_1041 (1041): 2 paths
  wire en157 = gin[175] | gin[234];
  wire dn157 = gin[175];
  wire up157 = gin[234];
  assign nx[157] = en157 ? (~dn157 & up157) : q[157];

  // n_1049 (1049): 1 paths
  wire en158 = gin[164];
  wire dn158 = (gin[164] & ~gin[18]);
  wire up158 = (gin[164] & gin[18]);
  assign nx[158] = en158 ? (~dn158 & up158) : q[158];

  // n_1059 (1059): 1 paths  [q-edges: n_633]
  wire en159 = gin[164];
  wire dn159 = (gin[164] & ~q[92]);
  wire up159 = (gin[164] & q[92]);
  assign nx[159] = en159 ? (~dn159 & up159) : q[159];

  // n_1080 (1080): 2 paths
  wire en160 = gin[135] | gin[187];
  wire dn160 = gin[135] | (gin[187] & ~gin[124]);
  wire up160 = (gin[187] & gin[124]);
  assign nx[160] = en160 ? (~dn160 & up160) : q[160];

  // n_1100 (1100): 3 paths
  wire en161 = gin[164] | gin[202] | gin[299];
  wire dn161 = (gin[164] & ~gin[17]) | gin[202];
  wire up161 = (gin[164] & gin[17]) | gin[299];
  assign nx[161] = en161 ? (~dn161 & up161) : q[161];

  // n_1103 (1103): 2 paths
  wire en162 = gin[36] | gin[233];
  wire dn162 = (gin[36] & ~gin[204]) | gin[233];
  wire up162 = (gin[36] & gin[204]);
  assign nx[162] = en162 ? (~dn162 & up162) : q[162];

  // pipeUNK42 (1104): 1 paths
  wire en163 = gin[164];
  wire dn163 = (gin[164] & ~gin[151]);
  wire up163 = (gin[164] & gin[151]);
  assign nx[163] = en163 ? (~dn163 & up163) : q[163];

  // n_1113 (1113): 1 paths
  wire en164 = gin[164];
  wire dn164 = (gin[164] & ~gin[312]);
  wire up164 = (gin[164] & gin[312]);
  assign nx[164] = en164 ? (~dn164 & up164) : q[164];

  // n_1118 (1118): 2 paths
  wire en165 = gin[27] | gin[107];
  wire dn165 = gin[27] | (gin[107] & ~gin[98]);
  wire up165 = (gin[107] & gin[98]);
  assign nx[165] = en165 ? (~dn165 & up165) : q[165];

  // n_1121 (1121): 1 paths
  wire en166 = gin[164];
  wire dn166 = (gin[164] & ~gin[228]);
  wire up166 = (gin[164] & gin[228]);
  assign nx[166] = en166 ? (~dn166 & up166) : q[166];

  // n_1124 (1124): 1 paths
  wire en167 = gin[164];
  wire dn167 = (gin[164] & ~gin[189]);
  wire up167 = (gin[164] & gin[189]);
  assign nx[167] = en167 ? (~dn167 & up167) : q[167];

  // n_1126 (1126): 1 paths
  wire en168 = gin[164];
  wire dn168 = (gin[164] & ~gin[272]);
  wire up168 = (gin[164] & gin[272]);
  assign nx[168] = en168 ? (~dn168 & up168) : q[168];

  // pipe#WR.phi2 (1131): 1 paths
  wire en169 = gin[164];
  wire dn169 = (gin[164] & ~gin[253]);
  wire up169 = (gin[164] & gin[253]);
  assign nx[169] = en169 ? (~dn169 & up169) : q[169];

  // n_1132 (1132): 1 paths
  wire en170 = gin[118];
  wire dn170 = (gin[118] & ~gin[197]);
  wire up170 = (gin[118] & gin[197]);
  assign nx[170] = en170 ? (~dn170 & up170) : q[170];

  // n_1149 (1149): 1 paths
  wire en171 = gin[118];
  wire dn171 = (gin[118] & ~gin[255]);
  wire up171 = (gin[118] & gin[255]);
  assign nx[171] = en171 ? (~dn171 & up171) : q[171];

  // n_1161 (1161): 1 paths
  wire en172 = gin[118];
  wire dn172 = (gin[118] & ~gin[14]);
  wire up172 = (gin[118] & gin[14]);
  assign nx[172] = en172 ? (~dn172 & up172) : q[172];

  // n_1177 (1177): 1 paths
  wire en173 = gin[164];
  wire dn173 = (gin[164] & ~gin[190]);
  wire up173 = (gin[164] & gin[190]);
  assign nx[173] = en173 ? (~dn173 & up173) : q[173];

  // n_1189 (1189): 2 paths  [q-edges: pipeUNK29]
  wire en174 = q[153] | gin[311];
  wire dn174 = q[153] | (gin[311] & ~gin[38]);
  wire up174 = (gin[311] & gin[38]);
  assign nx[174] = en174 ? (~dn174 & up174) : q[174];

  // n_1191 (1191): 2 paths
  wire en175 = gin[22] | gin[223];
  wire dn175 = gin[223];
  wire up175 = gin[22];
  assign nx[175] = en175 ? (~dn175 & up175) : q[175];

  // s6 (1212): 2 paths
  wire en176 = gin[110] | gin[146];
  wire dn176 = (gin[110] & ~gin[102]) | (gin[146] & ~gin[248]);
  wire up176 = (gin[110] & gin[102]) | (gin[146] & gin[248]);
  assign nx[176] = en176 ? (~dn176 & up176) : q[176];

  // dpc32_PCHADH (1235): 2 paths
  wire en177 = gin[237] | gin[266];
  wire dn177 = gin[266];
  wire up177 = gin[237];
  assign nx[177] = en177 ? (~dn177 & up177) : q[177];

  // n_1249 (1249): 2 paths  [q-edges: n_1269]
  wire en178 = gin[225] | q[182];
  wire dn178 = (gin[225] & ~gin[104]) | q[182];
  wire up178 = (gin[225] & gin[104]);
  assign nx[178] = en178 ? (~dn178 & up178) : q[178];

  // n_1252 (1252): 1 paths
  wire en179 = gin[164];
  wire dn179 = (gin[164] & ~gin[257]);
  wire up179 = (gin[164] & gin[257]);
  assign nx[179] = en179 ? (~dn179 & up179) : q[179];

  // n_1254 (1254): 3 paths
  wire en180 = gin[22] | gin[164] | gin[223];
  wire dn180 = gin[22] | (gin[164] & ~gin[244]);
  wire up180 = (gin[164] & gin[244]) | gin[223];
  assign nx[180] = en180 ? (~dn180 & up180) : q[180];

  // notdor5 (1266): 1 paths
  wire en181 = gin[118];
  wire dn181 = (gin[118] & ~gin[171]);
  wire up181 = (gin[118] & gin[171]);
  assign nx[181] = en181 ? (~dn181 & up181) : q[181];

  // n_1269 (1269): 1 paths
  wire en182 = gin[164];
  wire dn182 = (gin[164] & ~gin[173]);
  wire up182 = (gin[164] & gin[173]);
  assign nx[182] = en182 ? (~dn182 & up182) : q[182];

  // notRdy0.phi1 (1272): 6 paths  [q-edges: n_902 n_1276 n_1624 n_1679]
  wire en183 = (gin[118] & gin[26]) | (gin[118] & gin[72]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]);
  wire dn183 = (gin[118] & gin[26]) | ((gin[118] & gin[118]) & ~q[138]) | ((gin[118] & gin[118]) & ~q[185]) | ((gin[118] & gin[118]) & ~q[247]) | ((gin[118] & gin[118]) & ~q[240]);
  wire up183 = (gin[118] & gin[72]) | ((gin[118] & gin[118]) & q[138]) | ((gin[118] & gin[118]) & q[185]) | ((gin[118] & gin[118]) & q[247]) | ((gin[118] & gin[118]) & q[240]);
  assign nx[183] = en183 ? (~dn183 & up183) : q[183];

  // n_1274 (1274): 1 paths
  wire en184 = gin[118];
  wire dn184 = (gin[118] & ~gin[156]);
  wire up184 = (gin[118] & gin[156]);
  assign nx[184] = en184 ? (~dn184 & up184) : q[184];

  // n_1276 (1276): 6 paths  [q-edges: n_902 notRdy0.phi1 n_1624 n_1679]
  wire en185 = (gin[118] & gin[26]) | (gin[118] & gin[72]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]);
  wire dn185 = (gin[118] & gin[26]) | ((gin[118] & gin[118]) & ~q[138]) | ((gin[118] & gin[118]) & ~q[183]) | ((gin[118] & gin[118]) & ~q[247]) | ((gin[118] & gin[118]) & ~q[240]);
  wire up185 = (gin[118] & gin[72]) | ((gin[118] & gin[118]) & q[138]) | ((gin[118] & gin[118]) & q[183]) | ((gin[118] & gin[118]) & q[247]) | ((gin[118] & gin[118]) & q[240]);
  assign nx[185] = en185 ? (~dn185 & up185) : q[185];

  // n_1278 (1278): 2 paths
  wire en186 = gin[79] | gin[137];
  wire dn186 = gin[79] | (gin[137] & ~gin[295]);
  wire up186 = (gin[137] & gin[295]);
  assign nx[186] = en186 ? (~dn186 & up186) : q[186];

  // n_1279 (1279): 2 paths
  wire en187 = gin[97] | gin[174];
  wire dn187 = gin[97] | (gin[174] & ~gin[56]);
  wire up187 = (gin[174] & gin[56]);
  assign nx[187] = en187 ? (~dn187 & up187) : q[187];

  // pipeUNK12 (1283): 1 paths
  wire en188 = gin[164];
  wire dn188 = (gin[164] & ~gin[54]);
  wire up188 = (gin[164] & gin[54]);
  assign nx[188] = en188 ? (~dn188 & up188) : q[188];

  // notidl3 (1284): 1 paths
  wire en189 = gin[164];
  wire dn189 = (gin[164] & ~gin[153]);
  wire up189 = (gin[164] & gin[153]);
  assign nx[189] = en189 ? (~dn189 & up189) : q[189];

  // notdor2 (1288): 1 paths
  wire en190 = gin[118];
  wire dn190 = (gin[118] & ~gin[259]);
  wire up190 = (gin[118] & gin[259]);
  assign nx[190] = en190 ? (~dn190 & up190) : q[190];

  // n_1291 (1291): 1 paths
  wire en191 = gin[118];
  wire dn191 = (gin[118] & ~gin[262]);
  wire up191 = (gin[118] & gin[262]);
  assign nx[191] = en191 ? (~dn191 & up191) : q[191];

  // n_1296 (1296): 2 paths
  wire en192 = gin[71] | gin[251];
  wire dn192 = gin[251];
  wire up192 = gin[71];
  assign nx[192] = en192 ? (~dn192 & up192) : q[192];

  // n_1338 (1338): 1 paths
  wire en193 = gin[118];
  wire dn193 = (gin[118] & ~gin[122]);
  wire up193 = (gin[118] & gin[122]);
  assign nx[193] = en193 ? (~dn193 & up193) : q[193];

  // n_1341 (1341): 1 paths
  wire en194 = gin[164];
  wire dn194 = (gin[164] & ~gin[114]);
  wire up194 = (gin[164] & gin[114]);
  assign nx[194] = en194 ? (~dn194 & up194) : q[194];

  // n_1360 (1360): 1 paths
  wire en195 = gin[118];
  wire dn195 = (gin[118] & ~gin[200]);
  wire up195 = (gin[118] & gin[200]);
  assign nx[195] = en195 ? (~dn195 & up195) : q[195];

  // n_1362 (1362): 2 paths
  wire en196 = gin[97] | gin[154];
  wire dn196 = (gin[97] & ~gin[100]) | gin[154];
  wire up196 = (gin[97] & gin[100]);
  assign nx[196] = en196 ? (~dn196 & up196) : q[196];

  // n_1365 (1365): 2 paths
  wire en197 = gin[32] | gin[145];
  wire dn197 = (gin[32] & ~gin[196]) | gin[145];
  wire up197 = (gin[32] & gin[196]);
  assign nx[197] = en197 ? (~dn197 & up197) : q[197];

  // pipeT4out (1373): 1 paths
  wire en198 = gin[164];
  wire dn198 = (gin[164] & ~gin[24]);
  wire up198 = (gin[164] & gin[24]);
  assign nx[198] = en198 ? (~dn198 & up198) : q[198];

  // n_1395 (1395): 1 paths  [q-edges: n_854]
  wire en199 = gin[118];
  wire dn199 = (gin[118] & ~q[128]);
  wire up199 = (gin[118] & q[128]);
  assign nx[199] = en199 ? (~dn199 & up199) : q[199];

  // n_1404 (1404): 1 paths
  wire en200 = gin[164];
  wire dn200 = (gin[164] & ~gin[204]);
  wire up200 = (gin[164] & gin[204]);
  assign nx[200] = en200 ? (~dn200 & up200) : q[200];

  // n_1409 (1409): 1 paths
  wire en201 = gin[118];
  wire dn201 = (gin[118] & ~gin[157]);
  wire up201 = (gin[118] & gin[157]);
  assign nx[201] = en201 ? (~dn201 & up201) : q[201];

  // notdor6 (1418): 1 paths
  wire en202 = gin[118];
  wire dn202 = (gin[118] & ~gin[304]);
  wire up202 = (gin[118] & gin[304]);
  assign nx[202] = en202 ? (~dn202 & up202) : q[202];

  // n_1426 (1426): 2 paths
  wire en203 = gin[41] | gin[300];
  wire dn203 = gin[41] | (gin[300] & ~gin[143]);
  wire up203 = (gin[300] & gin[143]);
  assign nx[203] = en203 ? (~dn203 & up203) : q[203];

  // pipe#VEC (1431): 1 paths
  wire en204 = gin[164];
  wire dn204 = (gin[164] & ~gin[212]);
  wire up204 = (gin[164] & gin[212]);
  assign nx[204] = en204 ? (~dn204 & up204) : q[204];

  // pipeUNK03 (1436): 1 paths
  wire en205 = gin[164];
  wire dn205 = (gin[164] & ~gin[217]);
  wire up205 = (gin[164] & gin[217]);
  assign nx[205] = en205 ? (~dn205 & up205) : q[205];

  // pipeUNK41 (1438): 1 paths
  wire en206 = gin[164];
  wire dn206 = (gin[164] & ~gin[87]);
  wire up206 = (gin[164] & gin[87]);
  assign nx[206] = en206 ? (~dn206 & up206) : q[206];

  // n_1445 (1445): 2 paths
  wire en207 = gin[41] | gin[276];
  wire dn207 = (gin[41] & ~gin[277]) | gin[276];
  wire up207 = (gin[41] & gin[277]);
  assign nx[207] = en207 ? (~dn207 & up207) : q[207];

  // n_1447 (1447): 1 paths
  wire en208 = gin[118];
  wire dn208 = (gin[118] & ~gin[38]);
  wire up208 = (gin[118] & gin[38]);
  assign nx[208] = en208 ? (~dn208 & up208) : q[208];

  // n_1450 (1450): 1 paths
  wire en209 = gin[118];
  wire dn209 = (gin[118] & ~gin[283]);
  wire up209 = (gin[118] & gin[283]);
  assign nx[209] = en209 ? (~dn209 & up209) : q[209];

  // n_1452 (1452): 1 paths
  wire en210 = gin[164];
  wire dn210 = (gin[164] & ~gin[274]);
  wire up210 = (gin[164] & gin[274]);
  assign nx[210] = en210 ? (~dn210 & up210) : q[210];

  // n_1456 (1456): 2 paths  [q-edges: pipeT3out]
  wire en211 = gin[32] | q[107];
  wire dn211 = (gin[32] & ~gin[73]) | q[107];
  wire up211 = (gin[32] & gin[73]);
  assign nx[211] = en211 ? (~dn211 & up211) : q[211];

  // n_1467 (1467): 2 paths
  wire en212 = gin[57] | gin[211];
  wire dn212 = gin[211];
  wire up212 = gin[57];
  assign nx[212] = en212 ? (~dn212 & up212) : q[212];

  // n_1470 (1470): 2 paths
  wire en213 = gin[207] | gin[267];
  wire dn213 = gin[207] | (gin[267] & ~gin[46]);
  wire up213 = (gin[267] & gin[46]);
  assign nx[213] = en213 ? (~dn213 & up213) : q[213];

  // n_1472 (1472): 1 paths
  wire en214 = gin[118];
  wire dn214 = (gin[118] & ~gin[139]);
  wire up214 = (gin[118] & gin[139]);
  assign nx[214] = en214 ? (~dn214 & up214) : q[214];

  // n_1477 (1477): 1 paths
  wire en215 = gin[164];
  wire dn215 = (gin[164] & ~gin[98]);
  wire up215 = (gin[164] & gin[98]);
  assign nx[215] = en215 ? (~dn215 & up215) : q[215];

  // n_1480 (1480): 3 paths  [q-edges: n_1472 n_1570 n_1581]
  wire en216 = q[214] | q[230] | q[234];
  wire dn216 = q[214] | (q[230] & ~gin[61]) | (q[234] & ~gin[61]);
  wire up216 = (q[230] & gin[61]) | (q[234] & gin[61]);
  assign nx[216] = en216 ? (~dn216 & up216) : q[216];

  // n_1505 (1505): 1 paths
  wire en217 = gin[164];
  wire dn217 = (gin[164] & ~gin[270]);
  wire up217 = (gin[164] & gin[270]);
  assign nx[217] = en217 ? (~dn217 & up217) : q[217];

  // n_1508 (1508): 2 paths
  wire en218 = gin[8] | gin[136];
  wire dn218 = gin[8] | (gin[136] & ~gin[203]);
  wire up218 = (gin[136] & gin[203]);
  assign nx[218] = en218 ? (~dn218 & up218) : q[218];

  // n_1510 (1510): 2 paths
  wire en219 = gin[179] | gin[242];
  wire dn219 = gin[179] | (gin[242] & ~gin[209]);
  wire up219 = (gin[242] & gin[209]);
  assign nx[219] = en219 ? (~dn219 & up219) : q[219];

  // n_1528 (1528): 1 paths
  wire en220 = gin[118];
  wire dn220 = (gin[118] & ~gin[227]);
  wire up220 = (gin[118] & gin[227]);
  assign nx[220] = en220 ? (~dn220 & up220) : q[220];

  // n_1529 (1529): 1 paths
  wire en221 = gin[118];
  wire dn221 = (gin[118] & ~gin[198]);
  wire up221 = (gin[118] & gin[198]);
  assign nx[221] = en221 ? (~dn221 & up221) : q[221];

  // pipeUNK01 (1530): 1 paths
  wire en222 = gin[164];
  wire dn222 = (gin[164] & ~gin[206]);
  wire up222 = (gin[164] & gin[206]);
  assign nx[222] = en222 ? (~dn222 & up222) : q[222];

  // n_1533 (1533): 1 paths
  wire en223 = gin[118];
  wire dn223 = (gin[118] & ~gin[220]);
  wire up223 = (gin[118] & gin[220]);
  assign nx[223] = en223 ? (~dn223 & up223) : q[223];

  // n_1538 (1538): 2 paths
  wire en224 = gin[158] | gin[191];
  wire dn224 = (gin[158] & ~gin[275]) | gin[191];
  wire up224 = (gin[158] & gin[275]);
  assign nx[224] = en224 ? (~dn224 & up224) : q[224];

  // n_1545 (1545): 2 paths
  wire en225 = gin[44] | gin[183];
  wire dn225 = gin[183];
  wire up225 = gin[44];
  assign nx[225] = en225 ? (~dn225 & up225) : q[225];

  // p2 (1553): 1 paths
  wire en226 = gin[118];
  wire dn226 = (gin[118] & ~gin[143]);
  wire up226 = (gin[118] & gin[143]);
  assign nx[226] = en226 ? (~dn226 & up226) : q[226];

  // n_1555 (1555): 2 paths
  wire en227 = gin[51] | gin[76];
  wire dn227 = (gin[51] & ~gin[205]) | gin[76];
  wire up227 = (gin[51] & gin[205]);
  assign nx[227] = en227 ? (~dn227 & up227) : q[227];

  // n_1563 (1563): 2 paths
  wire en228 = gin[67] | gin[250];
  wire dn228 = (gin[67] & ~gin[1]) | gin[250];
  wire up228 = (gin[67] & gin[1]);
  assign nx[228] = en228 ? (~dn228 & up228) : q[228];

  // n_1565 (1565): 1 paths
  wire en229 = gin[164];
  wire dn229 = (gin[164] & ~gin[115]);
  wire up229 = (gin[164] & gin[115]);
  assign nx[229] = en229 ? (~dn229 & up229) : q[229];

  // n_1570 (1570): 1 paths
  wire en230 = gin[118];
  wire dn230 = (gin[118] & ~gin[75]);
  wire up230 = (gin[118] & gin[75]);
  assign nx[230] = en230 ? (~dn230 & up230) : q[230];

  // n_1574 (1574): 1 paths
  wire en231 = gin[164];
  wire dn231 = (gin[164] & ~gin[229]);
  wire up231 = (gin[164] & gin[229]);
  assign nx[231] = en231 ? (~dn231 & up231) : q[231];

  // pipeUNK15 (1577): 1 paths
  wire en232 = gin[164];
  wire dn232 = (gin[164] & ~gin[264]);
  wire up232 = (gin[164] & gin[264]);
  assign nx[232] = en232 ? (~dn232 & up232) : q[232];

  // n_1579 (1579): 1 paths
  wire en233 = gin[118];
  wire dn233 = (gin[118] & ~gin[23]);
  wire up233 = (gin[118] & gin[23]);
  assign nx[233] = en233 ? (~dn233 & up233) : q[233];

  // n_1581 (1581): 1 paths
  wire en234 = gin[118];
  wire dn234 = (gin[118] & ~gin[240]);
  wire up234 = (gin[118] & gin[240]);
  assign nx[234] = en234 ? (~dn234 & up234) : q[234];

  // n_1584 (1584): 2 paths
  wire en235 = gin[0] | gin[147];
  wire dn235 = (gin[0] & ~gin[56]) | gin[147];
  wire up235 = (gin[0] & gin[56]);
  assign nx[235] = en235 ? (~dn235 & up235) : q[235];

  // n_1602 (1602): 1 paths
  wire en236 = gin[164];
  wire dn236 = (gin[164] & ~gin[88]);
  wire up236 = (gin[164] & gin[88]);
  assign nx[236] = en236 ? (~dn236 & up236) : q[236];

  // n_1606 (1606): 1 paths
  wire en237 = gin[118];
  wire dn237 = (gin[118] & ~gin[81]);
  wire up237 = (gin[118] & gin[81]);
  assign nx[237] = en237 ? (~dn237 & up237) : q[237];

  // n_1608 (1608): 2 paths
  wire en238 = gin[130] | gin[268];
  wire dn238 = gin[268];
  wire up238 = gin[130];
  assign nx[238] = en238 ? (~dn238 & up238) : q[238];

  // n_1615 (1615): 2 paths  [q-edges: pipeT5out]
  wire en239 = gin[32] | q[143];
  wire dn239 = (gin[32] & ~gin[80]) | q[143];
  wire up239 = (gin[32] & gin[80]);
  assign nx[239] = en239 ? (~dn239 & up239) : q[239];

  // n_1624 (1624): 6 paths  [q-edges: n_902 notRdy0.phi1 n_1276 n_1679]
  wire en240 = (gin[118] & gin[26]) | (gin[118] & gin[72]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]);
  wire dn240 = (gin[118] & gin[26]) | ((gin[118] & gin[118]) & ~q[138]) | ((gin[118] & gin[118]) & ~q[183]) | ((gin[118] & gin[118]) & ~q[185]) | ((gin[118] & gin[118]) & ~q[247]);
  wire up240 = (gin[118] & gin[72]) | ((gin[118] & gin[118]) & q[138]) | ((gin[118] & gin[118]) & q[183]) | ((gin[118] & gin[118]) & q[185]) | ((gin[118] & gin[118]) & q[247]);
  assign nx[240] = en240 ? (~dn240 & up240) : q[240];

  // p6 (1625): 1 paths
  wire en241 = gin[118];
  wire dn241 = (gin[118] & ~gin[46]);
  wire up241 = (gin[118] & gin[46]);
  assign nx[241] = en241 ? (~dn241 & up241) : q[241];

  // n_1633 (1633): 2 paths
  wire en242 = gin[21] | gin[31];
  wire dn242 = gin[21];
  wire up242 = gin[31];
  assign nx[242] = en242 ? (~dn242 & up242) : q[242];

  // n_1639 (1639): 2 paths
  wire en243 = gin[86] | gin[216];
  wire dn243 = gin[216];
  wire up243 = gin[86];
  assign nx[243] = en243 ? (~dn243 & up243) : q[243];

  // pipeUNK30 (1652): 1 paths
  wire en244 = gin[164];
  wire dn244 = (gin[164] & ~gin[62]);
  wire up244 = (gin[164] & gin[62]);
  assign nx[244] = en244 ? (~dn244 & up244) : q[244];

  // n_1673 (1673): 1 paths
  wire en245 = gin[164];
  wire dn245 = (gin[164] & ~gin[297]);
  wire up245 = (gin[164] & gin[297]);
  assign nx[245] = en245 ? (~dn245 & up245) : q[245];

  // n_1674 (1674): 1 paths
  wire en246 = gin[118];
  wire dn246 = (gin[118] & ~gin[161]);
  wire up246 = (gin[118] & gin[161]);
  assign nx[246] = en246 ? (~dn246 & up246) : q[246];

  // n_1679 (1679): 6 paths  [q-edges: n_902 notRdy0.phi1 n_1276 n_1624]
  wire en247 = (gin[118] & gin[26]) | (gin[118] & gin[72]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]) | (gin[118] & gin[118]);
  wire dn247 = (gin[118] & gin[26]) | ((gin[118] & gin[118]) & ~q[138]) | ((gin[118] & gin[118]) & ~q[183]) | ((gin[118] & gin[118]) & ~q[185]) | ((gin[118] & gin[118]) & ~q[240]);
  wire up247 = (gin[118] & gin[72]) | ((gin[118] & gin[118]) & q[138]) | ((gin[118] & gin[118]) & q[183]) | ((gin[118] & gin[118]) & q[185]) | ((gin[118] & gin[118]) & q[240]);
  assign nx[247] = en247 ? (~dn247 & up247) : q[247];

  // n_1683 (1683): 1 paths
  wire en248 = gin[164];
  wire dn248 = (gin[164] & ~gin[199]);
  wire up248 = (gin[164] & gin[199]);
  assign nx[248] = en248 ? (~dn248 & up248) : q[248];

  // n_1692 (1692): 2 paths
  wire en249 = gin[35] | gin[41];
  wire dn249 = gin[35] | (gin[41] & ~gin[195]);
  wire up249 = (gin[41] & gin[195]);
  assign nx[249] = en249 ? (~dn249 & up249) : q[249];

  // n_1693 (1693): 1 paths
  wire en250 = gin[164];
  wire dn250 = (gin[164] & ~gin[39]);
  wire up250 = (gin[164] & gin[39]);
  assign nx[250] = en250 ? (~dn250 & up250) : q[250];

  // n_1699 (1699): 1 paths
  wire en251 = gin[164];
  wire dn251 = (gin[164] & ~gin[180]);
  wire up251 = (gin[164] & gin[180]);
  assign nx[251] = en251 ? (~dn251 & up251) : q[251];

  // n_1706 (1706): 2 paths
  wire en252 = gin[61] | gin[163];
  wire dn252 = (gin[61] & ~gin[279]) | gin[163];
  wire up252 = (gin[61] & gin[279]);
  assign nx[252] = en252 ? (~dn252 & up252) : q[252];
endmodule
