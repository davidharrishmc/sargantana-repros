# Reproducer: menvcfg.PMM is writable although Smnpm is not implemented.
# menvcfg.PMM (bits 33:32) belongs to Smnpm, which controls pointer masking for the next-lower privilege mode
# (S/HS-mode here). Sargantana stores the field but never applies it: only senvcfg.PMM and henvcfg.PMM reach the
# load-store queue. Without Smnpm the bits are WPRI and read 0 (as on core_tile v4.0). In M-mode this writes
# PMM = 10 and PMM = 11 to menvcfg and reads the field back. Exit code = number of wrong values.
#include "harness.inc"
  .text
cases:
  li    s5, 0x200000000            # PMM = 10 (PMLEN = 57)
  csrw  menvcfg, s5
  csrr  s6, menvcfg
  li    s5, 0x300000000            # PMM = 11 (PMLEN = 48)
  csrw  menvcfg, s5
  csrr  s7, menvcfg
  csrw  menvcfg, zero
  li    t0, 0x300000000
  and   s6, s6, t0
  and   s7, s7, t0
  la    a0, c_10; call puts
  mv    a0, s6; li a1, 16; call puthex
  la    a0, c_exp; call puts
  beqz  s6, 1f
  addi  s1, s1, 1
  la    a0, s_bad; call puts
  j     2f
1: la   a0, s_ok; call puts
2: la   a0, c_11; call puts
  mv    a0, s7; li a1, 16; call puthex
  la    a0, c_exp; call puts
  beqz  s7, 3f
  addi  s1, s1, 1
  la    a0, s_bad; call puts
  j     finish
3: la   a0, s_ok; call puts
  j     finish

  .section .rodata
h_cases: .string "csrw menvcfg, PMM in M-mode; menvcfg & (PMM mask 0x300000000) read back:\n"
c_10:    .string "  PMM = 10: "
c_11:    .string "  PMM = 11: "
c_exp:   .string "   expected 0000000000000000"
