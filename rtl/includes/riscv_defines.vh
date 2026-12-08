// riscv_defines.vh
// RV32I base ISA field constants (opcode, funct3, funct7)
// Include this file in control_unit.v and anywhere else these fields are decoded.
//
// Organized as a hierarchy: OPCODE -> FUNCT3 -> FUNCT7
//   - opcode alone is enough for some instructions (LUI, AUIPC, JAL)
//   - opcode + funct3 is enough for most (Load, Store, Branch, most I-type)
//   - opcode + funct3 + funct7 is needed only where funct3 is shared by two
//     instructions (R-type ADD/SUB, SRL/SRA, and SLLI/SRLI/SRAI)
//
// Usage:
//   `include "riscv_defines.vh"
//   ...
//   case (opcode)
//       `OPCODE_RTYPE: ...
//   endcase

`ifndef RISCV_DEFINES_VH
`define RISCV_DEFINES_VH

// =================================================================
// QUICK REFERENCE: full RV32I opcode -> funct3 -> funct7 hierarchy
// =================================================================
//
// opcode = 0110011 (R-type)
// |-- funct3 = 000
// |   |-- funct7 = 0000000 -> ADD
// |   `-- funct7 = 0100000 -> SUB
// |-- funct3 = 001 -> SLL                      (funct7 always 0000000)
// |-- funct3 = 010 -> SLT                      (funct7 always 0000000)
// |-- funct3 = 011 -> SLTU                     (funct7 always 0000000)
// |-- funct3 = 100 -> XOR                      (funct7 always 0000000)
// |-- funct3 = 101
// |   |-- funct7 = 0000000 -> SRL
// |   `-- funct7 = 0100000 -> SRA
// |-- funct3 = 110 -> OR                       (funct7 always 0000000)
// `-- funct3 = 111 -> AND                      (funct7 always 0000000)
//
// opcode = 0010011 (I-type arithmetic)
// |-- funct3 = 000 -> ADDI                     (no funct7 field, full 12-bit immediate)
// |-- funct3 = 010 -> SLTI
// |-- funct3 = 011 -> SLTIU
// |-- funct3 = 100 -> XORI
// |-- funct3 = 110 -> ORI
// |-- funct3 = 111 -> ANDI
// |-- funct3 = 001 -> SLLI                     (funct7 always 0000000)
// `-- funct3 = 101
//     |-- funct7 = 0000000 -> SRLI
//     `-- funct7 = 0100000 -> SRAI
//
// opcode = 0000011 (Load)                      (no funct7 field -- full immediate)
// |-- funct3 = 000 -> LB
// |-- funct3 = 001 -> LH
// |-- funct3 = 010 -> LW
// |-- funct3 = 100 -> LBU
// `-- funct3 = 101 -> LHU
//
// opcode = 0100011 (Store)                     (no funct7 field)
// |-- funct3 = 000 -> SB
// |-- funct3 = 001 -> SH
// `-- funct3 = 010 -> SW
//
// opcode = 1100011 (Branch)                    (no funct7 field)
// |-- funct3 = 000 -> BEQ
// |-- funct3 = 001 -> BNE
// |-- funct3 = 100 -> BLT
// |-- funct3 = 101 -> BGE
// |-- funct3 = 110 -> BLTU
// `-- funct3 = 111 -> BGEU
//
// opcode = 0110111 -> LUI                      (no funct3, no funct7 -- opcode alone decides)
// opcode = 0010111 -> AUIPC                    (no funct3, no funct7)
// opcode = 1101111 -> JAL                      (no funct3, no funct7)
// opcode = 1100111 -> JALR                     (funct3 always 000, no funct7)
//
// Rule of thumb:
//   - opcode alone is enough      -> LUI, AUIPC, JAL
//   - opcode + funct3 is enough   -> Load, Store, Branch, most I-type arithmetic
//     (that bit range holds immediate bits for these, not a real funct7)
//   - opcode + funct3 + funct7    -> only R-type, and SLLI/SRLI/SRAI
//     (only where one funct3 is shared by two instructions)
// =================================================================

