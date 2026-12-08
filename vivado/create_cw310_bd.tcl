# Create the shell when launched without an open project.
set launch_project [expr {[current_project -quiet] eq ""}]
set memory_config split-bram
set use_hard_serial 0
if {$launch_project || [namespace current] eq "::cw310_shell::extension"} {
	set project_name "cw310-vexriscv"
	set project_dir ""
	for {set i 0} {$i < [llength $::argv]} {incr i} {
		set option [lindex $::argv $i]
		switch -exact -- $option {
			--project-name { set destination project_name }
			--project-dir  { set destination project_dir }
			--memory       { set destination memory_config }
			--use-dram {
				set memory_config ddr
				continue
			}
			--hard-serial -
			--use-hard-serial {
				set use_hard_serial 1
				continue
			}
			default { error "Unknown option '$option'." }
		}
		incr i
		set value [lindex $::argv $i]
		if {$value eq "" || [string match --* $value]} {
			error "Missing value for '$option'."
		}
		set $destination $value
	}

	if {$memory_config ni {split-bram unified-bram ddr}} {
		error "Unknown memory configuration '$memory_config'. Expected split-bram, unified-bram, or ddr."
	}
}
if {$launch_project} {
	set bd_script [file normalize [info script]]
	source [file join [file dirname $bd_script] .. boards cw310-shell vivado create-shell-project.tcl]
	::cw310_shell::create_shell_project $project_name $project_dir [expr {$memory_config eq "ddr"}] $bd_script
	return
}

variable design_name
set design_name main

set errMsg ""
set nRet 0

set cur_design [current_bd_design -quiet]
set list_cells [get_bd_cells -quiet]

set scriptPath [file normalize [info script]]
set scriptDir [file dirname $scriptPath]

common::send_gid_msg -ssname BD::TCL -id 2004 -severity "INFO" "Making design <$design_name> as current_bd_design."
current_bd_design $design_name
set use_ddr [expr {$memory_config eq "ddr"}]
if {$use_ddr != ([llength [get_bd_cells -quiet mig_7series_1]] != 0)} {
	error "Memory configuration '$memory_config' does not match the shell MIG configuration."
}

# add IP repo
set ip_repo_loc [file normalize [file join $scriptDir "ip_repo"]]
set src_set [current_fileset -quiet]
set current_ip_repo_paths [get_property "ip_repo_paths" $src_set]

# append
if { [lsearch -exact $current_ip_repo_paths $ip_repo_loc] == -1 } {
	lappend current_ip_repo_paths $ip_repo_loc
	set_property "ip_repo_paths" $current_ip_repo_paths $src_set
}
update_ip_catalog -rebuild

set constr_set [current_fileset -quiet -constrset]
if {$use_hard_serial} {
	import_files -fileset $constr_set [file join $scriptDir uart_cw310.xdc]
}

# ROM COE file path
set rom_file_path [file normalize [file join $scriptDir ".." "bootloader" "boot.coe"]]
if { [file exists $rom_file_path] == 0 } {
	set errMsg "ROM COE file not found at <$rom_file_path>."
	common::send_gid_msg -ssname BD::TCL -id 2005 -severity "ERROR" $errMsg
	return -code error $errMsg
}

# update block design
set parentCell [get_bd_cells /]

# Get object for parentCell
set parentObj [get_bd_cells $parentCell]
if { $parentObj == "" } {
	error "Unable to find parent cell <$parentCell>!"
}

# Make sure parentObj is hier blk
set parentType [get_property TYPE $parentObj]
if { $parentType ne "hier" } {
	error "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."
}

# Save current instance; Restore later
set oldCurInst [current_bd_instance .]

# disconnect existing GPIO ports and recreate them as IO ports to be connected to the new header_iobuf module.
foreach tio {CWIO_TIO1 CWIO_TIO2 CWIO_TIO3 CWIO_TIO4} {
	delete_bd_objs [get_bd_ports $tio]
	create_bd_port -dir IO -from 0 -to 0 $tio
}

# change PLL settings
set pll [ get_bd_cells pll ]
set_property -dict [list \
	CONFIG.CLKOUT1_JITTER {183.243} \
	CONFIG.CLKOUT1_PHASE_ERROR {98.575} \
	CONFIG.CLKOUT2_JITTER {130.958} \
	CONFIG.CLKOUT2_PHASE_ERROR {98.575} \
	CONFIG.CLKOUT2_USED {true} \
	CONFIG.MMCM_CLKFBOUT_MULT_F {10.000} \
	CONFIG.MMCM_CLKOUT0_DIVIDE_F {50.000} \
	CONFIG.MMCM_CLKOUT1_DIVIDE {10} \
	CONFIG.NUM_OUT_CLKS {2} \
] [get_bd_cells pll]

