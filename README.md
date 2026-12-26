# 4-bit ALU in Verilog

A 4-bit arithmetic logic unit: designed in Verilog, checked by a self-checking testbench, and synthesized to gates with Yosys.
Altrion Winter Cohort 01, VLSI track.

**Demo video:** _add link here_

![ALU block diagram](week2/block_diagram.svg)

## Features

- **7 operations**, selected by a 3-bit opcode: ADD, SUB, AND, OR, XOR, shift left, shift right
- **3 flags:** Zero, Carry and Overflow
- **One ripple-carry adder** for both ADD and SUB, using two's complement

| `op` | 000 | 001 | 010 | 011 | 100 | 101 | 110 | 111 |
|------|-----|-----|-----|-----|-----|-----|-----|-----|
| Operation | ADD | SUB | AND | OR | XOR | SHL | SHR | reserved (0) |

## Results

| Check | Result |
|-------|--------|
| RTL simulation: all 2048 input combinations, each run twice | PASS, 0 mismatches |
| Synthesis (Yosys, generic gates) | 96 cells, or 89 flattened; no latches |
| Same testbench on the synthesized gates | PASS, 0 mismatches |
| Formal equivalence, gates against RTL | proven |

## How to run

Needs Icarus Verilog and Yosys.

```bash
# simulate
cd week3
iverilog -o sim ../week2/design.v tb_alu.v
vvp sim

# synthesize
cd ../week4
yosys -s synth.ys
```

Or run `week4/demo.sh` to go through simulation and synthesis step by step.

## Week by week

| Week | Topic | Folder |
|------|-------|--------|
| 1 | Building blocks: full adder + 4-bit ripple-carry adder | [week1](week1/) |
| 2 | The ALU: 7 operations, 3-bit opcode, Zero/Carry/Overflow flags | [week2](week2/) |
| 3 | Self-checking testbench: reference model, 4096 checks | [week3](week3/) |
| 4 | Synthesis with Yosys: cell count, schematics, gate-level checks | [week4](week4/) |
