`timescale 1ns/1ps
// 4-bit register with synchronous reset and load enable.
module reg4 (
  input  logic       clk, reset, load,
  input  logic [3:0] d,
  output logic [3:0] q
);
  always_ff @(posedge clk) begin
    if (reset)     q <= 4'b0000;
    else if (load) q <= d;
  end
endmodule
