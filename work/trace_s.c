/* Trace harness for perfect6502: run a 64K image, dump architectural state per cycle
 * and (optionally) the full 1725-node bitmap per half cycle.
 *
 * build: cc -O3 -I../src/perfect6502 -o trace trace.c perfect6502.o netlist_sim.o
 * usage: ./trace image.bin base cycles out_prefix [node_halfcycles] [D]
 *        D>0 also dumps the node bitmap after every relaxation pass of a half
 *        cycle (up to D extra dumps), i.e. a sub-phase grid
 *        dump #0 is taken right after reset, then one dump per half cycle
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

extern unsigned long g_float_count[1725];
extern unsigned char g_float_any[1725], g_collect;
extern unsigned long g_flips[1725];
extern unsigned short g_ev_node[];
extern unsigned char g_ev_val[];
extern unsigned long g_ev_count;
extern void (*g_pass_hook)(void *state, int pass);

static void dump_nodes(void *state, FILE *f);

static FILE *g_fnd;            /* node dump file, for the pass hook */
static int   g_sub = 0;        /* how many sub-phase dumps to take per step */
static int   g_in_step = 0;    /* only inside step() */
static int   g_ndump = 0;
static int   g_calls = 0;      /* recalcNodeList calls inside this step */
static int   g_step_dumps = 0; /* sub-phase dumps taken inside this step */

static void pass_hook(void *state, int pass)
{
    if (!g_fnd || !g_in_step || pass >= g_sub)
        return;
    if (pass == 0 && ++g_calls > 1)     /* later recalcNodeList calls of the same step */
        return;
    if (g_calls > 1)
        return;
    dump_nodes(state, g_fnd);
    g_step_dumps++;
}

static void dump_nodes(void *state, FILE *f)
{
    unsigned char buf[216];
    memset(buf, 0, sizeof buf);
    for (int i = 0; i < 1725; i++)
        if (isNodeHigh(state, i)) buf[i >> 3] |= 1 << (i & 7);
    fwrite(buf, 1, sizeof buf, f);
}

int main(int argc, char **argv)
{
    if (argc < 5) {
        fprintf(stderr, "usage: %s image.bin base cycles out_prefix [node_halfcycles]\n", argv[0]);
        return 1;
    }
    const char *img = argv[1];
    long base = strtol(argv[2], NULL, 0);
    long ncyc = atol(argv[3]);
    const char *prefix = argv[4];
    long nodesteps = argc > 5 ? atol(argv[5]) : 0;
    g_sub = argc > 6 ? atoi(argv[6]) : 0;

    memset(memory, 0, sizeof memory);
    FILE *f = fopen(img, "rb");
    if (!f) { perror(img); return 1; }
    size_t n = fread(memory + base, 1, 65536 - base, f);
    fclose(f);
    fprintf(stderr, "loaded %zu bytes at $%04lX\n", n, base);
    if (base + (long)n < 0xFFFC) {
        memory[0xFFFC] = base & 0xFF;
        memory[0xFFFD] = (base >> 8) & 0xFF;
    }
    fprintf(stderr, "reset -> $%02X%02X\n", memory[0xFFFD], memory[0xFFFC]);

    void *state = initAndResetChip();
    g_collect = 1;
    char fn[512];
    snprintf(fn, sizeof fn, "%s.arch", prefix);
    FILE *fa = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.nodes", prefix);
    FILE *fnd = nodesteps ? fopen(fn, "wb") : NULL;

    long ndump = 0;
    unsigned long ev_mark = g_ev_count;
    snprintf(fn, sizeof fn, "%s.ev", prefix);
    FILE *fev = fopen(fn, "wb");
    static unsigned long prevflips[1725];
    static unsigned long glitch[1725];
    if (fnd) { dump_nodes(state, fnd); ndump++; }
    g_fnd = fnd;
    g_pass_hook = g_sub ? pass_hook : 0;

    unsigned short prevpc = 0; long same = 0;

    for (long s = 0; s < 2 * ncyc; s++) {
        for (int i = 0; i < 1725; i++) prevflips[i] = g_flips[i];
        ev_mark = g_ev_count;
        g_in_step = 1;
        g_calls = 0;
        g_step_dumps = 0;
        step(state);
        g_in_step = 0;
        {   unsigned int nev = (unsigned int)(g_ev_count - ev_mark);
            fwrite(&nev, 4, 1, fev);
            for (unsigned int e = 0; e < nev; e++) {
                fwrite(&g_ev_node[ev_mark + e], 2, 1, fev);
                fwrite(&g_ev_val[ev_mark + e], 1, 1, fev);
            }
        }
        for (int i = 0; i < 1725; i++) if (g_flips[i] - prevflips[i] >= 2) glitch[i]++;
        if (fnd) {
            dump_nodes(state, fnd); ndump++;
            /* pad with copies of the settled state so every half cycle occupies
             * exactly g_sub + 1 records (fixed sub-phase grid) */
            for (int pad = g_step_dumps; pad < g_sub; pad++) { dump_nodes(state, fnd); ndump++; }
        }
        if (s & 1) {
            unsigned short pc = readPC(state);
            fprintf(fa, "%ld %04X %02X %02X %02X %02X %02X %02X %04X %02X %d\n",
                    cycle, pc, readA(state), readX(state), readY(state), readSP(state),
                    readP(state), readIR(state), readAddressBus(state), readDataBus(state), readRW(state));
            if (same && pc == prevpc) same++; else { prevpc = pc; same = 1; }
            if (same > 50000) { fprintf(stderr, "halted at PC=%04X\n", pc); break; }
        }
    }
    fclose(fa);
    if (fnd) fclose(fnd);
    snprintf(fn, sizeof fn, "%s.float", prefix);
    FILE *ff = fopen(fn, "w");
    for (int i = 0; i < 1725; i++)
        fprintf(ff, "%d %lu %d\n", i, g_float_count[i], g_float_any[i]);
    fclose(ff);
    snprintf(fn, sizeof fn, "%s.glitch", prefix);
    ff = fopen(fn, "w");
    for (int i = 0; i < 1725; i++)
        fprintf(ff, "%d %lu\n", i, glitch[i]);
    fclose(ff);
    fclose(fev);
    fprintf(stderr, "done, %lu cycles, $0210=%02X\n", cycle, memory[0x0210]);
    return 0;
}
