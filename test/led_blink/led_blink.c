/*
*    Copyright (C) 2026 University of Tsukuba
*    
*    File:          /test/led_blink/led_blink.c
*    Project:       VexRiscv_SCA
*    Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
*    Created Date:  09-11-2026 19:59:38
*    Last Modified: 29-11-2026 18:08:43
*/

#define SLEEP_TIME 1000000
#include <minilib.h>

#if defined(TARGET_SAKURA_X)
#define LED_COUNT 10
#elif defined(TARGET_CW305)
#define LED_COUNT 3
#elif defined(TARGET_CW310)
#define LED_COUNT 8
#else
#error "Target board is not defined or unknown"
#endif

int main()
{
	int i;
	while(1) {
		for (int i = 0; i < LED_COUNT; i++) {
			if (i % 2 == 0) {
				led_on(i);
			} else {
				led_off(i);
			}
		}
		for(volatile int j=0; j<SLEEP_TIME; j++);
		for (int i = 0; i < LED_COUNT; i++) {
			if (i % 2 == 0) {
				led_off(i);
			} else {
				led_on(i);
			}
		}
		for(volatile int j=0; j<SLEEP_TIME; j++);
	}
	return 0;
}
