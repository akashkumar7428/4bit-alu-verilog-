# Week 1 – Building blocks

**Project:** 4-bit ALU in Verilog (VLSI track)
**Goal this week:** build and test the smallest pieces: a 1-bit full adder and a 4-bit ripple-carry adder.

## Files

| File | What it is |
|------|------------|
| `design.v` | RTL: `full_adder` (1-bit) and `rca4` (4-bit ripple-carry adder built from 4 full adders) |
| `tb.v` | Self-checking testbench: full adder truth table (8 cases) + every 4-bit input combination (512 cases) |
| `wave_full_adder.png` | Waveform: full adder stepping through all 8 input combinations |
| `wave_rca4.png` | Waveform: 4-bit adder, including internal carries `c1`, `c2`, `c3` |

## How to run

**EDA Playground:** paste `design.v` into the right pane (Design) and `tb.v` into the left pane (Testbench). Pick *Icarus Verilog*, tick *Open EPWave after run*, then click **Run**.

**On a laptop with Icarus Verilog:**
```bash
iverilog -o sim design.v tb.v
vvp sim
gtkwave dump.vcd      # optional, to view the waveform
```

**Output:**
```
--- 1-bit full adder truth table ---
 a b cin | cout sum
 0 0  0  |   0   0
 0 0  1  |   0   1
 0 1  0  |   0   1
 0 1  1  |   1   0
 1 0  0  |   0   1
 1 0  1  |   1   0
 1 1  0  |   1   0
 1 1  1  |   1   1

--- 4-bit ripple-carry adder: testing all 512 combinations ---

Sample results:
   3 +  5 + 0 = cout 0 sum  8
   9 +  7 + 0 = cout 1 sum  0
  15 +  0 + 1 = cout 1 sum  0  (carry ripples through all 4 bits)
  15 + 15 + 1 = cout 1 sum 15

ALL TESTS PASSED (8 + 512 cases)
```

## Design

### 1-bit full adder
A full adder adds three bits (`a`, `b` and the incoming carry `cin`) and outputs a `sum` bit and a carry-out `cout`.

```
sum  = a ^ b ^ cin
cout = (a & b) | ((a ^ b) & cin)
```

- `a & b` means the bit **generates** a carry by itself (1 + 1).
- `a ^ b` means the bit **propagates** an incoming carry (exactly one input is 1, so a carry-in pushes it over).

### 4-bit ripple-carry adder
Four full adders sit in a chain. Bit 0 takes the external `cin`. Each stage's `cout` becomes the next stage's `cin` (wires `c1`, `c2`, `c3`). The last stage's carry is the adder's `cout`. The 5-bit result is `{cout, sum}`.

```
  a[3] b[3]     a[2] b[2]     a[1] b[1]     a[0] b[0]
    |   |         |   |         |   |         |   |
  +-------+ c3  +-------+ c2  +-------+ c1  +-------+
  |  FA3  |<----|  FA2  |<----|  FA1  |<----|  FA0  |<---- cin
  +-------+     +-------+     +-------+     +-------+
   |    |          |             |             |
 cout sum[3]     sum[2]        sum[1]        sum[0]
```

## Carry propagation

In a ripple-carry adder, **each bit has to wait for the carry from the bit before it**. Bit 1 can't finish until bit 0 has produced `c1`. Bit 2 waits for `c2`, and so on. The carry "ripples" from the least significant bit (LSB) to the most significant bit (MSB), like a row of falling dominoes.

**Worst case example:** `1111 + 0000 + cin=1`
- FA0: 1 + 0 + 1 = 10 → sum 0, carry 1
- FA1: 1 + 0 + 1 = 10 → sum 0, carry 1
- FA2: 1 + 0 + 1 = 10 → sum 0, carry 1
- FA3: 1 + 0 + 1 = 10 → sum 0, **cout 1**

Result: `1 0000` = 16. Every bit propagates the carry, so it passes through all four stages before `cout` is correct. This is the **critical path**.

**Why it matters:**
- Delay grows **linearly** with width: an N-bit ripple adder needs about N carry delays. 4 bits is fine, but 32 or 64 bits gets slow.
- Until the carry arrives, the upper sum bits can briefly show wrong values (glitches) before settling.
- Faster adders, such as the **carry-lookahead adder**, compute the carries in parallel from the generate (`a & b`) and propagate (`a ^ b`) signals instead of waiting for them to ripple.

**Upside:** the ripple-carry adder is the simplest and smallest adder (just N full adders). That's why it's the right building block for this 4-bit ALU.

## Verification

- **Full adder:** all 8 input combinations checked against `a + b + cin`.
- **4-bit adder:** all 2⁴ × 2⁴ × 2 = **512** combinations of `a`, `b` and `cin` checked against `a + b + cin`. Any mismatch is printed and counted.
- **Result: 0 errors.**

## Waveforms

Full adder (all 8 input combinations, 10 ns each):

![Full adder waveform](wave_full_adder.png)

4-bit adder (end of the exhaustive sweep, then the sample cases). The internal carries `c1`–`c3` show the carry chain:

![4-bit adder waveform](wave_rca4.png)
