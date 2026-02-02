module alu (
    input  wire        clock, 
    input  wire        ain, 
    input  wire        gin,
    input  wire        sub,            // 0: cộng, 1: trừ
    input  wire [15:0] buswires,  
    output reg  [15:0] aluout = 16'd0,
    output reg  [15:0] A = 16'd0,
    output reg  [15:0] G = 16'd0
);

    wire [15:0] B;
    wire [15:0] SUM;
    wire        Cout;

    // Khi sub=1, thực hiện A + (~buswires + 1)
    assign B = sub ? ~buswires : buswires;

    //--------------------------------------
    // Brent–Kung 16-bit Adder
    //--------------------------------------
    brent_kung_adder_16 bk16 (
        .A(A),
        .B(B),
        .Cin(sub),      // sub=1 ⇒ Cin=1 ⇒ bù 2
        .Sum(SUM),
        .Cout(Cout)
    );

    always @(posedge clock) begin
        if (ain) A <= buswires;
        if (gin) G <= SUM;
        aluout <= SUM;
    end

endmodule
