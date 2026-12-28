vlib work

vlog part1.sv
vlog part2.sv

vsim -c part2

log {/*}
add wave {/*}

# Test #1: Addition
force A 4'b0011
force B 4'b0101
force Function 2'b00
run 10 ns

# Test #2
force Function 2'b01
run 10 ns

# Test #3
force A 4'b1111
force B 4'b1111
force Function 2'b01
run 10 ns

# Test #4
force A 4'b0101
force B 4'b1001
force Function 2'b11
run 10 ns

# Test #5 (addition with a carry)
force A 4'b1111
force B 4'b0001
force Function 2'b00
run 10 ns