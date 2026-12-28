.global _start
.text

_start:
    la s1, LIST     # s1 contains pointer to the current work in LIST
    li s10, 0       # s10 holds the maximum number of conseuctive 1s
    li t2, -1       # t2 holds the termination value -1

MAIN_LOOP:
    lw a0, 0(s1)    # load word from list into a0 (argument to ONES)
    beq a0, t2, FINISHED    #branch if equal; if word == -1, list is finished
    jal ra, ONES            # calls ONES subroutine; return value is in a0

    #compare subroutine result (a0) with current max (s10)
    ble a0, s10, NEXT_WORD  #if a0 <= s10, do not update max
    mv s10, a0              #otherwise, update max such that s10 = a0

NEXT_WORD:
    addi s1, s1, 4          # move pointer to next word (+4 bytes)
    j MAIN_LOOP             # jump to MAIN_LOOP and repeat for next word

FINISHED: 
    j END       #jump to the final instruction at the end of .text

ONES:
    li t0, 0        #t0 will hold the runing count of consecutive 1s

ONES_LOOP:
    beqz a0, ONES_DONE  # if data has no more ones, finish
    srli t1, a0, 1      # shift right by 1 into tempory register t1
    and a0, a0, t1      # a0 = a0 AND (a0 >> 1)
    addi t0, t0, 1      # increment 1 count
    j ONES_LOOP         # repeat 

ONES_DONE:
    mv a0, t0           # move result into return register a0
    ret                 # return to caller (jalr zero, ra, 0)

END: 
    j END  

.global LIST
.data
LIST:
    .word 0x103fe00f, 0x1423, 0xceffd, 0x1, 0x3452, 0x8, 0x11, 0xec3b049f, 0x4, 0x14, 0x21, -1
