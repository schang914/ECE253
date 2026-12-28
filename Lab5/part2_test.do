vlib work 
vlog part2.sv
vsim part2

log {/*}
add wave /part2/clk
add wave /part2/reset
add wave /part2/run
add wave /part2/INSTRin
add wave /part2/control/current_state
add wave /part2/control/next_state
add wave /part2/r0_out
add wave /part2/r1_out
add wave /part2/done

# Clock setup: period = 2ns
force clk 0, 1 1ns -r 2ns

# Reset
force reset 1
force run 0
force INSTRin 16'b0
run 2ns
force reset 0
run 1ns

# 1. mv r0, #5
force INSTRin 16'b0010000000000101
force run 1, 0 2ns
run 4ns

# 2. mv r1, #3
force INSTRin 16'b0011000000000011
force run 1, 0 2ns
run 4ns

# 3. mv r0, #7
force INSTRin 16'b0010000000000111
force run 1, 0 2ns
run 4ns