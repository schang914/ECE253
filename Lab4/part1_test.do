vlib work
vlog part1.sv

vsim work.part1

log {/*}
add wave {/*}

# 4. Generate continuous clock: 20ns period (10ns LOW, 10ns HIGH)
# Rising edges will happen at 10ns, 30ns, 50ns, 70ns, etc.
force -freeze clock 0 0ns, 1 10ns -repeat 20ns

# TEST 1: Synchronous Reset
# Expected Result: Q clears from 'xxxx' to '0000' on the rising edge
force reset 1
force ParallelLoadn 1
force RotateRight 0
force ASRight 0
force Data_IN 4'b0000
run 20ns

force reset 0

# TEST 2: Parallel Load an Asymmetric Pattern (1100)
# ParallelLoadn = 0 overrides all shift operations
# Expected Result: Q becomes 1100 on the next clock edge
force Data_IN 4'b1100
force ParallelLoadn 0
run 20ns

# TEST 3: Rotate Left (ParallelLoadn = 1, RotateRight = 0)
# Run for 4 clock cycles (80ns) to show full 360-degree rotation
# Expected sequence:
#   Start:   1100
#   Cycle 1: 1001
#   Cycle 2: 0011
#   Cycle 3: 0110
#   Cycle 4: 1100 (returns back to start!)
force ParallelLoadn 1
force RotateRight 0
run 80ns

# TEST 4: Rotate Right (ParallelLoadn = 1, RotateRight = 1, ASRight = 0)
# Run for 4 clock cycles (80ns)
# Expected sequence:
#   Start:   1100
#   Cycle 1: 0110
#   Cycle 2: 0011
#   Cycle 3: 1001
#   Cycle 4: 1100 (returns back to start!)
force RotateRight 1
force ASRight 0
run 80ns

# TEST 5: Arithmetic Shift Right with Negative Number (MSB = 1)
# Step 5a: Parallel load 1000
force ParallelLoadn 0
force Data_IN 4'b1000
run 20ns

# Step 5b: Enable Arithmetic Shift Right (RotateRight = 1, ASRight = 1)
# MSB (1) should copy itself across the register:
#   Start:   1000
#   Cycle 1: 1100
#   Cycle 2: 1110
#   Cycle 3: 1111 (filled with 1s!)
force ParallelLoadn 1
force RotateRight 1
force ASRight 1
run 60ns

# TEST 6: Arithmetic Shift Right with Positive Number (MSB = 0)
# Step 6a: Parallel load 0100
force ParallelLoadn 0
force Data_IN 4'b0100
run 20ns

# Step 6b: Shift right with MSB = 0
#   Start:   0100
#   Cycle 1: 0010
#   Cycle 2: 0001
#   Cycle 3: 0000 (filled with 0s!)
force ParallelLoadn 1
force RotateRight 1
force ASRight 1
run 60ns