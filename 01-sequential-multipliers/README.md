# 01 – Sequential Multipliers

**Goal.** Build 8-bit sequential (shift-and-add) multipliers in Verilog and refine them step by step, ending with a parameterized signed multiplier.

**Implementations** (`src/`). All share the interface `clk, start, A, B -> Product, ready`.

| Module | Idea |
|---|---|
| `multiplier1` | Unsigned; 16-bit multiplicand shifts left, multiplier shifts right, 16-bit adder. |
| `multiplier2` | Unsigned; 8-bit adder, product register shifts right and holds the multiplier in its low half. |
| `multiplier3` | Signed (two's complement); same datapath, but the last step subtracts instead of adds. |
| `multiplier4` | Signed, parameterized width (`nb`, default 32); `ready` is a register set at the final step. |

**Testbenches** (`tb/`). One per design: 100 random operand pairs, each result compared with the `*` operator and printed as `OK` / `ERROR`.

**Run** (verified with Icarus Verilog):
```
iverilog -g2012 -o m3 src/multiplier3.v tb/multiplier3__tb.v && vvp m3
```
Note: testbenches 1 and 2 (and the other labs) generate the clock with `always @(clk) clk <= #5 ~clk;`, which relies on an initial clock event at time 0 (as in commercial simulators). Icarus does not produce that event and the clock never toggles; replacing it with `always #5 clk = ~clk;` makes them run. With that change all four designs passed 100/100 tests.
