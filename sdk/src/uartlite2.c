/*
*    Copyright (C) 2026 University of Tsukuba
*    
*    File:          /sdk/src/uartlite2.c
*    Project:       VexRiscv_SCA
*    Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
*    Created Date:  08-12-2026 11:16:21
*    Last Modified: 08-12-2026 11:32:11
*/

#include <uartlite2.h>
#include <serial.h>

// void reset_uartlite2()
// {
// 	UARTLITE2->control.bits.reset_tx_fifo = 1;
// 	UARTLITE2->control.bits.reset_rx_fifo = 1;
// }

void serial_send(unsigned int data)
{
	while (UARTLITE2->status.bits.tx_fifo_full);
	UARTLITE2->tx_data = data;
}

unsigned int serial_recv()
{
	while (!UARTLITE2->status.bits.rx_valid_data);
	return UARTLITE2->rx_data;
}

unsigned int serial_available()
{
	return UARTLITE2->status.bits.rx_valid_data;
}