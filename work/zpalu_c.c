/* zpalu_c.c -- the zero-page ALU coprocessor of work/mac/nl6502_zpalu.v as a C
 * state machine, plugged into the perfect6502 netlist model's half-cycle loop.
 *
 * WHAT MATCHES THE RTL, LINE BY LINE
 *   * the opcode map                  -> decode()            == the RTL's decode()
 *   * the 8 states and their sequence -> advance()           == ST_IDLE/ST_OPND/ST_S1..ST_S6
 *   * the micro-control table         -> micro()             == the RTL's always @* block
 *   * one 9-bit adder, two byte passes for the *W ops, the registered carry
 *     between them                    -> asum9()/acout_of() == the RTL's asum/acout
 *   * bus address / R/W / write data  -> bus_ab(), c->bwr, wdata()
 *   * the transaction order per opcode (S1..SN) is the RTL's order, so the
 *     T lines of the log are the RTL's bus transactions in the RTL's order
 *
 * WHAT DELIBERATELY DIFFERS FROM THE RTL (all three are reported in
 * work/out/zpalu_report.txt; nothing here is a "fix" of the RTL)
 *   1. THE OPCODE MAP.  The RTL decodes $04 LDZ, $80 MOVZ, $44 ADDZ, $64 SUBZ,
 *      $82 INCW, $89 DECW, $C2 ADDW, $E2 SUBW.  SPEC.md §9.9.3 says
 *      $44 MOVZ / $64 ADDZ / $80 SUBZ.  This model follows the *RTL*.
 *   2. THE DUMMY READ.  $04/$44/$64 are real "NOP zp" opcodes on this netlist:
 *      they read ZP[operand] in a third bus cycle (work/out/opcode_bus_report.txt).
 *      The RTL starts stealing in that cycle (RDY_MODE=0), i.e. that read is
 *      swallowed by the stall.  Here the CPU is allowed to finish its own
 *      cycles first -- fetch, operand fetch, dummy read -- and the block only
 *      then pulls RDY low.  That costs $04/$44/$64 one cycle, and it is what
 *      `dummy_wait` (one bit, no extra state) implements.
 *   3. RDY IS RDY_MODE = 0.  hold = is_step, exactly `is_step || ((RDY_MODE != 0)
 *      && ...)`, with the RDY_MODE term dropped because the measured RDY
 *      semantics (SPEC §9.9.1) are the "freeze the cycle you are in" reading,
 *      under which RDY_MODE=1 would freeze the operand fetch and the block would
 *      latch the *opcode* as the operand.  Measured again here, see the report.
 *
 * THE STALL PROTOCOL, IN HALF CYCLES (measured, not assumed)
 *   A bus cycle is two halves: phi1 (clk0 1->0, no access) and phi2 (clk0 0->1,
 *   perfect6502.c calls handleMemory()).  hold is combinational from `state`,
 *   which changes at the phi2 edge, so a hold that is high during cycle C has
 *   been visible since the phi1 of C -- and SPEC §9.9.1 measures the effect at
 *   exactly that boundary: the cycle in progress is not started, the CPU keeps
 *   re-presenting the previous (address, R/W) pair, once per phi2, until RDY is
 *   released.  So one stolen bus cycle = RDY low for 2 half cycles.  The block
 *   therefore enters ST_S1 at the end of the CPU's last own cycle, drives node
 *   89 low before the next phi1, and raises it again at the end of the last
 *   steal cycle's phi2.  zpalu_set_hold_override() shortens/lengthens that
 *   window so the driver can measure what happens when it is not 2.
 *
 * build (from work/):
 *   cc -O3 -I../src/perfect6502 -c -o /tmp/zpalu_c.o zpalu_c.c
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "types.h"
#include "netlist_sim.h"
#include "perfect6502.h"
#include "zpalu_c.h"

/* Node numbers, copied the same way work/trace_rdy.c copies them:
 * netlist_6502.h *defines* arrays, so it cannot be included in a second
 * translation unit without duplicate symbols.
 *   rdy  = 89    src/perfect6502/netlist_6502.h (pad, node_is_pullup = 1)
 *   sync = 539   work/gen/name_table.csv ("sync_", commented out in the .h)
 */
