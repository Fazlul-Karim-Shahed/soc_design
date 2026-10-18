# --- SECTION 1: SYSTEM INITIALIZATION ---
addi x1, x0, 10
addi x2, x0, -10
addi x14, x0, 0
addi x15, x0, 1
addi x16, x0, 255
addi x17, x0, -255

# --- SECTION 2: BASIC ARITHMETIC CORE ---
add  x3, x1, x2
sub  x4, x1, x2
sll  x5, x1, x2
slt  x6, x1, x2
sltu x7, x1, x2
xor  x8, x1, x2
srl  x9, x1, x2
sra  x10, x1, x2
or   x11, x1, x1
and  x12, x1, x1

# --- SECTION 3: BUFFER MEMORY PATTERNS ---
sw   x12, 0(x1)
lw   x13, 0(x1)
sw   x1, 4(x1)
sw   x2, 8(x1)
sw   x16, 12(x1)
sw   x17, 16(x1)

# --- SECTION 4: DATA TRANSLATION & COMPARISONS ---
lw   x18, 4(x1)
lw   x19, 8(x1)
add  x20, x18, x19
sub  x21, x18, x19
slt  x22, x18, x19
sltu x23, x18, x19
xor  x24, x18, x19
or   x25, x18, x19
and  x26, x18, x19

# --- SECTION 5: ADVANCED CORNER CASES ---
addi x27, x0, 4
sll  x28, x16, x27
srl  x29, x16, x27
sra  x30, x17, x27
sw   x30, 20(x1)
lw   x31, 20(x1)
add  x14, x14, x15
