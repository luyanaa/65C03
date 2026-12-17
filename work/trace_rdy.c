/* trace_rdy.c -- what does the RDY pin do in the visual6502/perfect6502 netlist?
 *
 * The harness drives the chip exactly like work/trace.c does (step() toggles
 * clk0, perfect6502.c performs the memory access on the clk0 0->1 edge), and
 * adds three things:
 *
 *   1. RDY (node 89) is driven LOW at a chosen half cycle for N half cycles
 *      and then released.  Before and after the stall it is never touched, so
 *      it keeps the value initAndResetChip() gave it (1).
 *   2. per half cycle it logs the bus state  (-> <prefix>.io)
 *   3. per half cycle it logs the 410 latch bits of gen/latch_slot.csv
 *      (-> <prefix>.latch, one 410-character string per line)
 *
 * Records written to <prefix>.nodes are bit-identical in format to trace.c:
 * 216 bytes = 1725 nodes, LSB-first inside each byte, node i in bit i&7 of
 * byte i>>3.  Record 0 is taken right after reset, then one record per half
 * cycle (the same convention as trace.c, including the trap that the 5th
 * argument is a *count of records*, not a stride).
 *
 * usage:
 *   ./trace_rdy <image> <base> <cycles> <out_prefix> <dump_records>
 *                [stall_half] [stall_len] [latch_csv]
 *
 *   image         ROM image loaded at <base>; "-" = built-in test loop below
 *   base          load address; if base+n < $FFFC the reset vector is set
 *                 to <base> (same rule as trace.c)
 *   cycles        number of whole cycles = 2*cycles step() calls (as trace.c)
 *   dump_records  number of 216-byte records written to <prefix>.nodes
 *   stall_half    absolute half cycle at which RDY is driven low, applied
 *                 *before* that step(); "-" or absent = never stall
 *   stall_len     number of half cycles RDY stays low
 *   latch_csv     latch list, default gen/latch_slot.csv
 *
 * build (from work/), either against the plain or the instrumented simulator
 * (netlist_sim_i.c) -- both give byte-identical traces:
 *   cc -O3 -I../src/perfect6502 -o /tmp/trace_rdy trace_rdy.c \
 *      ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
 *
 * Format check against trace.c (do this once after changing the driver): the
 * built-in program is the same 9 bytes that the driver writes at $4000, so a
 * 64K image with identical contents must give a byte-identical .nodes file:
 *
 *   python3 -c "m=bytearray(b'\xEA'*65536); m[0x10]=0x33; m[0x11]=0; \
 *     m[0x4000:0x4009]=bytes([0xA5,0x10,0x85,0x11,0xE6,0x10,0x4C,0x00,0x40]); \
 *     m[0xFFFC]=0; m[0xFFFD]=0x40; open('/tmp/loop64k.bin','wb').write(bytes(m))"
 *   ./trace   /tmp/loop64k.bin 0 200 /tmp/ref 500     # trace.c, no stall
 *   ./trace_rdy /tmp/loop64k.bin 0 200 /tmp/rdy 500 - 0
 *   cmp /tmp/ref.nodes /tmp/rdy.nodes  &&  cmp /tmp/ref.arch /tmp/rdy.arch
 *
 * The built-in program (14 cycles per iteration):
 *   $4000  A5 10     LDA $10     3 cycles
 *   $4002  85 11     STA $11     3 cycles  (writes A; $11 starts at $00, A != 0)
 *   $4004  E6 10     INC $10     5 cycles
 *   $4006  4C 00 40  JMP $4000   3 cycles
 * RAM starts as $10 = $33, $11 = $00, so both writes change memory and a lost
 * or repeated write is visible in memory[] afterwards.
 *
 * Optional poke arguments (after latch_csv) let the harness change memory[]
 * while the bus is stalled, i.e. play the peripheral:
 *      <half>:<addr>:<val>      applied before that step(), up to 8 times
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"

/* node numbers -------------------------------------------------------------
 * netlist_6502.h cannot be #included here: it *defines* non-static arrays
 * (netlist_6502_node_is_pullup[], netlist_6502_transdefs[]), so a second
 * translation unit would produce duplicate symbols.  The numbers are copied:
 *   rdy  =   89   src/perfect6502/netlist_6502.h:157   (pad, node_is_pullup=1)
 *   res  =  159   src/perfect6502/netlist_6502.h:158
 *   clk0 = 1171   src/perfect6502/netlist_6502.h:66
 *   rw   = 1156   src/perfect6502/netlist_6502.h      (readRW())
 *   sync =  539   work/gen/name_table.csv  (visual6502 "sync_"; commented out
 *                 as `//sync_ = 539` in netlist_6502.h:177)
 *   cp1  =  710, clk1out = 1163, clk2out = 421, notRdy0 = 248
 *                 work/gen/name_table.csv -- internal clock phases and the
 *                 gate node the RDY pad drives; logged so the effect of the
 *                 stall on the two-phase clock is visible, not inferred.
 */
