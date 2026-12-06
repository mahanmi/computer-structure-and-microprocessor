`timescale 1ns / 1ns
module multiplier3 (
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
  wire [8:0] sub_output;
  wire [7:0] mux_output;
  //---------------------------------------------------------

  //-------------------------------------- combinational logic
  assign mux_output = Product[0] ? Multiplicand : 0;
  assign adder_output = {mux_output[7], mux_output} + {Product[15], Product[15:8]};
  assign sub_output = {Product[15], Product[15:8]} - {mux_output[7], mux_output};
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
      if (counter == 7) begin
        Product <= {sub_output, Product[7:1]};
      end else begin
        Product <= {adder_output, Product[7:1]};
      end
    end

endmodule
