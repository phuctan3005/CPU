module counter(
    input wire clear,
    input wire clock,
    output reg [1:0]state 
);
always @(posedge clock)begin
    if(clear) begin
        state <= 2'd0;
    end else begin
        state <= state + 1'b1;
    end
end
endmodule