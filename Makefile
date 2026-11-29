#
#    Copyright (C) 2024 The University of Tokyo
#    
#    File:          /Makefile
#    Project:       sakura-x-vexriscv
#    Author:        Takuya Kojima in The University of Tokyo (tkojima@hal.ipc.i.u-tokyo.ac.jp)
#    Created Date:  07-07-2024 20:39:17
#    Last Modified: 29-11-2026 15:14:52
#

TARGET_BOARD ?= sakura-x

VIVADO_PROJ_NAME ?= $(TARGET_BOARD)-vexriscv

lib/VexRiscv/build.sbt:
	git submodule update --init lib/VexRiscv

vivado/ip_repo/VexRiscv_Core_1_0/src/VexRiscvCore.v: $(wildcard src/main/scala/*.scala) lib/VexRiscv/build.sbt
	@echo "Generating VexRiscvCore.v to vivado/ip_repo/VexRiscv_Core_1_0/src"
	sbt "runMain CoreGen -o vivado/ip_repo/VexRiscv_Core_1_0/src/"

bootloader/boot.coe:
	$(MAKE) -C bootloader

.PHONY: init_vivado_project
ip_repo: vivado/ip_repo/VexRiscv_Core_1_0/src/VexRiscvCore.v bootloader/boot.coe

boards/sakura-x-shell:
	git submodule update --init boards/sakura-x-shell

boards/cw305-shell:
	git submodule update --init boards/cw305-shell

boards/cw310-shell:
	git submodule update --init boards/cw310-shell

ifeq ($(TARGET_BOARD), sakura-x)
init_vivado_project: ip_repo boards/sakura-x-shell
	@echo "Initializing Vivado project"
	vivado -source ./boards/sakura-x-shell/vivado/init-shell-project.tcl \
		-tclargs --project-dir $(VIVADO_PROJ_NAME) --project-name $(VIVADO_PROJ_NAME)
else ifeq ($(TARGET_BOARD), cw305)
init_vivado_project: ip_repo boards/cw305-shell
	@echo "Initializing Vivado project"
	vivado -source ./boards/cw305-shell/vivado/init-shell-project.tcl \
		-tclargs --project-dir $(VIVADO_PROJ_NAME) --project-name $(VIVADO_PROJ_NAME)
else ifeq ($(TARGET_BOARD), cw310)
init_vivado_project: ip_repo boards/cw310-shell
	@echo "Initializing Vivado project"
	vivado -source ./boards/cw310-shell/vivado/init-shell-project.tcl \
		-tclargs --project-dir $(VIVADO_PROJ_NAME) --project-name $(VIVADO_PROJ_NAME)
else
$(error "TARGET_BOARD must be sakura-x, cw305 or cw310")
endif

clean:
	rm -rf vivado/ip_repo/VexRiscv_Core_1_0/src/VexRiscvCore.v

DOCKER_IMAGE ?= vexriscv_sca_sdk
SIF_RUNTIME ?= $(or $(shell command -v apptainer),$(shell command -v singularity))

.PHONY: build_docker build_sif check_sif_runtime
build_docker:
	docker build -t "$(DOCKER_IMAGE)" .

build_sif: vexriscv_sca_sdk.sif

vexriscv_sca_sdk.sif: toolchain.sif container.def
	"$(SIF_RUNTIME)" build --force vexriscv_sca_sdk.sif container.def

.PRECIOUS: toolchain.sif
toolchain.sif: toolchain.def | check_sif_runtime
	"$(SIF_RUNTIME)" build --force $@ $<

check_sif_runtime:
	@if [ -z "$(SIF_RUNTIME)" ]; then \
		echo "Apptainer or Singularity is needed to build SIF images." >&2; \
		exit 1; \
	fi

