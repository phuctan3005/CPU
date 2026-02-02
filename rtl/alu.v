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