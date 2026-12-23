# 🖥️ ARM-1 — 8-Bit Microprocessor

<div align="center">

![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)
![Logisim](https://img.shields.io/badge/Simulation-Logisim-brightgreen?style=flat-square)
![SystemVerilog](https://img.shields.io/badge/HDL-SystemVerilog-orange?style=flat-square)
![Proteus](https://img.shields.io/badge/PCB-Proteus-red?style=flat-square)
![Status](https://img.shields.io/badge/Status-Complete-success?style=flat-square)

**A fully custom 8-bit CPU — designed from scratch, simulated in Logisim, implemented as a multi-cycle design in SystemVerilog, and realized as a physical PCB.**

</div>

---

## 📸 Project Gallery

### Logisim — Digital Circuit Simulation
![Logisim Simulation](logisim.png)

### PCB — Proteus Design & Physical Implementation
![PCB Design on Proteus](pcb_design_proteus.png)
![PCB After Implementation](pcb_after_implementation.jpeg)
![PCB](pcb.png)

---

## 📁 Project Structure

```
8-Bit-Microprocessor-PCB-SystemVerilog/
│
├── PCB_8/                          # Proteus schematic & PCB layout files
├── Logisim/                        # .circ simulation files (full datapath)
├── SystemVerilog/                  # RTL source files + one testbench per module
├── Presentations/                  # Project slides
├── Report/                         # Full technical documentation
└── *.png / *.jpeg                  # Project screenshots
```

---

## ⚙️ Architecture Overview

The ARM-1 is an **accumulator-based, multi-cycle processor** built on a Von Neumann memory model.

| Property | Value |
|---|---|
| Data Width | 8 bits |
| Instruction Width | 8 bits (4-bit opcode + 4-bit address) |
| Memory | 16 × 8 RAM (shared instruction/data) |
| Execution Model | Multi-cycle (Fetch → Decode → Execute) |
| Control Unit | Hardwired FSM |
| ALU Operations | Addition, Subtraction |
| Output | 8-bit binary display via 7-segment |

---

## 📋 Instruction Set (ISA)

| Opcode | Mnemonic | Operation |
|--------|----------|-----------|
| `0000` | `LDA addr` | AC ← M[addr] |
| `0001` | `ADD addr` | AC ← AC + M[addr] |
| `0010` | `SUB addr` | AC ← AC − M[addr] |
| `0101` | `STR addr` | M[addr] ← AC |
| `1110` | `OUT` | O ← AC |
| `1111` | `HLT` | Halt execution |

---

## 🔬 Implementation Layers

### 1️⃣ Logisim — Gate-Level Simulation
- Full datapath built from logic gates: PC, IR, ALU, AC, B register, Control Unit
- Ring counter FSM cycling through T1 (Fetch) → T2 (Decode) → T3 (Execute)
- Hardwired decoder asserting control signals per instruction per state

### 2️⃣ SystemVerilog — Multi-Cycle RTL
- Same accumulator datapath and instruction set as the Logisim design
- One-hot ring counter with six states: T0 fetch, T1 increment PC, T2–T4 execute, T5 idle
- Hardwired `ControlUnit`; `HLT` freezes the ring counter so the CPU stays stopped
- 256 × 8 RAM, of which instructions can address the first 16 bytes (4-bit operand)
- Self-checking testbench for every module; `ARM_I_TB` runs an ADD and a SUB program and checks the output, accumulator, memory and PC

Trace of the preloaded program (`M[9] = 5`, `M[A] = 3`):

| Clock cycle | Instruction | Result |
|---|---|---|
| 4 | `LDA 9` | AC = 5 |
| 10–11 | `ADD A` | B = 3, then AC = 8 |
| 16 | `STR B` | M[B] = 8 |
| 21 | `OUT` | Display = 8 |
| 26 | `HLT` | CPU stopped, PC = 5 |

For a pipelined design with forwarding, stalling and flushing, see [32-Bit-Pipelined-Processor](https://github.com/OmarIhabShehab/32-Bit-Pipelined-Processor).

### 3️⃣ PCB — Physical Realization (Proteus)
- **Dual-layer routing** — horizontal buses on top copper (red), vertical on bottom (blue)
- **Component grouping** — ALU ICs placed adjacent to A/B register ICs to minimize propagation delay
- **Power Distribution Network (PDN)** — bypass capacitors near IC power pins to suppress switching noise
- FR4 substrate with 7-segment display output

---

## 🛠️ Tools Used

| Tool | Purpose |
|------|---------|
| Logisim | Gate-level digital circuit simulation |
| SystemVerilog + ModelSim / Icarus Verilog | RTL design & simulation |
| Proteus | PCB schematic & layout design |
| Git | Version control |

---

## 🚀 How to Run

### Logisim
1. Install [Logisim Evolution](https://github.com/logisim-evolution/logisim-evolution)
2. Open `Logisim/arm-1.circ`
3. Load a program into RAM and start the clock

### SystemVerilog
```bash
cd SystemVerilog

# Using Icarus Verilog 12 (MSYS2 UCRT64: pacman -S mingw-w64-ucrt-x86_64-iverilog mingw-w64-ucrt-x86_64-bzip2)
iverilog -g2012 -s ARM_I_TB -o sim.vvp *.sv && vvp -n sim.vvp

# Using ModelSim / QuestaSim
vlib work
vlog -sv *.sv
vsim -c ARM_I_TB -do "onbreak {quit -f}; run -all"

# Replace ARM_I_TB with tb_ALU, tb_ControlUnit, ... to run a single module test
# simulation_log.txt holds the Icarus Verilog output of all seven testbenches
```

### PCB
- Open `PCB_8/8 bit computer.pdsprj` in Proteus 8+
- Run simulation or export Gerber files for manufacturing

---

## 👥 Team

Undergraduate project — Communications & Information Dept.
**University of Science and Technology, Zewail City**
Academic Year 2025/2026 | Supervisor: DR. Elmahdy Maree

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
