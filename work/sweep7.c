/* sweep7.c -- is the illegal-opcode result history dependent?
 *
 * The disputed group (ANC $0B/$2B, ALR $4B, ARR $6B, ANE $8B, LXA $AB) behaves
 * in our netlist as if part of the ALU operand path is not reloaded by the
 * opcode.  If that is the mechanism, the result must depend on what the
 * *previous* instruction left on those internal busses -- i.e. the opcode is not
 * a function of (A, imm) alone.
 *
 * Method: every opcode runs after each preamble below, with the given immediate,
 * then STA $0200 (so the value is observable) and JMP * (so nothing else runs):
 *
 *    preamble                       leaves
 *    ----------------------------   ---------------------------------
 *    LDA #$F0                       A=F0, X=Y=0   busses from power-up
 *    LDX #$AA; LDY #$55; LDA #$F0   A=F0, X=AA, Y=55
 *    LDA #$FF; AND #$00; LDA #$F0   adder B = 00
 *    LDA #$FF; AND #$FF; LDA #$F0   adder B = FF
 *    LDA #$00; ORA #$AA; LDA #$F0   adder B = AA
 *    LDA #$00; EOR #$55; LDA #$F0   adder B = 55
 *    LDA #$FF; ADC #$0F; LDA #$F0   adder B = 0F, C=1
 *    LDA #$FF; SBC #$F0; LDA #$F0   adder B = F0, C=0
 *
 * Fixed result across preambles -> deterministic opcode; varying result ->
 * charge/history dependent opcode, which is what the real chip is documented as.
 *
 * build: cc -O3 -I../src/perfect6502 -o sweep7 sweep7.c \
 *            ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o -lm
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

#define NCYC 26
#define RESULT_ADDR 0x0200

static const int ops[] = {0x0B, 0x2B, 0x4B, 0x6B, 0x8B, 0xAB, 0xCB, 0xEB,
                          0x29, 0x09, 0x49, 0xA9};
#define NOPS ((int)(sizeof ops / sizeof ops[0]))
static const int imms[] = {0x00, 0xFF, 0xAA};
#define NIMM ((int)(sizeof imms / sizeof imms[0]))

struct pre { const char *name; const unsigned char *code; int len; };

static const unsigned char c_none[]  = {0xA9, 0xF0};
static const unsigned char c_xy[]    = {0xA2, 0xAA, 0xA0, 0x55, 0xA9, 0xF0};
static const unsigned char c_and00[] = {0xA9, 0xFF, 0x29, 0x00, 0xA9, 0xF0};
static const unsigned char c_andff[] = {0xA9, 0xFF, 0x29, 0xFF, 0xA9, 0xF0};
static const unsigned char c_oraaa[] = {0xA9, 0x00, 0x09, 0xAA, 0xA9, 0xF0};
static const unsigned char c_eor55[] = {0xA9, 0x00, 0x49, 0x55, 0xA9, 0xF0};
static const unsigned char c_adc0f[] = {0xA9, 0xFF, 0x69, 0x0F, 0xA9, 0xF0};
static const unsigned char c_sbcf0[] = {0xA9, 0xFF, 0xE9, 0xF0, 0xA9, 0xF0};

static struct pre pres[] = {
    {"none",  c_none,  2}, {"xy",    c_xy,    6}, {"and00", c_and00, 6},
    {"andff", c_andff, 6}, {"oraaa", c_oraaa, 6}, {"eor55", c_eor55, 6},
    {"adc0f", c_adc0f, 6}, {"sbcF0", c_sbcf0, 6},
};
#define NPRES ((int)(sizeof pres / sizeof pres[0]))

int main(void)
{
    FILE *f = fopen("gen/opcode_history.csv", "w");
    if (!f) { perror("gen/opcode_history.csv"); return 1; }
    fprintf(f, "op,pre,imm,res,a,x,y,p\n");

    for (int oi = 0; oi < NOPS; oi++) {
        int op = ops[oi];
        for (int pi = 0; pi < NPRES; pi++) {
            for (int ii = 0; ii < NIMM; ii++) {
                int imm = imms[ii];
                memset(memory, 0xEA, 65536);
                int pc = 0;
                for (int i = 0; i < pres[pi].len; i++) memory[pc++] = pres[pi].code[i];
                memory[pc++] = (unsigned char)op;
                memory[pc++] = (unsigned char)imm;
                memory[pc++] = 0x8D; memory[pc++] = RESULT_ADDR & 0xFF;
                memory[pc++] = RESULT_ADDR >> 8;                 /* STA $0200 */
                memory[pc++] = 0x4C; memory[pc++] = pc & 0xFF;
                memory[pc++] = pc >> 8;                          /* JMP * */
                memory[0xFFFC] = 0x00;
                memory[0xFFFD] = 0x00;

                void *st = initAndResetChip();
                for (int c = 0; c < NCYC; c++) { step(st); step(st); }
                unsigned char a = readA(st), x = readX(st), y = readY(st);
                unsigned char p = readP(st);
                int res = memory[RESULT_ADDR];
                if (memory[RESULT_ADDR] == 0xEA && !(op == 0xA9 && imm == 0xEA))
                    res = -1;            /* store never happened: runaway */
                fprintf(f, "%d,%s,%02X,%d,%02X,%02X,%02X,%02X\n",
                        op, pres[pi].name, imm, res, a, x, y, p);
                fflush(f);
                destroyChip(st);
            }
        }
    }
    fclose(f);
    fprintf(stderr, "history probe done: %d opcodes x %d preambles x %d immediates\n",
            NOPS, NPRES, NIMM);
    return 0;
}
