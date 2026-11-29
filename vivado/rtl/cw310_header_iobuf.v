`timescale 1ns / 1ps
// GPIO bits 0-3: TIO1, TIO2, TIO3, TIO4.
module cw310_header_iobuf (
    input  wire [3:0] gpio_o,
    input  wire [3:0] gpio_t,
    output wire [3:0] gpio_i,
    inout  wire [0:0] CWIO_TIO1,
    inout  wire [0:0] CWIO_TIO2,
    inout  wire [0:0] CWIO_TIO3,
    inout  wire [0:0] CWIO_TIO4
);
    IOBUF tio1 (.I(gpio_o[0]), .T(gpio_t[0]), .O(gpio_i[0]), .IO(CWIO_TIO1[0]));
    IOBUF tio2 (.I(gpio_o[1]), .T(gpio_t[1]), .O(gpio_i[1]), .IO(CWIO_TIO2[0]));
    IOBUF tio3 (.I(gpio_o[2]), .T(gpio_t[2]), .O(gpio_i[2]), .IO(CWIO_TIO3[0]));
    IOBUF tio4 (.I(gpio_o[3]), .T(gpio_t[3]), .O(gpio_i[3]), .IO(CWIO_TIO4[0]));
endmodule
