#include <stdio.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"
int main(void){
  memset(memory,0xEA,65536);
  memory[0x0000]=0xEA; memory[0x0001]=0xEA;
  memory[0xFFFC]=0x00; memory[0xFFFD]=0x00;
  void *st=initAndResetChip();
  for(int i=0;i<24;i++){
    step(st);
    printf("%2d clk0=%d ab=%04X db=%02X rw=%d pc=%04X ir=%02X\n",i,
      -1,readAddressBus(st),readDataBus(st),readRW(st),readPC(st),readIR(st));
  }
  return 0;
}