# Create instance: rst_sys_clk, and set properties
set rst_core_clk [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_core_clk ]

# Reserve M00 for CPU control. The remaining ports feed the selected fabrics.
set host_interconnect usb_interface_0_axi_periph
set host_space usb_interface_0/M00_AXI
set instruction_space VexRiscv_Core_0/M_INST_AXI
set data_space VexRiscv_Core_0/M_DATA_AXI
set host_clock_pins [list $host_interconnect/M01_ACLK]
set host_reset_pins [list $host_interconnect/M01_ARESETN]

# The shell has already assigned MIG to M01. Reuse the MIG clocks and reset,
# and route all memory traffic through one fabric instead.
if {$use_ddr} {
	set mig_segment mig_7series_1/memmap/memaddr
	delete_bd_objs [get_bd_addr_segs -of_objects [get_bd_addr_spaces $host_space] \
		-filter {NAME =~ "*mig_7series_1*"}]
	delete_bd_objs [get_bd_intf_nets -of_objects [get_bd_intf_pins mig_7series_1/S_AXI]]
	foreach pin [concat $host_clock_pins $host_reset_pins] {
		disconnect_bd_net [get_bd_nets -of_objects [get_bd_pins $pin]] [get_bd_pins $pin]
	}
}

# Each BRAM row gives the AXI controller and its memory generator.
set brams {{axi_rom_ctrl rom_gen}}
switch -exact -- $memory_config {
	split-bram {
		lappend brams {axi_imem_ctrl imem_gen} {axi_dmem_ctrl dmem_gen}
		lappend host_clock_pins $host_interconnect/M02_ACLK
		lappend host_reset_pins $host_interconnect/M02_ARESETN
	}
	unified-bram {
		lappend brams {axi_unified_ram_ctrl unified_ram_gen}
	}
}
set_property -dict [list \
	CONFIG.NUM_MI [expr {1 + [llength $host_clock_pins]}] \
] [get_bd_cells $host_interconnect]

set clock_pins $host_clock_pins
set reset_pins $host_reset_pins
foreach bram $brams {
	lassign $bram controller memory
	create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl:4.1 $controller
	set_property CONFIG.SINGLE_PORT_BRAM {1} [get_bd_cells $controller]
	create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen:8.4 $memory
	if {$memory eq "rom_gen"} {
		set_property -dict [list \
			CONFIG.Coe_File $rom_file_path \
			CONFIG.Load_Init_File {true} \
			CONFIG.Memory_Type {Single_Port_ROM} \
		] [get_bd_cells $memory]
	}
	connect_bd_intf_net -intf_net ${controller}_BRAM_PORTA \
		[get_bd_intf_pins $controller/BRAM_PORTA] [get_bd_intf_pins $memory/BRAM_PORTA]
	lappend clock_pins $controller/s_axi_aclk
	lappend reset_pins $controller/s_axi_aresetn
}

# Create instance: VexRiscv_Core_0, and set properties
set VexRiscv_Core_0 [ create_bd_cell -type ip -vlnv user.org:user:VexRiscv_Core:1.0 VexRiscv_Core_0 ]

if {$use_hard_serial} {
	set serial_cell axi_uartlite_0
	set serial_segment $serial_cell/S_AXI/Reg
	set uart [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_uartlite:2.0 $serial_cell]
	# Set UART mode 8N1 (8 data bits, no parity, 1 stop bit) and baud rate 115200.
	set_property -dict [list \
		CONFIG.C_BAUDRATE {115200} \
		CONFIG.C_DATA_BITS {8} \
		CONFIG.C_USE_PARITY {0}] $uart
	set uart_port [create_bd_intf_port -mode Master -vlnv xilinx.com:interface:uart_rtl:1.0 UART]
	connect_bd_intf_net $uart_port [get_bd_intf_pins $serial_cell/UART]
} else {
	set serial_cell axi_buffer_0
	set serial_segment $serial_cell/S_AXI/S_AXI_reg
	create_bd_cell -type ip -vlnv tkojima.me:user:axi_buffer:1.0 $serial_cell
}

# Create instance: axi_lfsr_0, and set properties
set axi_lfsr_0 [ create_bd_cell -type ip -vlnv tkojima.me:user:axi_lfsr:1.0 axi_lfsr_0 ]

set axi_usr_dip_led [get_bd_cells axi_usr_dip_led]

set axi_pin_header [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_pin_header]
set_property -dict [list \
	CONFIG.C_ALL_INPUTS {0} \
	CONFIG.C_ALL_OUTPUTS {0} \
	CONFIG.C_GPIO_WIDTH {4} \
	CONFIG.C_IS_DUAL {0} \
] $axi_pin_header

