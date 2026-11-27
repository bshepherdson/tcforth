.PHONY: dcpu16
default: dcpu16

FORTH ?= gforth
EMULATOR ?= tc-dcpu
DCPU_HW ?= keyboard,lem1802,m35fd,clock,rng,hsdp-1d
DCPU_FLAGS ?=
EMU_FLAGS ?= -hw $(DCPU_HW) $(DCPU_FLAGS)
DCPU_DISK ?= /dev/null

MULTITASKING_TESTS ?= test/linked.ft

EXTRA_FILES ?=

ARM_QEMU ?= qemu-system-arm -M versatilepb -m 128M -nographic
ARM_QEMU_FLAGS ?= -drive if=sd,format=raw,file=test_arm_sd.img -d guest_errors --trace events=qemu.trace
#ARM_QEMU_FLAGS ?= -D log.txt -d exec,cpu,int
ARM_PREFIX ?= arm-none-eabi-

GBA_EMU ?= mGBA
GBA_EMU_FLAGS ?=

# Make globs aren't recursive (** acts like *), so use find for nested sources.
HOST_SRCS := $(shell find host shared -name '*.ft')
GBA_SRCS  := $(shell find arm gba -name '*.ft')

VICE_C64 ?= x64sc
VICE_C64_FLAGS ?= -nativemonitor \
		  -autostartprgmode 1 \
		  -iecdevice8 \
		  -drive8type 1541 \
		  -device8 1 \
		  -fs8 .

# DCPU-16 ====================================================================
forth-dcpu16.bin: $(HOST_SRCS) dcpu16/*.ft dcpu16/**/*.ft
	$(FORTH) dcpu16/preamble.ft \
		-e "' spaces::single IS default-spaces!" \
		dcpu16/system.ft dcpu16/disks.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		dcpu16/finalize.ft -e 'bye'

forth-dcpu16-separate.bin: $(HOST_SRCS) dcpu16/**/*.ft
	$(FORTH) dcpu16/preamble.ft \
		-e "' spaces::separate IS default-spaces!" \
		dcpu16/system.ft dcpu16/disks.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		dcpu16/finalize.ft -e 'bye'

forth-dcpu16-copying.bin: $(HOST_SRCS) dcpu16/**/*.ft
	$(FORTH) dcpu16/preamble.ft \
		-e "' spaces::copying IS default-spaces!" \
		dcpu16/system.ft dcpu16/disks.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		dcpu16/finalize.ft -e 'bye'

dcpu16: forth-dcpu16.bin
run-dcpu16: forth-dcpu16.bin
	$(EMULATOR) -disk $(DCPU_DISK) $<
run-dcpu16-separate: forth-dcpu16-separate.bin
	$(EMULATOR) -disk $(DCPU_DISK) $<
run-dcpu16-copying: forth-dcpu16-copying.bin
	$(EMULATOR) -disk $(DCPU_DISK) $<

