module alu (
    input wire clock, 
    input wire ain, 
    input wire gin,
    input wire sub,                   // 0: cộng, 1: trừ
    input wire [15:0] buswires,  
    output reg [15:0] aluout = 16'd0,
    output reg [15:0] A = 16'd0,
    output reg [15:0] G = 16'd0
);

    wire [15:0] B_in;
    wire [15:0] Sum;
    wire Cout;

    // Nếu sub = 1 → đảo buswires để thực hiện phép trừ: A + (~B + 1)
    assign B_in = sub ? ~buswires : buswires;

    // =========================
    // 16-bit Carry Look-Ahead Adder
    // =========================
    cla16 cla_adder (
        .A(A),
        .B(B_in),
        .Cin(sub),     // Khi trừ: Cin = 1 (để tạo +1)
        .Sum(Sum),
        .Cout(Cout)
    );

    always @(posedge clock) begin
        if (ain)
            A <= buswires;

        if (gin)
            G <= Sum;
    end

    always @(*) begin
        aluout <= G;
    end
endmodule
module cla4 (
    input  [3:0] A, B,
    input  Cin,
    output [3:0] Sum,
    output P_group, G_group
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
module cla16 (
    input  [15:0] A, B,
    input  Cin,
    output [15:0] Sum,
    output Cout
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

