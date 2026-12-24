# 4-bit ALU in SystemVerilog

A 4-bit Arithmetic and Logic Unit with 14 operations and four flags, built up from half adders and prepared for the DE0-Nano FPGA board.

![One adder working out 3 - 5, bit by bit, with its flags](docs/demo.gif)

## Highlights

- **One adder does all the arithmetic.** ADD, SUB, INC and NEG share a single ripple carry adder. Only its inputs and carry-in change.
- **Self-checking tests.** Three testbenches compare every output with the expected value and count errors. All report 0 errors.
- **Fits a small FPGA.** The board version uses 78 of 22,320 logic elements and meets timing at 50 MHz.

## Operations

| OpCode | Operation | Result | Flags |
| --- | --- | --- | --- |
| `0000` | AND | `A & B` | Z, N |
| `0001` | OR | `A \| B` | Z, N |
| `0010` | XOR | `A ^ B` | Z, N |
| `0011` | NOT A | `~A` | Z, N |
| `0100` | ADD | `A + B` | Z, V, C, N |
| `0101` | SUB | `A - B` | Z, V, C, N |
| `0110` | INC A | `A + 1` | Z, V, C, N |
| `0111` | NEG A | `0 - A` | Z, V, C, N |
| `1000` | Logical shift left | `A << 1` | Z, C, N |
| `1001` | Logical shift right | `A >> 1` | Z, N |
| `1010` | Arithmetic shift right | `{A[3], A[3:1]}` | Z, N |
| `1011` | Rotate left | `{A[2:0], A[3]}` | Z, N |
| `1100` | Equal | `A == B` | Z |
| `1101` | Greater than, unsigned | `A > B` | Z |

Z is zero, V is signed overflow, C is carry and N is negative. For SUB and NEG, C = 1 means no borrow. Opcodes `1110` and `1111` are unused and give all zeros.

## How one adder subtracts

In two's complement, `-B = ~B + 1`, so `A - B = A + ~B + 1`. The `~B` goes into the second adder input and the `+ 1` comes from the carry-in.

| Operation | x | y | Carry-in |
| --- | --- | --- | ---: |
| ADD | `A` | `B` | 0 |
| SUB | `A` | `~B` | 1 |
| INC A | `A` | `0000` | 1 |
| NEG A | `0000` | `~A` | 1 |

The animation above works through 3 − 5 this way. The complete ALU chooses the adder inputs, the result and the flags from the opcode:

![alu4 block diagram](docs/alu4.png)

The adder is a chain of four full adders, each made from two half adders and an OR gate:

![rca4 block diagram](docs/rca4.png)

## Tests

| Testbench | Covers | Result |
| --- | --- | --- |
| `tb_rca4` | All 512 adder input combinations | 0 errors |
| `tb_alu4` | 32 tests, two for every opcode, with each flag set and cleared | 0 errors |
| `tb_alu_top` | Key presses, LED display, switch changes and reset | 0 errors |

![ModelSim waveform of tb_alu4](docs/waveform.png)

Run them in ModelSim from the repository root:

```text
vlib work
vlog -sv rtl/*.sv fpga/*.sv tb/*.sv
vsim -c -do "run -all; quit -f" tb_alu4
```

Replace `tb_alu4` with `tb_rca4` or `tb_alu_top` for the others.

## On the DE0-Nano

![alu_top block diagram](docs/alu_top.png)

The board has four switches, so the values go in one at a time:

1. Set `SW[3:0]` to A and press `KEY[0]`.
2. Set B and press `KEY[0]`.
3. Set the opcode and press `KEY[0]`. The LEDs show Z, V, C, N and the 4-bit result.
4. Press `KEY[0]` to start again. `KEY[1]` resets at any time.

To build it, open `fpga/alu_top.qpf` in Quartus Prime (built with 23.1 Lite) and compile. Pin assignments are already in the project.

## Files

| Folder | Contents |
| --- | --- |
| `rtl/` | `half_adder`, `full_adder`, `rca4` and `alu4` |
| `fpga/` | Board top level, button and register modules, and the Quartus project |
| `tb/` | The three testbenches |

## Team

Omar Elnabawy, Yassin Islam, Yahya Osama and Nourhan Emad.

Made for CIE 239, Digital Design and Computer Architecture, at Zewail City, Fall 2026. The board top level, button circuit, register and adder testbench began from course lab material.