#define N_RDY    89
#define N_SYNC  539

/* ---------------------------------------------------------------- opcodes */
enum { OP_LDZ = 0, OP_MOVZ, OP_ADDZ, OP_SUBZ, OP_INCW, OP_DECW, OP_ADDW, OP_SUBW };
#define NOPCODES 8

static const char *const MNEMONIC[NOPCODES] = {
    "LDZ", "MOVZ", "ADDZ", "SUBZ", "INCW", "DECW", "ADDW", "SUBW"
};

/* ---------------------------------------------------------------- states */
enum { ST_IDLE = 0, ST_OPND, ST_S1, ST_S2, ST_S3, ST_S4, ST_S5, ST_S6 };

/* ------------------------------------------------------------- datapath selects */
enum { AX_ALO = 0, AX_AHI, AX_BLO, AX_BHI };
enum { BX_ALO = 0, BX_AHI, BX_BLO, BX_BHI, BX_ONE, BX_ZER };
enum { CI_0 = 0, CI_1, CI_C, CI_NC };
enum { ASEL_ZP = 0, ASEL_ZP1, ASEL_D, ASEL_D1 };

typedef struct {
    int asel, bwr, ld_blo, ld_bhi, ld_alo, ld_ahi;
    int axsel, bxsel, cisel, asub, wbypass, cld;
} uctl;

/* ------------------------------------------------------------------ block */
typedef struct {
    /* registers -- exactly the RTL's 55 flops minus the ones the SoC owns */
    int state;
    int op;
    unsigned char dptr;             /* D     */
    unsigned char zptr;             /* zp    */
    unsigned char blo, bhi;         /* ZP[zp], ZP[zp+1]       */
    unsigned char alo, ahi;         /* ZP[D],  ZP[D+1]        */
    int cbit;                       /* carry / borrow between the two passes */

    /* C-only, see note 2 above: one bit that says "the CPU's dummy read of a
     * `NOP zp` escape has not happened yet".  The RTL has no equivalent. */
    int dummy_wait;

    /* glue bookkeeping */
    unsigned int  fetch_ab;         /* address of the escape opcode (for the log) */
    unsigned char operand;          /* operand byte of the current instruction */
    unsigned int  frozen_ab;        /* the CPU's last own bus cycle: it must keep
                                     * presenting exactly this while we own the bus */
    int           frozen_rw;
    int           got_operand;
} zpalu_t;

static zpalu_t g_blk;
static int     g_installed;
static int     g_hold_override;     /* halves per stolen cycle, 0 = model */
static int     g_rdy_mode;          /* 0 = measured semantics (default), 1 = RTL RDY_MODE=1 */
static int     g_ovl_left;
static int     g_ovl_arm;
static int     g_bus_req_now;       /* block owns the bus in the current cycle */
static FILE   *g_log;
static zpalu_stats g_stat;

/* ====================================================================== */
/* RTL: decode()                                                          */
/* ====================================================================== */
int zpalu_op_index(unsigned char opcode)
{
    switch (opcode) {
    case 0x04: return OP_LDZ;
    case 0x80: return OP_MOVZ;
    case 0x44: return OP_ADDZ;
    case 0x64: return OP_SUBZ;
    case 0x82: return OP_INCW;
    case 0x89: return OP_DECW;
    case 0xC2: return OP_ADDW;
    case 0xE2: return OP_SUBW;
    default:   return -1;
    }
}

static unsigned char opcode_of(int op)
{
    static const unsigned char map[NOPCODES] = {
        0x04, 0x80, 0x44, 0x64, 0x82, 0x89, 0xC2, 0xE2
    };
    return map[op];
}

const char *zpalu_mnemonic(int op_index)
{
    if (op_index < 0 || op_index >= NOPCODES) return "?";
    return MNEMONIC[op_index];
}

