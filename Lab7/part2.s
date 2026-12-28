.global _start
.text

_start:
    la t0, LIST
    lw s1, 0(t0)    # s1 = N (number of elements)
    li t1, 1
    ble s1, t1, END     # if N <= 1, already sorted 

OUTER_LOOP:
    li s3, 0        # s3 (swapped flag) = 0
    la s0, LIST     # reset pointer to LIST
    addi s0, s0, 4  # s0 points to first element (LIST + 4)
    li s2, 0        # s2 (loop counter i) = 0

INNER_LOOP:
    addi t0, s1, -1    # t0 = N-1
    bge s2, t0, CHECK_FLAG  #if i >= n - 1, exit 

    mv a0, s0           # ao = address of current element
    jal ra, SWAP     # call SWAP subroutine

    beqz a0, NO_FLAG_SET    # if a0 == 0, no swap occurred
    li s3, 1            # if a0 == 1, set swapped flag = 1

NO_FLAG_SET:
    addi s0, s0, 4  # advance to next element (+ 4 bytes)
    addi s2, s2, 1  # i ++
    j INNER_LOOP

CHECK_FLAG:
    addi s1, s1, -1
	li t1, 1
	ble s1, t1, FINISHED
    bnez s3, OUTER_LOOP #if swapped == 1, do another outer loop pass
	
FINISHED:
	j END

SWAP:
    lw t0, 0(a0)    #load elemnt i
    lw t1, 4(a0)    #load element i + 1

    #unsigned comparison where if t0 <= t1, no swap is needed
    bgeu t1, t0, SWAP_FALSE     #branch if greater than or equal to unsigned

    #perform swap in the Memory
    sw t1, 0(a0)
    sw t0, 4(a0)
    li a0, 1    #return 1
    ret

SWAP_FALSE:
    li a0, 0    #return 0
    ret

END:
    j END

.global LIST
.data
LIST:
    .word 10, 1400, 45, 23, 5, 3, 8, 17, 4, 20, 33