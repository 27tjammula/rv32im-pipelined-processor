/* 
   Taarana Jammula (tjammula)
   Krishna Karthikeya Chemudupati (krishkc)
 */

`timescale 1ns / 1ns

// quotient = dividend / divisor

module DividerUnsigned (
    input  wire [31:0] i_dividend,
    input  wire [31:0] i_divisor,
    output wire [31:0] o_remainder,
    output wire [31:0] o_quotient
);

    wire [31:0] dividend [0:32];
    wire [31:0] remainder [0:32];
    wire [31:0] quotient [0:32];

    assign dividend[0] = i_dividend;
    assign remainder[0] = 32'b0;
    assign quotient[0] = 32'b0;

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : div_stages
            DividerOneIter stage (
                .i_dividend(dividend[i]),
                .i_divisor(i_divisor),
                .i_remainder(remainder[i]),
                .i_quotient(quotient[i]),
                .o_dividend(dividend[i+1]),
                .o_remainder(remainder[i+1]),
                .o_quotient(quotient[i+1])
            );
        end
    endgenerate

    assign o_remainder = remainder[32];
    assign o_quotient = quotient[32];

endmodule


module DividerOneIter (
    input  wire [31:0] i_dividend,
    input  wire [31:0] i_divisor,
    input  wire [31:0] i_remainder,
    input  wire [31:0] i_quotient,
    output wire [31:0] o_dividend,
    output wire [31:0] o_remainder,
    output wire [31:0] o_quotient
);
  /*
    for (int i = 0; i < 32; i++) {
        remainder = (remainder << 1) | ((dividend >> 31) & 0x1);
        if (remainder < divisor) {
            quotient = (quotient << 1);
        } else {
            quotient = (quotient << 1) | 0x1;
            remainder = remainder - divisor;
        }
        dividend = dividend << 1;
    }
    */

    logic [31:0] remainder_shifted;
    
    assign remainder_shifted = {i_remainder[30:0], i_dividend[31]};
    assign o_dividend = {i_dividend[30:0], 1'b0};
    assign o_quotient = (remainder_shifted < i_divisor) ? {i_quotient[30:0], 1'b0} : {i_quotient[30:0], 1'b1};
    assign o_remainder = (remainder_shifted < i_divisor) ? remainder_shifted : (remainder_shifted - i_divisor);

endmodule