/* ====================================================================== */
/* RTL: last_state()  -- the last micro-step of an opcode                 */
/* ====================================================================== */
static int last_state(int op)
{
    switch (op) {
    case OP_MOVZ:            return ST_S2;
    case OP_ADDZ: case OP_SUBZ: return ST_S3;
    case OP_INCW: case OP_DECW: return ST_S4;
    default:                 return ST_S6;      /* ADDW / SUBW (and LDZ: unused) */
    }
}

static int n_steps(int op) { return last_state(op) - ST_S1 + 1; }

/* The three opcodes that are a real "NOP zp" on this netlist and therefore
 * spend a third bus cycle reading ZP[operand] -- measured, see
 * work/out/opcode_bus_report.txt: $04/$44/$64 = 3 bus cycles, the other five
 * = 2.  This is the C-only `dummy_wait` decision (note 2 in the header). */
static int is_nop_zp(int op)
{
    return op == OP_LDZ || op == OP_ADDZ || op == OP_SUBZ;
}

/* ====================================================================== */
/* RTL: the `always @*` micro-control block                               */
/* ====================================================================== */
static void micro(int state, int op, uctl *c)
{
    memset(c, 0, sizeof *c);
    c->asel = ASEL_ZP;
    c->bwr = 0;
    c->axsel = AX_ALO;
    c->bxsel = BX_ZER;
    c->cisel = CI_0;

    switch (state) {
    case ST_S1:                                    /* read ZP[zp] -> blo */
        c->asel = ASEL_ZP;
        c->bwr = 0;
        c->ld_blo = 1;
        break;
    case ST_S2:
        switch (op) {
        case OP_MOVZ:                              /* write ZP[D] = blo */
            c->asel = ASEL_D;  c->bwr = 1;  c->wbypass = 1;
            break;
        case OP_ADDZ: case OP_SUBZ:                /* read ZP[D] -> alo */
            c->asel = ASEL_D;  c->bwr = 0;  c->ld_alo = 1;
            break;
        default:                                   /* read ZP[zp+1] -> bhi */
            c->asel = ASEL_ZP1; c->bwr = 0; c->ld_bhi = 1;
            break;
        }
        break;
    case ST_S3:
        switch (op) {
        case OP_ADDZ:                              /* write ZP[D] = alo + blo */
            c->asel = ASEL_D; c->bwr = 1;
            c->axsel = AX_ALO; c->bxsel = BX_BLO; c->asub = 0; c->cisel = CI_0;
            break;
        case OP_SUBZ:                              /* write ZP[D] = alo - blo */
            c->asel = ASEL_D; c->bwr = 1;
            c->axsel = AX_ALO; c->bxsel = BX_BLO; c->asub = 1; c->cisel = CI_1;
            break;
        case OP_INCW:                              /* write ZP[zp] = blo + 1 */
            c->asel = ASEL_ZP; c->bwr = 1; c->cld = 1;
            c->axsel = AX_BLO; c->bxsel = BX_ONE; c->asub = 0; c->cisel = CI_0;
            break;
        case OP_DECW:                              /* write ZP[zp] = blo - 1 */
            c->asel = ASEL_ZP; c->bwr = 1; c->cld = 1;
            c->axsel = AX_BLO; c->bxsel = BX_ONE; c->asub = 1; c->cisel = CI_1;
            break;
        default:                                   /* ADDW/SUBW: read ZP[D] -> alo */
            c->asel = ASEL_D; c->bwr = 0; c->ld_alo = 1;
            break;
        }
        break;
    case ST_S4:
        switch (op) {
        case OP_INCW:                              /* write ZP[zp+1] = bhi + carry */
            c->asel = ASEL_ZP1; c->bwr = 1;
            c->axsel = AX_BHI; c->bxsel = BX_ZER; c->asub = 0; c->cisel = CI_C;
            break;
        case OP_DECW:                              /* write ZP[zp+1] = bhi - borrow */
            c->asel = ASEL_ZP1; c->bwr = 1;
            c->axsel = AX_BHI; c->bxsel = BX_ZER; c->asub = 1; c->cisel = CI_NC;
            break;
        default:                                   /* ADDW/SUBW: read ZP[D+1] -> ahi */
            c->asel = ASEL_D1; c->bwr = 0; c->ld_ahi = 1;
            break;
        }
        break;
    case ST_S5:                                    /* ADDW/SUBW: write ZP[D] */
        c->asel = ASEL_D; c->bwr = 1; c->cld = 1;
        c->axsel = AX_ALO; c->bxsel = BX_BLO;
        c->asub = (op == OP_SUBW);
        c->cisel = (op == OP_SUBW) ? CI_1 : CI_0;
        break;
    case ST_S6:                                    /* ADDW/SUBW: write ZP[D+1] */
        c->asel = ASEL_D1; c->bwr = 1;
        c->axsel = AX_AHI; c->bxsel = BX_BHI;
        c->asub = (op == OP_SUBW);
        c->cisel = (op == OP_SUBW) ? CI_NC : CI_C;
        break;
    default:                                       /* ST_IDLE / ST_OPND */
        c->asel = ASEL_ZP;
        c->bwr = 0;
        break;
    }
}

