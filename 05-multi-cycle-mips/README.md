# 05 – Multi-Cycle MIPS Processor

**Goal.** Implement a multi-cycle MIPS CPU in Verilog: complete the controller for a given datapath, then extend datapath and controller with extra instructions, running each instruction in as few cycles as possible (clock period given as 2.5 ns, with stated memory/register-file/ALU delays).

**Required instruction set** (per the lab handout, summarized)
- R: `add, sub, addu, subu, and, or, xor, nor, slt, sltu, jr, jalr, multu, mfhi, mflo`
- I: `beq, bne, lw, sw, addi, addiu, slti, sltiu, andi, ori, xori, lui`
- J: `j, jal`
Signed-overflow exceptions are ignored.

**Organization** (`src/multi_cycle_mips.v`). Single file with: the top module `multi_cycle_mips` (datapath plus a state-machine controller with per-instruction states such as fetch, decode, ALU, load/store, branch, jump-register, `lui`, multiply and `mfhi/mflo`), `my_alu`, `reg_file`, and a 32×32 shift-add `multiplier` (about 32 cycles) used by `multu`. Memory is external to the CPU (ports `mem_addr`, `mem_read_data`, `mem_write_data`, `mem_read`, `mem_write`) and provided by an `async_mem` model in each testbench.

**Tests** (`tb/`, programs in `programs/`): `basic` (core ALU/memory ops), `advanced` (multu/mfhi/mflo, `j`, `jal`, `jr`, `jalr`), `isort` (insertion sort). Each testbench loads a `.hex` image and compares memory contents with expected values.

**Run** (verified with Icarus Verilog, after pointing `$readmemh` to `programs/...` and using `always #1.25 clk = ~clk;`):
```
iverilog -g2012 -o x src/multi_cycle_mips.v tb/multi_cycle_mips__tb_advanced.v && vvp x
```
All three programs finished with every compared word reported "Okay" / zero errors.
