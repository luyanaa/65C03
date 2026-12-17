/* 256-opcode sweep on the netlist.
 *
 * For every opcode: reset the chip, put the opcode at the reset vector target,
 * fill memory with a fixed pattern, run N cycles and record the architectural
 * state per cycle plus the full 1725-node state at the end.
 *
 * build: cc -O3 -I../src/perfect6502 -o sweep sweep.c perfect6502.o netlist_sim.o
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

#define NCYC 10

int main(int argc, char **argv)
{
    const char *csv = argc > 1 ? argv[1] : "gen/opcode_sweep.csv";
    const char *stf = argc > 2 ? argv[2] : "out/sweep_state.bin";
    FILE *f = fopen(csv, "w");
    FILE *fs = fopen(stf, "wb");
    if (!f || !fs) { perror("open"); return 1; }
    fprintf(f, "op,cyc,ab,db,rw,pc,a,x,y,s,p,ir\n");

    for (int op = 0; op < 256; op++) {
        memset(memory, 0xEA, 65536);           /* NOP sled everywhere */
        unsigned char pat[8] = {0x34, 0x12, 0x78, 0x56, 0xA5, 0x5A, 0xFF, 0x00};
        for (int i = 0; i < 8; i++) memory[1 + i] = pat[i];
        memory[0x00] = (unsigned char)op;
        memory[0xFFFC] = 0x00;
        memory[0xFFFD] = 0x00;

        void *st = initAndResetChip();
        for (int c = 0; c < NCYC; c++) {
            step(st);
            step(st);
            fprintf(f, "%d,%d,%04X,%02X,%d,%04X,%02X,%02X,%02X,%02X,%02X,%02X\n",
                    op, c, readAddressBus(st), readDataBus(st), readRW(st), readPC(st),
                    readA(st), readX(st), readY(st), readSP(st), readP(st), readIR(st));
        }
        unsigned char buf[216];
        memset(buf, 0, sizeof buf);
        for (int i = 0; i < 1725; i++)
            if (isNodeHigh(st, i)) buf[i >> 3] |= 1 << (i & 7);
        fwrite(buf, 1, sizeof buf, fs);
        destroyChip(st);
    }
    fclose(f);
    fclose(fs);
    fprintf(stderr, "sweep done: 256 opcodes x %d cycles\n", NCYC);
    return 0;
}
