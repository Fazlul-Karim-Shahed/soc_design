# =====================================================================
# RV32I extreme corner-case test (self-checking)
# Supported: ADDI SLTI SLTIU XORI ORI ANDI SLLI SRLI SRAI
#            ADD SUB SLL SLT SLTU XOR SRL SRA OR AND  + LW SW
#
# Register convention (only x0..x19 used, so a 20-reg dump is enough):
#   x16 = temp (xor result)    x17 = temp (expected value)
#   x18 = per-section error    x19 = global error (OR of all sections)
#   x15 = section E error, x14 = section F error, x13 = section G error (kept for debug)
#   x18 at the very end = section H (JAL) error
# Check pattern:  xor x16, result, expected ; or x18, x18, x16
#   -> x18 stays 0 only if every check passed (X also shows up as X)
# Section error words: Mem[0]=A  Mem[4]=B  Mem[8]=C  Mem[12]=D
# Memory scratch words: Mem[16] Mem[20] Mem[24] Mem[28]
# Section G also uses Mem[32,64,128,256,512,1016,1020]
#
# PASS  =>  x19 == 0, x18 == 0, x15 == 0, x14 == 0, x13 == 0, x17 == 0x7FF (reached end)
# Program ends with 'jal x0, 0' (self-loop halt).
# NOTE: Section H compares JAL link values with absolute addresses (PC+4).
#       Those constants depend on this exact file layout; if you insert code
#       above section H, regenerate them (see rv32i_asm_sim.py / labels).
# =====================================================================

# ---------------- Prologue ----------------
addi x19, x0, 0
addi x18, x0, 0

# =====================================================================
# SECTION A : I-type immediate extremes, sign extension, wrap-around
# =====================================================================
addi x1,  x0, 2047          # 0x000007FF  max positive imm
addi x2,  x0, -2048         # 0xFFFFF800  min imm (sign-extended)
addi x3,  x2, -1            # 0xFFFFF7FF
addi x4,  x1, 1             # 0x00000800  no false sign-extension
addi x5,  x0, -1            # 0xFFFFFFFF
addi x6,  x5, 1             # 0x00000000  wrap to zero
xori x7,  x5, -1            # 0x00000000  (-1 ^ -1)
xori x8,  x1, -1            # 0xFFFFF800  (NOT 0x7FF)
andi x9,  x5, -2048         # 0xFFFFF800  imm must be sign-extended
ori  x10, x1, -2048         # 0xFFFFFFFF
andi x11, x2, 2047          # 0x00000000
# ---- checks A ----
addi x17, x0, 1024
addi x17, x17, 1023         # 0x7FF
xor  x16, x1, x17
or   x18, x18, x16
addi x17, x0, -1
slli x17, x17, 11           # 0xFFFFF800
xor  x16, x2, x17
or   x18, x18, x16
addi x17, x17, -1           # 0xFFFFF7FF
xor  x16, x3, x17
or   x18, x18, x16
addi x17, x0, 1
slli x17, x17, 11           # 0x800
xor  x16, x4, x17
or   x18, x18, x16
or   x16, x6, x7            # both must be 0
or   x16, x16, x11
or   x18, x18, x16
xor  x16, x8, x2
or   x18, x18, x16
xor  x16, x9, x2
or   x18, x18, x16
xor  x16, x10, x5
or   x18, x18, x16
sw   x18, 0(x0)             # Mem[0] = section A error
or   x19, x19, x18
addi x18, x0, 0

