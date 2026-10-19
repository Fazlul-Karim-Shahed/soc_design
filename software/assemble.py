import re
import os

# ==============================================================================
# SET YOUR FILE PATHS HERE
# ==============================================================================
INPUT_PATH  = "../rtl/data/program.asm"   # Where to GET your assembly file
OUTPUT_PATH = "../rtl/data/program.hex"   # Where to SAVE your generated hex file
# ==============================================================================

# Register mapping dictionary (x0 -> 0, x1 -> 1, etc.)
REG = {f"x{i}": i for i in range(32)}

# Constants mapping to your SystemVerilog design
OPCODE_RTYPE = 0x33       # 7'b0110011
OPCODE_ITYPE_ARITH = 0x13 # 7'b0010011
OPCODE_LOAD = 0x03        # 7'b0000011
OPCODE_STORE = 0x23       # 7'b0100011

def parse_line(line):
    # Strip whitespace and ignore comments
    line = line.split('#')[0].strip()
    if not line:
        return None
        
    # Clean up commas and brackets to extract pure tokens
    tokens = re.split(r'[\s,\(\)]+', line)
    tokens = [t for t in tokens if t]
    
    inst = tokens[0].lower()
    
    # R-Type Layout: {funct7, rs2, rs1, funct3, rd, opcode}
    def r_type(f7, f3, rd, rs1, rs2):
        return (f7 << 25) | (REG[rs2] << 20) | (REG[rs1] << 15) | (f3 << 12) | (REG[rd] << 7) | OPCODE_RTYPE

    # I-Type Layout: {imm12, rs1, funct3, rd, opcode}
    def i_type(imm, f3, rd, rs1, op):
        imm = int(imm) & 0xFFF # Handle negative numbers safely with a 12-bit mask
        return (imm << 20) | (REG[rs1] << 15) | (f3 << 12) | (REG[rd] << 7) | op

    # S-Type Layout: {imm[11:5], rs2, rs1, funct3, imm[4:0], opcode}
    def s_type(imm, f3, rs2, rs1):
        imm = int(imm) & 0xFFF
        imm_11_5 = (imm >> 5) & 0x7F
        imm_4_0 = imm & 0x1F
        return (imm_11_5 << 25) | (REG[rs2] << 20) | (REG[rs1] << 15) | (f3 << 12) | (imm_4_0 << 7) | OPCODE_STORE

    # Mapping your assembly to the exact instruction layouts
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
    
    elif inst == "addi":  return i_type(tokens[3], 0x0, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "slti":  return i_type(tokens[3], 0x2, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "sltiu": return i_type(tokens[3], 0x3, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "xori":  return i_type(tokens[3], 0x4, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "ori":   return i_type(tokens[3], 0x6, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "andi":  return i_type(tokens[3], 0x7, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    # Shift-immediate (shamt lives in lower 5 bits of the immediate field)
    elif inst == "slli":  return i_type(tokens[3], 0x1, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "srli":  return i_type(tokens[3], 0x5, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)
    elif inst == "srai":  return (0x20 << 25) | i_type(tokens[3], 0x5, tokens[1], tokens[2], OPCODE_ITYPE_ARITH)

    # Syntax: lw rd, offset(rs1) -> tokens: ['lw', 'rd', 'offset', 'rs1']
    elif inst == "lw":    return i_type(tokens[2], 0x2, tokens[1], tokens[3], OPCODE_LOAD)
    
    # Syntax: sw rs2, offset(rs1) -> tokens: ['sw', 'rs2', 'offset', 'rs1']
    elif inst == "sw":    return s_type(tokens[2], 0x2, tokens[1], tokens[3])

    raise ValueError(f"Unknown instruction encountered: {inst}")

# --- EXECUTION ENGINE ---
import sys
try:
    if not os.path.exists(INPUT_PATH):
        print(f"Error: Could not find the file at {os.path.abspath(INPUT_PATH)}")
        sys.exit(1)
    else:
        # --- EXPLICITLY DELETE PREVIOUS FILE IF IT EXISTS ---
        if os.path.exists(OUTPUT_PATH):
            os.remove(OUTPUT_PATH)
            print("Previous program.hex deleted successfully.")
            
        # --- GENERATE FRESH NEW FILE ---
        with open(INPUT_PATH, "r") as f_in, open(OUTPUT_PATH, "w") as f_out:
            for line in f_in:
                encoded_instruction = parse_line(line)
                if encoded_instruction is not None:
                    f_out.write(f"{encoded_instruction:08x}\n")
        print(f"Success! New Hex file saved to: {os.path.abspath(OUTPUT_PATH)}")
except Exception as e:
    print(f"Error during assembly: {e}")
    sys.exit(1)
