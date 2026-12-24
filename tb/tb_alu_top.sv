`timescale 1ns/1ps
// Self-checking testbench for alu_top.
module tb_alu_top;
  logic       clk = 0;
  logic [1:0] KEY;
  logic [3:0] SW;
  logic [7:0] LED;
  int errors = 0;

  alu_top dut (.CLOCK_50(clk), .KEY(KEY), .SW(SW), .LED(LED));

  always #10 clk = ~clk;                   // 50 MHz clock (20 ns period)

  // set the switches, then press KEY0 for 10 clock cycles
  task press(input logic [3:0] value);
    SW = value;  #100;
    KEY[0] = 0;  #200;  KEY[0] = 1;  #100;
  endtask

  task check(input logic [7:0] expected);
    #20;
    if (LED !== expected) begin
      $display("ERROR at %0t: LED = %b, expected %b", $time, LED, expected);
      errors++;
    end
  endtask

  initial begin
    KEY = 2'b11;  SW = 4'b0000;
    KEY[1] = 0;  #100;  KEY[1] = 1;        // reset

    // 6 - (-3)
    SW = 4'b0110;   check(8'b0000_0110);   // entering A
    press(4'b0110); check(8'b0100_0110);   // A loaded, entering B
    press(4'b1101); check(8'b1000_1101);   // B loaded, entering OpCode
    press(4'b0101); check(8'b0101_1001);   // SUB: ZVCN = 0101, Result = 1001
    SW = 4'b1111;   check(8'b0101_1001);   // moving the switches changes nothing
    press(4'b1111); check(8'b0000_1111);   // fourth press: back to entering A

    // 7 + 1
    press(4'b0111);
    press(4'b0001);
    press(4'b0100); check(8'b0101_1000);   // ADD: ZVCN = 0101, Result = 1000

    // reset while entering OpCode clears A and B
    press(4'b0000);                        // back to entering A
    press(4'b0011);
    press(4'b0011);
    KEY[1] = 0;  #100;  KEY[1] = 1;
    check(8'b0000_0011);                   // entering A again
    if (dut.A !== 0 || dut.B !== 0 || dut.OpCode !== 0) begin
      $display("ERROR: reset did not clear A, B and OpCode");
      errors++;
    end

    $display("Finished: %0d errors", errors);
    $finish;
  end
endmodule
