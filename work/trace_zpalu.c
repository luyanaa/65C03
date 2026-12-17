/* trace_zpalu.c -- golden traces with the zero-page ALU coprocessor in the
 * perfect6502 reference model.
 *
 * This is work/trace_rdy.c + work/trace.c with the coprocessor of
 * work/zpalu_c.c (the C counterpart of work/mac/nl6502_zpalu.v) installed in
 * the model's memory path.  Everything about the trace format is trace.c's:
 *
 *   <prefix>.nodes   216 bytes = 1725 nodes per half cycle, LSB-first inside
 *                    each byte, node i in bit i&7 of byte i>>3.  Record 0 is
 *                    taken right after reset, then one record per half cycle
 *                    (the 5th argument is a *count of records*, not a stride).
 *   <prefix>.arch    the same rows as trace.c (one per whole cycle)
 *   <prefix>.io      one row per half cycle: the bus, the phases and what the
 *                    coprocessor was doing
 *   <prefix>.sum     machine-readable run summary (what was run, what the
 *                    coprocessor counted, whether any check failed)
 *   <prefix>.ram     final 64K RAM dump
 *   <log>            the coprocessor's transaction log, I/T/Z lines (below)
 *
 * THE ONE RULE: with --no-zpalu this driver must reproduce an existing trace
 * byte for byte.  It does (md5 of .nodes against trace.c/trace_rdy.c on the
 * same image; see work/out/zpalu_report.txt).
 *
 * LOG FORMAT (plain text, one event per line, replayable by an RTL testbench
 * with $fscanf -- work/mac/tb_zpalu_replay.v does exactly that):
 *   I <pc_hex4> <opcode_hex2> <operand_hex2>   header before each instruction
 *   T <addr_hex4> <rw> <data_hex2>             rw 0 = write, 1 = read, in the
 *                                              order the coprocessor drives them
 *   Z <addr_hex4> <data_hex2>                  every zero-page byte that changed
 *
 * usage:
 *   ./trace_zpalu <image|-> <base> <cycles> <out_prefix> <dump_records> [options]
 *
 *     image         ROM image loaded at <base>; "-" = the built-in program below
 *     base          load address; if base+n < $FFFC the reset vector is set to
 *                   <base> (the same rule as trace.c)
 *     cycles        whole cycles to run = 2*cycles step() calls (as trace.c)
 *     dump_records  number of 216-byte records written to <prefix>.nodes
 *
 *   options (any order, after the five positional arguments):
 *     --no-zpalu           do not install the coprocessor (stock model)
 *     --hold-halves <n>    diagnostic: hold rdy low for n half cycles per
 *                          stolen bus cycle instead of one whole cycle (2)
 *     --rdy-mode <m>       diagnostic: 1 = the RTL's RDY_MODE=1 hold expression
 *                          (also hold during the operand cycle), which is what
 *                          the measurement in item 4 rules out
 *     --log <path>         write the I/T/Z log there
 *     --save-image <path>  write the 64K image that was loaded (so trace.c and
 *                          trace_rdy.c can be run on exactly the same RAM)
 *     --ram <path>         write the final RAM dump there (default <prefix>.ram)
 *
 * build (from work/):
 *   cc -O3 -I../src/perfect6502 -o /tmp/trace_zpalu trace_zpalu.c zpalu_c.c \
 *      ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
 *
 * THE BUILT-IN PROGRAM (27 bytes at $4000, escapes use the *RTL's* opcode map
 * -- $80 MOVZ / $44 ADDZ / $64 SUBZ, see the difference note in zpalu_c.c):
 *
 *   $4000  A9 55      LDA #$55
 *   $4002  85 20      STA $20          ZP[$20] = $55        (a cell the CPU sets up)
 *   $4004  A9 11      LDA #$11
 *   $4006  85 21      STA $21          ZP[$21] = $11
 *   $4008  04 30      LDZ  $30         D = $30              (0 stolen cycles)
 *   $400A  80 32      MOVZ $32         ZP[$30] <- ZP[$32] = $F0
 *   $400C  44 34      ADDZ $34         ZP[$30] += $20 -> $10  (carry out, ignored)
 *   $400E  64 36      SUBZ $36         ZP[$30] -= $30 -> $E0  (borrow, ignored)
 *   $4010  82 FF      INCW $FF         ZP16[$FF] = $20FF -> $2100   (address wrap
 *                                      $FF+1 = $00, carry through the high pass)
 *   $4012  89 E0      DECW $E0         ZP16[$E0] = $2000 -> $1FFF   (borrow through
 *                                      the high pass)
 *   $4014  C2 40      ADDW $40         ZP16[$30] = $02E0 + $0220 = $0500
 *   $4016  E2 42      SUBW $42         ZP16[$30] = $0500 - $0130 = $03D0
 *   $4018  4C 18 40   JMP $4018        halt loop (deterministic, 3 cycles)
 *
 * RAM: $EA NOP sled everywhere, the cells above seeded, the reset vector at
 * $FFFC.  The program does not branch on any coprocessor result, so the run is
 * deterministic with the coprocessor on *and* off -- which is what makes the
 * --no-zpalu md5 comparison meaningful.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"
#include "zpalu_c.h"

/* node numbers, copied as in work/trace_rdy.c (netlist_6502.h defines arrays
 * and cannot be included twice) */
