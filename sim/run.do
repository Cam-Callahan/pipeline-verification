#clean and compile
if {[file exists work]} {vdel -lib work -all}
vlib work

#compile rtl
vlog -sv ../rtl/tiny_pipeline.sv

#compile tb files
vlog -sv ../tb/pipeline_if.sv
vlog -sv ../tb/pipeline_test.sv
vlog -sv ../tb/tb_top.sv

#Run Simulation
vsim -c work.tb_top -do "run -all; quit -f"