`timescale 1ns/1ps
// Self-checking testbench for alu4.
module tb_alu4;
  logic [3:0] A, B, OpCode, Result;
  logic       Z, V, C, N;
  int errors = 0;

  alu4 dut (.A(A), .B(B), .OpCode(OpCode), .Result(Result),
            .Z(Z), .V(V), .C(C), .N(N));

  // apply one test and compare every output with the expected values
  task check(input logic [3:0] op, a, b, exp_r,
             input logic exp_z, exp_v, exp_c, exp_n);
    OpCode = op;  A = a;  B = b;
    #10;
    if (Result !== exp_r || Z !== exp_z || V !== exp_v || C !== exp_c || N !== exp_n) begin
      $display("ERROR op=%b A=%b B=%b: got %b ZVCN=%b%b%b%b, expected %b ZVCN=%b%b%b%b",
               op, a, b, Result, Z, V, C, N, exp_r, exp_z, exp_v, exp_c, exp_n);
      errors++;
    end
  endtask

  initial begin
    //     OpCode   A        B        Result   Z  V  C  N
    check(4'b0000, 4'b1100, 4'b1010, 4'b1000, 0, 0, 0, 1);  // AND
    check(4'b0000, 4'b0101, 4'b1010, 4'b0000, 1, 0, 0, 0);
    check(4'b0001, 4'b1100, 4'b1010, 4'b1110, 0, 0, 0, 1);  // OR
    check(4'b0001, 4'b0000, 4'b0000, 4'b0000, 1, 0, 0, 0);
    check(4'b0010, 4'b1100, 4'b1010, 4'b0110, 0, 0, 0, 0);  // XOR
    check(4'b0010, 4'b1111, 4'b1111, 4'b0000, 1, 0, 0, 0);
    check(4'b0011, 4'b0101, 4'b0000, 4'b1010, 0, 0, 0, 1);  // NOT A
    check(4'b0011, 4'b1111, 4'b0000, 4'b0000, 1, 0, 0, 0);
    check(4'b0100, 4'b0111, 4'b0001, 4'b1000, 0, 1, 0, 1);  // ADD
    check(4'b0100, 4'b1000, 4'b1000, 4'b0000, 1, 1, 1, 0);
    check(4'b0101, 4'b0110, 4'b1101, 4'b1001, 0, 1, 0, 1);  // SUB
    check(4'b0101, 4'b0011, 4'b0011, 4'b0000, 1, 0, 1, 0);
    check(4'b0110, 4'b0111, 4'b0000, 4'b1000, 0, 1, 0, 1);  // INC A
    check(4'b0110, 4'b1111, 4'b0000, 4'b0000, 1, 0, 1, 0);
    check(4'b0111, 4'b1000, 4'b0000, 4'b1000, 0, 1, 0, 1);  // NEG A
    check(4'b0111, 4'b0000, 4'b0000, 4'b0000, 1, 0, 1, 0);
    check(4'b1000, 4'b1001, 4'b0000, 4'b0010, 0, 0, 1, 0);  // LSL
    check(4'b1000, 4'b0100, 4'b0000, 4'b1000, 0, 0, 0, 1);
    check(4'b1001, 4'b1001, 4'b0000, 4'b0100, 0, 0, 0, 0);  // LSR
    check(4'b1001, 4'b0001, 4'b0000, 4'b0000, 1, 0, 0, 0);
    check(4'b1010, 4'b1010, 4'b0000, 4'b1101, 0, 0, 0, 1);  // ASR
    check(4'b1010, 4'b0110, 4'b0000, 4'b0011, 0, 0, 0, 0);
    check(4'b1011, 4'b1001, 4'b0000, 4'b0011, 0, 0, 0, 0);  // ROL
    check(4'b1011, 4'b0100, 4'b0000, 4'b1000, 0, 0, 0, 1);
    check(4'b1100, 4'b0101, 4'b0101, 4'b0001, 0, 0, 0, 0);  // EQ
    check(4'b1100, 4'b0101, 4'b0100, 4'b0000, 1, 0, 0, 0);
    check(4'b1101, 4'b1000, 4'b0111, 4'b0001, 0, 0, 0, 0);  // GT
    check(4'b1101, 4'b0101, 4'b0101, 4'b0000, 1, 0, 0, 0);
    check(4'b1110, 4'b0101, 4'b0011, 4'b0000, 0, 0, 0, 0);  // unused
    check(4'b1110, 4'b0000, 4'b0000, 4'b0000, 0, 0, 0, 0);
    check(4'b1111, 4'b0101, 4'b0011, 4'b0000, 0, 0, 0, 0);  // unused
    check(4'b1111, 4'b0000, 4'b0000, 4'b0000, 0, 0, 0, 0);

    $display("Finished: %0d errors", errors);
    $finish;
  end
endmodule
