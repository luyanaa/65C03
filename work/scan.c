/* Parameter scan for a single opcode: A/X/Y in, immediate/operand bytes in,
 * architectural result + the list of memory writes out.
 *
 * usage: scan <op> <A> <X> <Y> <b1> <b2> [pinit]
 * build: cc -O3 -I../src/perfect6502 -o scan scan.c \
 *        ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

static unsigned char snap[65536];

int
main(int argc, char **argv)
{
    if (argc < 7) {
        fprintf(stderr, "usage: %s op A X Y b1 b2 [pinit]\n", argv[0]);
        return 1;
    }
    int op = (int)strtol(argv[1], NULL, 0);
    int a0 = (int)strtol(argv[2], NULL, 0);
    int x0 = (int)strtol(argv[3], NULL, 0);
    int y0 = (int)strtol(argv[4], NULL, 0);
    int b1 = (int)strtol(argv[5], NULL, 0);
    int b2 = (int)strtol(argv[6], NULL, 0);
    int pinit = argc > 7 ? (int)strtol(argv[7], NULL, 0) : 0x24;
    int order = argc > 8 ? (int)strtol(argv[8], NULL, 0) : 0;

    for (int i = 0; i < 65536; i++) memory[i] = 0xEA;
    for (int i = 0; i < 0x100; i++) memory[i] = (unsigned char)(i * 7 + 13);
    for (int i = 0x2000; i < 0x2100; i++) memory[i] = (unsigned char)(i * 7 + 13);
    memory[0x0000] = 0x00;
    memory[0xFFFC] = 0x00; memory[0xFFFD] = 0x04;
    memory[0xFFFE] = 0x00; memory[0xFFFF] = 0xFC;

    /* preamble: set S, P, A, X, Y from the parameters */
    unsigned char prog[64]; int n = 0;
    prog[n++] = 0xA2; prog[n++] = 0x7F; prog[n++] = 0x9A;
    prog[n++] = 0xA9; prog[n++] = (unsigned char)pinit; prog[n++] = 0x48;
    prog[n++] = 0xA9; prog[n++] = (unsigned char)a0; prog[n++] = 0x28;
    if (order == 0) {                       /* A last */
        prog[n++] = 0xA2; prog[n++] = (unsigned char)x0;
        prog[n++] = 0xA0; prog[n++] = (unsigned char)y0;
        prog[n++] = 0xA9; prog[n++] = (unsigned char)a0;
    } else {                                /* Y last */
        prog[n++] = 0xA9; prog[n++] = (unsigned char)a0;
        prog[n++] = 0xA2; prog[n++] = (unsigned char)x0;
        prog[n++] = 0xA0; prog[n++] = (unsigned char)y0;
    }
    prog[n++] = 0x4C; prog[n++] = 0x00; prog[n++] = 0x08;
    memcpy(memory + 0x0400, prog, (size_t)n);
    memory[0x0800] = (unsigned char)op;
    for (int i = 1; i < 8; i++) memory[0x0800 + i] = 0x00;
    memory[0x0801] = (unsigned char)b1;
    memory[0x0802] = (unsigned char)b2;
    memory[0x0803] = 0x00;
    memory[0x0804] = 0x00;
    memory[0xFC00] = 0xEA;

    void *st = initAndResetChip();
    for (int i = 0; i < 64; i++) {
        step(st);
        if (readPC(st) == 0x0400 && readAddressBus(st) == 0x0400) break;
    }
    /* run the preamble, stop right before the opcode fetch at $0800 */
    for (int i = 0; i < 200; i++) {
        step(st);
        if (readPC(st) == 0x0800 && readAddressBus(st) == 0x0800) break;
    }
    memcpy(snap, memory, 65536);

    int h, hit = 0;
    for (h = 0; h < 400; h++) {
        step(st);
        if (!(h & 1) && readRW(st) && readAddressBus(st) == 0xFC00) { hit = 1; break; }
    }
    printf("%02X %02X %02X %02X %02X %02X %02X %d", op, readA(st), readX(st),
           readY(st), readSP(st), readP(st) & 0xCF, readPC(st), hit);
    int n = 0;
    for (int i = 0; i < 65536 && n < 12; i++)
        if (memory[i] != snap[i]) { printf(" %04X:%02X", i, memory[i]); n++; }
    printf("\n");
    destroyChip(st);
    return 0;
}
