vlib work
vlog part2.sv
vsim -voptargs="+acc" -GCLOCK_FREQUENCY=10 work.part2

# Display signals
log /*
add wave /*
add wave -radix unsigned /part2/CounterValue
add wave /part2/en
add wave -radix unsigned /part2/rd/Counter
add wave -radix unsigned /part2/rd/Countrate
add wave /part2/rd/Enable

# Clock: 10 ns period
force ClockIn 0 0ns, 1 5ns -repeat 10ns

# 1. Reset
force Reset 1
force Speed 2#00
run 20ns
force Reset 0

# 2. Speed 00: Full speed
# Expected: increment every 1 clock cycle
run 200ns

# 3. Speed 01: 1 Hz
# Expected: increment every 10 clock cycles
force Speed 2#01
run 500ns

# 4. Speed 10: 0.5 Hz
# Expected: increment every 20 clock cycles
force Speed 2#10
run 1000ns

# 5. Speed 11: 0.25 Hz
# Expected: increment every 40 clock cycles
force Speed 2#11
run 2000ns

# 6. Change speed mid-count
# Start at speed 11, then switch to 00
# Expected: finish existing countdown,
# then increment every clock cycle
force Speed 2#11
run 150ns
force Speed 2#00
run 500ns

# 7. Reset during operation
# Expected: both counters clear on next
# rising clock edge
force Reset 1
run 20ns
force Reset 0
run 200ns

wave zoom full