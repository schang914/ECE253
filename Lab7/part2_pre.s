#PSEUDOCODE
_start:
    s0 = Address(LIST)              // Point to start of LIST
    s1 = Memory[s0]                 // Load N (number of items)
    if s1 <= 1 goto END             // If 0 or 1 item, already sorted

OUTER_LOOP:
    s3 = 0                          // swapped_flag = 0
    s2 = 0                          // inner loop counter i = 0
    s0 = Address(LIST) + 4          // s0 = address of first actual data element

INNER_LOOP:
    // Check if inner loop is done (i >= N - 1)
    temp = s1 - 1
    if s2 >= temp goto CHECK_SWAP

    // Call SWAP subroutine
    a0 = s0                         // Pass address of element i in a0
    call SWAP                       // jal ra, SWAP (returns 1 if swapped, 0 if not)

    // Check if a swap occurred
    if a0 == 1:
        s3 = 1                      // set swapped_flag = 1

    s0 = s0 + 4                     // Move pointer to the next word
    s2 = s2 + 1                     // i = i + 1
    goto INNER_LOOP

CHECK_SWAP:
    // If at least one swap occurred, run another pass
    if s3 == 1 goto OUTER_LOOP

END:
    goto END                        // Infinite loop (halt)


SWAP:
    t0 = Memory[a0]                 // Load element i
    t1 = Memory[a0 + 4]             // Load element i + 1

    // Unsigned comparison: if t0 <= t1, elements are already in order
    if (t0 <= t1) [unsigned] goto NO_SWAP

DO_SWAP:
    Memory[a0]     = t1             // Store smaller value at first position
    Memory[a0 + 4] = t0             // Store larger value at second position
    a0 = 1                          // Return 1 (swap occurred)
    return                          // ret

NO_SWAP:
    a0 = 0                          // Return 0 (no swap occurred)
    return                          // ret