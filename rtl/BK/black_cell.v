module ripple_carry_16bit (
    input  [15:0] A,
    input  [15:0] B,
    input         Cin,
    output [15:0] Sum,
    output        Cout
);
    wire [15:0] c;

    full_adder fa0  (A[0],  B[0],  Cin,     Sum[0],  c[0]);
    full_adder fa1  (A[1],  B[1],  c[0],    Sum[1],  c[1]);
    full_adder fa2  (A[2],  B[2],  c[1],    Sum[2],  c[2]);
    full_adder fa3  (A[3],  B[3],  c[2],    Sum[3],  c[3]);
    full_adder fa4  (A[4],  B[4],  c[3],    Sum[4],  c[4]);
    full_adder fa5  (A[5],  B[5],  c[4],    Sum[5],  c[5]);
    full_adder fa6  (A[6],  B[6],  c[5],    Sum[6],  c[6]);
    full_adder fa7  (A[7],  B[7],  c[6],    Sum[7],  c[7]);
    full_adder fa8  (A[8],  B[8],  c[7],    Sum[8],  c[8]);
    full_adder fa9  (A[9],  B[9],  c[8],    Sum[9],  c[9]);
    full_adder fa10 (A[10], B[10], c[9],    Sum[10], c[10]);
    full_adder fa11 (A[11], B[11], c[10],   Sum[11], c[11]);
    full_adder fa12 (A[12], B[12], c[11],   Sum[12], c[12]);
    full_adder fa13 (A[13], B[13], c[12],   Sum[13], c[13]);
    full_adder fa14 (A[14], B[14], c[13],   Sum[14], c[14]);
    full_adder fa15 (A[15], B[15], c[14],   Sum[15], Cout);
endmodule
