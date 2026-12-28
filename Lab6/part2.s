# Program that counts consecutive 1's.
.global _start
.text

_start:
    la   s2, LIST       # Loads the memory address of the LIST data into s2
    lw   s3, 0(s2)      # Loads the 32-bit test word from memory into s3 (s3 holds our data)
    addi s4, zero, 0    # Initializes s4 = 0 (s4 will hold the final count result)

LOOP:
    beqz s3, END        # "Branch if Equal to Zero": If s3 == 0 (no 1s left), jump to END
    srli s2, s3, 1      # "Shift Right Logical Immediate": s2 = s3 >> 1
    and  s3, s3, s2     # "Bitwise AND": s3 = s3 & s2 (shrinks every group of 1s by one)
    addi s4, s4, 1      # s4 = s4 + 1 (increment our length counter)
    j    LOOP           # Jump back to check if s3 is 0 yet

END: j END              # Infinite loop to halt execution

.global LIST
.data
LIST:
.word 0x103fe00f        # The test word