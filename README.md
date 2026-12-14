# Mini 8-Bit Accumulator-Based Computer (Verilog HDL)

A simulation-first teaching project implementing a small 8-bit accumulator-based computer. The CPU fetches 8-bit instructions, decodes them, performs ALU operations, reads/writes data memory, writes an output register, and halts.

## Instruction format

Each instruction is 8 bits wide:

- `instruction[7:5]`: 3-bit opcode
- `instruction[4:0]`: 5-bit immediate value or memory address

This gives unsigned immediate values and data-memory addresses from 0 to 31.

| Opcode | Mnemonic | Meaning |
|---|---|---|
| `000` | `LDI n` | Load immediate value `n` into the accumulator |
| `001` | `ADDI n` | Add immediate value `n` to the accumulator |
| `010` | `SUBI n` | Subtract immediate value `n` from the accumulator |
| `011` | `STA a` | Store the accumulator at data-memory address `a` |
| `100` | `LDA a` | Load data-memory address `a` into the accumulator |
| `101` | `OUT` | Copy the accumulator to the output register |
| `110` | `HLT` | Halt further CPU state updates |
| `111` | `ANDI n` | Bitwise AND the accumulator with immediate value `n` |

The ALU also implements OR, although the initial instruction set does not include an OR-immediate opcode.

## Default demonstration program

The program is initialized in `rtl/instruction_memory.v`:

```asm
LDI  10
ADDI 20
SUBI 5
STA  0
LDA  0
OUT
HLT
```

Expected final state:

- Accumulator: `25`
- Data memory location 0: `25`
- Output register (`result`): `25`
- `halted`: `1`

## Files

- `rtl/alu.v`: arithmetic and bitwise operations
- `rtl/accumulator.v`: 8-bit accumulator register
- `rtl/program_counter.v`: 5-bit program counter
- `rtl/instruction_memory.v`: 32 x 8-bit initialized instruction memory and demo program
- `rtl/data_memory.v`: 32 x 8-bit data memory
- `rtl/control_unit.v`: instruction decoder/control signals
- `rtl/cpu.v`: top-level integration
- `testbench/cpu_tb.v`: clock, reset, waveform dump and self-checking testbench

## Run with Icarus Verilog

From this project directory:

```bash
iverilog -g2012 -o cpu_sim \
  rtl/alu.v rtl/accumulator.v rtl/program_counter.v \
  rtl/instruction_memory.v rtl/data_memory.v \
  rtl/control_unit.v rtl/cpu.v testbench/cpu_tb.v
vvp cpu_sim
```

The testbench writes `cpu_waveform.vcd`. Open it with GTKWave:

```bash
gtkwave cpu_waveform.vcd
```

Expected console message includes `PASS: all expected final-state checks passed.`

## How to change the program

Edit the `mem[0]`, `mem[1]`, ... assignments inside `rtl/instruction_memory.v`. Encode an instruction by placing the 3-bit opcode in bits `[7:5]` and the 5-bit operand in bits `[4:0]`.

| Example | Binary | Hex |
|---|---|---|
| `LDI 10` | `00001010` | `8'h0A` |
| `ADDI 20` | `00110100` | `8'h34` |
| `SUBI 5` | `01000101` | `8'h45` |
| `STA 0` | `01100000` | `8'h60` |
| `LDA 0` | `10000000` | `8'h80` |
| `OUT` | `10100000` | `8'hA0` |
| `HLT` | `11000000` | `8'hC0` |

## Design limitations

- This is an educational, simulation-first CPU, not a full commercial processor.
- Instructions execute sequentially; there are no branches, stack, interrupts, or pipeline.
- Immediate operands are unsigned 5-bit values (0–31).
- Arithmetic results are 8-bit, so overflow wraps modulo 256; overflow flags are not implemented.
- Instruction memory is initialized with an `initial` block. FPGA synthesis support for memory initialization depends on the device/toolchain.
- Reset is active-high and asynchronous for the state elements. Data memory is cleared by reset.

## Suggested team split

1. ALU and accumulator: `alu.v`, `accumulator.v`
2. Program counter and memories: `program_counter.v`, `instruction_memory.v`, `data_memory.v`
3. Control unit and integration: `control_unit.v`, `cpu.v`
4. Testbench, testing, and documentation: `cpu_tb.v`, README and report

All team members should review the instruction encoding and module interfaces before integration.
