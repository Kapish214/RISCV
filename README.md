# RISC-V Processor with a Systolic Array Accelerator

This Verilog design connects a five-stage, 32-bit RISC-V processor to data RAM and a 4×4 matrix-multiplication accelerator. Software writes matrix rows, starts the accelerator and reads the result with ordinary word stores and loads.

## Architecture

```text
Instruction ROM -> RISC-V pipeline -> CPU-to-AXI controller -> AXI interconnect
                                                                 |-- RAM controller -> data RAM
                                                                 `-- Systolic slave -> 4x4 array -> result SRAM
```

[`RISCV_single/src/Top/top.v`](RISCV_single/src/Top/top.v) is the integrated top level. It routes addresses having bits `[31:28]` equal to `0x8` to the accelerator and other data addresses to RAM. The top level uses single-beat, full-word transactions over an internal AXI4-Lite-style interface. The cache and prefetcher source files are for the earlier memory subsystem variant.

### Accelerator memory map

| Byte address | Access | Operation |
| --- | --- | --- |
| `0x80000000`–`0x8000000C` | Write | Four rows of matrix A |
| `0x80000100`–`0x8000010C` | Write | Four rows of matrix B |
| `0x80000200` | Write | Start multiplication |
| `0x80000300`–`0x8000033C` | Read | Sixteen 32-bit results in row-major order |

Use aligned word addresses. Each input row is packed into one word, with column 0 in bits `[7:0]` and column 3 in bits `[31:24]`. Result reads wait while the accelerator is busy.

## Run the integration test

Install Icarus Verilog and make `iverilog` and `vvp` available on your path. Run the simulation from `RISCV_single/src` so the instruction and matrix initialization files resolve.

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

The checked-in [assembly program](RISCV_single/assembler/integration_demo.asm) and [ROM image](RISCV_single/src/program.mem) exercise both slaves in one CPU run. The testbench checks all 16 multiplication results in CPU registers, successful RAM write and read responses, and the value loaded from RAM after the accelerator accesses.

```text
PASS: CPU read all 16 systolic results and completed the RAM round trip
```

Run `vvp top_sim +vcd` to produce `processor_system.vcd` for GTKWave. Some older standalone benches under `src/testbench` still target earlier module interfaces. The integration test above is the supported check for this top level.

[`RISCV_single/constraints.xdc`](RISCV_single/constraints.xdc) records the Nexys A7-100T clock and reset pin assignments. The verification documented here covers RTL simulation.

## Author

**Kapish Eluri**

Integrated M.Tech, Electronics and Communication Engineering
