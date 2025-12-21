# 3-Stage Pipeline with Stall Control

SystemVerilog implementation of a 3-stage arithmetic pipeline with valid bit propagation and stall logic.

## Features

- 3-stage pipelined datapath (a+b, s1^c, s2+1)
- Valid bit propagation through pipeline
- Stall control with bubble injection
- Class-based self-checking testbench
- Automated scoreboard verification
- Parameterized data width

## Architecture
```
Stage 1: s1 = a + b
Stage 2: s2 = s1 ^ c  
Stage 3: y = s2 + 1
```

Pipeline freezes stages 1-2 when `stall_s2` is asserted, injecting bubbles into stage 3.

## Directory Structure
```
pipeline-verification/
├── rtl/
│   └── tiny_pipeline.sv       # Pipeline RTL
├── tb/
│   ├── pipeline_if.sv         # Interface definition
│   ├── pipeline_test.sv       # Test class
│   └── tb_top.sv              # Testbench top
└── sim/
    └── run.do                 # ModelSim script
```

## Running Simulation

### Requirements
- ModelSim (Intel FPGA Edition or equivalent)
- SystemVerilog support

### Quick Start
```bash
cd sim
vsim -c -do "do run.do; quit -f"
```

### GUI Mode
```bash
vsim -do run.do
```

## Tests Implemented

1. **Normal Operation**: Continuous data flow without stalls
2. **Stall Behavior**: Pipeline freeze with bubble injection
3. **Input Bubbles**: Random valid/invalid input toggling

## Status

Work in progress - currently implementing self-checking testbench with scoreboard.

## Author

Cameron Callahan