# =====================================================================
# SECTION B : shifts (imm + reg), shamt 0/31, srli vs srai, shamt mask
# =====================================================================
addi x1,  x0, -1
srli x2,  x1, 28            # 0x0000000F
srai x3,  x1, 28            # 0xFFFFFFFF
slli x4,  x1, 31            # 0x80000000
srai x5,  x4, 31            # 0xFFFFFFFF
srli x6,  x4, 31            # 0x00000001
slli x7,  x1, 0             # 0xFFFFFFFF  shamt 0
srai x8,  x4, 0             # 0x80000000  shamt 0 with srai bit set
addi x9,  x0, 33            # shift amount 33 -> only low 5 bits (=1) used
sll  x10, x6, x9            # 0x00000002
srl  x11, x4, x9            # 0x40000000
sra  x12, x4, x9            # 0xC0000000
addi x13, x0, 31
sra  x14, x4, x13           # 0xFFFFFFFF
srl  x15, x4, x13           # 0x00000001
# ---- checks B ----
addi x16, x1, 1             # x1 must be -1
or   x18, x18, x16
addi x17, x0, 15
xor  x16, x2, x17
or   x18, x18, x16
xor  x16, x3, x1
or   x18, x18, x16
addi x17, x0, 1
slli x17, x17, 31           # 0x80000000
xor  x16, x4, x17
or   x18, x18, x16
xor  x16, x5, x1
or   x18, x18, x16
addi x16, x6, -1            # x6 must be 1
or   x18, x18, x16
xor  x16, x7, x1
or   x18, x18, x16
xor  x16, x8, x17
or   x18, x18, x16
addi x16, x10, -2           # x10 must be 2
or   x18, x18, x16
addi x16, x0, 1
slli x16, x16, 30           # 0x40000000
xor  x16, x11, x16
or   x18, x18, x16
addi x16, x0, 3
slli x16, x16, 30           # 0xC0000000
xor  x16, x12, x16
or   x18, x18, x16
xor  x16, x14, x1
or   x18, x18, x16
addi x16, x15, -1           # x15 must be 1
or   x18, x18, x16
sw   x18, 4(x0)             # Mem[4] = section B error
or   x19, x19, x18
addi x18, x0, 0

# =====================================================================
# SECTION C : signed vs unsigned compare (reg + imm), INT_MIN / INT_MAX
# =====================================================================
addi x1,  x0, -1
addi x2,  x0, 1
slt  x3,  x1, x2            # 1   (-1 < 1)
sltu x4,  x1, x2            # 0   (0xFFFFFFFF < 1 ?)
slt  x5,  x2, x1            # 0
sltu x6,  x2, x1            # 1
slt  x7,  x1, x1            # 0   equal
sltu x8,  x2, x2            # 0   equal
slti x9,  x1, 0             # 1
sltiu x10, x1, 0            # 0
sltiu x11, x0, 1            # 1   (seqz idiom)
sltiu x12, x1, -1           # 0   imm = 0xFFFFFFFF
sltiu x13, x2, -1           # 1
slti x14, x2, -2048         # 0
# ---- checks C1 ----
addi x16, x1, 1
or   x18, x18, x16
addi x17, x0, 1
xor  x16, x3, x17
or   x18, x18, x16
xor  x16, x6, x17
or   x18, x18, x16
xor  x16, x9, x17
or   x18, x18, x16
xor  x16, x11, x17
or   x18, x18, x16
xor  x16, x13, x17
or   x18, x18, x16
or   x16, x4, x5
or   x16, x16, x7
or   x16, x16, x8
or   x16, x16, x10
or   x16, x16, x12
or   x16, x16, x14
or   x18, x18, x16
# ---- INT_MIN / INT_MAX ----
addi x1,  x0, 1
slli x1,  x1, 31            # 0x80000000 INT_MIN
addi x2,  x1, -1            # 0x7FFFFFFF INT_MAX
slt  x3,  x1, x2            # 1
sltu x4,  x1, x2            # 0
slt  x5,  x2, x1            # 0
sltu x6,  x2, x1            # 1
slti x7,  x1, -2048         # 1
sltiu x8, x1, -2048         # 1  (0x80000000 < 0xFFFFF800)
slti x9,  x2, 2047          # 0
sltiu x10, x2, 2047         # 0
# ---- checks C2 (x17 still = 1) ----
srli x16, x1, 31
xor  x16, x16, x17          # INT_MIN bit31 = 1
or   x18, x18, x16
addi x16, x2, 1
xor  x16, x16, x1           # INT_MAX + 1 == INT_MIN
or   x18, x18, x16
srli x16, x2, 31            # INT_MAX bit31 = 0
or   x18, x18, x16
xor  x16, x3, x17
or   x18, x18, x16
xor  x16, x6, x17
or   x18, x18, x16
xor  x16, x7, x17
or   x18, x18, x16
xor  x16, x8, x17
or   x18, x18, x16
or   x16, x4, x5
or   x16, x16, x9
or   x16, x16, x10
or   x18, x18, x16
sw   x18, 8(x0)             # Mem[8] = section C error
or   x19, x19, x18
addi x18, x0, 0

