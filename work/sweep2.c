/* 256-opcode sweep on the netlist: one instruction per opcode, from a known state.
 *
 * For each opcode:
 *   memory = NOP sled (0xEA) everywhere
 *   memory[0] = opcode, memory[1..8] = operand pattern 34 12 78 56 A5 5A FF 00
 *   reset vector -> 0x0000
 *   run reset to completion (PC==0x0000 && AB==0x0000)
 *   capture the machine state at the moment IR first becomes the opcode
 *   run until IR changes again (instruction boundary), recording:
 *      half-cycles used, PC at boundary, A/X/Y/S/P, every memory write
 *   dump the full 1725-node bitmap at the boundary
 *
 * outputs: gen/sweep_ops.csv    op,len,cyc,pc,a,x,y,s,p,nw
 *          gen/sweep_writes.csv op,addr,val
 *          out/sweep_state.bin  256 x 216 bytes (boundary state)
 *
 * build: cc -O3 -I../src/perfect6502 -o sweep2 sweep2.c ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

#define MAXHALF 200

static unsigned char memcopy[65536];

int main(int argc, char **argv)
{
    const char *cop = argc > 1 ? argv[1] : "gen/sweep_ops.csv";
    const char *cwr = argc > 2 ? argv[2] : "gen/sweep_writes.csv";
    const char *stf = argc > 3 ? argv[3] : "out/sweep_state.bin";
    FILE *fop = fopen(cop, "w");
    FILE *fwr = fopen(cwr, "w");
    FILE *fs  = fopen(stf, "wb");
    if (!fop || !fwr || !fs) { perror("open"); return 1; }
    fprintf(fop, "op,len,cyc,pc,a,x,y,s,p,nw\n");
    fprintf(fwr, "op,addr,val\n");

    for (int op = 0; op < 256; op++) {
        memset(memory, 0xEA, 65536);
        unsigned char pat[8] = {0x34, 0x12, 0x78, 0x56, 0xA5, 0x5A, 0xFF, 0x00};
        for (int i = 0; i < 8; i++) memory[1 + i] = pat[i];
        memory[0x0000] = (unsigned char)op;
        memory[0xFFFC] = 0x00;
        memory[0xFFFD] = 0x00;

        void *st = initAndResetChip();

        /* 1. run the reset sequence to completion */
        int guard = 0;
        while (guard++ < 64) {
            step(st);
            if (readPC(st) == 0x0000 && readAddressBus(st) == 0x0000) break;
        }

        /* 2. run until the opcode is latched into IR */
        guard = 0;
        while (guard++ < 64 && readIR(st) != (unsigned char)op) {
            step(st);
            if (readIR(st) == (unsigned char)op) break;
        }
        int cyc0 = guard;

        /* 3. run until IR changes (instruction boundary), logging writes */
        memcpy(memcopy, memory, 65536);
        int nw = 0, h = 0;
        while (h++ < MAXHALF) {
            step(st);
            for (int a = 0; a < 65536; a++)
                if (memory[a] != memcopy[a]) {
                    fprintf(fwr, "%d,%04X,%02X\n", op, a, memory[a]);
                    memcopy[a] = memory[a];
                    nw++;
                }
            if (readIR(st) != (unsigned char)op) break;
        }

        unsigned char ir = readIR(st);
        int pc = readPC(st);
        int len = 0;
        if (ir == 0xEA && pc > 0x0000 && pc <= 0x0008) len = pc - 0x0000;
        fprintf(fop, "%d,%d,%d,%04X,%02X,%02X,%02X,%02X,%02X,%d\n",
                op, len, h, pc, readA(st), readX(st), readY(st),
                readSP(st), readP(st), nw);

        unsigned char buf[216];
        memset(buf, 0, sizeof buf);
        for (int i = 0; i < 1725; i++)
            if (isNodeHigh(st, i)) buf[i >> 3] |= 1 << (i & 7);
        fwrite(buf, 1, sizeof buf, fs);

        destroyChip(st);
    }
    fclose(fop); fclose(fwr); fclose(fs);
    fprintf(stderr, "sweep2 done\n");
    return 0;
}