/* ====================================================================== */
/* RTL: the 9-bit adder and the write-data muxes                          */
/* ====================================================================== */
static int ax_of(const zpalu_t *z, int sel)
{
    switch (sel) {
    case AX_AHI: return z->ahi;
    case AX_BLO: return z->blo;
    case AX_BHI: return z->bhi;
    default:     return z->alo;
    }
}

static int bx_of(const zpalu_t *z, int sel)
{
    switch (sel) {
    case AX_AHI: return z->ahi;
    case AX_BLO: return z->blo;
    case AX_BHI: return z->bhi;
    case BX_ONE: return 0x01;
    case BX_ZER: return 0x00;
    default:     return z->alo;
    }
}

static int acin_of(const zpalu_t *z, int cisel)
{
    switch (cisel) {
    case CI_1:  return 1;
    case CI_C:  return z->cbit;
    case CI_NC: return !z->cbit;
    default:    return 0;
    }
}

/* {1'b0,ax} + {1'b0,(asub ? ~bx : bx)} + {8'b0,acin} -- 9 bits, as in the RTL */
static int asum9(const zpalu_t *z, const uctl *c)
{
    int ax = ax_of(z, c->axsel);
    int bx = bx_of(z, c->bxsel);
    int b  = c->asub ? (bx ^ 0xFF) : bx;
    return (ax + b + acin_of(z, c->cisel)) & 0x1FF;
}

static int acout_of(const zpalu_t *z, const uctl *c)
{
    int carry = (asum9(z, c) >> 8) & 1;
    return c->asub ? (carry ^ 1) : carry;
}

static unsigned char wdata_of(const zpalu_t *z, const uctl *c)
{
    return (unsigned char)(c->wbypass ? z->blo : (asum9(z, c) & 0xFF));
}

/* RTL: bus_ab -- 8-bit zero-page arithmetic, so $FF+1 = $00 is intended */
static unsigned int bus_ab_of(const zpalu_t *z, const uctl *c)
{
    unsigned char zp1 = (unsigned char)(z->zptr + 1);
    unsigned char dp1 = (unsigned char)(z->dptr + 1);
    switch (c->asel) {
    case ASEL_ZP1: return zp1;
    case ASEL_D:   return z->dptr;
    case ASEL_D1:  return dp1;
    default:       return z->zptr;
    }
}

/* ====================================================================== */
/* logging                                                                */
/* ====================================================================== */
int zpalu_log_open(const char *path)
{
    zpalu_log_close();
    g_log = fopen(path, "w");
    return g_log ? 0 : -1;
}

void zpalu_log_close(void)
{
    if (g_log) { fclose(g_log); g_log = NULL; }
}

static void log_T(unsigned int ab, int rw, unsigned char d)
{
    if (g_log) fprintf(g_log, "T %04X %d %02X\n", ab, rw, d);
}

