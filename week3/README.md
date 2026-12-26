# Week 3 – Self-checking testbench

**Project:** 4-bit ALU in Verilog (VLSI track)
**Goal this week:** let the testbench prove the design is correct, with no need to read waveforms by eye.

## Files

| File | What it is |
|------|------------|
| `tb_alu.v` | Self-checking testbench with a reference model |
| `sim_log.txt` | Simulation output, ending in `RESULT: PASS` |

The design under test is the Week 2 ALU, [`../week2/design.v`](../week2/design.v), unchanged.

## How to run

**On a laptop with Icarus Verilog**, from this folder:
```bash
iverilog -Wall -o sim ../week2/design.v tb_alu.v
vvp sim | tee sim_log.txt
```

**EDA Playground:** paste `week2/design.v` into the right pane (Design) and `tb_alu.v` into the left pane (Testbench). Pick *Icarus Verilog*, tick *Open EPWave after run*, then click **Run**.

## How it works

```
            +--> alu4 (DUT) --------> result, Z, C, V --+
op, a, b ---|                                           |--> compare --> count --> PASS / FAIL
            +--> reference model ---> result, Z, C, V --+
```

1. **Drive:** a loop applies every combination of `op`, `a` and `b`.
2. **Predict:** the reference model works out the correct outputs.
3. **Compare:** `result` and all three flags are checked with `!==`, so an unknown `X` or `Z` also counts as a mismatch.
4. **Report:** the first 10 mismatches are printed and all are counted. The run ends with `RESULT: PASS` or `RESULT: FAIL`.

### Reference model
The model gets the same answers in a different way from the RTL. If it copied the RTL's logic, it would copy its bugs too.

| Output | RTL (`design.v`) | Reference model (`tb_alu.v`) |
|--------|------------------|------------------------------|
| SUB | `a + ~b + 1` in a ripple-carry adder | integer `a - b` |
| Carry (ADD) | carry out of the last full adder | is the exact answer above 15? |
| Carry (SUB) | carry out of the last full adder | is `a >= b`? |
| Overflow | compares sign bits | is the exact signed answer outside -8 to 7? |
| Shifts | moves bits | multiplies or divides by 2 |

### Why 4096 checks?
A 3-bit opcode and two 4-bit inputs make 11 input bits, so there are 2¹¹ = **2048** different combinations. The testbench applies all of them twice, giving **4096** checks:

- **Pass 1** counts up.
- **Pass 2** counts down, so each input follows a different one.

The ALU is combinational, so its answers must not depend on the order of the inputs.

## Result

```
Total checks: 4096, mismatches: 0
RESULT: PASS
```

The testbench found no bugs in the Week 2 ALU, so the design needed no fixes.

## Testing the testbench

A testbench that always prints PASS proves nothing. To check that this one can fail, bugs were put into temporary copies of `design.v`, one at a time:

| Bug added on purpose | Mismatches | Result |
|----------------------|-----------:|--------|
| SUB without the "+ 1" (`cin` tied to 0) | 512 | FAIL |
| Carry flag inverted for ADD and SUB | 1024 | FAIL |
| Overflow ignores the sign of the sum | 256 | FAIL |
| SHR copies the sign bit instead of shifting in 0 | 256 | FAIL |
| Zero flag looks at the adder, not `result` | 932 | FAIL |
| OR replaced by XOR | 350 | FAIL |
| `carry` default removed (creates a latch) | 1280 | FAIL |

All seven were caught. For example, the first one printed:

```
MISMATCH t=2570 ns SUB  a=0000 b=0000 | DUT 1111 Z0 C0 V0 | REF 0000 Z1 C1 V0
```
