# ============================================================
# Makefile for cross-toolchain-lab
# ============================================================
#   make all       — compiles for all 3 architectures
#   make x86       — compiles only for x86_64
#   make arm       — compiles only for ARM 32-bit
#   make arm64     — compiles only for  ARM 64-bit
#   make verify    — executes scripts/verify.sh
#   make run-x86   — launches the binary x86 (native)
#   make run-arm64 — launches the binary arm64 through qemu-aarch64-static
#   make clean     — delete the generated binaries 
# ============================================================


#Congihuring the compilers
CC_X86 := gcc
CC_ARM := arm-linux-gnueabihf-gcc
CC_ARM64 := aarch64-linux-gnu-gcc

# Flags of compilation
CFLAGS := -Wall -Wextra -O2 -std=c11
STATIC := -static

#Lists of files
SRCS := hello system-info compute
SRC_DIR := src
BUILD_DIR := build

#Generate the complete list of the expected binaries
BIN_X86	:= $(addprefix $(BUILD_DIR)/x86/, $(SRCS))
BIN_ARM := $(addprefix $(BUILD_DIR)/arm/, $(SRCS))
BIN_ARM64 := $(addprefix $(BUILD_DIR)/arm64/, $(SRCS))

#---targets "phony" : they are actions, not files
.PHONY: all x86 arm arm64 verify run-x86 run-arm64 clean help

#--- Target by default : 
all: x86 arm arm64

#---targets----
x86: $(BIN_X86)
arm: $(BIN_ARM)
arm64: $(BIN_ARM64)

#---Compiling the binary of each architecture
$(BUILD_DIR)/x86/%: $(SRC_DIR)/%.c | $(BUILD_DIR)/x86
	@echo "[x86_64] Compile $< -> $@"
	$(CC_X86) $(CFLAGS) $(STATIC) -o $@ $<

$(BUILD_DIR)/arm/%: $(SRC_DIR)/%.c | $(BUILD_DIR)/arm
	@echo "[arm] Compile $< -> $@"
	$(CC_ARM) $(CFLAGS) $(STATIC) -o $@ $<

$(BUILD_DIR)/arm64/%: $(SRC_DIR)/%.c | $(BUILD_DIR)/arm64
	@echo "[arm64] Compile $< -> $@"
	$(CC_ARM64) $(CFLAGS) $(STATIC) -o $@ $<

#-- Creating all directories of build
$(BUILD_DIR)/x86 $(BUILD_DIR)/arm $(BUILD_DIR)/arm64:
	@mkdir -p $@

#Verifying the architecture of all binaries
verify: all
	@bash scripts/verify.sh

#--Running the libraries----
run-x86: x86
	@for prog in $(BIN_X86); do \
		echo "--- $$prog ---"; \
		$$prog; echo; \
	done

run-arm64: arm64
	@for prog in $(BIN_ARM64); do \
		echo "--- $$prog (via qemu-aarch64-static) ---"; \
		qemu-aarch64-static $$prog; echo; \
	done

#---Cleaning ----
clean:
	@rm -rf $(BUILD_DIR)
	@echo "Build directory removed."

#----Help---
help:
	@echo "Available targets : all, x86, arm, arm64, verify, run-x86, run-arm64, clean"

