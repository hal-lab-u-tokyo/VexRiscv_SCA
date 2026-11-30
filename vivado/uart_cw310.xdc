############################
####   UART via SAM3X   ####
############################
set_property -dict { PACKAGE_PIN AB22  IOSTANDARD   LVCMOS33 } [get_ports { UART_TXD }]; #IO_L17P_T2_12 - FPGA->Host
set_property -dict { PACKAGE_PIN AA24  IOSTANDARD   LVCMOS33 } [get_ports { UART_RXD }]; #IO_L12N_T1_MRCC_12 - Host->FPGA

