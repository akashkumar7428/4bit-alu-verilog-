# Week 4 – Synthesize and present

**Project:** 4-bit ALU in Verilog (VLSI track)
**Goal this week:** turn the RTL into real logic gates with Yosys, and check that the gates still behave like the RTL.

**Demo video:** _add link here_

## Results

| Measurement | Value |
|-------------|------:|
| Cells, hierarchy kept (`synth -top alu4`) | **96** |
| Cells, flattened (`synth -flatten -top alu4`) | **89** |
| Longest path, flattened | 12 gates |
| Flip-flops / latches | 0 / 0 |
| Week 3 testbench on the synthesized gates | PASS, 0 mismatches in 4096 checks |
| Formal equivalence, gates against RTL | proven |

Tool: Yosys 0.72. Full output: [`synth_report.txt`](synth_report.txt).

### Where the 96 cells are

| Part | Cells |
|------|------:|
| 4 full adders, 5 cells each (2 XOR + 3 NAND) | 20 |
| The rest of `alu4`: `b` inverter, logic, shifts, opcode mux and flags | 76 |
| **Total** | **96** |

### What the numbers mean

- **The adder is only about a fifth of the design.** Most gates select between the operations and compute the flags.
- **Flattening saves 7 cells.** With the module boundaries gone, Yosys can simplify logic across them.
- **There are no flip-flops or latches**, as expected: the ALU is purely combinational.
- **The longest path is 12 gates**, from `op[1]` to `zero`. The opcode decides whether `b` is inverted, the carry ripples through the adder, the mux picks the result, and only then can `zero` be computed.
- These are Yosys's generic gates, not cells from a real chip library. The counts are useful for comparing designs, but they are not an area in µm² or a delay in ns.

## Schematics

**RTL view**, before mapping to gates. The adder (`rca4`), the logic operators and the multiplexers (`$pmux`) are all visible:

![RTL schematic](schematic_rtl.svg)

**One full adder as gates.** The Week 1 equations became 2 XOR and 3 NAND gates:

![Full adder gates](schematic_full_adder.svg)

**The whole ALU as gates** (flattened, 89 cells): [`schematic_gates.svg`](schematic_gates.svg)

## How to run

Install the tools:
```bash
brew install icarus-verilog yosys graphviz        # macOS
sudo apt install iverilog yosys graphviz          # Ubuntu / WSL
```

Then, from this folder:
```bash
yosys -s synth.ys        # writes synth_report.txt and netlist.v
yosys -s schematic.ys    # draws the three schematics
yosys -s equiv.ys        # proves netlist.v matches the RTL
./demo.sh                # simulation + synthesis, one step at a time
```

Cell counts can differ slightly between Yosys versions.

## Files

| File | What it is |
|------|------------|
| `synth_report.txt` | Yosys `stat` output (hierarchical, then flattened) and longest path |
| `netlist.v` | The synthesized gates, as Verilog |
| `schematic_*.svg` | Schematics drawn by Yosys |
| `synth.ys`, `schematic.ys`, `equiv.ys` | Yosys scripts |
| `demo.sh` | Step-by-step demo |
