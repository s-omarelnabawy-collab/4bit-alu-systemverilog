`timescale 1ns/1ps
// One-clock pulse for each press of an active-low key.
module button_pulse (
  input  logic clk,
  input  logic key_n,      // 0 while the key is pressed
  output logic pulse
);
  logic s0, s1, prev;

  always_ff @(posedge clk) begin
    s0   <= ~key_n;
    s1   <= s0;
    prev <= s1;
  end

  assign pulse = s1 & ~prev;
endmodule
