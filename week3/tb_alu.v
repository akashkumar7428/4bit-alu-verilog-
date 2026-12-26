// =============================================================
// Week 3 - Self-checking testbench for the 4-bit ALU (alu4)
//
// For every input, the DUT (device under test) is compared with a
// reference model written in this file. Mismatches are printed and
// counted, and the run ends with a single PASS or FAIL.
//
// Inputs: 8 opcodes x 16 a x 16 b = 2048 different combinations.
// They are applied twice, for 4096 checks:
//   Pass 1: counting up
//   Pass 2: counting down, so each input follows a different one.
// A combinational ALU must give the same answers in both orders.
// =============================================================
`timescale 1ns/1ps

module tb_alu;
    parameter MAX_PRINT = 10;    // print only the first few mismatches

    // ---------- DUT signals ----------
    reg  [3:0] a, b;
    reg  [2:0] op;
    wire [3:0] result;
    wire       zero, carry, overflow;

    alu4 dut (.a(a), .b(b), .op(op), .result(result),
              .zero(zero), .carry(carry), .overflow(overflow));

    // ---------- reference model outputs ----------
    reg [3:0] ref_result;
    reg       ref_zero, ref_carry, ref_overflow;

    // ---------- bookkeeping ----------
    integer i, checks, errors;
    integer op_checks [0:7];
    integer op_errors [0:7];

    // -------------------------------------------------------------
    // Reference model
    // Works on 32-bit integers and range checks. It does not look at
    // carries or sign bits like the RTL does, so the same mistake is
    // unlikely to be in both.
    // -------------------------------------------------------------
    task reference_model;
        integer ua, ub;          // unsigned values: 0..15
        integer sa, sb;          // signed values:  -8..7
        integer full, sfull;     // exact answers, before cutting to 4 bits
        begin
            ua = a;
            ub = b;
            sa = (ua >= 8) ? ua - 16 : ua;
            sb = (ub >= 8) ? ub - 16 : ub;
            full      = 0;
            sfull     = 0;
            ref_carry = 1'b0;
            case (op)
                3'd0: begin full = ua + ub; sfull = sa + sb; ref_carry = (full > 15); end // ADD
                3'd1: begin full = ua - ub; sfull = sa - sb; ref_carry = (ua >= ub);  end // SUB
                3'd2: full = ua & ub;                                                     // AND
                3'd3: full = ua | ub;                                                     // OR
                3'd4: full = ua ^ ub;                                                     // XOR
                3'd5: begin full = ua * 2; ref_carry = (full > 15);    end                // SHL
                3'd6: begin full = ua / 2; ref_carry = (ua % 2 == 1);  end                // SHR
                default: full = 0;                                                        // reserved
            endcase
            ref_result   = full[3:0];
            ref_zero     = (ref_result == 0);
            ref_overflow = (sfull > 7) || (sfull < -8);
        end
    endtask

    // Operation name, for printing
    function [8*4-1:0] op_name(input [2:0] code);
        case (code)
            3'd0: op_name = "ADD ";
            3'd1: op_name = "SUB ";
            3'd2: op_name = "AND ";
            3'd3: op_name = "OR  ";
            3'd4: op_name = "XOR ";
            3'd5: op_name = "SHL ";
            3'd6: op_name = "SHR ";
            default: op_name = "RSVD";
        endcase
    endfunction

    // -------------------------------------------------------------
    // Apply one input, wait for it to settle, compare all outputs.
    // !== is used instead of != so that X or Z counts as a mismatch.
    // -------------------------------------------------------------
    task apply_and_check(input [10:0] vector);
        begin
            {op, a, b} = vector;
            #10;
            reference_model;
            checks        = checks + 1;
            op_checks[op] = op_checks[op] + 1;
            if ({result, zero, carry, overflow} !==
                {ref_result, ref_zero, ref_carry, ref_overflow}) begin
                errors        = errors + 1;
                op_errors[op] = op_errors[op] + 1;
                if (errors <= MAX_PRINT)
                    $display("MISMATCH t=%0t %s a=%b b=%b | DUT %b Z%b C%b V%b | REF %b Z%b C%b V%b",
                             $time, op_name(op), a, b,
                             result, zero, carry, overflow,
                             ref_result, ref_zero, ref_carry, ref_overflow);
                if (errors == MAX_PRINT)
                    $display("(further mismatches are counted but not printed)");
            end
        end
    endtask

    initial begin
        $timeformat(-9, 0, " ns", 0);
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_alu);
        checks = 0;
        errors = 0;
        for (i = 0; i < 8; i = i + 1) begin
            op_checks[i] = 0;
            op_errors[i] = 0;
        end

        $display("Pass 1: all 2048 input combinations, counting up");
        for (i = 0; i < 2048; i = i + 1)
            apply_and_check(i[10:0]);

        $display("Pass 2: all 2048 input combinations, counting down");
        for (i = 2047; i >= 0; i = i - 1)
            apply_and_check(i[10:0]);

        $display("\n op  | name | checks | mismatches");
        $display("-----+------+--------+-----------");
        for (i = 0; i < 8; i = i + 1)
            $display(" %b | %s |  %4d  | %4d", i[2:0], op_name(i[2:0]), op_checks[i], op_errors[i]);

        $display("\nTotal checks: %0d, mismatches: %0d", checks, errors);
        // Also require the full count, so a broken loop cannot "pass"
        if (errors == 0 && checks == 4096) $display("RESULT: PASS");
        else                               $display("RESULT: FAIL");
        $finish;
    end
endmodule