#define N_RDY     89
#define N_CLK0  1171
#define N_RW    1156
#define N_SYNC   539
#define N_CP1    710
#define N_CLK1  1163
#define N_CLK2   421
#define N_NRDY   248

#define NNODES 1725
#define PROGBASE 0x4000

/* the eight instructions, see the header */
static const unsigned char PROG[] = {
    0xA9, 0x55,        /* LDA #$55          */
    0x85, 0x20,        /* STA $20           */
    0xA9, 0x11,        /* LDA #$11          */
    0x85, 0x21,        /* STA $21           */
    0x04, 0x30,        /* LDZ  $30          */
    0x80, 0x32,        /* MOVZ $32          */
    0x44, 0x34,        /* ADDZ $34          */
    0x64, 0x36,        /* SUBZ $36          */
    0x82, 0xFF,        /* INCW $FF          */
    0x89, 0xE0,        /* DECW $E0          */
    0xC2, 0x40,        /* ADDW $40          */
    0xE2, 0x42,        /* SUBW $42          */
    0x4C, 0x18, 0x40   /* JMP $4018         */
};

static void build_image(void)
{
    memset(memory, 0xEA, sizeof memory);              /* NOP sled */
    memcpy(memory + PROGBASE, PROG, sizeof PROG);

    /* zero-page cells the program works on */
    memory[0x20] = 0x00;                              /* set up by LDA/STA */
    memory[0x21] = 0x00;
    memory[0x30] = 0x00;  memory[0x31] = 0x02;        /* ZP16[$30] = $0200 (D) */
    memory[0x32] = 0xF0;                              /* MOVZ source */
    memory[0x34] = 0x20;                              /* ADDZ source */
    memory[0x36] = 0x30;                              /* SUBZ source */
    memory[0x40] = 0x20;  memory[0x41] = 0x02;        /* ADDW source = $0220 */
    memory[0x42] = 0x30;  memory[0x43] = 0x01;        /* SUBW source = $0130 */
    memory[0xFF] = 0xFF;  memory[0x00] = 0x20;        /* ZP16[$FF] = $20FF */
    memory[0xE0] = 0x00;  memory[0xE1] = 0x20;        /* ZP16[$E0] = $2000 */

    memory[0xFFFC] = PROGBASE & 0xFF;
    memory[0xFFFD] = PROGBASE >> 8;
}

static void dump_nodes(void *state, FILE *f)
{
    unsigned char buf[216];
    memset(buf, 0, sizeof buf);
    for (int i = 0; i < NNODES; i++)
        if (isNodeHigh(state, i)) buf[i >> 3] |= 1 << (i & 7);
    fwrite(buf, 1, sizeof buf, f);
}

