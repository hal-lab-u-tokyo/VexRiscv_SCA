/*
*    Copyright (C) 2026 University of Tsukuba
*    
*    File:          /test/header_out/header_out.c
*    Project:       VexRiscv_SCA
*    Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
*    Created Date:  09-11-2026 19:59:38
*    Last Modified: 29-11-2026 19:19:20
*/

#include <minilib.h>

int main()
{
	printf("program start\n");
	// led_all_on();
	// for (int i = 0; i < 4; i++) {
	// 	pinMode(i, PIN_MODE_OUTPUT);
	// 	// pinHeaderWrite(i, (i + 1) % 2);
	// 	// pinHeaderWrite(i, 1);
	// }
	// pinHeaderWrite(0, 1);
	// pinHeaderWrite(1, 1);
	// pinHeaderWrite(2, 0);
	// pinHeaderWrite(3, 0);
	for (int i = 0; i < 4; i++) {
		pinMode(i, PIN_MODE_INPUT);
		printf("pinHeaderRead(%d) = %d\n", i, pinHeaderRead(i));
	}

	printf("program end\n");
	return 0;
}