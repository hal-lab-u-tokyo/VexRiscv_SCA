`timescale 1ns / 1ps
// GPIO bits 0-3: TIO4, TIO3, TIO2, TIO1; bits 4-27: HEADER_OUT[0-23].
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
    IOBUF tio4 (.I(gpio_o[0]), .T(gpio_t[0]), .O(gpio_i[0]), .IO(CWIO_TIO4[0]));
    genvar pin;
    generate
        for (pin = 0; pin < 24; pin = pin + 1) begin : header
            IOBUF buffer (.I(gpio_o[pin+4]), .T(gpio_t[pin+4]),
                          .O(gpio_i[pin+4]), .IO(HEADER_OUT[pin]));
        end
    endgenerate
    IOBUF tio1 (.I(gpio_o[3]), .T(gpio_t[3]), .O(gpio_i[3]), .IO(CWIO_TIO1[0]));
    IOBUF tio2 (.I(gpio_o[2]), .T(gpio_t[2]), .O(gpio_i[2]), .IO(CWIO_TIO2[0]));
    IOBUF tio3 (.I(gpio_o[1]), .T(gpio_t[1]), .O(gpio_i[1]), .IO(CWIO_TIO3[0]));
endmodule
