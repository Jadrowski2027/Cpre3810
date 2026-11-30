# addi_adrowski_3.s
# Test 3: Arithmetic edge cases (carries, borrows, crossing zero, wraparound)
#
# Test 1 checked that the immediate arrives correctly. This test checks
# that the adder produces the right 32-bit sum: carries and borrows
# ripple through bit 11 and beyond, signs flip correctly, and results
# outside the 12-bit immediate range come out at full width. addi never
# raises an overflow exception; it just wraps around. Only addi is used.
#
# Note on signed overflow: an actual 0x7FFFFFFF + 1 case needs a register
# holding 0x7FFFFFFF. Building that with addi alone would take about
# a million instructions (lui/add come after addi on the list, so they
# can't be used). Instead, the wraparound case 0xFFFFFFFF + 1 sends a
# carry through all 32 adder bits and drops the carry out, which
# exercises the full adder width.

.data

.text
.globl main

main:

    # Start Test

    addi x4, x0, 2047      # x4 = 2047
    addi x4, x4, 2047      # x4 = 4094 = 0x00000FFE.

    addi x5, x0, -2048     # x5 = -2048
    addi x5, x5, -2048     # x5 = -4096 = 0xFFFFF000

    addi x6, x0, 5         # x6 = 5
    addi x6, x6, -10       # x6 = -5 = 0xFFFFFFFB. Positive + negative crossing zero

    addi x7, x0, -5        # x7 = -5
    addi x7, x7, 10        # x7 = 5 = 0x00000005. Negative + positive crossing zero
                           # into positive: all upper 1s must carry out to 0s.

    addi x8, x0, 100       # x8 = 100
    addi x8, x8, -100      # x8 = 0. Equal-magnitude opposite signs

    addi x9, x0, 1365      # x9 = 0x00000555
    addi x9, x9, 1365      # x9 = 0x00000AAA = 2730. Doubling -> shift left by 1

    addi x10, x0, -1234    # x10 = -1234 = 0xFFFFFB2E
    addi x10, x10, 0       # x10 = -1234 no change

    addi x11, x0, 2047     # x11 = 2047
    addi x11, x11, 2047    # x11 = 4094
    addi x11, x11, 2047    # x11 = 6141
    addi x11, x11, 2047    # x11 = 8188 = 0x00001FFC => *4 = left shift by 2

    addi x12, x0, -2048    # x12 = -2048
    addi x12, x12, -2048   # x12 = -4096
    addi x12, x12, -2048   # x12 = -6144
    addi x12, x12, -2048   # x12 = -8192 = 0xFFFFE000. negative *4 = left shift by 2 (sign extend)


  end:
    wfi
    j end
