# 04 – Single-Cycle MIPS Processor

**Goal.** Implement a single-cycle MIPS CPU in Verilog and check it with two assembly programs.

**Supported instructions** (from the header of the source): `add(u)`, `sub(u)`, `and`, `or`, `xor`, `nor`, `slt`, `sltu`, `beq`, `bne`, `lw`, `sw`, `addi(u)`, `slti`, `sltiu`, `andi`, `ori`, `xori`, `lui`.

**Organization** (`src/`)
- `single_cycle_mips.v` – top module (PC, combinational controller decoding `op`/`func`, datapath) plus `my_alu` with a 4-bit operation code (ADD, SUB, SLT, SLTU, AND, OR, NOR, XOR, LUI).
- `building_blocks.v` – `async_mem` (asynchronous-read memory, used for instruction and data memory) and `reg_file`.

**Tests** (`tb/`, programs in `programs/`)
- `basic` – exercises each instruction and stores results to memory; the testbench prints the stored words (compare with the `.asm`/`.cod` listings by eye).
- `isort` – insertion sort of 96 numbers; the testbench checks the result is sorted and matches `exp_sorted_numbers.hex`.

Program files: `.asm` source (basic only), `.cod`/`.dsm` listings and `.hex` memory images.

**Run** (verified with Icarus Verilog, after pointing the `$readmemh` paths in the testbenches to `programs/...` and using `always #5 clk = ~clk;`):
```
iverilog -g2012 -o s src/*.v tb/single_cycle_mips__tb_isort.v && vvp s
```
`isort` reported "PASS1, All Sorted!" and "Pass2, Output Matches the expected Numbers!".