# Split the GPIO's I/O/T signals into the existing physical port names.
add_files -norecurse [file join $scriptDir rtl cw310_header_iobuf.v]
update_compile_order -fileset $src_set
set header_iobuf [create_bd_cell -type module -reference cw310_header_iobuf header_iobuf]

# Reassign the shell GPIO behind the CPU fabric. Its host address changes.
delete_bd_objs [get_bd_addr_segs -of_objects [get_bd_addr_spaces $host_space] \
	-filter {NAME =~ "*axi_usr_dip_led*"}]
delete_bd_objs [get_bd_intf_nets usb_interface_0_axi_periph_M00_AXI]
disconnect_bd_net [get_bd_nets -of_objects [get_bd_pins axi_usr_dip_led/s_axi_aclk]] \
	[get_bd_pins axi_usr_dip_led/s_axi_aclk]
disconnect_bd_net [get_bd_nets -of_objects [get_bd_pins axi_usr_dip_led/s_axi_aresetn]] \
	[get_bd_pins axi_usr_dip_led/s_axi_aresetn]

# Rows contain the SmartConnect name followed by its input and output lists.
set peripheral_outputs [list \
	axi_usr_dip_led/S_AXI $serial_cell/S_AXI axi_lfsr_0/S00_AXI axi_pin_header/S_AXI]
if {$memory_config eq "split-bram"} {
	set fabrics [list \
		[list axi_smc_inst [list $instruction_space $host_interconnect/M01_AXI] \
			{axi_imem_ctrl/S_AXI axi_rom_ctrl/S_AXI}] \
		[list axi_smc_data [list $data_space $host_interconnect/M02_AXI] \
			[linsert $peripheral_outputs 0 axi_dmem_ctrl/S_AXI]]]
} else {
	if {$use_ddr} {
		set ram_interface axi_mig_clock_converter/S_AXI
		set converter [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_clock_converter:2.1 axi_mig_clock_converter]
		set_property CONFIG.ACLK_ASYNC {1} $converter
		connect_bd_intf_net [get_bd_intf_pins axi_mig_clock_converter/M_AXI] \
			[get_bd_intf_pins mig_7series_1/S_AXI]
		connect_bd_net [get_bd_pins mig_7series_1/ui_clk] \
			[get_bd_pins axi_mig_clock_converter/m_axi_aclk]
		connect_bd_net [get_bd_pins rst_mig_7series_1/interconnect_aresetn] \
			[get_bd_pins axi_mig_clock_converter/m_axi_aresetn]
		lappend clock_pins axi_mig_clock_converter/s_axi_aclk
		lappend reset_pins axi_mig_clock_converter/s_axi_aresetn
	} else {
		set ram_interface axi_unified_ram_ctrl/S_AXI
	}
	set fabrics [list [list axi_smc_memory \
		[list $instruction_space $data_space $host_interconnect/M01_AXI] \
		[linsert $peripheral_outputs 0 $ram_interface axi_rom_ctrl/S_AXI]]]
}

connect_bd_intf_net -intf_net ${host_interconnect}_M00_AXI \
	[get_bd_intf_pins $host_interconnect/M00_AXI] \
	[get_bd_intf_pins VexRiscv_Core_0/S_CTRL_AXI]
foreach fabric $fabrics {
	lassign $fabric name inputs outputs
	set cell [create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 $name]
	set_property -dict [list CONFIG.NUM_SI [llength $inputs] CONFIG.NUM_MI [llength $outputs]] $cell
	set index 0
	foreach input $inputs {
		connect_bd_intf_net [get_bd_intf_pins $input] \
			[get_bd_intf_pins [format "%s/S%02d_AXI" $name $index]]
		incr index
	}
	set index 0
	foreach output $outputs {
		connect_bd_intf_net [get_bd_intf_pins [format "%s/M%02d_AXI" $name $index]] \
			[get_bd_intf_pins $output]
		incr index
	}
	lappend clock_pins $name/aclk
	lappend reset_pins $name/aresetn
}

## Make new port connections
foreach signal {i o t} {
	connect_bd_net [get_bd_pins axi_pin_header/gpio_io_$signal] \
		[get_bd_pins header_iobuf/gpio_$signal]
}
foreach port {CWIO_TIO1 CWIO_TIO2 CWIO_TIO3 CWIO_TIO4} {
	connect_bd_net [get_bd_ports $port] [get_bd_pins header_iobuf/$port]
}

# Connect the CPU fabric and its peripherals to the CPU clock and reset.
lappend clock_pins VexRiscv_Core_0/m_inst_axi_aclk VexRiscv_Core_0/m_data_axi_aclk \
	rst_core_clk/slowest_sync_clk $serial_cell/s_axi_aclk axi_lfsr_0/s00_axi_aclk \
	axi_usr_dip_led/s_axi_aclk axi_pin_header/s_axi_aclk
