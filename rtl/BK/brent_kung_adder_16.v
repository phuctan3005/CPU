module brent_kung_adder_16 (
    input  wire [15:0] A,
    input  wire [15:0] B,
    input  wire        Cin,
    output wire [15:0] Sum,
    output wire        Cout
);
    wire [15:0] G, P;
    wire [15:0] C;

    assign G = A & B;
    assign P = A ^ B;
    assign C[0] = Cin;

    // ===== LEVEL 1 =====
    wire [15:0] G1, P1;

    black_cell bc1 (G[1], P[1], G[0], P[0], G1[1], P1[1]);
    black_cell bc3 (G[3], P[3], G[2], P[2], G1[3], P1[3]);
    black_cell bc5 (G[5], P[5], G[4], P[4], G1[5], P1[5]);
    black_cell bc7 (G[7], P[7], G[6], P[6], G1[7], P1[7]);
    black_cell bc9 (G[9], P[9], G[8], P[8], G1[9], P1[9]);
    black_cell bc11 (G[11], P[11], G[10], P[10], G1[11], P1[11]);
    black_cell bc13 (G[13], P[13], G[12], P[12], G1[13], P1[13]);
    black_cell bc15 (G[15], P[15], G[14], P[14], G1[15], P1[15]);

    // ===== LEVEL 2 =====
    wire [15:0] G2, P2;

    black_cell bc3_2  (G1[3],  P1[3],  G1[1],  P1[1],  G2[3],  P2[3]);
    black_cell bc7_2  (G1[7],  P1[7],  G1[5],  P1[5],  G2[7],  P2[7]);
    black_cell bc11_2 (G1[11], P1[11], G1[9],  P1[9],  G2[11], P2[11]);
    black_cell bc15_2 (G1[15], P1[15], G1[13], P1[13], G2[15], P2[15]);

    // ===== LEVEL 3 =====
    wire G3_7,  P3_7;
    wire G3_15, P3_15;

    black_cell bc7_3  (G2[7],  P2[7],  G2[3],  P2[3],  G3_7,  P3_7);
    black_cell bc15_3 (G2[15], P2[15], G2[11], P2[11], G3_15, P3_15);

    // ===== LEVEL 4 =====
    wire G4_15, P4_15;
    black_cell bc15_4(G3_15, P3_15, G3_7, P3_7, G4_15, P4_15);

    // ===== Downsweep (carry compute) =====
    wire C2, C4, C6, C8, C10, C12, C14, C16;

    gray_cell gc1  (G[0],  P[0],  C[0], C[1]);
    gray_cell gc3  (G1[1], P1[1], C[0], C2);
    gray_cell gc3b (G1[3], P1[3], C2,  C4);

    gray_cell gc5  (G1[5], P1[5], C4,  C6);
    gray_cell gc7  (G1[7], P1[7], C6,  C8);

    gray_cell gc9  (G1[9],  P1[9],  C8,  C10);
    gray_cell gc11 (G1[11], P1[11], C10, C12);
    gray_cell gc13 (G1[13], P1[13], C12, C14);
    gray_cell gc15 (G4_15,  P4_15,  C14, C16);

    assign C[1]  = C[1];
    assign C[2]  = C2;
    assign C[3]  = C2;
    assign C[4]  = C4;
    assign C[5]  = C4;
    assign C[6]  = C6;
    assign C[7]  = C6;
    assign C[8]  = C8;
    assign C[9]  = C8;
    assign C[10] = C10;
    assign C[11] = C10;
    assign C[12] = C12;
    assign C[13] = C12;
    assign C[14] = C14;
    assign C[15] = C14;

    assign Cout = C16;
    assign Sum  = P ^ C;

endmodule
