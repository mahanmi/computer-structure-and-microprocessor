# Computer Structure & Microprocessor (25-754)

| | |
|---|---|
| **University** | Sharif University of Technology |
| **Department** | Electrical Engineering |
| **Course no.** | 25-754 |
| **Semester** | Spring 2024–2025 |
| **Instructor** | MohammadReza Movahhedin |
| **Student** | Mahan Majlesi (402170516) |

## About
Lab work for a computer-architecture course: sequential arithmetic, floating-point hardware, MIPS assembly, and Verilog implementations of single-cycle and multi-cycle MIPS processors.

## Projects
| # | Folder | Goal |
|---|---|---|
| 1 | [01-sequential-multipliers](01-sequential-multipliers) | Four shift-and-add multipliers (unsigned, signed, parameterized). |
| 2 | [02-fp-adder](02-fp-adder) | Combinational IEEE-754 single-precision adder with rounding. |
| 3 | [03-mips-assembly](03-mips-assembly) | 64-bit unsigned addition in MIPS assembly. |
| 4 | [04-single-cycle-mips](04-single-cycle-mips) | Single-cycle MIPS CPU in Verilog, tested with basic and insertion-sort programs. |
| 5 | [05-multi-cycle-mips](05-multi-cycle-mips) | Multi-cycle MIPS CPU with FSM controller, `multu`, `jal/jalr`. |

(Folder numbers are for ordering; the original course folders were Lab1–Lab4 and a multi-cycle MIPS lab, which the handout numbers as experiment 5.)

## Tools
Verilog / SystemVerilog, MIPS assembly. Simulation checked with Icarus Verilog; see each project's README for the small changes the testbenches need (file paths, clock idiom).

## Note
This repository contains only my own work. Lab manuals, slides and other course materials are not included. The test programs, test vectors and testbench skeletons come with the lab assignments and are kept only so the designs can be re-run.
