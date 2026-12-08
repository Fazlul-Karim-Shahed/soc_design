import re
import os
import sys

# ==============================================================================
# SET YOUR FILE PATHS HERE
# ==============================================================================
INPUT_PATH  = "../rtl/data/program.asm"   # Where to GET your assembly file
OUTPUT_PATH = "../rtl/data/program.hex"   # Where to SAVE your generated hex file
# ==============================================================================

# Register mapping dictionary (x0 -> 0, x1 -> 1, etc.)
REG = {f"x{i}": i for i in range(32)}

# Constants mapping to your SystemVerilog design
OPCODE_RTYPE       = 0x33 # 7'b0110011
OPCODE_ITYPE_ARITH = 0x13 # 7'b0010011
OPCODE_LOAD        = 0x03 # 7'b0000011
OPCODE_STORE       = 0x23 # 7'b0100011
OPCODE_JAL         = 0x6F # 7'b1101111

def r_type(f7, f3, rd, rs1, rs2):
    return (f7 << 25) | (REG[rs2] << 20) | (REG[rs1] << 15) | (f3 << 12) | (REG[rd] << 7) | OPCODE_RTYPE

def i_type(imm, f3, rd, rs1, op):
    imm = int(imm) & 0xFFF # Handle negative numbers safely with a 12-bit mask
    return (imm << 20) | (REG[rs1] << 15) | (f3 << 12) | (REG[rd] << 7) | op

def s_type(imm, f3, rs2, rs1):
    imm = int(imm) & 0xFFF
    imm_11_5 = (imm >> 5) & 0x7F
    imm_4_0 = imm & 0x1F
    return (imm_11_5 << 25) | (REG[rs2] << 20) | (REG[rs1] << 15) | (f3 << 12) | (imm_4_0 << 7) | OPCODE_STORE

def j_type(imm, rd):
    imm = int(imm) & 0x1FFFFF # 21-bit mask
    imm_20 = (imm >> 20) & 0x1
    imm_10_1 = (imm >> 1) & 0x3FF
    imm_11 = (imm >> 11) & 0x1
    imm_19_12 = (imm >> 12) & 0xFF
    return (imm_20 << 31) | (imm_10_1 << 21) | (imm_11 << 20) | (imm_19_12 << 12) | (REG[rd] << 7) | OPCODE_JAL

def encode_instruction(tokens, current_pc, labels):
    inst = tokens[0].lower()
    
    def resolve_imm(val, is_relative=False):
        if val in labels:
            if is_relative:
                return labels[val] - current_pc
            else:
                return labels[val]
        return int(val, 0)

    # R-Type
    if inst == "add":   return r_type(0x00, 0x0, tokens[1], tokens[2], tokens[3])
    elif inst == "sub": return r_type(0x20, 0x0, tokens[1], tokens[2], tokens[3])
    elif inst == "sll": return r_type(0x00, 0x1, tokens[1], tokens[2], tokens[3])
    elif inst == "slt": return r_type(0x00, 0x2, tokens[1], tokens[2], tokens[3])
    elif inst == "sltu":return r_type(0x00, 0x3, tokens[1], tokens[2], tokens[3])
    elif inst == "xor": return r_type(0x00, 0x4, tokens[1], tokens[2], tokens[3])
    elif inst == "srl": return r_type(0x00, 0x5, tokens[1], tokens[2], tokens[3])
    elif inst == "sra": return r_type(0x20, 0x5, tokens[1], tokens[2], tokens[3])
    elif inst == "or":  return r_type(0x00, 0x6, tokens[1], tokens[2], tokens[3])
    elif inst == "and": return r_type(0x00, 0x7, tokens[1], tokens[2], tokens[3])
    
    # I-Type
    elif inst == "addi":  return i_type(resolve_imm(tokens[3]), 0x0, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "slti":  return i_type(resolve_imm(tokens[3]), 0x2, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "sltiu": return i_type(resolve_imm(tokens[3]), 0x3, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "xori":  return i_type(resolve_imm(tokens[3]), 0x4, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "ori":   return i_type(resolve_imm(tokens[3]), 0x6, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "andi":  return i_type(resolve_imm(tokens[3]), 0x7, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "slli":  return i_type(resolve_imm(tokens[3]), 0x1, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "srli":  return i_type(resolve_imm(tokens[3]), 0x5, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "srai":  return (0x20 << 25) | i_type(resolve_imm(tokens[3]), 0x5, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)

    # Loads and Stores
    elif inst == "lw":    return i_type(resolve_imm(tokens[2]), 0x2, tokens[1], tokens[3], OPCODE_LOAD)
    elif inst == "sw":    return s_type(resolve_imm(tokens[2]), 0x2, tokens[1], tokens[3])

    # Jumps
    elif inst == "jal":   return j_type(resolve_imm(tokens[2], is_relative=True), tokens[1])
    elif inst == "j":     return j_type(resolve_imm(tokens[1], is_relative=True), "x0")

    raise ValueError(f"Unknown instruction encountered: {inst}")

# --- EXECUTION ENGINE ---
try:
    if not os.path.exists(INPUT_PATH):
        print(f"Error: Could not find the file at {os.path.abspath(INPUT_PATH)}")
        sys.exit(1)
        
    labels = {}
    instructions = [] # list of (pc, tokens, line_num)
    current_pc = 0

    # PASS 1: collect labels and instruction tokens
    with open(INPUT_PATH, "r") as f_in:
        for line_num, raw_line in enumerate(f_in, start=1):
            line = raw_line.split('#')[0].strip()
            if not line:
                continue
            
            # Extract labels (supports multiple or inline labels)
            while ':' in line:
                label_part, line = line.split(':', 1)
                label_name = label_part.strip()
                if label_name:
                    labels[label_name] = current_pc
                line = line.strip()
                
            if not line:
                continue
                
            tokens = re.split(r'[\s,\(\)]+', line)
            tokens = [t for t in tokens if t]
            if tokens:
                instructions.append((current_pc, tokens, line_num))
                current_pc += 4

    # PASS 2: encode instructions
    if os.path.exists(OUTPUT_PATH):
        os.remove(OUTPUT_PATH)
        print("Previous program.hex deleted successfully.")

    with open(OUTPUT_PATH, "w") as f_out:
        for pc, tokens, line_num in instructions:
            try:
                encoded = encode_instruction(tokens, pc, labels)
                f_out.write(f"{encoded:08x}\n")
            except Exception as err:
                print(f"Error on line {line_num} (PC 0x{pc:04x}): {err}")
                raise err

    print(f"Success! New Hex file saved to: {os.path.abspath(OUTPUT_PATH)}")
except Exception as e:
    print(f"Error during assembly: {e}")
    sys.exit(1)
