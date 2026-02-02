module cla4 (
    input  wire [3:0] A, B,
    input  wire Cin,
    output reg [3:0] Sum,
    output reg P_group, G_group
);
    wire [3:0] P, G;
    wire [4:0] C;
    assign C[0] = Cin;

    assign P = A | B;
    assign G = A & B;

    // Carry nội bộ 4-bit
    assign C[1] = G[0] | (P[0] & C[0]);
    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C[0]);
    assign C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & C[0]);
    assign C[4] = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0])
                        | (P[3] & P[2] & P[1] & P[0] & C[0]);

    assign Sum = A ^ B ^ C[3:0];
    assign P_group = &P;  // tất cả bit đều propagate
    assign G_group = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]);
endmodule