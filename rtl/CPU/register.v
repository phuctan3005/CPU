module register(
    input wire r_in,
    input wire clock,
    input wire [15:0]buswires,
    output reg [15:0]r = 16'd0 // default value
);

always @(posedge clock )begin
    if(r_in == 1) begin
        r <= buswires;
    end 
end
endmodule