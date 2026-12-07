/*
*    Copyright (C) 2024 The University of Tokyo
*    
*    File:          /sdk/src/gpio.c
*    Project:       sakura-x-vexriscv
*    Author:        Takuya Kojima in The University of Tokyo (tkojima@hal.ipc.i.u-tokyo.ac.jp)
*    Created Date:  17-07-2024 21:48:37
*    Last Modified: 09-11-2026 19:55:41
*/

#include <minilib.h>
#include <iodef.h>

void pinMode(int pos, pinMode_t mode)
{
	switch(pos) {
		#define X(n) case n: PIN_HEADER->pin_header_tri.bits.mode##n = mode; break;
		#if defined(__SAKURA_X_TARGET__)
		BIT_FIELDS_10
		#elif defined(__CW305_TARGET__)
		BIT_FIELDS_28
		#elif defined(__CW310_TARGET__)
		BIT_FIELDS_4
		#endif
		#undef X
	}
}

void pinHeaderWrite(int pos, int val)
{
	switch(pos) {
		#define X(n) case n: PIN_HEADER->pin_header_data.bits.data##n = val; break;
		#if defined(__SAKURA_X_TARGET__)
		BIT_FIELDS_10
		#elif defined(__CW305_TARGET__)
		BIT_FIELDS_28
		#elif defined(__CW310_TARGET__)
		BIT_FIELDS_4
		#endif
		#undef X
	}
}

int pinHeaderRead(int pos)
{
	switch(pos) {
		#define X(n) case n: return PIN_HEADER->pin_header_data.bits.data##n;
		#if defined(__SAKURA_X_TARGET__)
		BIT_FIELDS_10
		#elif defined(__CW305_TARGET__)
		BIT_FIELDS_28
		#elif defined(__CW310_TARGET__)
		BIT_FIELDS_4
		#endif
		#undef X
	}
	return 0;
}

int dipSwitchRead(int pos)
{
	switch(pos) {
		#define X(n) case n: return GPIO->dip_data.bits.in##n;
		#if defined(__SAKURA_X_TARGET__)
		BIT_FIELDS_8
		#elif defined(__CW305_TARGET__)
		BIT_FIELDS_4
		#endif
		#undef X
	}
	return 0;
}

