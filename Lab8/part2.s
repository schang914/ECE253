.equ LEDS_BASE, 0xFF200000
.equ KEYS_BASE, 0xFF200050
.equ EDGECAPTURE_OFF, 12

.equ COUNTER_DELAY, 500000

.global _start
.text

_start:
    li s0, LEDS_BASE    # base address of LEDs
    li s1, KEYS_BASE    # base address of KEYs

    # clear any leftover edge-capture bits at startup by writing 1s
    li t0, 0xF
    sw t0, EDGECAPTURE_OFF(s1)

    li s2, 0    # s2 = counter value (0 to 255)
    li s3, 1    # s3 = run state (1 = running, 0 = stopped)

MAIN_LOOP:
    # 1. output current count to the 10 LEDs
    sw s2, 0(s0)

    # 2. check if the counter is currently running or stopped
    beqz s3, STOPPED_STATE

RUNNING_STATE:
    # 0.25s software delay loop
    li t4, COUNTER_DELAY
DELAY_LOOP:
    addi t4, t4, -1
    bnez t4, DELAY_LOOP

    # check if any button was pressed during the delay
    lw t0, EDGECAPTURE_OFF(s1)  # read edgecapture register
    andi t0, t0, 0xF
    beqz t0, INCREMENT_COUNT    # no press -> continue to increment

    # button press detected: clear edgecapture and toggle to STOPPED
    sw t0, EDGECAPTURE_OFF(s1) # write 1s to reset the asserted bits
    li s3, 0
    j MAIN_LOOP

INCREMENT_COUNT:
    # increment counter module 256 (0 to 255)
    addi s2, s2, 1
    li t1, 256
    blt s2, t1, MAIN_LOOP
    li s2, 0    # wrap around to 0 when reaching 256
    j MAIN_LOOP

STOPPED_STATE:
    # counter is paused; poll edgecapture until any key is pressed to resume
    lw t0, EDGECAPTURE_OFF(s1)
    andi t0, t0, 0xF
    beqz t0, STOPPED_STATE #keep waiting if no press

    # button press detected: clear edgecapture and toggle back to running
    sw t0, EDGECAPTURE_OFF(s1)      # write-1-to-clear
    li s3, 1                        # set state to running
    j MAIN_LOOP