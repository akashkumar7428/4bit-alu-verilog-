// =============================================================
// Week 2 testbench
//   Part 1: a few readable examples (easy to find in the waveform)
//   Part 2: all 2048 combinations of op, a and b
// Expected values use integer arithmetic, not the ALU's own logic,
// so a mistake in the design is not repeated here.
// =============================================================
`timescale 1ns/1ps

module tb;
    reg  [3:0] a, b;
    reg  [2:0] op;
    wire [3:0] result;
    wire       zero, carry, overflow;

    integer i, errors;
    integer ua, ub;         // a and b as unsigned: 0..15
    integer sa, sb;         // a and b as signed:  -8..7
    integer res, sres;      // full-precision unsigned / signed results
    reg [3:0] exp_result;
    reg       exp_zero, exp_carry, exp_overflow;
    reg [8*4-1:0] name;     // operation name; set the radix to ASCII to read it

    alu4 dut (.a(a), .b(b), .op(op), .result(result),
              .zero(zero), .carry(carry), .overflow(overflow));

    // Work out what the ALU should output for the current op, a, b
    task compute_expected;
        begin
            ua = a;
            ub = b;
            sa = (ua > 7) ? ua - 16 : ua;
            sb = (ub > 7) ? ub - 16 : ub;
            res = 0;
            sres = 0;
            exp_carry = 0;
            case (op)
                0: begin name = "ADD"; res = ua + ub; sres = sa + sb; exp_carry = (res > 15); end
                1: begin name = "SUB"; res = ua - ub; sres = sa - sb; exp_carry = (ua >= ub); end
                2: begin name = "AND"; res = ua & ub; end
                3: begin name = "OR";  res = ua | ub; end
                4: begin name = "XOR"; res = ua ^ ub; end
                5: begin name = "SHL"; res = ua * 2;  exp_carry = (ua > 7); end
                6: begin name = "SHR"; res = ua / 2;  exp_carry = (ua % 2 == 1); end
                default: name = "RSVD";
            endcase
            exp_result   = res[3:0];
            exp_zero     = (exp_result == 0);
            exp_overflow = (sres > 7) || (sres < -8);   // does not fit in 4 signed bits
        end
    endtask

    // Apply one input, wait, compare all four outputs
    task check(input [2:0] t_op, input [3:0] t_a, input [3:0] t_b);
        begin
            op = t_op; a = t_a; b = t_b;
            compute_expected;
            #10;
            if ({result, zero, carry, overflow} !==
                {exp_result, exp_zero, exp_carry, exp_overflow}) begin
                $display("MISMATCH %0s a=%b b=%b: got %b Z%b C%b V%b, expected %b Z%b C%b V%b",
                         name, a, b, result, zero, carry, overflow,
                         exp_result, exp_zero, exp_carry, exp_overflow);
                errors = errors + 1;
            end
        end
    endtask

    task show(input [2:0] t_op, input [3:0] t_a, input [3:0] t_b);
        begin
            check(t_op, t_a, t_b);
            $display(" %s  %b  %b |  %b   %b %b %b", name, a, b, result, zero, carry, overflow);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        errors = 0;

        $display("\n--- Examples ---");
        $display("   op     a     b | result Z C V");
        show(0, 4'd3,    4'd4);      // 3 + 4 = 7, no flags
        show(0, 4'd15,   4'd1);      // unsigned carry, but signed -1 + 1 = 0 is fine
        show(0, 4'd7,    4'd1);      // signed overflow (7 + 1 = 8 > 7), but no carry
        show(1, 4'd7,    4'd3);      // 7 - 3 = 4, carry = 1 means no borrow
        show(1, 4'd3,    4'd5);      // 3 - 5 = -2, carry = 0 means borrow
        show(1, 4'd5,    4'd5);      // equal inputs set Zero
        show(1, 4'b1000, 4'd1);      // -8 - 1 = -9: signed overflow
        show(2, 4'b1100, 4'b1010);
        show(3, 4'b1100, 4'b1010);
        show(4, 4'b1100, 4'b1010);
        show(5, 4'b1001, 4'd0);      // a[3] shifted into carry
        show(6, 4'b1001, 4'd0);      // a[0] shifted into carry
        show(7, 4'b1111, 4'b1111);   // reserved opcode gives 0

        $display("\n--- Testing all 2048 combinations (8 opcodes x 16 a x 16 b) ---");
        for (i = 0; i < 2048; i = i + 1)
            check(i[10:8], i[7:4], i[3:0]);

        if (errors == 0) $display("\nALL TESTS PASSED (13 examples + 2048 cases)\n");
        else             $display("\n%0d TEST(S) FAILED\n", errors);
        $finish;
    end
endmodule
