.equ LEDS_BASE, 0XFF200000
.equ KEYS_BASE, 0Xff200050
.equ TIMER_BASE, 0XFF202000

# KEY offsets
.equ EDGECAPTURE_OFF, 12 # KEY Edgecapture register 

# timer register offsets
.equ TIMER_STATUS, 0        # status register: bit 0 = T0, bit 1 = RUN
.equ TIMER_CONTROL, 4       # control register: bit 0 = ITO, 1 = CONT, 2 = START, 3 = STOPPED
.equ TIMER_START_LO, 8      # counter start value (low 16 bits)
.equ TIMER_START_HI, 12     # counter start value (high 16 bits)

# 25 000 000 cycles for 0.25s delay at 100 MHz
.equ DELAY_COUNT_LO, 0x7840
.equ DELAY_COUNT_HI, 0x017D

.global _start
.text
_start:
    li s0, LEDS_BASE    # base address of LEDs
    li s1, KEYS_BASE    # base address of KEYs
    li s4, TIMER_BASE   # base address of interval timer

    # 1. clear KEY Edgecapture bits by writing 1s
    li t0, 0xF
    sw t0, EDGECAPTURE_OFF(s1)

    # 2. configure hardware timer
    li t0, 0b1000 # STOP bit = 1
    sw t0, TIMER_CONTROL(s4)

    # load 25 000 000 into coutner start registers
    li   t0, DELAY_COUNT_LO
    sw   t0, TIMER_START_LO(s4)
    li   t0, DELAY_COUNT_HI
    sw   t0, TIMER_START_HI(s4)

    # clear TO bit in the status register by writing 0
    sw zero, TIMER_STATUS(s4)

    # start timer: CONT = 1 (bit 1), START = 1 (bit 2) -< 0b0110 (6)
    li t0, 0b0110
    sw t0, TIMER_CONTROL(s4)

    # 3. initialize counter and running state
    li s2, 0    # s2 = counter value (0 to 255)
    li s3, 1    # s3 = state (1 = RUNNING, 0 = STOPPED)

MAIN_LOOP:
    # output current count to the 10 LEDs 
    sw s2, 0(s0)

    # check whether RUNNING or STOPPED
    beqz s3, STOPPED_STATE

RUNNING_STATE:
    # wait for the hardware timer to reach 0 (poll TO bit)

WAIT_TIMER:
    lw t0, TIMER_STATUS(s4) # read status register
    andi t0, t0, 0x1         # check TO bit (bit 0)
    beqz t0, WAIT_TIMER     # loop while TO == 0

    # Reset TO bit by writing 0 to the status register
    sw   zero, TIMER_STATUS(s4)

    # Check if any button was pressed during the 0.25s timer duration
    lw   t0, EDGECAPTURE_OFF(s1)   # Read Edgecapture register
    andi t0, t0, 0xF
    beqz t0, INCREMENT_COUNT       # No press -> continue to increment

    # Button pressed: clear Edgecapture and toggle to STOPPED
    sw   t0, EDGECAPTURE_OFF(s1)   # Write 1s to clear
    li   s3, 0                     # Set state to STOPPED
    j    MAIN_LOOP

INCREMENT_COUNT:
    # Increment counter modulo 256 (0 to 255)
    addi s2, s2, 1
    li   t1, 256
    blt  s2, t1, MAIN_LOOP
    li   s2, 0                     # Wrap around to 0 when reaching 256
    j    MAIN_LOOP

STOPPED_STATE:
    # Paused: poll Edgecapture until a key is pressed to resume
    lw   t0, EDGECAPTURE_OFF(s1)
    andi t0, t0, 0xF
    beqz t0, STOPPED_STATE         # Wait for button press

    # Button pressed: clear Edgecapture, clear stale TO, and resume
    sw   t0, EDGECAPTURE_OFF(s1)   # Write 1s to clear Edgecapture
    sw   zero, TIMER_STATUS(s4)    # Clear any timeout that occurred while paused
    li   s3, 1                     # Set state to RUNNING
    j    MAIN_LOOP