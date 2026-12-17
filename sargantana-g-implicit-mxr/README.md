# sstatus.MXR makes an execute-only G-stage leaf readable for an implicit VS-stage page-table read

Reproducer for [sargantana#184](https://github.com/bsc-loca/sargantana/issues/184).

Found by the RISC-V architectural tests ([riscv-arch-test](https://github.com/riscv/riscv-arch-test)
Sv_H_sv39x4_implicit_mxr, `cp_implicit_mxr`).

Two-stage translation with 4 KiB leaves; VS-mode loads whose VS-level leaf PTE lies on a page the G stage maps
execute-only, with mstatus.MXR (= sstatus.MXR) and vsstatus.MXR as listed.

Every trap goes to M-mode. Each case `mret`s into VS-mode, performs one load with `a0` = the address and executes
`ecall`, so a case that does not trap reports the ecall (`mcause` 10). The M-mode handler records `mcause`,
`mstatus.GVA`, `mtval2`, `mtinst` and `a1` (the loaded word, or ffffffff if nothing was loaded); a field printed as
dashes in the expected column is not checked. The exit code is the number of cases that differ from the expected values.
The comment block at the top of [mxr.S](mxr.S) cites the specification and describes the page tables.

| File | |
|---|---|
| [mxr.elf](mxr.elf) | prebuilt ELF (rv64imah_zicsr_zicbom_zicboz, linked at 0x8000_0000) |
| [mxr.S](mxr.S), [mmu-harness.inc](mmu-harness.inc), [link.ld](link.ld), [Makefile](Makefile) | source; `make` rebuilds the ELF with riscv64-unknown-elf-gcc |
| [run.sh](run.sh) | runs the ELF on core_tile's `sim` and, if found, on Spike |
| [sargantana.log](sargantana.log) | output on core_tile 81e857e (v4.1.0; Sargantana 47291eb, mmu 9f86ad0): 2 wrong cases |
| [spike-expected.log](spike-expected.log) | output on Spike 5a76066: 0 wrong cases |
| [possible-fix-mmu.patch](possible-fix-mmu.patch) | a possible fix against bsc-loca/mmu 9f86ad0 (`git apply` in that repository): drop the MXR term |
| [sargantana-patched.log](sargantana-patched.log) | output on core_tile 81e857e with the fix: 0 wrong cases |

Run from a core_tile checkout built with `make sim`:

```sh
./sim +bootrom=bootrom.hex +max-cycles=3000000 +deadlock-cycles=20000 +load=/path/to/mxr.elf
```

or `SARGANTANA_TILE=/path/to/core_tile ./run.sh`. `+deadlock-cycles` raises the testbench's 200-cycle no-commit
watchdog, which a cold two-stage page-table walk can exceed.