#define N_RDY     89
#define N_CLK0  1171
#define N_RW    1156
#define N_SYNC   539
#define N_CP1    710
#define N_CLK1  1163
#define N_CLK2   421
#define N_NRDY   248

#define NNODES 1725
#define NLATCH 410

static int latch[NLATCH];
static int nlatch;

static int load_latches(const char *path)
{
    FILE *f = fopen(path, "r");
    char line[512];
    if (!f) { perror(path); return -1; }
    if (!fgets(line, sizeof line, f)) { fclose(f); return -1; }   /* header */
    nlatch = 0;
    while (nlatch < NLATCH && fgets(line, sizeof line, f)) {
        int q, node;
        if (sscanf(line, "%d,%d", &q, &node) != 2) continue;
        latch[nlatch++] = node;
    }
    fclose(f);
    return nlatch;
}

static void dump_nodes(void *state, FILE *f)
{
    unsigned char buf[216];
    memset(buf, 0, sizeof buf);
    for (int i = 0; i < NNODES; i++)
        if (isNodeHigh(state, i)) buf[i >> 3] |= 1 << (i & 7);
    fwrite(buf, 1, sizeof buf, f);
}

static void dump_latches(void *state, FILE *f)
{
    for (int i = 0; i < nlatch; i++)
        fputc(isNodeHigh(state, latch[i]) ? '1' : '0', f);
    fputc('\n', f);
}

static const unsigned char PROG[] = {
    0xA5, 0x10,        /* LDA $10 */
    0x85, 0x11,        /* STA $11 */
    0xE6, 0x10,        /* INC $10 */
    0x4C, 0x00, 0x40   /* JMP $4000 */
};

#define MAXPOKE 8
static long poke_half[MAXPOKE], poke_addr[MAXPOKE], poke_val[MAXPOKE];
static int npoke;