lappend reset_pins VexRiscv_Core_0/m_inst_axi_aresetn VexRiscv_Core_0/m_data_axi_aresetn \
	$serial_cell/s_axi_aresetn axi_lfsr_0/s00_axi_aresetn \
	axi_usr_dip_led/s_axi_aresetn axi_pin_header/s_axi_aresetn
connect_bd_net -net net_core_clk [get_bd_pins [linsert $clock_pins 0 pll/clk_out2]]
connect_bd_net [get_bd_pins [linsert $reset_pins 0 rst_core_clk/peripheral_aresetn]]

connect_bd_net \
	[get_bd_pins pll/clk_out1] \
	[get_bd_pins VexRiscv_Core_0/s_ctrl_axi_aclk]

connect_bd_net \
	[get_bd_pins rst_sys_clk/peripheral_aresetn] \
	[get_bd_pins VexRiscv_Core_0/s_ctrl_axi_aresetn]

connect_bd_net \
	[get_bd_ports RESET_N] \
	[get_bd_pins rst_core_clk/ext_reset_in]
connect_bd_net \
	[get_bd_pins usb_interface_0/sw_reset_n] \
	[get_bd_pins rst_core_clk/aux_reset_in]
connect_bd_net \
	[get_bd_pins pll/locked] \
	[get_bd_pins rst_core_clk/dcm_locked]

# Rows contain a slave segment, base address, range, and the masters that
# should be able to access it. The host and CPU retain their existing peripheral addresses.
set host_and_data [list $host_space $data_space]
set host_and_inst [list $host_space $instruction_space]
set all_masters [list $host_space $instruction_space $data_space]
set control_segment VexRiscv_Core_0/S_CTRL_AXI/S_CTRL_AXI_reg
set led_segment axi_usr_dip_led/S_AXI/Reg
set rom_segment axi_rom_ctrl/S_AXI/Mem0
set address_map [list \
	[list $rom_segment 0x70000000 0x00002000 [list $instruction_space]] \
	[list $control_segment 0x40000000 0x00010000 [list $host_space]] \
	[list $led_segment 0xC0000000 0x00010000 [list $host_space]] \
	[list $led_segment 0xA0000000 0x00010000 [list $data_space]] \
	[list axi_pin_header/S_AXI/Reg 0xA1000000 0x00010000 $host_and_data] \
	[list $serial_segment 0xA2000000 0x00010000 $host_and_data] \
	[list axi_lfsr_0/S00_AXI/S00_AXI_reg 0xA3000000 0x00010000 $host_and_data]]
switch -exact -- $memory_config {
	split-bram {
		lappend address_map \
			[list axi_imem_ctrl/S_AXI/Mem0 0x80000000 0x00040000 $host_and_inst] \
			[list axi_dmem_ctrl/S_AXI/Mem0 0x81000000 0x00040000 $host_and_data]
	}
	unified-bram {
		lappend address_map [list axi_unified_ram_ctrl/S_AXI/Mem0 0x80000000 0x00080000 $all_masters]
	}
	ddr {
		lappend address_map [list $mig_segment 0x80000000 0x20000000 $all_masters]
	}
}
foreach mapping $address_map {
	lassign $mapping segment base range masters
	foreach master $masters {
		assign_bd_address -offset $base -range $range -target_address_space \
			[get_bd_addr_spaces $master] [get_bd_addr_segs $segment] -force
	}
}

# Exclude the unused paths exposed by the unified fabric.
if {$memory_config ne "split-bram"} {
	foreach mapping $address_map {
		lassign $mapping segment base range masters
		if {$segment in [list $control_segment $led_segment $rom_segment]} {
			continue
		}
		if {$instruction_space ni $masters} {
			exclude_bd_addr_seg -target_address_space [get_bd_addr_spaces $instruction_space] \
				[get_bd_addr_segs $segment]
		}
	}
	exclude_bd_addr_seg -target_address_space [get_bd_addr_spaces $instruction_space] \
		[get_bd_addr_segs $led_segment]
	foreach master $host_and_data {
		exclude_bd_addr_seg -target_address_space [get_bd_addr_spaces $master] \
			[get_bd_addr_segs $rom_segment]
	}
}

# Restore current instance
current_bd_instance $oldCurInst

validate_bd_design
save_bd_design
# Refresh the wrapper when adding VexRiscv to an existing project.
if {[namespace current] ne "::cw310_shell::extension"} {
	set wrapper_path [make_wrapper -files [get_files ${design_name}.bd] -top -force]
	if { [llength [get_files -quiet $wrapper_path]] == 0 } {
		add_files -norecurse -fileset $src_set $wrapper_path
	}
	update_compile_order -fileset $src_set
}
