# 🖥️ RISC-V CPU Design (RV32I)

A 32-bit single-cycle RISC-V (RV32I subset) CPU core implemented in **SystemVerilog** and simulated with AMD Vivado (`xvlog`, `xelab`, `xsim`). Includes a custom Python assembler for assembling programs from assembly to machine code hex.


## Micro Architecture
https://drive.google.com/file/d/15DQunu_s0I5fTdfY9U49wbGMpKY85dbP/view?usp=sharing


---

## 📁 Project Structure

```
soc_design/
├── Makefile                # Build & simulation automation
├── flist/                  # Simulator filelists (rtl.f, sim.f)
├── rtl/                    # SystemVerilog RTL modules
│   ├── cpu_top.sv          # Top-level core datapath
│   ├── pc.sv               # Program Counter
│   ├── instr_mem.sv        # Instruction Memory
│   ├── decoder.sv          # Instruction Decoder
│   ├── control_unit.sv     # Control Unit
│   ├── reg_file.sv         # 32x32-bit Register File
│   ├── alu.sv              # Arithmetic Logic Unit
│   ├── sign_extender.sv    # Sign Extension Unit
│   ├── data_mem.sv         # Data Memory (RAM)
│   ├── includes/           # Constants & defines (riscv_defines.vh, alu_params.svh)
│   └── data/               # Assembly source (program.asm) & generated hex
├── software/               # Toolchain
│   ├── assemble.py         # Assembler (ASM -> HEX)
│   └── load_task.sv        # Hex loading testbench task
└── verif/                  # Verification
    └── sim/tb_cpu_core.sv  # Testbench
```

---

## 🚀 Quick Start

### Prerequisites
- **AMD Vivado** (`xvlog`, `xelab`, `xsim` in `PATH`)
- **Python 3**
- **GNU Make**

### Run Simulation
From the project root:

```bash
make
```

This automatically:
1. Assembles `rtl/data/program.asm` into `rtl/data/program.hex`
2. Compiles RTL and testbench with `xvlog`
3. Elaborates the design with `xelab`
4. Runs batch simulation with `xsim` and prints final register & memory values

---

## 📋 Make Commands

| Command | Action |
|---|---|
| `make` / `make sim` | Full flow: assemble, compile, elaborate, and run simulation |
| `make assemble` | Assemble `program.asm` into `program.hex` |
| `make compile_rtl` | Fast syntax check on RTL files |
| `make compile_tb` | Fast syntax check on testbench files |
| `make waves` / `make gui` | Run simulation and open Vivado waveform GUI |
| `make clean` | Delete simulation build artifacts and logs |
| `make help` | Show target summary |

---

## 📝 Supported Instructions (RV32I Subset)

- **R-Type:** `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra`, `slt`, `sltu`
- **I-Type:** `addi`, `andi`, `ori`, `xori`, `slli`, `srli`, `srai`, `slti`, `sltiu`
- **Load / Store:** `lw`, `sw`
- **Jump:** `jal`, `j` (pseudo-op: `jal x0, offset`)

---

## ✍️ Running Custom Code

1. Write your RISC-V assembly in:
   ```
   rtl/data/program.asm
   ```
2. Run `make` to assemble and simulate:
   ```bash
   make
   ```
3. Inspect register (`Regs[x]`) and memory values in the simulation output.
