
set_property -dict {PACKAGE_PIN A12 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[0]}];	# IO_L5N_T0_AD9N_15
set_property -dict {PACKAGE_PIN B12 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[1]}];	# IO_L5P_T0_AD9P_15
set_property -dict {PACKAGE_PIN A14 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[2]}];	# IO_L7N_T1_AD2N_15
set_property -dict {PACKAGE_PIN A13 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[3]}];	# IO_L7P_T1_AD2P_15
set_property -dict {PACKAGE_PIN A15 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[4]}];	# IO_L9N_T1_DQS_AD3N_15
set_property -dict {PACKAGE_PIN B15 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[5]}];	# IO_L9P_T1_DQS_AD3P_15
set_property -dict {PACKAGE_PIN C12 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[6]}];	# IO_L11N_T1_SRCC_15
set_property -dict {PACKAGE_PIN C11 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[7]}];	# IO_L11P_T1_SRCC_15
set_property -dict {PACKAGE_PIN B14 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[8]}];	# IO_L8N_T1_AD10N_15
set_property -dict {PACKAGE_PIN C14 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[9]}];	# IO_L8P_T1_AD10P_15
set_property -dict {PACKAGE_PIN B16 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[10]}];	# IO_L10N_T1_AD11N_15
set_property -dict {PACKAGE_PIN C16 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[11]}];	# IO_L10P_T1_AD11P_15
set_property -dict {PACKAGE_PIN C13 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[12]}];	# IO_L12N_T1_MRCC_15
set_property -dict {PACKAGE_PIN D13 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[13]}];	# IO_L12P_T1_MRCC_15
set_property -dict {PACKAGE_PIN D15 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[14]}];	# IO_L15N_T2_DQS_ADV_B_15
set_property -dict {PACKAGE_PIN D14 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[15]}];	# IO_L15P_T2_DQS_15
set_property -dict {PACKAGE_PIN E15 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[16]}];	# IO_L18N_T2_A23_15
set_property -dict {PACKAGE_PIN D16 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[17]}];	# IO_L17N_T2_A25_15
set_property -dict {PACKAGE_PIN E13 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[18]}];	# IO_L13N_T2_MRCC_15
set_property -dict {PACKAGE_PIN E16 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[19]}];	# IO_L17P_T2_A26_15
set_property -dict {PACKAGE_PIN F15 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[20]}];	# IO_L18P_T2_A24_15
set_property -dict {PACKAGE_PIN F12 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[21]}];	# IO_L16P_T2_A28_15
set_property -dict {PACKAGE_PIN E11 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[22]}];	# IO_L14P_T2_SRCC_15
set_property -dict {PACKAGE_PIN F13 IOSTANDARD LVCMOS33} [get_ports {HEADER_OUT[23]}];	# IO_L16N_T2_A27_15

set_input_delay -add_delay 0.0 [get_ports USR_DIP]
set_false_path -from [get_ports USR_DIP]

set_output_delay -add_delay 0.0 [get_ports HEADER_OUT]
set_false_path -to [get_ports HEADER_OUT]
# Asynchronous GPIO inputs are sampled by software.
set_false_path -from [get_ports {HEADER_OUT[*]}]
