/*
*    Copyright (C) 2026 University of Tsukuba
*    
*    File:          /sdk/src/led.c
*    Project:       VexRiscv_SCA
*    Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
*    Created Date:  09-11-2026 19:23:08
*    Last Modified: 09-11-2026 19:56:58
*/



#include <minilib.h>
#include <iodef.h>

inline void led_set(int pos, int val)
{
	switch(pos) {
		#define X(n) case n: GPIO->led_data.bits.out##n = val; break;
		#if defined(__SAKURA_X_TARGET__)
		BIT_FIELDS_10
		#elif defined(__CW305_TARGET__)
		BIT_FIELDS_3
		#elif defined(__CW310_TARGET__)
		BIT_FIELDS_8
		#endif
		#undef X
	}
}
void led_on(int pos)
{
	led_set(pos, 1);
}

void led_off(int pos)
{
	led_set(pos, 0);
}

void led_all_on()
{
	GPIO->led_data.data = (1u << LED_COUNT) - 1;
}

void led_all_off()
{
	GPIO->led_data.data = 0x0;
}
