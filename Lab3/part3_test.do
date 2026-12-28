vlib work

vlog part3.sv

vsim -c part3

log {/*}
add wave {/*}

# Generate a clock: period = 10 ns
force -freeze sim:/part3/Clock 0 0ns, 1 5ns -repeat 10ns

# Test 1: Reset the register
force Reset_b 1
force Data 4'b0000
force Function 3'b000
run 10 ns

# Turn reset off
force Reset_b 0

# Test 2: Add Data (3) to Signal_B (currently 0)
force Data 4'b0011
force Function 3'b000
run 10 ns

# Test 3: Add Data (2) to Signal_B (currently 3)
force Data 4'b0010
force Function 3'b000
run 10 ns

# Test 4: Multiply Data (2) by Signal_B (currently 5)
force Data 4'b0010
force Function 3'b001
run 10 ns

# Test 5: Hold the register value
force Function 3'b011
run 10 ns
