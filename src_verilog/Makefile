HW_DIR = hardware
SW_DIR = software

SW_SRCS = $(SW_DIR)/crt0.s \
          $(SW_DIR)/main.c \
          $(SW_DIR)/sound.c \
          $(SW_DIR)/shell.c \
          $(wildcard $(SW_DIR)/driver/*.c) \
          $(wildcard $(SW_DIR)/games/*.c)

CFLAGS  = -march=rv32im -mabi=ilp32 -nostdlib -T linker.ld -O2 -I$(SW_DIR) -I$(SW_DIR)/driver

firmware:
	riscv64-unknown-elf-gcc $(CFLAGS) $(SW_SRCS) -o firmware.elf
	riscv64-unknown-elf-objcopy -O verilog --verilog-data-width=4 firmware.elf rom_init.hex

bitstream:
	yosys -p "read_verilog -sv $(HW_DIR)/*.v; synth_gowin -top top -json hardware.json"
	nextpnr-gowin --json hardware.json --write pnr_hardware.json --device GW2AR-LV18QN88C8/I7 --cst tangnano20k.cst
	gowin_pack -d GW2A-18C -o pack.fs pnr_hardware.json

flash:
	openFPGALoader -b tangnano20k -f pack.fs

all: firmware bitstream flash