/*
*    Copyright (C) 2026 University of Tsukuba
*    
*    File:          /sdk/src/include/iodef.h
*    Project:       VexRiscv_SCA
*    Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
*    Created Date:  09-11-2026 19:03:35
*    Last Modified: 29-11-2026 17:18:36
*/


#define GPIO_BASE_ADDR			0xA0000000
#define PIN_HEADER_BASE_ADDR	0xA1000000
#define BUFFER_BASE_ADDR		0xA2000000
#define LFSR_BASE_ADDR			0xA3000000

#define BIT_FIELDS_10 \
    X(0)  \
    X(1)  \
    X(2)  \
    X(3)  \
    X(4)  \
    X(5)  \
    X(6)  \
    X(7)  \
    X(8)  \
    X(9)

#define BIT_FIELDS_13 \
    X(0)  \
    X(1)  \
    X(2)  \
    X(3)  \
    X(4)  \
    X(5)  \
    X(6)  \
    X(7)  \
    X(8)  \
    X(9)  \
	X(10) \
	X(11) \
	X(12)

#define BIT_FIELDS_16 \
    BIT_FIELDS_13 \
    X(13) \
    X(14) \
    X(15)

#define BIT_FIELDS_28 \
    BIT_FIELDS_16 \
    X(16) \
    X(17) \
    X(18) \
    X(19) \
    X(20) \
    X(21) \
    X(22) \
    X(23) \
    X(24) \
    X(25) \
    X(26) \
    X(27)

#define BIT_FIELDS_8 \
	X(0)  \
	X(1)  \
	X(2)  \
	X(3)  \
	X(4)  \
	X(5)  \
	X(6)  \
	X(7)

#define BIT_FIELDS_4 \
	X(0)  \
	X(1)  \
	X(2)  \
	X(3)

#define BIT_FIELDS_3 \
	X(0)  \
	X(1)  \
	X(2)


#if defined(__SAKURA_X_TARGET__)
#define LED_COUNT 10
#define PIN_HEADER_COUNT 10
#elif defined(__CW305_TARGET__)
#define LED_COUNT 3
#define PIN_HEADER_COUNT 28
#elif defined(__CW310_TARGET__)
#define LED_COUNT 8
#define PIN_HEADER_COUNT 4
#else
#error "Target board is not defined or unknown"
#endif


// Xilinx AXI GPIO IP
typedef struct {
	// channel 1: DIP switch input
	union {
		struct {
			#define X(n) unsigned int in##n : 1;
			#if defined(__SAKURA_X_TARGET__)
			BIT_FIELDS_8
			#elif defined(__CW305_TARGET__)
			BIT_FIELDS_4
			# elif defined(__CW310_TARGET__)
			BIT_FIELDS_8
			#endif
			#undef X
		} __attribute__((__packed__)) bits;
		unsigned int data;
	} dip_data;
	unsigned int gpio_tri;		// not used in this design
	// channel 2: LED output
	union {
		struct {
			#define X(n) unsigned int out##n : 1;
			#if defined(__SAKURA_X_TARGET__)
			BIT_FIELDS_10
			#elif defined(__CW305_TARGET__)
			BIT_FIELDS_3
			# elif defined(__CW310_TARGET__)
			BIT_FIELDS_8
			#endif
			#undef X
		} __attribute__((__packed__)) bits;
		unsigned int data;
	} led_data;
	unsigned int gpio2_tri;		// not used in this design
} __attribute__((__packed__)) gpio_ctrl_t;


#define GPIO ((volatile gpio_ctrl_t*)GPIO_BASE_ADDR)

typedef struct {
	// channel 1: tri-state I/O for pin header
	union {
		struct {
			#define X(n) unsigned int data##n : 1;
			#if defined(__SAKURA_X_TARGET__)
			BIT_FIELDS_10
			#elif defined(__CW305_TARGET__)
			BIT_FIELDS_28
			#elif defined(__CW310_TARGET__)
			BIT_FIELDS_4
			#endif
			#undef X
		} __attribute__((__packed__)) bits;
		unsigned int data;
	} pin_header_data;
	union {
		struct {
			#define X(n) unsigned int mode##n : 1;
			#if defined(__SAKURA_X_TARGET__)
			BIT_FIELDS_10
			#elif defined(__CW305_TARGET__)
			BIT_FIELDS_28
			#elif defined(__CW310_TARGET__)
			BIT_FIELDS_4
			#endif
			#undef X
		} __attribute__((__packed__)) bits;
		unsigned int data;
	} pin_header_tri;
} __attribute__((__packed__)) pin_header_ctrl_t;


#define PIN_HEADER ((volatile pin_header_ctrl_t*)PIN_HEADER_BASE_ADDR)


// dual channel buffer for serial-like communication b/w VexRiscv and Spartan6()

typedef struct {
	unsigned char empty;
	unsigned char full;
	unsigned short count;
} __attribute__((__packed__)) buf_status_t;

typedef struct {
	unsigned int tx_data;
	buf_status_t tx_status;
	unsigned int rx_data;
	buf_status_t rx_status;
} __attribute__((__packed__)) buffer_t;


#define BUFFER ((volatile buffer_t*)0xA2000000)

// LFSR
typedef struct {
	unsigned int lfsr_seed;
	unsigned int lfsr_data;
} __attribute__((__packed__)) lfsr_ctrl_t;

#define LFSR ((volatile lfsr_ctrl_t*)LFSR_BASE_ADDR)