void zpalu_log_zpage(const unsigned char *before, const unsigned char *after)
{
    int a;
    if (!g_log) return;
    for (a = 0; a < 256; a++)
        if (before[a] != after[a])
            fprintf(g_log, "Z %04X %02X\n", a, after[a]);
}

/* ====================================================================== */
/* RTL: the sequencer,  always @(posedge clk)                             */
/* One call = one bus cycle, sampled at its phi2 edge -- the edge at which */
/* perfect6502.c performs the memory access, so `din` really is the byte   */
/* of *this* cycle (the RTL's A1/A2 assumption, measured here: SYNC goes   */
/* high in the phi1 half, the opcode byte only appears in phi2).           */
/* ====================================================================== */
static void advance(unsigned int ab, int din, int rw, int sync)
{
    zpalu_t *z = &g_blk;
    uctl c;
    int old_state = z->state;
    int bdi = -1;

    micro(old_state, z->op, &c);

    /* ---- the bus cycle this state emits, before any register moves ---- */
    if (old_state >= ST_S1) {
        unsigned int badr = bus_ab_of(z, &c);
        if (c.bwr) {
            unsigned char d = wdata_of(z, &c);
            memory[badr] = d;
            log_T(badr, 0, d);
            g_stat.stolen[z->op]++;
        } else {
            bdi = memory[badr];
            log_T(badr, 1, (unsigned char)bdi);
            g_stat.stolen[z->op]++;
        }
    }

    /* ---- the registers ---- */
    if (old_state == ST_IDLE) {
        int op = zpalu_op_index((unsigned char)din);
        if (sync && rw && op >= 0) {              /* fetch_hit */
            z->op = op;
            z->state = ST_OPND;
            z->fetch_ab = ab;                     /* the opcode's own address */
            z->got_operand = 0;
            z->dummy_wait = 0;
            g_stat.instr[op]++;
        }
    } else if (old_state == ST_OPND) {
        if (!z->dummy_wait) {
            z->zptr = (unsigned char)din;
            if (z->op == OP_LDZ) z->dptr = (unsigned char)din;
            z->operand = (unsigned char)din;
            if (!z->got_operand) {
                z->got_operand = 1;
                if (g_log)
                    fprintf(g_log, "I %04X %02X %02X\n",
                            z->fetch_ab, opcode_of(z->op), z->operand);
            }
            if (is_nop_zp(z->op)) {
                z->dummy_wait = 1;                /* wait for the CPU's own read */
            } else {
                z->state = (z->op == OP_LDZ) ? ST_IDLE : ST_S1;
                z->frozen_ab = ab;  z->frozen_rw = rw;  /* last CPU-owned cycle */
            }
        } else {
            z->dummy_wait = 0;                    /* the dummy read has happened */
            z->state = (z->op == OP_LDZ) ? ST_IDLE : ST_S1;
            z->frozen_ab = ab;  z->frozen_rw = rw;
        }
    } else {                                      /* ST_S1 .. ST_S6 */
        if (c.ld_blo) z->blo = (unsigned char)bdi;
        if (c.ld_bhi) z->bhi = (unsigned char)bdi;
        if (c.ld_alo) z->alo = (unsigned char)bdi;
        if (c.ld_ahi) z->ahi = (unsigned char)bdi;
        if (c.cld)    z->cbit = acout_of(z, &c);
        z->state = (old_state == last_state(z->op)) ? ST_IDLE : old_state + 1;
    }

    /* arm the diagnostic hold override (see the hook, where it is counted in
     * half cycles -- `hold` itself is a whole-cycle signal) */
    if (old_state == ST_OPND && z->state == ST_S1) {
        g_ovl_arm = n_steps(z->op);
        g_stat.stalls++;
    }
}

/* ====================================================================== */
/* RTL: assign hold = is_step (RDY_MODE = 0), plus the diagnostic override */
/* ====================================================================== */
static int hold_wanted(void)
{
    if (g_hold_override > 0) return g_ovl_left > 0;
    /* the RTL's `hold = is_step || ((RDY_MODE != 0) && (state == ST_OPND) && ...)`
     * with RDY_MODE = 0 (the measured semantics) or 1 (the RTL's default, shown
     * broken by work/trace_zpalu.c --rdy-mode 1) */
    if (g_rdy_mode != 0 && g_blk.state == ST_OPND && g_blk.op != OP_LDZ) return 1;
    return g_blk.state >= ST_S1;
}

