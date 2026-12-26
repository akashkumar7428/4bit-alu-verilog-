// =============================================================
// Week 1 testbench
//   Part 1: all 8 input combinations of the 1-bit full adder
//   Part 2: all 512 combinations (a, b, cin) of the 4-bit adder
// Every result is compared against the expected value.
// =============================================================
`timescale 1ns/1ps

module tb;
    // ---------- full adder signals ----------
    reg  fa_a, fa_b, fa_cin;
    wire fa_sum, fa_cout;

    // ---------- 4-bit adder signals ----------
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout; 

    integer i, errors;
    reg [4:0] expected;   // 5 bits: {cout, sum}

    full_adder dut_fa (.a(fa_a), .b(fa_b), .cin(fa_cin), .sum(fa_sum), .cout(fa_cout));
    rca4       dut    (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        errors = 0;
        {fa_a, fa_b, fa_cin} = 3'b000;
        {a, b, cin} = 9'd0;

        // ---------------- Part 1: full adder truth table ----------------
        $display("\n--- 1-bit full adder truth table ---");
        $display(" a b cin | cout sum");
        for (i = 0; i < 8; i = i + 1) begin
            {fa_a, fa_b, fa_cin} = i[2:0];
            #10;
            expected = fa_a + fa_b + fa_cin;
            $display(" %b %b  %b  |   %b   %b %s", fa_a, fa_b, fa_cin, fa_cout, fa_sum,
                     ({fa_cout, fa_sum} === expected[1:0]) ? "" : "  <-- MISMATCH");
            if ({fa_cout, fa_sum} !== expected[1:0]) errors = errors + 1;
        end

        // ---------------- Part 2: exhaustive 4-bit adder test ----------------
        $display("\n--- 4-bit ripple-carry adder: testing all 512 combinations ---");
        for (i = 0; i < 512; i = i + 1) begin
            {cin, a, b} = i[8:0];
            #10;
            expected = a + b + cin;
            if ({cout, sum} !== expected) begin
                $display("MISMATCH: %0d + %0d + %0d = %0d (got cout=%b sum=%0d)",
                         a, b, cin, expected, cout, sum);
                errors = errors + 1;
            end
        end

        // A few readable examples, including the worst-case carry ripple
        $display("\nSample results:");
        {a, b, cin} = {4'd3,  4'd5,  1'b0}; #10 $display("  %2d + %2d + %b = cout %b sum %2d", a, b, cin, cout, sum);
        {a, b, cin} = {4'd9,  4'd7,  1'b0}; #10 $display("  %2d + %2d + %b = cout %b sum %2d", a, b, cin, cout, sum);
        {a, b, cin} = {4'd15, 4'd0,  1'b1}; #10 $display("  %2d + %2d + %b = cout %b sum %2d  (carry ripples through all 4 bits)", a, b, cin, cout, sum);
        {a, b, cin} = {4'd15, 4'd15, 1'b1}; #10 $display("  %2d + %2d + %b = cout %b sum %2d", a, b, cin, cout, sum);

        if (errors == 0) $display("\nALL TESTS PASSED (8 + 512 cases)\n");
        else             $display("\n%0d TEST(S) FAILED\n", errors);
        $finish;
    end
endmodule
