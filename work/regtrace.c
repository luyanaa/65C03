/* regtrace.c -- print the architectural registers each instruction cycle */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"
int main(int argc, char **argv){
  const char *img = argv[1]; int base = strtol(argv[2], NULL, 0), ncyc = atoi(argv[3]);
  memset(memory, 0xEA, 65536);
  FILE *f = fopen(img, "rb"); fread(memory + base, 1, 64, f); fclose(f);
  memory[0xFFFC] = base & 0xFF; memory[0xFFFD] = base >> 8;
  void *st = initAndResetChip();
  for (int c = 0; c < ncyc; c++) { int skip = c < 1;
    step(st); step(st);
    printf("c%-2d A=%02X X=%02X Y=%02X S=%02X P=%02X PC=%04X IR=%02X\n", c,
           readA(st), readX(st), readY(st), readSP(st), readP(st), readPC(st), readIR(st));
  }
  return 0;
}
