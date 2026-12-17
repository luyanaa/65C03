/* opcode_bus.c -- put one opcode on the bus and log every half cycle.
 *
 * Built for the question "are the NOP-family escape opcodes write-free?": for
 * each opcode the harness builds a fresh memory image, runs a short preamble so
 * A/X/Y/SP are known, executes the opcode once, and logs
 *
 *    op, half, clk0 before the step, whether the step did the memory access,
 *    address bus, data bus, R/W (1 = read, 0 = write), SYNC, PC, IR, A
 *
 * plus a diff of the whole 64K RAM before/after, so "never changes RAM" is
 * measured and not argued.
 *
 * Memory layout for every run (fill = $EA NOP sled):
 *   $0100  A9 5A      LDA #$5A      A = $5A
 *   $0102  A2 AA      LDX #$AA      X = $AA
 *   $0104  A0 55      LDY #$55      Y = $55
 *   $0106  <op>       the opcode under test
 *   $0107  34         operand 1  -> zero page address $34
 *   $0108  12         operand 2  -> high byte for absolute addressing
 *   $0109..           $EA
 *   $0034 = $99, $0012 = $77, $0000 = $11, $1234 = $3C, $12AA = $A5
 *   $FFFC/$FFFD = $0100
 * A write of A ($5A) to any of those is therefore visible twice: as a R/W=0
 * bus cycle, and as a changed byte in the memory diff.
 *
 * usage: ./opcode_bus <out_prefix> [opnd=<hex>] [op ...]   (op = 0x04, 4, 68 ...)
 * default op set: the eight candidates plus reference opcodes
 * opnd= changes the operand byte at $0107 (default $34 = the zero page address
 * the opcode should read); it exists to prove the address comes from the
 * operand byte and not from somewhere else.
 * copies=N lays out N copies of (opcode, operand) back to back starting at
 * $0106, to measure a *run* of the opcode rather than a single execution.
 * The opcode must really be 2 bytes long for that layout to line up; the
 * single-execution run is what measures the length.
 *
 * build (from work/):
 *   cc -O3 -I../src/perfect6502 -o /tmp/opcode_bus opcode_bus.c \
 *      ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

#define N_CLK0 1171
#define N_SYNC 539
#define NCYC   26                     /* 52 half cycles: reset + preamble + opcode + sled */

static const int DEFOPS[] = { 0x04, 0x44, 0x64, 0x80, 0x82, 0x89, 0xC2, 0xE2,
                              0xEA, 0xA5, 0x85, 0xA9, 0xE6 };
#define NDEF ((int)(sizeof DEFOPS / sizeof *DEFOPS))

int main(int argc, char **argv)
{
    if (argc < 2) {
        fprintf(stderr, "usage: %s <out_prefix> [op ...]\n", argv[0]);
        return 1;
    }
    const char *prefix = argv[1];
    int ops[64], nop = 0, opnd = 0x34, copies = 1;
    for (int i = 2; i < argc; i++) {
        if (strncmp(argv[i], "opnd=", 5) == 0)
            opnd = (int)strtol(argv[i] + 5, NULL, 0);
        else if (strncmp(argv[i], "copies=", 7) == 0)
            copies = (int)strtol(argv[i] + 7, NULL, 0);
        else if (nop < 64)
            ops[nop++] = (int)strtol(argv[i], NULL, 0);
    }
    if (copies < 1) copies = 1;
    if (copies > 8) copies = 8;
    const int ncyc = 16 + 5 * copies + 4;     /* reset+preamble, the copies (5 cycles is the longest here), tail */
    if (nop == 0)
        for (int i = 0; i < NDEF; i++) ops[nop++] = DEFOPS[i];

    char fn[512];
    snprintf(fn, sizeof fn, "%s.csv", prefix);
    FILE *fc = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.memdiff", prefix);
    FILE *fm = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.sum", prefix);
    FILE *fs = fopen(fn, "w");
    if (!fc || !fm || !fs) { perror("open"); return 1; }
    fprintf(fc, "op,half,clk_before,mem,ab,db,rw,sync,pc,ir,a\n");
    fprintf(fm, "op,addr,old,new\n");
    fprintf(fs, "# operand=%02X copies=%d\n", opnd, copies);
    fprintf(fs, "op,bus_cycles,read_cycles,write_cycles,halves,op_fetch_half,next_fetch_at,mem_diffs\n");

    for (int o = 0; o < nop; o++) {
        unsigned char op = (unsigned char)ops[o];
        memset(memory, 0xEA, sizeof memory);
        memory[0x0100] = 0xA9; memory[0x0101] = 0x5A;      /* LDA #$5A */
        memory[0x0102] = 0xA2; memory[0x0103] = 0xAA;      /* LDX #$AA */
        memory[0x0104] = 0xA0; memory[0x0105] = 0x55;      /* LDY #$55 */
        for (int c = 0; c < copies; c++) {
            memory[0x0106 + 2 * c] = op;
            memory[0x0107 + 2 * c] = (unsigned char)opnd;
        }
        if (copies == 1)
            memory[0x0108] = 0x12;
        memory[0x0034] = 0x99;
        memory[0x0012] = 0x77;
        memory[0x0000] = 0x11;
        memory[0x1234] = 0x3C;
        memory[0x12AA] = 0xA5;
        memory[0xFFFC] = 0x00;
        memory[0xFFFD] = 0x01;

        static unsigned char before[65536];
        memcpy(before, memory, sizeof before);

        void *state = initAndResetChip();
        int nextfetch = -1, opfetch = -1, nb = 0, nr = 0, nw = 0;
        for (int s = 0; s < 2 * ncyc; s++) {
            int clk_before = isNodeHigh(state, N_CLK0);
            step(state);
            unsigned int ab = readAddressBus(state);
            int rw = readRW(state), sync = isNodeHigh(state, N_SYNC);
            if (!clk_before) {            /* this step performed the access */
                nb++;
                if (rw) nr++; else nw++;
            }
            fprintf(fc, "%02X,%d,%d,%d,%04X,%02X,%d,%d,%04X,%02X,%02X\n",
                    op, s, clk_before, !clk_before, ab, readDataBus(state),
                    rw, sync, readPC(state), readIR(state), readA(state));
            /* window = from the fetch of the opcode under test ($0106) up to
             * (not including) the next opcode fetch */
            if (opfetch < 0 && sync && ab == 0x0106)
                opfetch = s;
            if (opfetch >= 0 && nextfetch < 0 && s > opfetch && sync && ab != 0x0106)
                nextfetch = s;
        }
        destroyChip(state);

        int diffs = 0;
        for (int a = 0; a < 65536; a++) {
            if (memory[a] != before[a]) {
                fprintf(fm, "%02X,%04X,%02X,%02X\n", op, a, before[a], memory[a]);
                diffs++;
            }
        }
        fprintf(fs, "%02X,%d,%d,%d,%d,%d,%d,%d\n",
                op, nb, nr, nw, 2 * ncyc, opfetch, nextfetch, diffs);
    }
    fclose(fc); fclose(fm); fclose(fs);
    fprintf(stderr, "opcode_bus: %d opcodes, %d copies, %d half cycles, operand $%02X -> %s.csv\n",
            nop, copies, 2 * ncyc, opnd, prefix);
    return 0;
}
