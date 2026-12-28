.global _start
.text

_start:
    la s2, LIST     # load the memory address of LIST into s2
    lw a0, 0(s2)    #load the word from LIST into a0 (argument to ONES)
    jal ra, ONES    # call ONES subroutine
    mv s4, a0       # store result in s4 (or can keep it in a0)

END: j END

ONES:
    li t0, 0        #t0 will hold the runing count of consecutive 1s

ONES_LOOP:
    beqz a0, ONES_DONE  # if data has no more ones, finish
    srli t1, ao, 1      # shift right by 1 into tempory register t1
    and a0, a0, t1      # a0 = a0 AND (a0 >> 1)
    addi t0, t0, 1      # increment 1 count
    j ONES_LOOP         # repeat 

ONES_DONE:
    mv a0, t0           # move result into return register a0
    ret                 # return to caller (jalr zero, ra, 0)

.global LIST
.data
LIST:
    .word 0x103fe00f