int main(int argc, char **argv)
{
    if (argc < 6) {
        fprintf(stderr, "usage: %s <image|-> <base> <cycles> <out_prefix> <dump_records>"
                        " [--no-zpalu] [--hold-halves n] [--log path]"
                        " [--save-image path] [--ram path]\n", argv[0]);
        return 1;
    }
    const char *img        = argv[1];
    long        base       = strtol(argv[2], NULL, 0);
    long        ncyc       = atol(argv[3]);
    const char *prefix     = argv[4];
    long        nodesteps  = atol(argv[5]);

    int         enable     = 1;
    int         hold_halves = 0;
    int         rdy_mode   = 0;
    const char *logpath    = NULL;
    const char *savepath   = NULL;
    const char *rampath    = NULL;
    char        ramdef[512];

    for (int i = 6; i < argc; i++) {
        if (strcmp(argv[i], "--no-zpalu") == 0)            enable = 0;
        else if (strcmp(argv[i], "--hold-halves") == 0 && i + 1 < argc)
            hold_halves = (int)strtol(argv[++i], NULL, 0);
        else if (strcmp(argv[i], "--rdy-mode") == 0 && i + 1 < argc)
            rdy_mode = (int)strtol(argv[++i], NULL, 0);
        else if (strcmp(argv[i], "--log") == 0 && i + 1 < argc)
            logpath = argv[++i];
        else if (strcmp(argv[i], "--save-image") == 0 && i + 1 < argc)
            savepath = argv[++i];
        else if (strcmp(argv[i], "--ram") == 0 && i + 1 < argc)
            rampath = argv[++i];
        else {
            fprintf(stderr, "unknown option '%s'\n", argv[i]);
            return 1;
        }
    }
    if (!rampath) { snprintf(ramdef, sizeof ramdef, "%s.ram", prefix); rampath = ramdef; }

    /* ------------------------------------------------------------------ image */
    long nimg;
    if (strcmp(img, "-") == 0) {
        build_image();
        base = 0;
        nimg = 65536;
        fprintf(stderr, "built-in program at $%04X (%zu bytes of code)\n",
                PROGBASE, sizeof PROG);
    } else {
        /* the same fill as trace.c ($00) and the same reset-vector rule, so that
         * `trace_zpalu --no-zpalu <image>` is comparable with `trace <image>`
         * for any image, not just for a full 64K one.  (The built-in program
         * above uses an $EA sled instead; both are stated here because the two
         * paths cannot be compared byte for byte without noticing.) */
        memset(memory, 0x00, sizeof memory);
        FILE *fi = fopen(img, "rb");
        if (!fi) { perror(img); return 1; }
        nimg = (long)fread(memory + base, 1, 65536 - base, fi);
        fclose(fi);
        fprintf(stderr, "loaded %ld bytes at $%04lX\n", nimg, base);
        if (base + nimg < 0xFFFC) {
            memory[0xFFFC] = base & 0xFF;
            memory[0xFFFD] = (base >> 8) & 0xFF;
        }
    }
    if (savepath) {
        FILE *fs = fopen(savepath, "wb");
        if (!fs) { perror(savepath); return 1; }
        fwrite(memory, 1, 65536, fs);
        fclose(fs);
        fprintf(stderr, "image written to %s\n", savepath);
    }

    static unsigned char zp_before[256];
    memcpy(zp_before, memory, sizeof zp_before);

    /* ------------------------------------------------------------------- chip */
    void *state = initAndResetChip();
    if (enable) {
        zpalu_install();
        if (hold_halves > 0) zpalu_set_hold_override(hold_halves);
        if (rdy_mode != 0) zpalu_set_rdy_mode(rdy_mode);
        fprintf(stderr, "zpalu: installed%s\n",
                hold_halves > 0 ? " (hold override active)" : "");
    } else {
        fprintf(stderr, "zpalu: not installed (stock model)\n");
    }
    if (logpath) {
        if (zpalu_log_open(logpath) != 0) { perror(logpath); return 1; }
        fprintf(stderr, "zpalu: transaction log %s\n", logpath);
    }

    char fn[512];
    FILE *fa, *fio, *fnd;
    snprintf(fn, sizeof fn, "%s.arch",  prefix); fa  = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.io",    prefix); fio = fopen(fn, "w");
    snprintf(fn, sizeof fn, "%s.nodes", prefix); fnd = nodesteps ? fopen(fn, "wb") : NULL;
    if (!fa || !fio || (nodesteps && !fnd)) { perror("open"); return 1; }

    fprintf(fio, "half,clk_before,clk_after,mem,ab,db,rw,sync,pc,ir,rdy,cp1,clk1,clk2,notrdy,"
                 "stalled,rdy_before,zst,steal\n");

    long ndump = 0;
    if (fnd) { dump_nodes(state, fnd); ndump++; }

    for (long s = 0; s < 2 * ncyc; s++) {
        int clk_before = isNodeHigh(state, N_CLK0);
        int rdy_before = isNodeHigh(state, N_RDY);
        step(state);
        int clk_after = isNodeHigh(state, N_CLK0);

        if (fnd && ndump < nodesteps) { dump_nodes(state, fnd); ndump++; }

        fprintf(fio, "%ld,%d,%d,%d,%04X,%02X,%d,%d,%04X,%02X,%d,%d,%d,%d,%d,%d,%d,%d,%d\n",
                s, clk_before, clk_after, !clk_before,
                readAddressBus(state), readDataBus(state), readRW(state),
                isNodeHigh(state, N_SYNC), readPC(state), readIR(state),
                isNodeHigh(state, N_RDY),
                isNodeHigh(state, N_CP1), isNodeHigh(state, N_CLK1),
                isNodeHigh(state, N_CLK2), isNodeHigh(state, N_NRDY),
                (!rdy_before ? 1 : 0),
                rdy_before,
                enable ? zpalu_state() : 0,
                enable ? zpalu_bus_req() : 0);

        if (s & 1)   /* the same row trace.c writes */
            fprintf(fa, "%ld %04X %02X %02X %02X %02X %02X %02X %04X %02X %d\n",
                    cycle, readPC(state), readA(state), readX(state), readY(state),
                    readSP(state), readP(state), readIR(state),
                    readAddressBus(state), readDataBus(state), readRW(state));
    }
    fclose(fa); fclose(fio);
    if (fnd) fclose(fnd);

    /* -------------------------------------------------- Z lines, RAM, summary */
    zpalu_log_zpage(zp_before, memory);
    zpalu_log_close();

    FILE *fr = fopen(rampath, "w");
    if (!fr) { perror(rampath); return 1; }
    fprintf(fr, "# 64K RAM after %ld cycles, 16 bytes per line\n", cycle);
    for (int a = 0; a < 65536; a += 16) {
        fprintf(fr, "%04X ", a);
        for (int b = 0; b < 16; b++) fprintf(fr, " %02X", memory[a + b]);
        fputc('\n', fr);
    }
    fclose(fr);

    const zpalu_stats *st = zpalu_stats_get();
    snprintf(fn, sizeof fn, "%s.sum", prefix);
    FILE *fs = fopen(fn, "w");
    if (fs) {
        fprintf(fs, "image=%s\nbase=%ld\ncycles=%ld\nhalves=%ld\nrecords=%ld\n"
                    "zpalu=%s\nhold_halves_override=%d\nrdy_mode=%d\nlog=%s\n"
                    "half_cycles_hooked=%lu\nhold_halves=%lu\nstalls=%lu\n"
                    "frozen_cpu_cycles=%lu\ncpu_moved_in_steal=%lu\n"
                    "dummy_read_ok=%lu\ndummy_read_bad=%lu\ndptr=%02X\n",
                img, base, ncyc, 2 * ncyc, ndump,
                enable ? "on" : "off", hold_halves, rdy_mode, logpath ? logpath : "-",
                st->half_cycles, st->hold_halves, st->stalls,
                st->frozen_cpu_cycles, st->cpu_moved_in_steal,
                st->dummy_ok, st->dummy_bad, st->dptr);
        for (int o = 0; o < 8; o++)
            fprintf(fs, "op_%s_instr=%lu\nop_%s_stolen=%lu\n",
                    zpalu_mnemonic(o), st->instr[o], zpalu_mnemonic(o), st->stolen[o]);
        fprintf(fs, "mem_00=%02X\nmem_20=%02X\nmem_21=%02X\nmem_30=%02X\nmem_31=%02X\n"
                    "mem_E0=%02X\nmem_E1=%02X\nmem_FF=%02X\n",
                memory[0x00], memory[0x20], memory[0x21], memory[0x30], memory[0x31],
                memory[0xE0], memory[0xE1], memory[0xFF]);
        fclose(fs);
    }

    fprintf(stderr, "done: %ld halves, %ld records, $0030=%02X $0031=%02X, "
                    "hold=%lu halves, cpu_moved_in_steal=%lu, dummy_bad=%lu\n",
            cycle, ndump, memory[0x30], memory[0x31],
            st->hold_halves, st->cpu_moved_in_steal, st->dummy_bad);
    return 0;
}
