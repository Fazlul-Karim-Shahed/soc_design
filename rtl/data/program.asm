# Simple test program covering one example of every supported instruction
# Supported:
#   I-type : addi, slti, sltiu, xori, ori, andi, slli, srli, srai
#   R-type : add, sub, sll, slt, sltu, xor, srl, sra, or, and
#   Mem    : sw, lw
#   Jump   : jal (and pseudo-op j)

# --- I-Type Arithmetic ---
addi  x1,  x0, 10         # add rd(x1) = rs1(x0) and imm(10)
slti  x2,  x1, 20         # signed compare rd(x2) = (rs1(x1) < imm(20)) ? 1 : 0
sltiu x3,  x1, 5          # unsigned compare rd(x3) = (rs1(x1) < imm(5)) ? 1 : 0
xori  x4,  x0, -8         # xor rd(x4) = rs1(x0) and imm(-8)
ori   x5,  x1, 5          # or rd(x5) = rs1(x1) and imm(5)
andi  x6,  x5, 6          # and rd(x6) = rs1(x5) and imm(6)
slli  x7,  x1, 2          # shift left logical rd(x7) = rs1(x1) and imm(2)
srli  x8,  x7, 1          # shift right logical rd(x8) = rs1(x7) and imm(1)
srai  x9,  x4, 1          # shift right arithmetic rd(x9) = rs1(x4) and imm(1)

# --- R-Type Arithmetic & Logic ---
add   x10, x1, x6         # add rd(x10) = rs1(x1) and rs2(x6)
sub   x11, x1, x6         # sub rd(x11) = rs1(x1) and rs2(x6)
sll   x12, x1, x2         # shift left logical rd(x12) = rs1(x1) and rs2(x2)
slt   x13, x4, x1         # signed compare rd(x13) = (rs1(x4) < rs2(x1)) ? 1 : 0
sltu  x14, x4, x1         # unsigned compare rd(x14) = (rs1(x4) < rs2(x1)) ? 1 : 0
xor   x15, x5, x6         # xor rd(x15) = rs1(x5) and rs2(x6)
srl   x16, x1, x2         # shift right logical rd(x16) = rs1(x1) and rs2(x2)
sra   x17, x4, x2         # shift right arithmetic rd(x17) = rs1(x4) and rs2(x2)
or    x18, x1, x6         # or rd(x18) = rs1(x1) and rs2(x6)
and   x19, x5, x6         # and rd(x19) = rs1(x5) and rs2(x6)

# --- Store & Load ---
sw    x10, 0(x0)          # store Mem[rs1(x0) + imm(0)] = rs2(x10)
lw    x20, 0(x0)          # load rd(x20) = Mem[rs1(x0) + imm(0)]

# --- Jump ---
jal   x21, done           # jump and link rd(x21) = PC + 4, PC = PC + imm(done)
done:
j     done                # jump rd(x0) = PC + 4 (discarded), PC = PC + imm(done)
