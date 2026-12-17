/* sweep3.c -- illegal-opcode probes with a NON-DEGENERATE register state.
 *
 * The earlier sweep.c executed each opcode straight after reset, so A=X=Y=0.
 * That makes "A & imm" indistinguishable from "A unchanged" (ANC/ALR/ARR/ANE),
 * which is exactly the ambiguity we need to settle.
 *
 * Here every opcode is preceded by
 *      LDA #$FF ; LDX #$AA ; TXS ; LDY #$F0
 * so A=$FF, X=$AA, S=$AA, Y=$F0 before the opcode runs.  Operand bytes follow
 * the opcode and are 34 12 78 56 ... (same pattern as sweep.c).
 *
 * build: cc -O3 -I../src/perfect6502 -o sweep3 sweep3.c \
 *            ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o -lm
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

#define NCYC 24                     /* reset(8) + preamble(8) + opcode */

int main(int argc, char **argv)
{
    const char *csv = argc > 1 ? argv[1] : "gen/opcode_probe_ff.csv";
    FILE *f = fopen(csv, "w");
    if (!f) { perror("open"); return 1; }
    fprintf(f, "op,cyc,ab,db,rw,pc,a,x,y,s,p,ir\n");

    for (int op = 0; op < 256; op++) {
        memset(memory, 0xEA, 65536);
        unsigned char pat[16] = {0x34, 0x12, 0x78, 0x56, 0xA5, 0x5A, 0xFF, 0x00,
                                 0x0F, 0xF0, 0x33, 0xCC, 0x69, 0x96, 0x01, 0x80};
        /* preamble at $0000: LDA #$FF, LDX #$AA, TXS, LDY #$F0 */
        memory[0x0000] = 0xA9; memory[0x0001] = 0xFF;
        memory[0x0002] = 0xA2; memory[0x0003] = 0xAA;   /* LDX #$AA */
        memory[0x0004] = 0x9A;                          /* TXS  -> S=$AA */
        memory[0x0005] = 0xA2; memory[0x0006] = 0x55;   /* LDX #$55 (X != S) */
        memory[0x0007] = 0xA0; memory[0x0008] = 0xF0;   /* LDY #$F0 */
        /* opcode at $0009, operands at $000A.. */
        /* opcode at $0007, operands at $0008.. */
        memory[0x0009] = (unsigned char)op;
        for (int i = 0; i < 16; i++) memory[0x000A + i] = pat[i];
        /* page-aligned copy so absolute/X/Y variants have a high byte too */
        for (int i = 0; i < 16; i++) memory[0x1200 + i] = pat[i];
        memory[0xFFFC] = 0x00;
        memory[0xFFFD] = 0x00;

        void *st = initAndResetChip();
        for (int c = 0; c < NCYC; c++) {
            step(st);
            step(st);
            fprintf(f, "%d,%d,%04X,%02X,%d,%04X,%02X,%02X,%02X,%02X,%02X,%02X\n",
                    op, c, readAddressBus(st), readDataBus(st), readRW(st), readPC(st),
                    readA(st), readX(st), readY(st), readSP(st), readP(st), readIR(st));
            fflush(f);
        }
        destroyChip(st);
    }
    fclose(f);
    fprintf(stderr, "probe done: 256 opcodes x %d cycles (A=FF X=AA S=AA Y=F0)\n", NCYC);
    return 0;
}
