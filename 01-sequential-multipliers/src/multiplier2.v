`timescale 1ns / 1ns
module multiplier2 (
    //-----------------------Port directions and deceleration
    input clk,
    input start,
    input [7:0] A,
    input [7:0] B,
    output reg [15:0] Product,
    output ready
);



  //------------------------------------------------------

  //----------------------------------- register deceleration
  reg [7:0] Multiplicand;
  reg [3:0] counter;
  //-------------------------------------------------------

  //------------------------------------- wire deceleration
  wire product_write_enable;
  wire [8:0] adder_output;
  wire [7:0] mux_output;
  //---------------------------------------------------------

  //-------------------------------------- combinational logic
  assign mux_output = Product[0] ? Multiplicand : 0;
  assign adder_output = mux_output + Product[15:8];
  assign product_write_enable = Product[0];
  assign ready = counter[3];
  //---------------------------------------------------------

  //--------------------------------------- sequential Logic
  always @(posedge clk)

    if (start) begin
      counter <= 4'h0;
      Product <= {8'h00, A};
      Multiplicand <= B;
    end else if (!ready) begin
      counter <= counter + 1;
      Product <= {adder_output, Product[7:1]};
    end

endmodule
