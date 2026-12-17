# 64-bit Pipelined ARM CPU

A 5-stage pipelined 64-bit ARM processor implemented in SystemVerilog,
built as a course project for Design of Digital Circuits and Systems.
It builds on a custom register file, ALU, and single-cycle CPU from
earlier labs.

## Features
- **5-stage pipeline:** IF, ID, EX, MEM, WB with full pipeline registers
- **Data forwarding:** EX/MEM and MEM/WB paths into both ALU operands,
  plus register-file write-through bypass in decode
- **Hazard detection:** load-use stalls via PC and IF/ID write control
- **Control flow:** CBZ, B.LT, B, BL, and BR, with pipeline flushing
  on taken branches
- **Flags:** NZCV flag registers updated by flag-setting instructions
- **Edge cases:** hardwired-zero register 31 and link-register writeback

## Structure
- `CPU.sv`: top-level pipelined datapath
- `forward`, `hazard`, `control`: forwarding, hazard, and control logic
- `regfile`, `alu`: register file and ALU from earlier labs

## Testing
Verified against provided instruction sequences by checking the final
register state in simulation.
