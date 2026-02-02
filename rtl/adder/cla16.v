module cla16 (
    input  wire [15:0] A, B,
    input  wire Cin,
    output reg [15:0] Sum,
    output reg Cout
);
    wire [3:0] P, G;     // propagate & generate từng khối 4-bit
    wire [4:0] C;        // carry từng khối
    assign C[0] = Cin;

    // 4 khối 4-bit CLA4
    cla4 cla0(A[3:0],   B[3:0],   C[0], Sum[3:0],   P[0], G[0]);
    cla4 cla1(A[7:4],   B[7:4],   C[1], Sum[7:4],   P[1], G[1]);
    cla4 cla2(A[11:8],  B[11:8],  C[2], Sum[11:8],  P[2], G[2]);
    cla4 cla3(A[15:12], B[15:12], C[3], Sum[15:12], P[3], G[3]);

    // Carry Look-Ahead logic cho 4 khối
    assign C[1] = G[0] | (P[0] & C[0]);
    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C[0]);
    assign C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & C[0]);
    assign C[4] = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0])
                        | (P[3] & P[2] & P[1] & P[0] & C[0]);
    assign Cout = C[4];
endmodule