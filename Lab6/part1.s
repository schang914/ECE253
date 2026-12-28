#assembler directives give commands to compiler on how to set up memory
.global _start  #makes the symbol _start visible globally outsode of this file
.text           #everything following this line is executable code

_start:
    la s2, LIST         #load address. finds the memory where LIST starts and puts that address into register s2
    addi s10, zero, 0   #adds (addi = add immediate) constant 0 to register zero, and saves to s10
    addi s11, zero, 0

LOOP:   #a label that simply name the memory address so that it can be referred to by name
    lw t0, 0(s2)        #load word at address s2 into t0
    blt t0, zero, DONE  #if t0<0 (they see -1), exit the LOOP and branch to DONE
    add s10, s10, t0    #sum = sum + t0
    addi s11, s11, 1    #count = count + 1
    addi s2, s2, 4      #move pinter to the next word (4 bytes forward)
    j LOOP


DONE: # this marks the end of the code

    .equ LEDs, 0xFF200000
    la s2, LEDs
    sw s10, 0(s2)
    
END: j END

.global LIST
.data   #everything below this line of code is raw data, not code
LIST:
.word 1, 2, 3, 5, 0xA, -1   #allocates space in memory and initalizes it with 32-bit integers (words); each word takes 4 bytes