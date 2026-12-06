# 02 – IEEE-754 Single-Precision Adder

**Goal.** Design a combinational 32-bit floating-point adder (`fp_adder`, ports `a`, `b`, `s`) with round-to-nearest-even behaviour, and verify it against reference results.

**Design** (`src/fp_adder.v`). A purely combinational pipeline of stages: unpack sign/exponent/fraction (treating a zero exponent as denormal), align the smaller operand with a sticky bit, add in two's complement, convert back to sign-magnitude, normalize with a leading-zero count, round, and repack. Subtraction is done by flipping the sign of `b`.
`src/fp_adder_alt.v` is a second, more verbosely commented version of the same module (same module name, so compile only one at a time).

**Verification** (`tb/`, `data/`)
- `fp_adder__tb.v` – reads 10 000 vectors from `data/fp.hex` (4 words each: a, b, a+b, a−b) and counts mismatches.
- `fp_adder__tb2.sv` – up to 2 000 000 random pairs checked against SystemVerilog `shortreal` addition (skips Inf/NaN exponents).
- `fp_adder__tb3.sv` – directed corner cases plus random tests, via a `test_vector` task.

**Run** (verified with Icarus Verilog, from this folder; `tb.v` needs its `$readmemh` path edited to `data/fp.hex`):
```
iverilog -g2012 -o t src/fp_adder.v tb/fp_adder__tb.v && vvp t
```
Both `fp_adder.v` and `fp_adder_alt.v` printed "NO ERROR Found" on `fp_adder__tb.v`; `fp_adder__tb3.sv` also ran without reported errors.
