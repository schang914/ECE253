vlib work
vlog part1.sv

vsim -c part1

log {/*}
add wave {/*}

# test case 1, expected s = 0000 and c_out = 0000
force {a} 0000
force {b} 0000
force {c_in} 0
run 10ns

# test case 2, espected s = 1000 and c_out = 0111
force {a} 0101
force {b} 0011
force {c_in} 0
run 10ns

# test case 3, espected s = 0000 and c_out = 1111
force {a} 1111
force {b} 0001
force {c_in} 0
run 10ns

# test case 4, espected s = 0100 and c_out = 0000
force {a} 0010
force {b} 0001
force {c_in} 1
run 10ns