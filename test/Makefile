# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

SIM ?= icarus
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src

VERILOG_SOURCES += $(SRC_DIR)/digital/sar_logic.v
VERILOG_SOURCES += $(SRC_DIR)/digital/sar_digital.v
VERILOG_SOURCES += $(PWD)/tb.v
COMPILE_ARGS += -I$(SRC_DIR)

TOPLEVEL = tb
MODULE = test_sar

include $(shell cocotb-config --makefiles)/Makefile.sim