int main(int argc, char **argv)
{
    if (argc < 6) {
        fprintf(stderr, "usage: %s <image|-> <base> <cycles> <out_prefix> "
                        "<dump_records> [stall_half] [stall_len] [latch_csv] "
                        "[half:addr:val ...]\n", argv[0]);
        return 1;
    }
    const char *img    = argv[1];
    long base          = strtol(argv[2], NULL, 0);
    long ncyc          = atol(argv[3]);
    const char *prefix = argv[4];
    long nodesteps     = atol(argv[5]);
    long stall_half    = (argc > 6 && strcmp(argv[6], "-") != 0) ? atol(argv[6]) : -1;
    long stall_len     = argc > 7 ? atol(argv[7]) : 0;
    const char *latch_csv = argc > 8 ? argv[8] : "gen/latch_slot.csv";

    for (int i = 9; i < argc && npoke < MAXPOKE; i++) {
        if (sscanf(argv[i], "%li:%li:%li", &poke_half[npoke], &poke_addr[npoke],
                   &poke_val[npoke]) != 3) {
            fprintf(stderr, "bad poke '%s' (want half:addr:val)\n", argv[i]);
            return 1;
        }
        npoke++;
    }

    if (load_latches(latch_csv) != NLATCH) {
        fprintf(stderr, "could not read %d latches from %s\n", NLATCH, latch_csv);
        return 1;
    }

    memset(memory, 0xEA, sizeof memory);          /* NOP sled */
    memory[0x10] = 0x33;                          /* source byte of the loop */
    memory[0x11] = 0x00;                          /* destination, starts different */
    long nimg;
    if (strcmp(img, "-") == 0) {
        memcpy(memory + (0x4000 & 0xFFFF), PROG, sizeof PROG);
        base = 0x4000;
        nimg = (long)sizeof PROG;
        fprintf(stderr, "built-in program at $4000 (%ld bytes)\n", nimg);
    } else {
        FILE *fi = fopen(img, "rb");
        if (!fi) { perror(img); return 1; }
        nimg = (long)fread(memory + base, 1, 65536 - base, fi);
        fclose(fi);
        fprintf(stderr, "loaded %ld bytes at $%04lX\n", nimg, base);
    }
    if (base + nimg < 0xFFFC) {
        memory[0xFFFC] = base & 0xFF;
        memory[0xFFFD] = (base >> 8) & 0xFF;
    }
    fprintf(stderr, "reset -> $%02X%02X\n", memory[0xFFFD], memory[0xFFFC]);

    void *state = initAndResetChip();

    char fn[512];
    FILE *fa, *fio, *flt, *fnd;
    snprintf(fn, sizeof fn, "%s.arch", prefix);  fa  = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.io",   prefix);  fio = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.latch", prefix); flt = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.nodes", prefix); fnd = nodesteps ? fopen(fn, "wb") : NULL;
    if (!fa || !fio || !flt) { perror("open"); return 1; }

    fprintf(fio, "half,clk_before,clk_after,mem,ab,db,rw,sync,pc,ir,rdy,cp1,clk1,clk2,notrdy,stalled\n");
    long ndump = 0;
    if (fnd) { dump_nodes(state, fnd); ndump++; }

    fprintf(stderr, "stall: half=%ld len=%ld (rdy=1 before/after)\n", stall_half, stall_len);
    for (long s = 0; s < 2 * ncyc; s++) {
        if (stall_half >= 0 && s == stall_half) {
            setNode(state, N_RDY, 0);            /* setNode() recalcs internally */
            fprintf(stderr, "half %ld: rdy=0  (AB=%04X rw=%d clk0=%d sync=%d)\n",
                    s, readAddressBus(state), readRW(state),
                    isNodeHigh(state, N_CLK0), isNodeHigh(state, N_SYNC));
        }
        if (stall_half >= 0 && stall_len > 0 && s == stall_half + stall_len) {
            setNode(state, N_RDY, 1);
            fprintf(stderr, "half %ld: rdy=1  (AB=%04X rw=%d clk0=%d sync=%d)\n",
                    s, readAddressBus(state), readRW(state),
                    isNodeHigh(state, N_CLK0), isNodeHigh(state, N_SYNC));
        }
        for (int p = 0; p < npoke; p++) {
            if (s == poke_half[p]) {
                fprintf(stderr, "half %ld: poke $%04lX = $%02lX (was $%02X)\n",
                        s, poke_addr[p], poke_val[p], memory[poke_addr[p] & 0xFFFF]);
                memory[poke_addr[p] & 0xFFFF] = (unsigned char)poke_val[p];
            }
        }
        int stalled = (stall_half >= 0 && s >= stall_half && s < stall_half + stall_len);

        int clk_before = isNodeHigh(state, N_CLK0);
        step(state);                              /* canonical memory handling */
        int clk_after = isNodeHigh(state, N_CLK0);

        if (fnd && ndump < nodesteps) { dump_nodes(state, fnd); ndump++; }
        dump_latches(state, flt);

        fprintf(fio, "%ld,%d,%d,%d,%04X,%02X,%d,%d,%04X,%02X,%d,%d,%d,%d,%d,%d\n",
                s, clk_before, clk_after, !clk_before,
                readAddressBus(state), readDataBus(state), readRW(state),
                isNodeHigh(state, N_SYNC), readPC(state), readIR(state),
                isNodeHigh(state, N_RDY),
                isNodeHigh(state, N_CP1), isNodeHigh(state, N_CLK1),
                isNodeHigh(state, N_CLK2), isNodeHigh(state, N_NRDY), stalled);

        if (s & 1)   /* same rows as trace.c's .arch */
            fprintf(fa, "%ld %04X %02X %02X %02X %02X %02X %02X %04X %02X %d\n",
                    cycle, readPC(state), readA(state), readX(state), readY(state),
                    readSP(state), readP(state), readIR(state),
                    readAddressBus(state), readDataBus(state), readRW(state));
    }
    fclose(fa); fclose(fio); fclose(flt);
    if (fnd) fclose(fnd);

    /* machine-readable run summary, so the analysis script never has to guess
     * what was run or what memory looked like afterwards */
    snprintf(fn, sizeof fn, "%s.sum", prefix);
    FILE *fs = fopen(fn, "w");
    if (fs) {
        fprintf(fs, "image=%s\nbase=%ld\ncycles=%ld\nrecords=%ld\n"
                    "stall_half=%ld\nstall_len=%ld\nnpoke=%d\n"
                    "mem_0010=%02X\nmem_0011=%02X\n",
                img, base, ncyc, ndump, stall_half, stall_len, npoke,
                memory[0x0010], memory[0x0011]);
        fclose(fs);
    }
    fprintf(stderr, "done: %ld halves, %ld records, $0010=%02X $0011=%02X\n",
            cycle, ndump, memory[0x0010], memory[0x0011]);
    return 0;
}