test_single.disk: test/*.ft
	cat test/harness.ft test/basics.ft test/comparisons.ft test/arithmetic.ft \
		test/parsing.ft test/rest.ft test/end.ft > test_single.disk

test_multi.disk: test/*.ft
	cat test/harness.ft test/basics.ft test/comparisons.ft test/arithmetic.ft \
		test/parsing.ft test/rest.ft test/output.ft $(MULTITASKING_TESTS) test/end.ft > test_multi.disk

test-dcpu16: forth-dcpu16.bin test_multi.disk test.dcs FORCE
	$(EMULATOR) -turbo -disk test_multi.disk -script test.dcs $<
test-dcpu16-separate: forth-dcpu16-separate.bin test_multi.disk test.dcs FORCE
	$(EMULATOR) -turbo -disk test_multi.disk -script test.dcs $<
test-dcpu16-copying: forth-dcpu16-copying.bin test_multi.disk test.dcs FORCE
	$(EMULATOR) -turbo -disk test_multi.disk -script test.dcs $<


# Native compiled DCPU-16 apps ===============================================
app-dcpu16-nc.bin: $(HOST_SRCS) dcpu16/*.ft dcpu16/**/*.ft exp/*.ft
	$(FORTH) dcpu16/compiler/preamble.ft \
		dcpu16/compiler/system.ft \
		-e 'host definitions :noname S" $@" ; IS tcforth-output' \
		exp/headless-dcpu.ft \
		dcpu16/compiler/finalize.ft -e 'bye'

run-dcpu16-nc: app-dcpu16-nc.bin FORCE
	$(EMULATOR) -disk $(DCPU_DISK) $<

test-dcpu16-nc.bin: $(HOST_SRCS) dcpu16/*.ft dcpu16/**/*.ft exp/*.ft test_cmp/*.ft
	$(FORTH) dcpu16/compiler/preamble.ft \
		dcpu16/compiler/system.ft \
		-e 'host definitions :noname S" $@" ; IS tcforth-output' \
		test_cmp/suite.ft \
		dcpu16/compiler/finalize.ft -e 'bye'


test-dcpu16-nc: test-dcpu16-nc.bin FORCE
	$(EMULATOR) -turbo -disk $(DCPU_DISK) -script test-cmp.dcs $<


bench-dcpu16-nc.bin: $(HOST_SRCS) dcpu16/*.ft dcpu16/**/*.ft exp/*.ft bench/*.ft
	$(FORTH) dcpu16/compiler/preamble.ft \
		dcpu16/compiler/system.ft \
		-e 'host definitions :noname S" $@" ; IS tcforth-output' \
		bench/suite.ft \
		dcpu16/compiler/finalize.ft -e 'bye'

bench-dcpu16-nc: bench-dcpu16-nc.bin FORCE
	$(EMULATOR) -turbo -disk $(DCPU_DISK) $<

# Risque-16 ==================================================================
# My RISC-style, Thumb-inspired "competitor" in the DCPU cinematic universe.
forth-rq16.bin: $(HOST_SRCS) rq16/*.ft dcpu16/*.ft
	$(FORTH) rq16/preamble.ft \
		-e "' spaces::single IS default-spaces!" \
		rq16/system.ft dcpu16/disks.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		rq16/finalize.ft -e 'bye'

forth-rq16-separate.bin: $(HOST_SRCS) rq16/*.ft dcpu16/*.ft
	$(FORTH) rq16/preamble.ft \
		-e "' spaces::separate IS default-spaces!" \
		rq16/system.ft dcpu16/disks.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		rq16/finalize.ft -e 'bye'

forth-rq16-copying.bin: $(HOST_SRCS) rq16/*.ft dcpu16/*.ft
	$(FORTH) rq16/preamble.ft \
		-e "' spaces::copying IS default-spaces!" \
		rq16/system.ft dcpu16/disks.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		rq16/finalize.ft -e 'bye'

rq16: forth-rq16.bin forth-rq16-separate.bin forth-rq-copying.bin
run-rq16: forth-rq16.bin
	$(EMULATOR) -arch rq -disk $(DCPU_DISK) $<
run-rq16-separate: forth-rq16-separate.bin
	$(EMULATOR) -arch rq -disk $(DCPU_DISK) $<
run-rq16-copying: forth-rq16-copying.bin
	$(EMULATOR) -arch rq -disk $(DCPU_DISK) $<

test-rq16: forth-rq16.bin test_single.disk test.dcs FORCE
	$(EMULATOR) -arch rq -turbo -disk test_single.disk -script test.dcs $<
test-rq16-separate: forth-rq16-separate.bin test_single.disk test.dcs FORCE
	$(EMULATOR) -arch rq -turbo -disk test_single.disk -script test.dcs $<
test-rq16-copying: forth-rq16-copying.bin test_single.disk test.dcs FORCE
	$(EMULATOR) -arch rq -turbo -disk test_single.disk -script test.dcs $<

# Mocha 86k ==================================================================
# My 32-bit big brother to the DCPU-16.
forth-mocha86k.bin: $(HOST_SRCS) mocha86k/*.ft dcpu16/*.ft
	$(FORTH) mocha86k/main.ft dcpu16/disks.ft mocha86k/tail.ft \
		-e 'S" forth-mocha86k.bin" dump bye'

mocha86k: forth-mocha86k.bin

run-mocha86k: forth-mocha86k.bin
	$(EMULATOR) $(EMU_FLAGS) -arch mocha -disk $(DCPU_DISK) forth-mocha86k.bin

test-mocha86k: forth-mocha86k.bin test_single.disk test-long.dcs FORCE
	$(EMULATOR) -arch mocha -turbo -disk test_single.disk -script test-long.dcs \
		forth-mocha86k.bin

# ARMv7 32-bit (bare metal) ==================================================
forth-arm.bin: $(HOST_SRCS) arm/*.ft $(EXTRA_FILES)
	$(FORTH) arm/preamble.ft -e "' spaces::single IS default-spaces!" \
		arm/system.ft $(EXTRA_FILES) -e 'host :noname S" $@" ; IS tcforth-output' \
		arm/finalize.ft -e 'bye'

forth-arm-separate.bin: $(HOST_SRCS) arm/*.ft $(EXTRA_FILES)
	$(FORTH) arm/preamble.ft -e "' spaces::separate IS default-spaces!" \
		arm/system.f $(EXTRA_FILES) -e 'host :noname S" $@" ; IS tcforth-output' \
		arm/finalize.ft -e 'bye'

forth-arm-copying.bin: $(HOST_SRCS) arm/*.ft $(EXTRA_FILES)
	$(FORTH) arm/preamble.ft -e "' spaces::copying IS default-spaces!" \
		arm/system.f $(EXTRA_FILES) -e 'host :noname S" $@" ; IS tcforth-output' \
		arm/finalize.ft -e 'bye'

arm: forth-arm.bin forth-arm-separate.bin forth-arm-copying.bin
run-arm: forth-arm.bin FORCE
	$(ARM_QEMU) $(ARM_QEMU_FLAGS) -kernel $<
run-arm-separate: forth-arm-separate.bin
	$(ARM_QEMU) $(ARM_QEMU_FLAGS) -kernel $<
run-arm-copying: forth-arm-copying.bin
	$(ARM_QEMU) $(ARM_QEMU_FLAGS) -kernel $<

forth-arm-tests.bin: $(HOST_SRCS) arm/*.ft test/*.ft
	$(FORTH) arm/preamble.ft -e "' spaces::single IS default-spaces!" \
		arm/system.ft -e 'host :noname S" $@" ; IS tcforth-output' \
		arm/embedding.ft arm/finalize.ft -e 'bye'

forth-arm-separate-tests.bin: $(HOST_SRCS) arm/*.ft test/*.ft
	$(FORTH) arm/preamble.ft -e "' spaces::separate IS default-spaces!" \
		arm/system.ft -e 'host :noname S" $@" ; IS tcforth-output' \
		arm/embedding.ft arm/finalize.ft -e 'bye'

forth-arm-copying-tests.bin: $(HOST_SRCS) arm/*.ft test/*.ft
	$(FORTH) arm/preamble.ft -e "' spaces::copying IS default-spaces!" \
		arm/system.ft -e 'host :noname S" $@" ; IS tcforth-output' \
		arm/embedding.ft arm/finalize.ft -e 'bye'

test-arm: forth-arm-tests.bin test_multi.disk FORCE
	$(ARM_QEMU) $(ARM_QEMU_FLAGS) -kernel $<
test-arm-separate: forth-arm-separate-tests.bin test_multi.disk FORCE
	$(ARM_QEMU) $(ARM_QEMU_FLAGS) -kernel $<
test-arm-copying: forth-arm-copying-tests.bin test_multi.disk FORCE
	$(ARM_QEMU) $(ARM_QEMU_FLAGS) -kernel $<

# Bonus tests for ARM and Thumb assemblers
test-arm-asm: arm/*.ft $(HOST_SRCS) FORCE
	$(FORTH) arm/assembler-test.ft

test-thumb-asm: arm/*.ft $(HOST_SRCS) FORCE
	$(FORTH) arm/thumb-asm-test.ft


# ARM OS with Hardware =======================================================
forth-armos.bin: $(HOST_SRCS) arm/*.ft arm/os/*.ft arm/os/**/*.ft
	$(FORTH) arm/preamble.ft -e "' spaces::single IS default-spaces!" \
		arm/system.ft arm/os/main.ft -e 'host :noname S" $@" ; IS tcforth-output' \
		arm/finalize.ft -e 'bye'