# =====================================================================
# SECTION D : R-type add/sub/xor/and/or, overflow & identities
# =====================================================================
addi x1,  x0, 1
slli x1,  x1, 31            # 0x80000000
addi x2,  x1, -1            # 0x7FFFFFFF
addi x3,  x0, -1            # 0xFFFFFFFF
add  x4,  x2, x2            # 0xFFFFFFFE
add  x5,  x1, x1            # 0x00000000 (overflow wrap)
add  x6,  x3, x3            # 0xFFFFFFFE
sub  x7,  x0, x1            # 0x80000000 (-INT_MIN = INT_MIN)
sub  x8,  x1, x2            # 0x00000001
sub  x9,  x2, x1            # 0xFFFFFFFF
sub  x10, x3, x3            # 0x00000000
xor  x11, x1, x2            # 0xFFFFFFFF
and  x12, x1, x2            # 0x00000000
or   x13, x1, x2            # 0xFFFFFFFF
and  x14, x3, x1            # 0x80000000
xor  x15, x3, x3            # 0x00000000
# ---- checks D1 ----
srli x16, x1, 31
addi x17, x0, 1
xor  x16, x16, x17          # x1 really is 0x80000000 (not 0)
or   x18, x18, x16
addi x16, x3, 1            # x3 must be -1
or   x18, x18, x16
addi x16, x2, 1
xor  x16, x16, x1
or   x18, x18, x16
addi x17, x0, -2
xor  x16, x4, x17
or   x18, x18, x16
or   x16, x5, x10
or   x16, x16, x12
or   x16, x16, x15
or   x18, x18, x16
xor  x16, x6, x4
or   x18, x18, x16
xor  x16, x7, x1
or   x18, x18, x16
addi x16, x8, -1
or   x18, x18, x16
xor  x16, x9, x3
or   x18, x18, x16
xor  x16, x11, x3
or   x18, x18, x16
xor  x16, x13, x3
or   x18, x18, x16
xor  x16, x14, x1
or   x18, x18, x16
# ---- D2 : bit-pattern arithmetic ----
addi x1,  x0, 1365          # 0x555
addi x2,  x0, 682           # 0x2AA
xor  x3,  x1, x2            # 0x7FF
and  x4,  x1, x2            # 0
or   x5,  x1, x2            # 0x7FF
add  x6,  x1, x2            # 0x7FF
sub  x7,  x1, x2            # 683
sub  x8,  x2, x1            # -683
add  x9,  x7, x8            # 0
# ---- checks D2 ----
addi x17, x0, 2047
xor  x16, x3, x17
or   x18, x18, x16
xor  x16, x5, x17
or   x18, x18, x16
xor  x16, x6, x17
or   x18, x18, x16
addi x17, x0, 683
xor  x16, x7, x17
or   x18, x18, x16
or   x16, x4, x9
or   x18, x18, x16
sw   x18, 12(x0)            # Mem[12] = section D error
or   x19, x19, x18
addi x18, x0, 0

# =====================================================================
# SECTION E : x0 hardwired zero, RAW chains, rd==rs1==rs2, shamt mask
# =====================================================================
addi x0,  x0, 5            # must be ignored
add  x1,  x0, x0           # 0
addi x2,  x0, -1
sub  x3,  x0, x2           # 1
add  x0,  x2, x2           # must be ignored
or   x4,  x0, x0           # 0
xori x0,  x0, -1           # must be ignored
sltiu x5, x0, 1            # 1 only if x0 == 0
addi x6,  x0, 1
add  x6,  x6, x6           # 2   back-to-back dependency
add  x6,  x6, x6           # 4
add  x6,  x6, x6           # 8
slli x6,  x6, 1            # 16
sub  x6,  x6, x2           # 17
add  x7,  x6, x6           # 34
sub  x7,  x7, x6           # 17
addi x8,  x0, 5
sll  x8,  x8, x8           # 5 << 5 = 160
sra  x9,  x8, x8           # shamt 160&31 = 0 -> 160
srl  x10, x8, x8           # 160
sub  x11, x6, x6           # 0
slt  x12, x6, x6           # 0
# ---- checks E ----
addi x16, x2, 1
or   x18, x18, x16
or   x16, x1, x4
or   x16, x16, x11
or   x16, x16, x12
or   x18, x18, x16
addi x17, x0, 1
xor  x16, x3, x17
or   x18, x18, x16
xor  x16, x5, x17
or   x18, x18, x16
addi x17, x0, 17
xor  x16, x6, x17
or   x18, x18, x16
xor  x16, x7, x17
or   x18, x18, x16
addi x17, x0, 160
xor  x16, x8, x17
or   x18, x18, x16
xor  x16, x9, x17
or   x18, x18, x16
xor  x16, x10, x17
or   x18, x18, x16
or   x15, x18, x0           # x15 = section E error
or   x19, x19, x18
addi x18, x0, 0

