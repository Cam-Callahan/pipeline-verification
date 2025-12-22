# Clean and compile
if {[file exists work]} {vdel -lib work -all}
vlib work

# Compile RTL
vlog -sv ../rtl/tiny_pipeline.sv

# Compile TB files
vlog -sv ../tb/pipeline_if.sv
vlog -sv ../tb/pipeline_test.sv
vlog -sv ../tb/tb_top.sv

# Load simulation in GUI mode
vsim work.tb_top

# Add all signals to waveform viewer
add wave -r /*

# Add specific groups for better organization (optional)
add wave -divider "Inputs"
add wave /tb_top/dut/clk
add wave /tb_top/dut/nrst
add wave /tb_top/dut/stall_s2
add wave /tb_top/dut/in_valid
add wave /tb_top/dut/a
add wave /tb_top/dut/b
add wave /tb_top/dut/c

add wave -divider "Pipeline Stages"
add wave /tb_top/dut/reg_s1
add wave /tb_top/dut/reg_s2
add wave /tb_top/dut/reg_s3
add wave /tb_top/dut/v1
add wave /tb_top/dut/v2
add wave /tb_top/dut/v3

add wave -divider "Outputs"
add wave /tb_top/dut/out_valid
add wave /tb_top/dut/y

# Run simulation
run -all

# Keep GUI open (don't quit)