run-armos: forth-armos.bin FORCE
	$(ARM_QEMU) $(ARM_QEMU_FLAGS) -kernel $<

# Gameboy Advance ============================================================
forth-gba.bin: $(HOST_SRCS) $(GBA_SRCS)
	$(FORTH) gba/preamble.ft gba/system.ft gba/game/core.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		gba/finalize.ft -e 'bye'

run-gba: forth-gba.bin FORCE
	$(GBA_EMU) $(GBA_EMU_FLAGS) $<

forth-tester.gba: $(HOST_SRCS) $(GBA_SRCS) test_cmp/*.ft
	$(FORTH) gba/preamble.ft gba/system.ft gba/game/testing.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		gba/finalize.ft -e 'bye'

test-gba-core: forth-tester.gba FORCE
	$(GBA_EMU) $(GBA_EMU_FLAGS) $<

flappy.gba: $(HOST_SRCS) $(GBA_SRCS)
	$(FORTH) gba/preamble.ft gba/system.ft gba/game/flappy/core.ft \
		-e 'host :noname S" $@" ; IS tcforth-output' \
		gba/finalize.ft -e 'bye'

run-flappy: flappy.gba FORCE
	$(GBA_EMU) $(GBA_EMU_FLAGS) $<

# Commodore 64 ===============================================================
forth-c64.prg: $(HOST_SRCS) 6502/*.ft
	$(FORTH) 6502/preamble.ft -e "' spaces::single IS default-spaces!" \
		6502/system.ft -e 'host :noname S" $@" ; IS tcforth-output' \
		6502/finalize.ft -e 'bye'

forth-c64-test.prg: $(HOST_SRCS) 6502/*.ft
	$(FORTH) 6502/preamble.ft -e "' spaces::single IS default-spaces!" \
		6502/system.ft -e 'host :noname S" $@" ; IS tcforth-output' \
		6502/test-tail.ft \
		6502/finalize.ft -e 'bye'

c64: forth-c64.prg

run-c64: forth-c64.prg
	$(VICE_C64) $(VICE_C64_FLAGS) forth-c64.prg

test-c64: forth-c64-test.prg FORCE
	$(VICE_C64) $(VICE_C64_FLAGS) -warp $<

# Top level ==================================================================
test: test-dcpu16 test-dcpu16-separate test-dcpu16-copying \
	test-rq16 test-rq16-separate test-rq16-copying \
	test-arm test-arm-separate test-arm-copying \
	test-c64 test-mocha86k FORCE

clean: FORCE
	rm -f *.bin forth-c64.prg test_single.disk test_multi.disk serial.in serial.out

FORCE:
