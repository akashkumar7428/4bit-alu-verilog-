# Week 2 – The ALU

**Project:** 4-bit ALU in Verilog (VLSI track)
**Goal this week:** combine add, subtract, logic and shift operations behind a 3-bit opcode, with status flags.

## Files

| File | What it is |
|------|------------|
| `design.v` | RTL: `alu4`, plus `full_adder` and `rca4` reused from Week 1 |
| `tb.v` | Self-checking testbench: 13 readable examples + all 2048 input combinations |
| `block_diagram.svg` | Block diagram of the ALU |

## Block diagram

![ALU block diagram](block_diagram.svg)

All operations are computed in parallel. The opcode only selects which one reaches `result`.

## Operations

| `op` | Operation | `result` | `carry` |
|------|-----------|----------|---------|
| `000` | ADD | `a + b` | carry out |
| `001` | SUB | `a - b` | carry out (1 = no borrow) |
| `010` | AND | `a & b` | 0 |
| `011` | OR | `a \| b` | 0 |
| `100` | XOR | `a ^ b` | 0 |
| `101` | SHL | `a << 1` | bit shifted out, `a[3]` |
| `110` | SHR | `a >> 1` (logical) | bit shifted out, `a[0]` |
| `111` | reserved | `0000` | 0 |

Shifts move `a` by one position and ignore `b`.

## How it works

### Subtraction with two's complement
To negate a number, invert its bits and add 1. So:

```
a - b = a + (~b) + 1
```

One adder can do both jobs. When `op` is SUB, the signal `sub` is 1. It inverts `b` through XOR gates and also feeds the adder's `cin`, which supplies the "+ 1".

Example, 7 - 3: `0111 + 1100 + 1 = 1 0100`. The result is 4 with carry out 1.

### Flags

- **Zero:** `result` is `0000`, for any operation.
- **Carry:** the *unsigned* answer went out of range on ADD (above 15). On SUB, 1 means no borrow (`a >= b`) and 0 means a borrow. Some processors define this the other way round.
- **Overflow:** the *signed* answer does not fit in -8 to 7. This happens when both adder inputs have the same sign but the sum has the opposite sign. It is 0 for logic and shift operations.

Carry and overflow are independent:

| Example | Result | Carry | Overflow | Why |
|---------|--------|-------|----------|-----|
| `1111 + 0001` | `0000` | 1 | 0 | Unsigned 15 + 1 does not fit; signed -1 + 1 = 0 does |
| `0111 + 0001` | `1000` | 0 | 1 | Unsigned 7 + 1 = 8 fits; signed 8 does not |

### No latches
The `always @(*)` block gives every output a default value before the `case`, and the `case` has a `default`. Every output is therefore always assigned, so the logic stays combinational.

## How to run

**EDA Playground:** paste `design.v` into the right pane (Design) and `tb.v` into the left pane (Testbench). Pick *Icarus Verilog*, tick *Open EPWave after run*, then click **Run**.

**On a laptop with Icarus Verilog:**
```bash
iverilog -o sim design.v tb.v
vvp sim
gtkwave dump.vcd      # optional, to view the waveform
```

The 13 examples are the first 130 ns of the waveform.

## Verification

All 8 opcodes × 16 values of `a` × 16 values of `b` = **2048** cases are checked for `result` and all three flags. The expected values come from integer arithmetic in the testbench, not from the ALU's own logic.

**Result: 0 errors.**