# =====================================================================
# SECTION F : lw / sw  (+/- offset, x0 base, overwrite, copy, rd==rs1,
#             lw to x0, sw of x0, no collateral writes)
# =====================================================================
addi x1,  x0, 24            # base
addi x2,  x0, -1
addi x16, x2, 1
or   x18, x18, x16
sw   x2,  4(x1)             # Mem[28] = 0xFFFFFFFF  (+offset)
sw   x2,  -8(x1)            # Mem[16] = 0xFFFFFFFF  (-offset)
sw   x0,  0(x1)             # Mem[24] = 0
addi x3,  x0, 1365
sw   x3,  -4(x1)            # Mem[20] = 0x555
lw   x4,  4(x1)             # 0xFFFFFFFF
lw   x5,  -8(x1)            # 0xFFFFFFFF
lw   x6,  0(x1)             # 0
lw   x7,  -4(x1)            # 0x555
lw   x8,  28(x0)            # 0xFFFFFFFF  (x0 base)
lw   x9,  16(x0)            # 0xFFFFFFFF
addi x10, x0, 291           # 0x123
sw   x10, 0(x1)             # Mem[24] = 0x123 (overwrite)
lw   x11, 0(x1)             # 0x123 right after store
lw   x12, 4(x1)             # 0xFFFFFFFF
sw   x12, -4(x1)            # Mem[20] = 0xFFFFFFFF (mem->mem copy)
lw   x13, -4(x1)            # 0xFFFFFFFF
lw   x0,  24(x0)            # must NOT change x0
add  x14, x0, x0            # 0
# ---- checks F1 ----
xor  x16, x4, x2
or   x18, x18, x16
xor  x16, x5, x2
or   x18, x18, x16
xor  x16, x8, x2
or   x18, x18, x16
xor  x16, x9, x2
or   x18, x18, x16
xor  x16, x12, x2
or   x18, x18, x16
xor  x16, x13, x2
or   x18, x18, x16
or   x16, x6, x14
or   x18, x18, x16
xor  x16, x7, x3
or   x18, x18, x16
addi x17, x0, 291
xor  x16, x11, x17
or   x18, x18, x16
# ---- final memory state ----
sw   x0,  4(x1)             # Mem[28] = 0 (store x0 over old data)
lw   x2,  28(x0)            # 0
lw   x7,  16(x0)            # 0xFFFFFFFF
lw   x8,  20(x0)            # 0xFFFFFFFF
lw   x9,  24(x0)            # 0x123
lw   x1,  0(x1)             # rd == rs1 -> x1 = 0x123
lw   x3,  0(x0)             # section error words (must be 0)
lw   x4,  4(x0)
lw   x5,  8(x0)
lw   x6,  12(x0)
# ---- checks F2 ----
or   x18, x18, x2
xor  x16, x7, x13
or   x18, x18, x16
xor  x16, x8, x13
or   x18, x18, x16
xor  x16, x9, x11
or   x18, x18, x16
xor  x16, x1, x11
or   x18, x18, x16
or   x16, x3, x4
or   x16, x16, x5
or   x16, x16, x6
or   x18, x18, x16
or   x19, x19, x18
or   x14, x18, x0           # x14 = section F error (kept for debug)
addi x18, x0, 0

