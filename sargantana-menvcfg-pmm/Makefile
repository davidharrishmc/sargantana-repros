RISCV_CC ?= riscv64-unknown-elf-gcc
pmm.elf: pmm.S harness.inc link.ld
	$(RISCV_CC) -march=rv64imah_zicsr -mabi=lp64 -nostdlib -nostartfiles -T link.ld -o $@ pmm.S
clean:
	rm -f pmm.elf
