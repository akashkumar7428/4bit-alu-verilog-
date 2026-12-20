`timescale 1ns/1ps
// =============================================================
// Week 1 - Building blocks
// 1-bit full adder + 4-bit ripple-carry adder
// =============================================================

// -------------------------------------------------------------
// 1-bit full adder
//   sum  = a XOR b XOR cin
//   cout = (a AND b) OR (cin AND (a XOR b))
// -------------------------------------------------------------
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    wire p;               // propagate: a XOR b

    assign p    = a ^ b;
    assign sum  = p ^ cin;
    assign cout = (a & b) | (p & cin);
endmodule

// -------------------------------------------------------------
// 4-bit ripple-carry adder
// Four full adders chained: carry out of bit i feeds carry in of bit i+1
// -------------------------------------------------------------
module rca4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire c1, c2, c3;      // internal carries between stages

    full_adder fa0 (.a(a[0]), .b(b[0]), .cin(cin), .sum(sum[0]), .cout(c1));
    full_adder fa1 (.a(a[1]), .b(b[1]), .cin(c1),  .sum(sum[1]), .cout(c2));
    full_adder fa2 (.a(a[2]), .b(b[2]), .cin(c2),  .sum(sum[2]), .cout(c3));
    full_adder fa3 (.a(a[3]), .b(b[3]), .cin(c3),  .sum(sum[3]), .cout(cout));
endmodule
