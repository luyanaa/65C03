/* Per-opcode architectural probe on the netlist.
 *
 * For each opcode the identical program is executed from the identical
 * memory image; we stop when the CPU fetches at 0xFC00 (the BRK vector set
 * up by the preamble) and dump the architectural state plus a hash of the
 * whole 64K memory image.  A reference interpreter (ref6502.py) computes
 * the same numbers from the same image; the two are compared opcode by
 * opcode.
 *
 * usage: probe <P-initial> > csv
 *   P-initial: 0x24 (C=0,D=0,I=1) or 0x25 (C=1,D=0,I=1)
 * build:
 *   cc -O3 -I../src/perfect6502 -o probe probe.c \
 *      ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"
#include "gen/oplens.h"

#define MAXHALF 400

static unsigned
memhash(void)
{
    unsigned h = 2166136261u;
    for (int i = 0; i < 65536; i++)
        h = (h ^ memory[i]) * 16777619u;
    return h;
}

static void
setup_memory(int op, int pinit, int seed)
{
    for (int i = 0; i < 65536; i++) memory[i] = 0xEA;
    for (int i = 0; i < 0x100; i++) memory[i] = (unsigned char)(i * 7 + 13 + seed * 41);
    for (int i = 0x2000; i < 0x2100; i++) memory[i] = (unsigned char)(i * 7 + 13 + seed * 41);

    memory[0xFFFC] = 0x00; memory[0xFFFD] = 0x04;
    memory[0xFFFE] = 0x00; memory[0xFFFF] = 0xFC;

    unsigned char prog[] = {
        0xA2, 0x7F, 0x9A,             /* LDX #$7F ; TXS        */
        0xA9, (unsigned char)pinit, 0x48,  /* LDA #P ; PHA      */
        0xA9, 0x55, 0x28,             /* LDA #$55 ; PLP        */
        0xA0, 0x27,                   /* LDY #$27              */
        0x4C, 0x00, 0x08              /* JMP $0800             */
    };
    memory[0x0000] = 0x00;            /* JMP/JSR $0000 -> BRK, ends cleanly */
    memcpy(memory + 0x0400, prog, sizeof prog);
    /* opcode at $0800, then a run of BRKs: whatever the instruction
     * length (1/2/3), the next thing executed is BRK -> $FC00.
     * The operand bytes are 0x00/0x00 so that they are harmless; the
     * operand value itself comes from the seeded pages. */
    memory[0x0800] = (unsigned char)op;
    for (int i = 1; i < 8; i++) memory[0x0800 + i] = 0x00;
    /* operand bytes: a per-opcode deterministic value, so that immediate
     * addressing is exercised with something other than 0 */
    int imm1 = (op * 7 + 3) & 0xFF, imm2 = (op * 11 + 0x20) & 0xFF;
    /* branches: offset 0 -> taken to the next instruction (the BRK), which
     * keeps the run inside the test (branch semantics are covered by the
     * program-level tests instead) */
    if ((op & 0x1F) == 0x10) imm1 = 0;
    if (LEN[op] >= 2) memory[0x0801] = (unsigned char)imm1;
    if (LEN[op] >= 3) memory[0x0802] = (unsigned char)imm2;
    memory[0x0800 + LEN[op]] = 0x00;              /* BRK right behind us */
    for (int i = LEN[op] + 1; i < 8; i++) memory[0x0800 + i] = 0x00;
    memory[0xFC00] = 0xEA;
}

int
main(int argc, char **argv)
{
    int pinit = argc > 1 ? (int)strtol(argv[1], NULL, 0) : 0x24;
    int seed  = argc > 2 ? (int)strtol(argv[2], NULL, 0) : 0;
    printf("op,pc,a,x,y,s,p,memhash,halves\n");
    for (int op = 0; op < 256; op++) {
        setup_memory(op, pinit, seed);
        void *st = initAndResetChip();
        /* run the reset sequence out and stop right at the first fetch of
         * the preamble at $0400, so the measured window starts there */
        for (int i = 0; i < 64; i++) {
            step(st);
            if (readPC(st) == 0x0400 && readAddressBus(st) == 0x0400) break;
        }

        int h, hit = 0;
        for (h = 0; h < MAXHALF; h++) {
            step(st);
            if (!(h & 1) && readRW(st) && readAddressBus(st) == 0xFC00) { hit = 1; break; }
        }
        printf("%d,%04X,%02X,%02X,%02X,%02X,%02X,%08X,%d\n",
               op, readPC(st), readA(st), readX(st), readY(st), readSP(st),
               readP(st) & 0xCF, memhash(), hit ? h : -h);
        destroyChip(st);
    }
    return 0;
}
