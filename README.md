# t1c_riscv_cpu

A Quartus-based RV32I RISC-V CPU implementation for the E-Yantra project.

## Overview

This repository contains the Verilog source for a 32-bit RV32I processor along with the top-level integration logic, memory modules, and a test assembly program used for verification.

## Project structure

- `code/t1c_riscv_cpu.v` - top-level wrapper
- `code/riscv_cpu.v` - CPU core integration
- `code/instr_mem.v` - instruction memory
- `code/data_mem.v` - data memory
- `code/rv32i_test.s` - RV32I test program
- `t1c_riscv_cpu.qpf` / `t1c_riscv_cpu.qsf` - Quartus project files
- `simulation/` - simulation-related files
- `output_files/` - Quartus build outputs

## Notes

- The design supports the RV32I instruction set used in the included test program.
- The project is intended to be opened and built in Intel Quartus Prime.

## License

No license file is currently included in the repository.