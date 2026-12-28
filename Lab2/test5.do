vlib work

vlog part3.sv

vsim mux7to1
log {/*} 
add wave {/*}

# first test case
force {MuxIn[0]} 0
force {MuxIn[1]} 0
force {MuxIn[2]} 0
force {MuxIn[3]} 0
force {MuxIn[4]} 0
force {MuxIn[5]} 0
force {MuxIn[6]} 0

force {MuxSelect[0]} 0
force {MuxSelect[1]} 0
force {MuxSelect[2]} 1