`timescale 1ns/1ps
// DE0-Nano top level: KEY0 loads A, B, OpCode in turn, KEY1 resets.
module alu_top (
  input  logic       CLOCK_50,
  input  logic [1:0] KEY,
  input  logic [3:0] SW,
  output logic [7:0] LED
);
  logic       reset, press;
  logic [1:0] step;        // 00: enter A, 01: enter B, 10: enter OpCode, 11: show result
  logic [3:0] A, B, OpCode, Result;
  logic       Z, V, C, N;

  assign reset = ~KEY[1];

  button_pulse bp (.clk(CLOCK_50), .key_n(KEY[0]), .pulse(press));

  // each press moves to the next step (11 goes back to 00)
  always_ff @(posedge CLOCK_50) begin
    if (reset)      step <= 2'b00;
    else if (press) step <= step + 2'b01;
  end

  // each register loads only in its own step
  reg4 regA  (.clk(CLOCK_50), .reset(reset), .load(press && step == 2'b00), .d(SW), .q(A));
  reg4 regB  (.clk(CLOCK_50), .reset(reset), .load(press && step == 2'b01), .d(SW), .q(B));
  reg4 regOp (.clk(CLOCK_50), .reset(reset), .load(press && step == 2'b10), .d(SW), .q(OpCode));

  alu4 alu (.A(A), .B(B), .OpCode(OpCode), .Result(Result), .Z(Z), .V(V), .C(C), .N(N));

  assign LED = (step == 2'b11) ? {Z, V, C, N, Result} : {step, 2'b00, SW};
endmodule
