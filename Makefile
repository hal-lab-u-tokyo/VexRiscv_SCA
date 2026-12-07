#
#    Copyright (C) 2026 University of Tsukuba
#    
#    File:          /Makefile
#    Project:       VexRiscv_SCA
#    Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
#    Created Date:  07-07-2024 20:39:17
#    Last Modified: 29-11-2026 18:32:51
#


TARGET_BOARD ?= sakura-x

VIVADO_PROJ_NAME ?= $(TARGET_BOARD)-vexriscv
TCL_ARGS ?=

lib/VexRiscv/build.sbt:
	git submodule update --init lib/VexRiscv

vivado/ip_repo/VexRiscv_Core_1_0/src/VexRiscvCore.v: $(wildcard src/main/scala/*.scala) lib/VexRiscv/build.sbt
	@echo "Generating VexRiscvCore.v to vivado/ip_repo/VexRiscv_Core_1_0/src"
	sbt "runMain CoreGen -o vivado/ip_repo/VexRiscv_Core_1_0/src/"

bootloader/boot.coe: bootloader/boot.s bootloader/main.c bootloader/trap.s bootloader/ld.script
	$(MAKE) -C bootloader boot.coe

ip_repo: vivado/ip_repo/VexRiscv_Core_1_0/src/VexRiscvCore.v bootloader/boot.coe

boards/sakura-x-shell:
	git submodule update --init boards/sakura-x-shell

boards/cw305-shell:
	git submodule update --init boards/cw305-shell

boards/cw310-shell:
	git submodule update --init boards/cw310-shell


$(VIVADO_PROJ_NAME)/$(VIVADO_PROJ_NAME).xpr: | vivado/create_$(TARGET_BOARD)_bd.tcl ip_repo boards/$(TARGET_BOARD)-shell
	@echo "Generating Vivado project for $(TARGET_BOARD)"
	vivado -source ./vivado/create_$(TARGET_BOARD)_bd.tcl \
		-tclargs --project-dir "$(VIVADO_PROJ_NAME)" --project-name "$(VIVADO_PROJ_NAME)" $(TCL_ARGS)

.PHONY: create_vivado_project ip_repo
create_vivado_project: $(VIVADO_PROJ_NAME)/$(VIVADO_PROJ_NAME).xpr


clean:
	rm -rf vivado/ip_repo/VexRiscv_Core_1_0/src/VexRiscvCore.v

DOCKER_IMAGE ?= vexriscv_sca_sdk
SIF_RUNTIME ?= $(or $(shell command -v apptainer),$(shell command -v singularity))
APT_MIRROR ?=
SDK_BUILD_INPUTS := $(shell find sdk -type f -o -type d)

.PHONY: build_docker build_sif check_sif_runtime
build_docker:
	docker build -t "$(DOCKER_IMAGE)" .

build_sif: vexriscv_sca_sdk.sif

vexriscv_sca_sdk.sif: toolchain.sif container.def $(SDK_BUILD_INPUTS)
	"$(SIF_RUNTIME)" build --force vexriscv_sca_sdk.sif container.def

.PRECIOUS: toolchain.sif
toolchain.sif: toolchain.def | check_sif_runtime
	"$(SIF_RUNTIME)" build --force $(if $(APT_MIRROR),--build-arg "APT_MIRROR=$(APT_MIRROR)") $@ $<

check_sif_runtime:
	@if [ -z "$(SIF_RUNTIME)" ]; then \
		echo "Apptainer or Singularity is needed to build SIF images." >&2; \
		exit 1; \
	fi

