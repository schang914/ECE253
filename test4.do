vlib work

vlog part2.sv

vsim mux2to1
log {/*}
add wave {/*}

# first test case
force {x} 0
force {y} 0
force {s} 0
run 10ns

# second test case
force {x} 0
force {y} 0
force {s} 1
run 10ns

# third test case
force {x} 0
force {y} 1
force {s} 0
run 10ns

# fourth test case
force {x} 0
force {y} 1
force {s} 1
run 10ns

# fifth test case
force {x} 1
force {y} 0
force {s} 0
run 10ns

# sixth test case
force {x} 1
force {y} 0
force {s} 1
run 10ns

# seventh test case
force {x} 1
force {y} 1
force {s} 0
run 10ns

# eighth test case
force {x} 1
force {y} 1
force {s} 1
run 10ns