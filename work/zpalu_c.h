/* zpalu_c.h -- the zero-page ALU coprocessor as a C state machine inside the
 * perfect6502 reference model.
 *
 * This is the C counterpart of work/mac/nl6502_zpalu.v.  It is a *peripheral*
 * in the memory path, not part of the CPU: it watches the CPU's bus, decodes the
 * eight escape opcodes, pulls the CPU's RDY pin (node 89) low, performs its own
 * memory transactions on the same `memory[]` array that perfect6502.c's
 * handleMemory() uses, and releases RDY again.
 *
 * Why it has to live in the reference at all: SPEC.md §9.9.5 item 0.  The L2
 * model replays the program counter and the instruction length, so a trace of a
 * program that executes the escape opcodes is only self-consistent if the same
 * peripheral that changes their length is present in the model that produced it.
 *
 * Wiring: perfect6502.c calls the optional `peripheral_half_hook` once per
 * half cycle (after the clock edge and after handleMemory()).  With the hook
 * left at NULL -- the default, and what trace.c / trace_rdy.c / opcode_bus.c
 * get -- the model is stock and its traces are byte-identical (see
 * work/out/zpalu_report.txt for the md5 evidence).
 *
 * usage:
 *      zpalu_reset();                  // clears D/state, like the RTL's rst
 *      zpalu_install();                // hooks into perfect6502's step()
 *      ... run ...
 *      zpalu_uninstall();
 *
 * build: the peripheral is a separate translation unit so a program that does
 * not use it does not even link it.
 */
#ifndef ZPALU_C_H
#define ZPALU_C_H

/* ---- installer ---------------------------------------------------------- */
void zpalu_install(void);
void zpalu_uninstall(void);
void zpalu_reset(void);

/* ---- transaction log ---------------------------------------------------- */
/* Format (plain text, one event per line, replayable by an RTL testbench with
 * $fscanf):
 *   I <pc_hex4> <opcode_hex2> <operand_hex2>   header before each instruction
 *   T <addr_hex4> <rw> <data_hex2>             rw 0 = write, 1 = read, in the
 *                                              order the coprocessor drives them
 *   Z <addr_hex4> <data_hex2>                  every changed zero-page byte
 * zpalu_log_open()/zpalu_log_close() bracket the run; the Z lines are written by
 * zpalu_log_zpage() (the driver has the before/after snapshots). */
int  zpalu_log_open(const char *path);
void zpalu_log_close(void);
void zpalu_log_zpage(const unsigned char *before, const unsigned char *after);

/* ---- the stall-length experiment ---------------------------------------- */
/* 0 (default) = the model: RDY is low for exactly one whole CPU cycle per
 * stolen bus cycle (hold = is_step, the RTL's RDY_MODE = 0 expression).
 * n > 0 = diagnostic override: RDY is low for n half cycles per stolen bus
 * cycle instead.  Used by work/trace_zpalu.c to *measure* that 2 is the
 * minimum; never used by the golden trace. */
void zpalu_set_hold_override(int halves_per_stolen_cycle);

/* Diagnostic: 0 (default) = the measured RDY semantics, i.e. the RTL's
 * RDY_MODE = 0 (hold only during the steal cycles).  1 = the RTL's RDY_MODE = 1
 * expression, which also holds during the operand cycle; used to *show* why
 * that value cannot be the right one on this chip (work/trace_zpalu.c
 * --rdy-mode 1).  Never used by the golden trace. */
void zpalu_set_rdy_mode(int mode);

/* ---- observation -------------------------------------------------------- */
typedef struct {
    unsigned long half_cycles;        /* half cycles the hook has seen */
    unsigned long instr[8];           /* escapes decoded, per opcode */
    unsigned long stolen[8];          /* stolen bus cycles, per opcode */
    unsigned long hold_halves;        /* halves with RDY low */
    unsigned long stalls;             /* instructions that stalled the CPU */
    unsigned long frozen_cpu_cycles;  /* phi2 accesses the CPU re-presented */
    unsigned long cpu_moved_in_steal; /* MUST be 0: CPU advanced while the block
                                       * owned the bus (i.e. RDY was too short) */
    unsigned long dummy_ok;           /* the CPU's own `NOP zp` dummy read seen  */
    unsigned long dummy_bad;          /* ... but not where the opcode table says */
    int state;                        /* 0 = idle, else ST_* of the RTL */
    int op;
    unsigned char dptr;
} zpalu_stats;

const zpalu_stats *zpalu_stats_get(void);
void zpalu_stats_reset(void);

/* 0..7 index into the tables, -1 if the byte is not an escape opcode */
int   zpalu_op_index(unsigned char opcode);
const char *zpalu_mnemonic(int op_index);

/* state after the half cycle that just finished, and whether the block owned
 * the bus in it -- for the driver's .io log */
int zpalu_state(void);
int zpalu_bus_req(void);

#endif
