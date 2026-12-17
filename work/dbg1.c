#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"
int main(int argc,char**argv){
  int op=argc>1?atoi(argv[1]):1;
  for(int i=0;i<65536;i++) memory[i]=0xEA;
  for(int i=0;i<0x100;i++) memory[i]=(unsigned char)(i*7+13);
  for(int i=0x2000;i<0x2100;i++) memory[i]=(unsigned char)(i*7+13);
  memory[0xFFFC]=0; memory[0xFFFD]=0x04; memory[0xFFFE]=0; memory[0xFFFF]=0xFC;
  unsigned char prog[]={0xA2,0x7F,0x9A,0xA9,0x24,0x48,0xA9,0x55,0x28,0xA0,0x27,0x4C,0x00,0x08};
  memcpy(memory+0x0400,prog,sizeof prog);
  memory[0x0800]=op; memory[0x0801]=0x13; memory[0x0802]=0x20; memory[0x0803]=0; memory[0x0804]=0; memory[0xFC00]=0xEA;
  void*st=initAndResetChip();
  for(int i=0;i<62;i++) step(st);
  for(int h=0;h<60;h++){
    step(st);
    printf("%2d ab=%04X db=%02X rw=%d pc=%04X a=%02X s=%02X\n",h,readAddressBus(st),readDataBus(st),readRW(st),readPC(st),readA(st),readSP(st));
  }
  return 0;
}
