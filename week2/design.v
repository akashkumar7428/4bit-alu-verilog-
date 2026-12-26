`timescale 1ns/1ps
// =============================================================
// Week 2 - The ALU
// 4-bit ALU: 7 operations selected by a 3-bit opcode,
// with Zero, Carry and Overflow flags.
// full_adder and rca4 are reused unchanged from Week 1.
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

// -------------------------------------------------------------
// 4-bit ALU (purely combinational)
//
//   op  | operation | result  | carry flag
//   000 | ADD       | a + b   | carry out of bit 3
//   001 | SUB       | a - b   | carry out of bit 3 (1 = no borrow)
//   010 | AND       | a & b   | 0
//   011 | OR        | a | b   | 0
//   100 | XOR       | a ^ b   | 0
//   101 | SHL       | a << 1  | bit shifted out, a[3]
//   110 | SHR       | a >> 1  | bit shifted out, a[0]
//   111 | reserved  | 0       | 0
// -------------------------------------------------------------
module alu4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire [2:0] op,
    output reg  [3:0] result,
    output wire       zero,
    output reg        carry,
    output reg        overflow
);
    localparam OP_ADD = 3'b000,
               OP_SUB = 3'b001,
               OP_AND = 3'b010,
               OP_OR  = 3'b011,
               OP_XOR = 3'b100,
               OP_SHL = 3'b101,
               OP_SHR = 3'b110;

    // One adder does both ADD and SUB.
    // Two's complement: a - b = a + (~b) + 1
    //   sub = 0: b passes through, carry-in is 0
    //   sub = 1: b is inverted,    carry-in is 1
    wire       sub = (op == OP_SUB);
    wire [3:0] addend = b ^ {4{sub}};
    wire [3:0] sum;
    wire       cout;

    rca4 adder (.a(a), .b(addend), .cin(sub), .sum(sum), .cout(cout));

    // Signed overflow: both adder inputs have the same sign,
    // but the sum has the opposite sign.
    wire add_ovf = (a[3] == addend[3]) && (sum[3] != a[3]);

    always @(*) begin
        // Defaults first, so every path assigns every output (no latches)
        result   = 4'b0000;
        carry    = 1'b0;
        overflow = 1'b0;

        case (op)
            OP_ADD, OP_SUB: begin
                result   = sum;
                carry    = cout;
                overflow = add_ovf;
            end
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_SHL: {carry, result} = {a, 1'b0};   // a[3] goes to carry
            OP_SHR: {result, carry} = {1'b0, a};   // a[0] goes to carry
            default: ;                             // 111: keep the defaults
        endcase
    end

    assign zero = (result == 4'b0000);
endmodule
