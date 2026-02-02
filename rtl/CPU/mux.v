module mux (
    // data in
    input wire [15:0]r0,
    input wire [15:0]r1,
    input wire [15:0]r2,
    input wire [15:0]r3,
    input wire [15:0]r4,
    input wire [15:0]r5,
    input wire [15:0]r6,
    input wire [15:0]r7,
    input wire [15:0]din,
    input wire [15:0]aluout,
    // controll
    input wire [2:0]rout,
    input wire din_en,
    input wire gout,
    //output
    output reg [15:0]buswires
);
always @(*) begin
    // Ưu tiên: gout > din_en > rout
        if (gout)
            buswires = aluout;
        else if (din_en)
            buswires = din;
        else begin
            case (rout)
                3'b000: buswires = r0;
                3'b001: buswires = r1;
                3'b010: buswires = r2;
                3'b011: buswires = r3;
                3'b100: buswires = r4;
                3'b101: buswires = r5;
                3'b110: buswires = r6;
                3'b111: buswires = r7;
                default: buswires = 16'd0;
            endcase
        end
end
endmodule