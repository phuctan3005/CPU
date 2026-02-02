module register_ir(
    input wire r_in,
    input wire clock,
    input wire [15:0]buswires,
    output reg [8:0]r = 8'd0 // default value
);

always @(posedge clock )begin
    if(r_in == 1) begin
        r[8:0] <= buswires[8:0];
    end 
end
endmodule