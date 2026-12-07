# RISC-V Processor with an Integrated Systolic Array Accelerator

This Verilog project integrates a five-stage, 32-bit RISC-V processor, a 4 KiB data RAM, and a 4×4 systolic array. All three run together in one RTL simulation. A RISC-V program writes the input matrices, starts the accelerator, and reads the product using ordinary `sw` and `lw` instructions.

## System architecture

```text
 Instruction ROM
       |
       v
 Five-stage RISC-V pipeline
       |
       v
 CPU-to-AXI controller
       |
       v
 Dual-slave AXI interconnect
       |
       +-- Slave 0 --> RAM controller --> 4 KiB data RAM
       |
       `-- Slave 1 --> Systolic controller --> 4×4 PE array --> Result SRAM
```

The integrated top module exposes a clock and an active-high reset. The CPU-to-AXI controller translates pipeline memory requests into single-beat, full-word transactions on an internal AXI4-Lite-style interface. The pipeline stalls while a memory operation is outstanding and resumes when the controller reports completion. [Top-level RTL](RISCV_single/src/Top/top.v)

The interconnect sends addresses with bits `[31:28]` equal to `0x8` to the accelerator. All other data addresses select the RAM controller. The data RAM holds 1,024 32-bit words and uses address bits `[11:2]` as its word index. Programs can use the first 4 KiB of the address space as the RAM window. The repository also contains a two-way cache and a prefetch table from an earlier memory subsystem experiment. The integrated top uses the direct CPU-to-AXI path shown above.

## Processor pipeline

| Stage | Responsibility |
| --- | --- |
| IF — Instruction fetch | Fetch the instruction from ROM and select the next program counter with branch prediction. |
| ID — Instruction decode | Decode the instruction, read the register file, and generate immediates and control signals. |
| EX — Execute | Run ALU operations, calculate effective addresses, and resolve branches and jumps. |
| MEM — Memory access | Issue RAM and accelerator reads and writes through the shared interconnect. |
| WB — Writeback | Write ALU results, load results, or return addresses to the register file. |

The pipeline includes forwarding, load-use hazard detection, and branch recovery. The integration test exercises the instruction sequence below and checks both memory targets at the system level. [Processor pipeline RTL](RISCV_single/src/Top/processor_pipeline.v)

## Systolic array accelerator

The array computes `C = A × B` with sixteen processing elements. Each element receives two unsigned 8-bit operands and accumulates products in an 18-bit sum. The controller loads the operand matrices, sequences the computation, and writes the sixteen sums to result SRAM. The CPU reads each sum as a zero-extended 32-bit word. [Processing element](RISCV_single/src/systolic_array/pe.v) · [Systolic controller](RISCV_single/src/systolic_array/systolic_controller.v)

### Accelerator memory map

| Byte address | Access | Operation |
| --- | --- | --- |
| `0x80000000`–`0x8000000C` | Write | Store one packed row of A at each of four word addresses. |
| `0x80000100`–`0x8000010C` | Write | Store one packed row of B at each of four word addresses. |
| `0x80000200` | Write | Start matrix multiplication. |
| `0x80000300`–`0x8000033C` | Read | Read one result at each of sixteen word addresses in row-major order. |

1. Write A and B using aligned word stores. Pack column 0 in bits `[7:0]` through column 3 in bits `[31:24]`. For example, pack the row `[1, 2, 3, 4]` as `0x04030201`.
2. Store to `0x80000200` after writing both matrices. The demo stores `1` to start the calculation.
3. Load result `C[row][column]` from `0x80000300 + 4 × (4 × row + column)`. Result reads wait while the array is busy, so the demo can issue the first load immediately after the start write.

## Repository layout

| Path under `RISCV_single/` | Contents |
| --- | --- |
| `src/Top/` | System top, processor pipeline, and earlier standalone top modules |
| `src/Fetch/`, `src/Decode/`, `src/Execute/`, `src/Pipeline/` | CPU datapath and pipeline control |
| `src/Branch_predictor/` | Branch predictor and target buffer |
| `src/Controllers/`, `src/Interconnects/`, `src/Memory/` | CPU-to-AXI controller, interconnect, RAM controller, and data RAM |
| `src/systolic_array/` | AXI slave, array controller, processing elements, operand storage, and result SRAM |
| `src/testbench/` | Integration test and standalone component benches |
| `assembler/`, `src/program.mem` | Assembly program, assembler, and simulation ROM image |
| `constraints.xdc` | Nexys A7-100T clock and reset pin assignments |

## Run the integration test

Install Icarus Verilog and make sure `iverilog` and `vvp` are on your path. Start from the repository root. The commands change to `RISCV_single/src` so the simulator can find the ROM and matrix initialization files.

### Bash

```bash
cd RISCV_single/src
iverilog -g2012 -s tb -o top_sim testbench/top_tb.v \
  Branch_predictor/*.v Controllers/*.v Decode/*.v Execute/*.v Fetch/*.v \
  Interconnects/*.v Memory/*.v Pipeline/*.v systolic_array/*.v \
  Top/processor_pipeline.v Top/top.v
vvp top_sim
```

### PowerShell

```powershell
Set-Location RISCV_single/src
$dirs = 'Branch_predictor','Controllers','Decode','Execute','Fetch','Interconnects','Memory','Pipeline','systolic_array'
$rtl = $dirs | ForEach-Object { Get-ChildItem $_ -Filter *.v | ForEach-Object FullName }
iverilog -g2012 -s tb -o top_sim testbench/top_tb.v @rtl Top/processor_pipeline.v Top/top.v
vvp top_sim
```

### Demo and expected result

The demo writes the values 1 through 16 into A in row order and supplies the B matrix shown below. It starts the accelerator and loads the sixteen entries of C into registers `x12`–`x27`.

```text
B = [ 1  2  3  4 ]      C = [  27   27   23   23 ]
    [ 4  3  2  1 ]          [  67   67   63   63 ]
    [ 2  1  4  3 ]          [ 107  107  103  103 ]
    [ 3  4  1  2 ]          [ 147  147  143  143 ]
```

The same program then stores `0x5A6` at RAM address `0x00000040` and reads it back into `x11`. The testbench checks all sixteen entries in the CPU register file, the successful RAM write and read handshakes, and the loaded RAM value. [Demo assembly](RISCV_single/assembler/integration_demo.asm) · [ROM image](RISCV_single/src/program.mem) · [Testbench](RISCV_single/src/testbench/top_tb.v)

```text
PASS: CPU read all 16 systolic results and completed the RAM round trip
```

### Waveforms

Generate a VCD from the same compiled simulation and open it in GTKWave.

```sh
vvp top_sim +vcd
gtkwave processor_system.vcd
```

The testbench exposes the CPU memory request and stall signals, AXI handshakes for each target, and accelerator start and busy signals under `tb.dut`.

## Verification and FPGA constraints

The documented result is from Icarus Verilog RTL simulation. The [Nexys A7-100T constraints](RISCV_single/constraints.xdc) assign the 100 MHz clock and center reset button. FPGA implementation and timing are outside the verification reported here. Some standalone benches under `src/testbench` use earlier module interfaces. Use the integration test above to check the current system.

## Author

**Kapish Eluri**

Integrated M.Tech, Electronics and Communication Engineering
