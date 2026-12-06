# 03 – MIPS Assembly: 64-bit Unsigned Addition

**Goal.** Warm-up in MIPS assembly: add two 64-bit unsigned numbers using only 32-bit instructions.

**Program** (`src/64bit_Add_Unsigned.asm`). Loads two 64-bit constants into register pairs (`$t1:$t0` and `$t3:$t2`, high:low) with `lui`/`ori`, adds the low words with `addu`, detects the carry with `sltu`, and folds it into the high-word sum. Result: high word in `$t5`, low word in `$t4`.

No testbench or simulator output is included; the program has not been run as part of this repository.
