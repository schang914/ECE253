# Create library and compile
vlib work
vlog part1.sv
vsim part1

# Log and add all relevant signals to wave window
log {/*}
add wave -divider "Inputs"
add wave /part1/Clock
add wave /part1/Reset
add wave /part1/w

add wave -divider "FSM State"
# Shows the readable state name (A, B, C...)
add wave -radix symbolic /part1/y_Q
add wave -radix symbolic /part1/Y_D
add wave -radix binary   /part1/CurState

add wave -divider "Output"
add wave /part1/z

# Define a 2ns clock (Period = 2ns, rising edge at 1ns, 3ns, 5ns...)
force Clock 0, 1 1ns -r 2ns

force Reset 1
force w 0
run 2ns
# Release reset
force Reset 0
run 2ns

force w 1
run 8ns

# Send one more '1' to verify it stays in state F (z=1)
force w 1
run 2ns

force w 0
run 2ns

force w 1
run 2ns

force w 0
run 2ns

force w 1; run 2ns   ;# A -> B
force w 1; run 2ns   ;# B -> C
force w 0; run 2ns   ;# C -> E
force w 1; run 2ns   ;# E -> G (z should be 1)

force Reset 1
run 2ns              ;# Must jump immediately to state A, z=0
force Reset 0
run 2ns