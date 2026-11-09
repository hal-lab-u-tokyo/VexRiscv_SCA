`timescale 1ns / 1ps
module tb;
reg [27:0] gpio_o, gpio_t, external_data;
wire [27:0] gpio_i, pins;
wire [23:0] header;
wire [0:0] tio1,tio2,tio3,tio4;
assign pins = {header,tio1,tio2,tio3,tio4};
genvar n;
generate for (n=0;n<28;n=n+1) begin
  if (n == 0) assign tio4[0] = gpio_t[n] ? external_data[n] : 1'bz;
  else if (n == 1) assign tio3[0] = gpio_t[n] ? external_data[n] : 1'bz;
  else if (n == 2) assign tio2[0] = gpio_t[n] ? external_data[n] : 1'bz;
  else if (n == 3) assign tio1[0] = gpio_t[n] ? external_data[n] : 1'bz;
  else assign header[n-4] = gpio_t[n] ? external_data[n] : 1'bz;
end endgenerate
cw305_header_iobuf dut(gpio_o,gpio_t,gpio_i,header,tio1,tio2,tio3,tio4);
integer i;
initial begin
 gpio_o=0; gpio_t=0; external_data=0; #200;
 for(i=0;i<28;i=i+1) begin
  gpio_o=28'b1 << i; #10;
  if (pins !== gpio_o || gpio_i !== gpio_o) $fatal(1,"output mapping bit %d",i);
 end
 gpio_t=28'hfffffff;
 for(i=0;i<28;i=i+1) begin
  external_data=28'b1 << i; #10;
  if(gpio_i !== external_data) $fatal(1,"input mapping bit %d",i);
 end
 gpio_t=28'ha55a55a; gpio_o=28'h1234567; external_data=28'hcdef012; #10;
 if(gpio_i !== ((gpio_o & ~gpio_t) | (external_data & gpio_t))) $fatal(1,"mixed directions");
 $display("IOBUF_TEST_PASSED"); $finish;
end
endmodule
