/*
*    Copyright (C) 2026 University of Tsukuba
*    
*    File:          /sdk/src/include/uartlite2.h
*    Project:       VexRiscv_SCA
*    Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
*    Created Date:  08-12-2026 11:16:47
*    Last Modified: 08-12-2026 11:40:33
*/

#define UARTLITE2_BASE_ADDR		0xA2000000

// Xilinx AXI UART Lite IP
typedef struct {
	unsigned int rx_data;		// receive data (read-only) upper 24 bits are reserved
	unsigned int tx_data;		// transmit data (write-only) upper 24 bits are reserved
	union {
		struct {
			unsigned int rx_valid_data : 1;	// RX FIFO has valid data
			unsigned int rx_fifo_full : 1;	// RX FIFO is full
			unsigned int tx_fifo_empty : 1;	// TX FIFO is empty
			unsigned int tx_fifo_full : 1;	// TX FIFO is full
			unsigned int intr_enabled : 1;	// interrupt enabled
			unsigned int overrun_error : 1;	// overrun error
			unsigned int framing_error : 1;	// framing error
			unsigned int parity_error : 1;	// parity error
			unsigned int _reserved : 24;		// reserved
		} __attribute__((__packed__)) bits;
		unsigned int data;
	} status;				// status register (read-only)
	union {
		struct {
			unsigned int reset_tx_fifo : 1;	// reset TX FIFO
			unsigned int reset_rx_fifo : 1;	// reset RX FIFO
			unsigned int _reserved1 : 2;		// reserved
			unsigned int enable_intr : 1;		// enable interrupt
			unsigned int _reserved2 : 27;		// reserved
		} __attribute__((__packed__)) bits;
		unsigned int data;
	} control;				// control register
} __attribute__((__packed__)) uartlite2_ctrl_t;

#define UARTLITE2 ((volatile uartlite2_ctrl_t*)UARTLITE2_BASE_ADDR)