# =====================================================================
# SECTION G : memory boundaries & address-bit aliasing (256-word dmem)
#   Single-bit addresses 32/64/128/256/512, last word 1016/1020,
#   x0-base with big offset, big negative offset, neighbour integrity
# =====================================================================
addi x1,  x0, 1020          # last word (index 255)
addi x2,  x0, 291           # 0x123
sw   x2,  0(x1)             # Mem[1020] = 0x123
addi x3,  x0, 1016
addi x4,  x0, -2            # 0xFFFFFFFE
sw   x4,  0(x3)             # Mem[1016] = 0xFFFFFFFE
addi x5,  x0, 512
addi x6,  x0, 85            # 0x55
sw   x6,  0(x5)             # Mem[512] = 0x55
addi x7,  x0, 256
addi x8,  x0, 170           # 0xAA
sw   x8,  0(x7)             # Mem[256] = 0xAA
addi x9,  x0, 128
addi x10, x0, 1365          # 0x555
sw   x10, 0(x9)             # Mem[128] = 0x555
addi x11, x0, 64
addi x12, x0, 682           # 0x2AA
sw   x12, 0(x11)            # Mem[64] = 0x2AA
addi x13, x0, 32
addi x17, x0, 2047          # 0x7FF
sw   x17, 0(x13)            # Mem[32] = 0x7FF
# ---- read back (rd == rs1) : every address must hold its own value ----
lw   x1,  0(x1)
lw   x3,  0(x3)
lw   x5,  0(x5)
lw   x7,  0(x7)
lw   x9,  0(x9)
lw   x11, 0(x11)
lw   x13, 0(x13)
xor  x16, x1, x2
or   x18, x18, x16
xor  x16, x3, x4
or   x18, x18, x16
xor  x16, x5, x6
or   x18, x18, x16
xor  x16, x7, x8
or   x18, x18, x16
xor  x16, x9, x10
or   x18, x18, x16
xor  x16, x11, x12
or   x18, x18, x16
xor  x16, x13, x17
or   x18, x18, x16
# ---- x0 base with big offset, big negative offset ----
lw   x1,  1020(x0)          # 0x123
lw   x3,  1016(x0)          # 0xFFFFFFFE
addi x5,  x0, 1020
lw   x5,  -1020(x5)         # address 0 -> Mem[0] = 0 (section A error word)
addi x7,  x0, 1020
lw   x7,  -508(x7)          # address 512 -> 0x55
xor  x16, x1, x2
or   x18, x18, x16
xor  x16, x3, x4
or   x18, x18, x16
or   x18, x18, x5
xor  x16, x7, x6
or   x18, x18, x16
# ---- low words must be untouched (no address aliasing) ----
lw   x1,  0(x0)
lw   x3,  4(x0)
lw   x5,  8(x0)
lw   x7,  12(x0)
or   x16, x1, x3
or   x16, x16, x5
or   x16, x16, x7
or   x18, x18, x16
lw   x1,  16(x0)            # 0xFFFFFFFF
lw   x3,  20(x0)            # 0xFFFFFFFF
lw   x5,  24(x0)            # 0x123
lw   x7,  28(x0)            # 0
addi x16, x1, 1
or   x18, x18, x16
xor  x16, x3, x1
or   x18, x18, x16
xor  x16, x5, x2
or   x18, x18, x16
or   x18, x18, x7
or   x19, x19, x18
or   x13, x18, x0           # x13 = section G error (kept for debug)
addi x18, x0, 0

