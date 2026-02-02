module gray_cell (
    input  wire Gk, Pk,
    input  wire Ci,
    output wire Cout
);
    assign Cout = Gk | (Pk & Ci);
endmodule
