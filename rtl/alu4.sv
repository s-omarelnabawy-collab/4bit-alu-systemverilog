`timescale 1ns/1ps

module alu4 (
	input  logic [3:0] A, B, OpCode,
	output logic [3:0] Result,
	output logic Z, V, C, N
);

	logic [3:0] x, y, s;   // adder inputs and sum
	logic Cin, Cout;

	// The single adder shared by ADD, SUB, INC A and NEG A
	rca4 adder (.a(x), .b(y), .cin(Cin), .s(s), .cout(Cout));

	// 1) Choose the adder inputs
	always_comb begin
		case (OpCode)
			4'b0100: begin x = A;       y = B;       Cin = 1'b0; end  // ADD:   A + B
			4'b0101: begin x = A;       y = ~B;      Cin = 1'b1; end  // SUB:   A + ~B + 1
			4'b0110: begin x = A;       y = 4'b0000; Cin = 1'b1; end  // INC A: A + 0 + 1
			4'b0111: begin x = 4'b0000; y = ~A;      Cin = 1'b1; end  // NEG A: 0 + ~A + 1
			default: begin x = 4'b0000; y = 4'b0000; Cin = 1'b0; end  // adder not used
		endcase
	end

	// 2) Choose the result
	always_comb begin
		case (OpCode)
			4'b0000: Result = A & B;                         // AND
			4'b0001: Result = A | B;                         // OR
			4'b0010: Result = A ^ B;                         // XOR
			4'b0011: Result = ~A;                            // NOT A
			4'b0100: Result = s;                             // ADD
			4'b0101: Result = s;                             // SUB
			4'b0110: Result = s;                             // INC A
			4'b0111: Result = s;                             // NEG A
			4'b1000: Result = {A[2:0], 1'b0};                // LSL
			4'b1001: Result = {1'b0, A[3:1]};                // LSR
			4'b1010: Result = {A[3], A[3:1]};                // ASR
			4'b1011: Result = {A[2:0], A[3]};                // ROL
			4'b1100: Result = (A == B) ? 4'b0001 : 4'b0000;  // EQ
			4'b1101: Result = (A > B)  ? 4'b0001 : 4'b0000;  // GT (unsigned)
			default: Result = 4'b0000;                       // 1110, 1111: unused
		endcase
	end

	// 3) Flags
	always_comb begin
		// V and C stay 0 unless the operation affects them
		V = 1'b0;
		C = 1'b0;
		case (OpCode)
			4'b0100, 4'b0101, 4'b0110, 4'b0111: begin  // ADD, SUB, INC A, NEG A
				V = (x[3] == y[3]) && (s[3] != x[3]);  // same input signs, different sum sign
				C = Cout;
			end
			4'b1000: C = A[3];                         // LSL: the bit shifted out
			default: ;                                 // keep V = 0 and C = 0
		endcase

		// Z is 0 for the unused opcodes 1110 and 1111
		Z = (Result == 4'b0000) && (OpCode != 4'b1110) && (OpCode != 4'b1111);
		// N is always 0 for EQ, GT and unused opcodes, because their Result[3] = 0
		N = Result[3];
	end

endmodule
