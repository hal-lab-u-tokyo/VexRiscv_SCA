`timescale 1ns / 1ps
// GPIO bits 0-23: HEADER_OUT[0-23]; bits 24-27: TIO1, TIO2, TIO3, TIO4.
module cw305_header_iobuf (
    input  wire [27:0] gpio_o,
    input  wire [27:0] gpio_t,
    output wire [27:0] gpio_i,
    inout  wire [23:0] HEADER_OUT,
    inout  wire [0:0] CWIO_TIO1,
    inout  wire [0:0] CWIO_TIO2,
    inout  wire [0:0] CWIO_TIO3,
    inout  wire [0:0] CWIO_TIO4
);
    genvar pin;
    generate
        for (pin = 0; pin < 24; pin = pin + 1) begin : header
            IOBUF buffer (.I(gpio_o[pin]), .T(gpio_t[pin]),
                          .O(gpio_i[pin]), .IO(HEADER_OUT[pin]));
        end
    endgenerate
    IOBUF tio1 (.I(gpio_o[24]), .T(gpio_t[24]), .O(gpio_i[24]), .IO(CWIO_TIO1[0]));
    IOBUF tio2 (.I(gpio_o[25]), .T(gpio_t[25]), .O(gpio_i[25]), .IO(CWIO_TIO2[0]));
    IOBUF tio3 (.I(gpio_o[26]), .T(gpio_t[26]), .O(gpio_i[26]), .IO(CWIO_TIO3[0]));
    IOBUF tio4 (.I(gpio_o[27]), .T(gpio_t[27]), .O(gpio_i[27]), .IO(CWIO_TIO4[0]));
endmodule