static void apply_rdy(state_t *state)
{
    int want = hold_wanted() ? 0 : 1;
    int cur  = isNodeHigh(state, N_RDY) ? 1 : 0;
    if (want != cur) setNode(state, N_RDY, want);
}

/* ====================================================================== */
/* the half-cycle hook perfect6502.c calls                                */
/* ====================================================================== */
static void zpalu_hook(state_t *state, int old_clk)
{
    zpalu_t *z = &g_blk;
    unsigned int ab = readAddressBus(state);
    int rw = readRW(state) ? 1 : 0;
    int sync = isNodeHigh(state, N_SYNC) ? 1 : 0;
    int rdy_before = isNodeHigh(state, N_RDY) ? 1 : 0;

    g_stat.half_cycles++;
    if (!rdy_before) g_stat.hold_halves++;
    if (!rdy_before) g_stat.frozen_cpu_cycles += (old_clk ? 0 : 1);

    /* the state that is in force during this whole cycle, before it advances */
    g_bus_req_now = (z->state >= ST_S1);

    if (old_clk == 0) {                            /* phi2: the access half */
        int din = readDataBus(state);

        /* --- is the CPU really standing still while the block owns the bus? ---
         * While the block owns the bus the CPU must present its last own cycle,
         * unchanged, at every phi2.  Anything else means RDY was released too
         * early -- the CPU ran ahead of the peripheral. */
        if (z->state >= ST_S1 && (ab != z->frozen_ab || rw != z->frozen_rw))
            g_stat.cpu_moved_in_steal++;

        /* --- the CPU's own third cycle of a `NOP zp` escape: check, do not
         *     assume, that it is a read of ZP[operand] with SYNC low --- */
        if (z->state == ST_OPND && z->dummy_wait) {
            if (rw && !sync && ab == (unsigned int)z->zptr) g_stat.dummy_ok++;
            else                                            g_stat.dummy_bad++;
        }

        advance(ab, din, rw, sync);
    }

    if (g_hold_override > 0) {           /* diagnostic: count in half cycles */
        if (g_ovl_arm) { g_ovl_left = g_hold_override * g_ovl_arm; g_ovl_arm = 0; }
        else if (g_ovl_left > 0) g_ovl_left--;
    }

    apply_rdy(state);
}

/* ====================================================================== */
/* API                                                                    */
/* ====================================================================== */
void zpalu_reset(void)
{
    memset(&g_blk, 0, sizeof g_blk);
    g_blk.state = ST_IDLE;
    g_blk.op = OP_LDZ;
    g_ovl_left = 0;
    g_ovl_arm = 0;
    g_bus_req_now = 0;
    zpalu_stats_reset();
}

void zpalu_install(void)
{
    if (g_installed) return;
    zpalu_reset();
    peripheral_half_hook = zpalu_hook;
    g_installed = 1;
}

void zpalu_uninstall(void)
{
    if (peripheral_half_hook == zpalu_hook) peripheral_half_hook = NULL;
    g_installed = 0;
}

void zpalu_set_rdy_mode(int mode)
{
    g_rdy_mode = mode;
}

void zpalu_set_hold_override(int halves_per_stolen_cycle)
{
    g_hold_override = halves_per_stolen_cycle;
    g_ovl_left = 0;
    g_ovl_arm = 0;
}

const zpalu_stats *zpalu_stats_get(void)
{
    g_stat.state = g_blk.state;
    g_stat.op = g_blk.op;
    g_stat.dptr = g_blk.dptr;
    return &g_stat;
}

void zpalu_stats_reset(void)
{
    memset(&g_stat, 0, sizeof g_stat);
}

int zpalu_state(void)    { return g_blk.state; }
int zpalu_bus_req(void)  { return g_bus_req_now; }