# =====================================================================
# SECTION H : JAL only (no JALR)
#   link = PC+4 (absolute check), forward/backward/+4 offsets, big offsets,
#   rd = x0 / x1 / x20 / x30 / x31, jal-to-jal chains, skipped instructions
#   must have NO side effect (sw / lw / addi x0 / even another jal)
# =====================================================================
addi x10, x0, 1                 # sentinel for H5
addi x25, x0, 9                 # sentinel for H8
addi x23, x0, 3                 # counter for H6
# ---- H1: forward skip (+8), link = PC+4, link read right after jal ----
H1:
jal  x1, H1_t                  # +8 ; x1 = &H1_skip
H1_skip:
addi x18, x18, 1              # SKIPPED (error mark)
H1_t:
add  x2, x1, x1                # RAW on link register
addi x17, x0, 1704
addi x17, x17, 0
xor  x16, x1, x17
or   x18, x18, x16
addi x17, x0, 1704
addi x17, x17, 0
add  x17, x17, x17
xor  x16, x2, x17
or   x18, x18, x16
# ---- H2: offset +4 (jump to the very next instruction), twice in a row ----
H2:
jal  x3, H2_n                  # +4 ; x3 = H2_n
H2_n:
jal  x4, H2_m                  # +4 ; x4 = H2_m
H2_m:
addi x17, x0, 1752
addi x17, x17, 0
xor  x16, x3, x17
or   x18, x18, x16
addi x17, x0, 1756
addi x17, x17, 0
xor  x16, x4, x17
or   x18, x18, x16
# ---- H3: forward over a block, then BACKWARD jump (negative offset), rd = x0 ----
H3:
jal  x0, H3_fwd                # forward +12, link ignored
H3_blk:
addi x5, x0, 77                # executed ONCE (via the backward jump)
jal  x0, H3_cont               # forward +8
H3_fwd:
jal  x6, H3_blk                # BACKWARD -8 ; x6 = H3_cont
H3_cont:
addi x17, x0, 77
xor  x16, x5, x17
or   x18, x18, x16
addi x17, x0, 1804
addi x17, x17, 0
xor  x16, x6, x17
or   x18, x18, x16
or   x18, x18, x0                # x0 must still be 0
# ---- H4: three jal in a row (each lands on a jal), high rd numbers x31 x30 x20 ----
H4:
jal  x31, H4_a
H4_s1:
addi x18, x18, 1              # SKIPPED
H4_a:
jal  x30, H4_b
H4_s2:
addi x18, x18, 1              # SKIPPED
H4_b:
jal  x20, H4_c
H4_s3:
addi x18, x18, 1              # SKIPPED
H4_c:
addi x17, x0, 1840
addi x17, x17, 0
xor  x16, x31, x17
or   x18, x18, x16
addi x17, x0, 1848
addi x17, x17, 0
xor  x16, x30, x17
or   x18, x18, x16
addi x17, x0, 1856
addi x17, x17, 0
xor  x16, x20, x17
or   x18, x18, x16
# ---- H5: skipped block must have no side effect (sw / lw / write to x0) ----
jal  x0, H5_t                  # +20
sw   x2, 36(x0)                 # SKIPPED: Mem[36] must stay X (see dump)
lw   x10, 0(x0)                 # SKIPPED: would change x10 (1 -> 0)
addi x0, x0, 5                  # SKIPPED
addi x18, x18, 1                # SKIPPED
H5_t:
addi x16, x10, -1                # x10 must still be 1
or   x18, x18, x16
# ---- H6: BIG offsets: forward +1024, backward -1020, forward +1020 (253 NOPs) ----
H6:
jal  x21, H6_far               # forward +1024 ; x21 = H6_blk
H6_blk:
addi x23, x23, 4               # must run exactly once: 3 -> 7
jal  x0, H6_cont               # forward +1020
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
addi x0, x0, 0
H6_far:
jal  x22, H6_blk               # BACKWARD -1020 ; x22 = H6_cont
H6_cont:
addi x17, x0, 7
xor  x16, x23, x17
or   x18, x18, x16
addi x17, x0, 1940
addi x17, x17, 0
xor  x16, x21, x17
or   x18, x18, x16
addi x17, x0, 2047
addi x17, x17, 917
xor  x16, x22, x17
or   x18, x18, x16
# ---- H8: skipping a jal that has rd != x0 (x25 must keep its value) ----
jal  x0, H8_t
jal  x25, H8_t                 # SKIPPED jal: must NOT write x25
H8_t:
addi x17, x0, 9
xor  x16, x25, x17
or   x18, x18, x16
# ---- H9: x0 stays zero after several jal x0 ----
add  x26, x0, x0
or   x18, x18, x26
# ---- H11: store -> jal -> load (memory op around a jump) ----
addi x27, x0, 123
sw   x27, 40(x0)                # Mem[40] = 0x7B
jal  x28, H11_t
H11_s:
addi x18, x18, 1              # SKIPPED
H11_t:
lw   x29, 40(x0)                # 123
addi x17, x0, 2047
addi x17, x17, 1001
xor  x16, x28, x17
or   x18, x18, x16
xor  x16, x29, x27
or   x18, x18, x16
or   x19, x19, x18
addi x17, x0, 2047          # "reached end" marker
jal  x0, 0                      # HALT: jump to self (offset 0)