# menvcfg.PMM is writable although Smnpm is not implemented

Reproducer for [csr#18](https://github.com/bsc-loca/csr/issues/18).

Found by the RISC-V architectural tests ([riscv-arch-test](https://github.com/riscv/riscv-arch-test) Sm_mcsr_access and
Sm_mcsr_walk).

In M-mode the program writes PMM = 10 and PMM = 11 to `menvcfg` and reads bits 33:32 back. The exit code is the number of
wrong values.

| File | |
|---|---|
| [pmm.elf](pmm.elf) | prebuilt ELF (rv64imah_zicsr, linked at 0x8000_0000) |
| [pmm.S](pmm.S), [harness.inc](harness.inc), [link.ld](link.ld), [Makefile](Makefile) | source; `make` rebuilds the ELF with riscv64-unknown-elf-gcc |
| [run.sh](run.sh) | runs the ELF on core_tile's `sim` and, if found, on Spike |
| [sargantana.log](sargantana.log) | output on core_tile 81e857e (v4.1.0; Sargantana 47291eb, csr a2b72e3): PMM reads back as written, exit code 2 |
| [spike-expected.log](spike-expected.log) | output on Spike 5a76066 (no Smnpm): PMM reads 0, exit code 0 |
| [possible-fix-csr.patch](possible-fix-csr.patch) | a possible fix against bsc-loca/csr a2b72e3 (`git apply` in that repository): menvcfg.PMM read-only zero |
| [sargantana-patched.log](sargantana-patched.log) | output on core_tile 81e857e with the fix: exit code 0 |

Run from a core_tile checkout built with `make sim`:

```sh
./sim +bootrom=bootrom.hex +max-cycles=3000000 +load=/path/to/pmm.elf
```

or `SARGANTANA_TILE=/path/to/core_tile ./run.sh`. A nonzero exit code ends the tile run in its `l2_behav.sv:670`
assertion, which is how the tile reports a failing test.
