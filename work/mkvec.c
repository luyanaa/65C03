/* Build a diverse node-vector dump: 256 opcodes x 40 half-cycles.
 *
 * For every opcode the chip is reset, the fixed preamble runs, and starting at
 * the opcode fetch we dump one 216-byte node bitmap per half-cycle.  The file
 * therefore contains samples from all 256 instruction decodes, including the
 * illegal ones, which is exactly the input the assembled combinational cloud
 * has to reproduce.
 *
 * build: cc -O3 -I../src/perfect6502 -o mkvec mkvec.c \
 *        ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
 * usage: ./mkvec out/opvec.nodes [n_samples_per_op]
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"
#include "gen/oplens.h"

static void
setup_memory(int op)
{
    for (int i = 0; i < 65536; i++) memory[i] = 0xEA;
    for (int i = 0; i < 0x100; i++) memory[i] = (unsigned char)(i * 7 + 13);
    for (int i = 0x2000; i < 0x2100; i++) memory[i] = (unsigned char)(i * 7 + 13);
    memory[0x0000] = 0x00;
    memory[0xFFFC] = 0x00; memory[0xFFFD] = 0x04;
    memory[0xFFFE] = 0x00; memory[0xFFFF] = 0xFC;

    unsigned char prog[] = {
        0xA2, 0x7F, 0x9A,
        0xA9, 0x24, 0x48,
        0xA9, 0x55, 0x28,
        0xA0, 0x27,
        0x4C, 0x00, 0x08
    };
    memcpy(memory + 0x0400, prog, sizeof prog);
    memory[0x0800] = (unsigned char)op;
    for (int i = 1; i < 8; i++) memory[0x0800 + i] = 0x00;
    int imm1 = (op * 7 + 3) & 0xFF, imm2 = (op * 11 + 0x20) & 0xFF;
    if ((op & 0x1F) == 0x10) imm1 = 0;
    if (LEN[op] >= 2) memory[0x0801] = (unsigned char)imm1;
    if (LEN[op] >= 3) memory[0x0802] = (unsigned char)imm2;
    memory[0x0800 + LEN[op]] = 0x00;
    for (int i = LEN[op] + 1; i < 8; i++) memory[0x0800 + i] = 0x00;
    memory[0xFC00] = 0xEA;
}

int
main(int argc, char **argv)
{
    const char *path = argc > 1 ? argv[1] : "out/opvec.nodes";
    int nsamp = argc > 2 ? atoi(argv[2]) : 40;
    FILE *f = fopen(path, "wb");
    if (!f) { perror(path); return 1; }
    unsigned char buf[216];
    long written = 0;

    for (int op = 0; op < 256; op++) {
        setup_memory(op);
        void *st = initAndResetChip();
        for (int i = 0; i < 64; i++) {
            step(st);
            if (readPC(st) == 0x0400 && readAddressBus(st) == 0x0400) break;
        }
        for (int i = 0; i < 400; i++) {
            step(st);
            if (readPC(st) == 0x0800 && readAddressBus(st) == 0x0800) break;
        }
        memset(buf, 0, sizeof buf);
        for (int i = 0; i < 1725; i++)
            if (isNodeHigh(st, i)) buf[i >> 3] |= 1 << (i & 7);
        fwrite(buf, 1, sizeof buf, f); written++;
        for (int s = 1; s < nsamp; s++) {
            step(st);
            memset(buf, 0, sizeof buf);
            for (int i = 0; i < 1725; i++)
                if (isNodeHigh(st, i)) buf[i >> 3] |= 1 << (i & 7);
            fwrite(buf, 1, sizeof buf, f); written++;
        }
        destroyChip(st);
    }
    fclose(f);
    fprintf(stderr, "wrote %s: %ld samples (%d opcodes x %d)\n", path, written, 256, nsamp);
    return 0;
}
