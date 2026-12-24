`timescale 1ns/1ps

module tb_rca4;

    logic [3:0] a;
    logic [3:0] b;
    logic       cin;
    logic [3:0] s;
    logic       cout;

    int errors = 0;
    logic [4:0] expected;

    rca4 dut (
        .a    (a),
        .b    (b),
        .cin  (cin),
        .s    (s),
        .cout (cout)
    );

    initial begin
        for (int i = 0; i < 16; i++) begin
            for (int j = 0; j < 16; j++) begin
                for (int k = 0; k < 2; k++) begin
                    a = i[3:0];
                    b = j[3:0];
                    cin = k[0];
                    #10;
                    
                    expected = i + j + k;
                    if ({cout, s} !== expected) begin
                        $display("ERROR: a=%0d, b=%0d, cin=%0b | Expected=%0d, Got=%0d", a, b, cin, expected, {cout, s});
                        errors++;
                    end
                end
            end
        end

        $display("Simulation finished with %0d errors.", errors);
        $finish;
    end

endmodule

      