/* Order-sensitivity probe for all 256 opcodes.
 *
 * Runs an identical fixed program for every opcode and prints the
 * architectural result. Run it twice with RECALC_REV=0 and RECALC_REV=1
 * (the worklist evaluation order reversed): any opcode whose result
 * changes is NOT determined by the Boolean netlist model -- its outcome
 * depends on the order in which the switch-level solver happens to
 * evaluate nodes (i.e. on charge sharing / ratio races, which is L1).
 *
 * build:
 *   cc -O3 -I../src/perfect6502 -o ordtest ordtest.c ns_ord.c \
 *      ../src/perfect6502/perfect6502.o
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

#define MAXHALF 400

static unsigned fnv = 2166136261u;
static void mix(unsigned v) { fnv = (fnv ^ v) * 16777619u; }

static void setup_memory(int op)
{
    for (int i = 0; i < 65536; i++) memory[i] = 0xEA;
    for (int i = 0; i < 0x100; i++) memory[i] = (unsigned char)(i * 7 + 13);
    for (int i = 0x2000; i < 0x2100; i++) memory[i] = (unsigned char)(i * 7 + 13);

    memory[0xFFFC] = 0x00; memory[0xFFFD] = 0x04;
    memory[0xFFFE] = 0x00; memory[0xFFFF] = 0xFC;

    unsigned char prog[] = {
        0xA2, 0x7F, 0x9A,             /* LDX #$7F ; TXS        */
        0xA9, 0x0F, 0x48,             /* LDA #$0F ; PHA        */
        0xA9, 0x55, 0x28,             /* LDA #$55 ; PLP        */
        0xA0, 0x27,                   /* LDY #$27              */
        0x4C, 0x00, 0x08              /* JMP $0800             */
    };
    memcpy(memory + 0x0400, prog, sizeof prog);
    memory[0x0800] = (unsigned char)op;
    memory[0x0801] = 0x13;
    memory[0x0802] = 0x20;
    memory[0x0803] = 0x00;            /* BRK -> ends the test  */
    memory[0x0804] = 0x00;
    memory[0xFC00] = 0xEA;
}

int main(void)
{
    printf("op,pc,a,x,y,s,p,stack0,stack1,stack2,whash,halves\n");
    for (int op = 0; op < 256; op++) {
        setup_memory(op);
        void *st = initAndResetChip();
        for (int i = 0; i < 62; i++) step(st);   /* reset, as measure.c */

        fnv = 2166136261u;
        int h = 0, hit = 0;
        for (h = 0; h < MAXHALF; h++) {
            step(st);
            /* a write cycle is visible as RW low on the phi2 half */
            if (!readRW(st) && (h & 1)) {
                mix(readAddressBus(st));
                mix(readDataBus(st));
            }
            if (readAddressBus(st) == 0xFC00 && readRW(st) && !(h & 1)) { hit = 1; break; }
        }
        unsigned char sp = readSP(st);
        printf("%d,%04X,%02X,%02X,%02X,%02X,%02X,%02X,%02X,%02X,%08X,%d\n",
               op, readPC(st), readA(st), readX(st), readY(st), sp, readP(st),
               memory[0x0100 + sp], memory[0x0101 + sp], memory[0x0102 + sp],
               fnv, hit ? h : -h);
        destroyChip(st);
    }
    return 0;
}
