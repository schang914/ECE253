.equ LEDS_BASE, 0xFF200000
.equ KEYS_BASE, 0xFF200050

.global _start
.text 

_start:
    # setting pointers to memory-mapped I/O
    li s0, LEDS_BASE
    li s1, KEYS_BASE

    # display starting blank (initial state)
    li s2, 0        # s2 = current display value
    sw s2, 0(s0)   # writing initial values to LEDS

POLL_LOOP: # POLL KEY Data register until button is pressed
    lw t0, 0(s1)        # read KEY data register
    andi t0, t0, 0xF    # KEY lowest four bits (KEY3,...0)
    beqz t0, POLL_LOOP  # if no key pressed (all 0s), keep polling 

    #button press detected
    #wait until all buttons are released beofre updating the state

WAIT_RELEASE:
    lw t1, 0(s1)
    andi t1, t1, 0xF
    bnez t1, WAIT_RELEASE  # wait until reigster turns to 0
    beqz s2, HANDLE_BANKED

# Normal Operation: s2 is between 1-15, display is not blank
CHECK_KEY0:
    andi t2, t0, 0x1        # KEY0 bit
    beqz t2, CHECK_KEY1
    li s2, 1                # set display value to 1
    j UPDATE_LEDS

CHECK_KEY1:
    andi t2, t0, 0x2        # KEY1 bit
    beqz t2, CHECK_KEY2
    li t3, 15   
    bge s2, t3, UPDATE_LEDS     # don't go above 15
    addi s2, s2, 1              # increment
    j UPDATE_LEDS

CHECK_KEY2:
    andi t2, t0, 0x4        # KEY2 bit
    beqz t2, CHECK_KEY3
    li t3, 1
    ble s2, t3, UPDATE_LEDS
    addi s2, s2, -1                # decrement
    j UPDATE_LEDS

CHECK_KEY3:
    andi t2, t0, 0x8        # KEY0 bIT
    beqz t2, UPDATE_LEDS
    li s2, 0                # set display value to 1
    j UPDATE_LEDS

HANDLE_BANKED:
    andi t2, t0, 0x8        # check if KEY3 was pressed
    bnez t2, UPDATE_LEDS    # if pressed, keep it 0
    li s2, 1                # any other key sets display back to 1

UPDATE_LEDS:
    sw s2, 0(s0)       # write updated value to LED register
    j POLL_LOOP         # keep polling
