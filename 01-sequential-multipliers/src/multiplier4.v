`timescale 1ns / 1ns
module multiplier4 #(
    parameter nb = 32
) (
    //-----------------------Port directions and deceleration
    input clk,
    input start,
    input [nb-1:0] A,
    input [nb-1:0] B,
    output reg [2*nb-1:0] Product,
    output reg ready
);
  //------------------------------------------------------

  //----------------------------------- register deceleration
  reg [nb-1:0] Multiplicand;
  reg [nb:0] counter;
  //-------------------------------------------------------

  //------------------------------------- wire deceleration
  wire product_write_enable;
  wire [nb:0] adder_output;
  wire [nb:0] sub_output;
  wire [nb-1:0] mux_output;
  //---------------------------------------------------------

  //-------------------------------------- combinational logic
  assign mux_output = Product[0] ? Multiplicand : 0;
  assign adder_output = {mux_output[nb-1], mux_output} + {Product[2*nb-1], Product[2*nb-1:nb]};
  assign sub_output = {Product[2*nb-1], Product[2*nb-1:nb]} - {mux_output[nb-1], mux_output};
  assign product_write_enable = Product[0];
  //---------------------------------------------------------

  //--------------------------------------- sequential Logic
  always @(posedge clk)

    if (start) begin
      counter <= 4'h0;
      Product <= {{nb{1'b0}}, A};
      Multiplicand <= B;
      ready <= 0;
    end else if (!ready) begin
      counter <= counter + 1;
      if (counter == nb - 1) begin
        Product <= {sub_output, Product[nb-1:1]};
        ready   <= 1;
      end else begin
        Product <= {adder_output, Product[nb-1:1]};
      end
    end

endmodule