// =================================================================
// OPCODES (instr[6:0])
// =================================================================
`define OPCODE_LUI         7'b0110111   // U-type -- opcode alone decides (no funct3/funct7)
`define OPCODE_AUIPC       7'b0010111   // U-type -- opcode alone decides
`define OPCODE_JAL         7'b1101111   // J-type -- opcode alone decides
`define OPCODE_JALR        7'b1100111   // I-type -- funct3 always 000, no funct7
`define OPCODE_BRANCH      7'b1100011   // B-type -- opcode + funct3 only
`define OPCODE_LOAD        7'b0000011   // I-type -- opcode + funct3 only
`define OPCODE_STORE       7'b0100011   // S-type -- opcode + funct3 only
`define OPCODE_ITYPE_ARITH 7'b0010011   // I-type -- opcode + funct3 (+ funct7 for shifts only)
`define OPCODE_RTYPE       7'b0110011   // R-type -- opcode + funct3 + funct7
`define OPCODE_FENCE       7'b0001111
`define OPCODE_SYSTEM      7'b1110011   // ecall / ebreak

// =================================================================
// opcode = OPCODE_BRANCH  -->  funct3 only (no funct7 field exists here)
// =================================================================
`define FUNCT3_BEQ         3'b000   // -> BEQ
`define FUNCT3_BNE         3'b001   // -> BNE
`define FUNCT3_BLT         3'b100   // -> BLT
`define FUNCT3_BGE         3'b101   // -> BGE
`define FUNCT3_BLTU        3'b110   // -> BLTU
`define FUNCT3_BGEU        3'b111   // -> BGEU

// =================================================================
// opcode = OPCODE_LOAD  -->  funct3 only (no funct7 field exists here)
// =================================================================
`define FUNCT3_LB          3'b000   // -> LB
`define FUNCT3_LH          3'b001   // -> LH
`define FUNCT3_LW           3'b010   // -> LW
`define FUNCT3_LBU         3'b100   // -> LBU
`define FUNCT3_LHU         3'b101   // -> LHU

// =================================================================
// opcode = OPCODE_STORE  -->  funct3 only (no funct7 field exists here)
// =================================================================
`define FUNCT3_SB          3'b000   // -> SB
`define FUNCT3_SH          3'b001   // -> SH
`define FUNCT3_SW          3'b010   // -> SW

// =================================================================
// opcode = OPCODE_ITYPE_ARITH
//   funct3 alone decides, EXCEPT funct3=101 which also needs funct7
// =================================================================
`define FUNCT3_ADDI        3'b000   // -> ADDI                 (funct7 field = immediate bits, unused)
`define FUNCT3_SLTI        3'b010   // -> SLTI                 (funct7 field = immediate bits, unused)
`define FUNCT3_SLTIU       3'b011   // -> SLTIU                (funct7 field = immediate bits, unused)
`define FUNCT3_XORI        3'b100   // -> XORI                 (funct7 field = immediate bits, unused)
`define FUNCT3_ORI         3'b110   // -> ORI                  (funct7 field = immediate bits, unused)
`define FUNCT3_ANDI        3'b111   // -> ANDI                 (funct7 field = immediate bits, unused)
`define FUNCT3_SLLI        3'b001   // -> SLLI  (funct7 always FUNCT7_NORMAL, only one variant exists)
`define FUNCT3_SRLI_SRAI   3'b101   // funct3=101 -> then check funct7:
                                     //   FUNCT7_NORMAL -> SRLI
                                     //   FUNCT7_ALT    -> SRAI

// =================================================================
// opcode = OPCODE_RTYPE
//   funct3 alone decides, EXCEPT funct3=000 and funct3=101 which also need funct7
// =================================================================
`define FUNCT3_ADD_SUB     3'b000   // funct3=000 -> then check funct7:
                                     //   FUNCT7_NORMAL -> ADD
                                     //   FUNCT7_ALT    -> SUB
`define FUNCT3_SLL         3'b001   // -> SLL   (funct7 always FUNCT7_NORMAL)
`define FUNCT3_SLT         3'b010   // -> SLT   (funct7 always FUNCT7_NORMAL)
`define FUNCT3_SLTU        3'b011   // -> SLTU  (funct7 always FUNCT7_NORMAL)
`define FUNCT3_XOR         3'b100   // -> XOR   (funct7 always FUNCT7_NORMAL)
`define FUNCT3_SRL_SRA     3'b101   // funct3=101 -> then check funct7:
                                     //   FUNCT7_NORMAL -> SRL
                                     //   FUNCT7_ALT    -> SRA
`define FUNCT3_OR          3'b110   // -> OR    (funct7 always FUNCT7_NORMAL)
`define FUNCT3_AND         3'b111   // -> AND   (funct7 always FUNCT7_NORMAL)

// =================================================================
// funct7 values -- only meaningful where funct3 above says "check funct7"
// (R-type ADD/SUB, SRL/SRA, and I-type SLLI/SRLI/SRAI)
// =================================================================
`define FUNCT7_NORMAL      7'b0000000   // selects: ADD, SRL, SLLI, SRLI (and default for all other R-type)
`define FUNCT7_ALT         7'b0100000   // selects: SUB, SRA, SRAI
`define FUNCT7_MULDIV      7'b0000001   // M-extension family (see below) -- not implemented yet

// =================================================================
// opcode = OPCODE_RTYPE, funct7 = FUNCT7_MULDIV  -->  then funct3 decides
// M-extension (multiply/divide) -- not implemented in this design yet,
// included here only for future reference.
// =================================================================
`define FUNCT3_MUL         3'b000
`define FUNCT3_MULH        3'b001
`define FUNCT3_MULHSU      3'b010
`define FUNCT3_MULHU       3'b011
`define FUNCT3_DIV         3'b100
`define FUNCT3_DIVU        3'b101
`define FUNCT3_REM         3'b110
`define FUNCT3_REMU        3'b111

`endif // RISCV_DEFINES_VH

