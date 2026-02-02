module cpu(
    input wire clock,
    input wire resetn,
    input wire run,
    input wire [15:0]din,
    output reg [15:0]bus,
    output reg done
);
wire [15:0] buswires;
///////////////////////8-REG////////////////////
wire [7:0] rin;
wire [15:0] r [7:0];
wire [2:0] rout;
wire din_en,gout;
genvar i;
generate
        for (i = 0; i < 8; i = i + 1) begin 
            register cpu_register(
                .r_in(rin[i]),
                .clock(clock),
                .buswires(buswires),
                .r(r[i])
            );
        end
endgenerate
/////////////////////////////////////////////

////////////////////ALU//////////////////////
wire ain,gin,sub;
wire [15:0]aluout;
alu cpu_alu(
    .clock(clock),
    .ain(ain),
    .gin(gin),
    .sub(sub),
    .buswires(buswires),
    .aluout(aluout)
);
////////////////////////////////////////////

//////////////////MUX///////////////////////

mux cpu_mux(
    .r0(r[0]),
    .r1(r[1]),
    .r2(r[2]),
    .r3(r[3]),
    .r4(r[4]),
    .r5(r[5]),
    .r6(r[6]),
    .r7(r[7]),
    .din(din),
    .aluout(aluout),
    .rout(rout),
    .din_en(din_en),
    .gout(gout),
    .buswires(buswires)
);
////////////////////////////////////////////

///////////////////IR//////////////////////
wire ir_en;
wire [8:0]ir;
register_ir cpu_ir(
    .r_in(ir_en),
    .clock(clock),
    .buswires(din),
    .r(ir)
);
//////////////////////////////////////////

//////////////////COUNTER////////////////
wire [1:0]state;
wire clear;
counter cpu_counter(
    .clear(clear),
    .clock(clock),
    .state(state)
);
/////////////////////////////////////////

/////////////////CONTROL UNIT////////////////
wire done_wire;
control_unit cpu_cu (
    .run(run),
    .resetn(resetn),
    .ir(ir),
    .state(state),
    .ain(ain),
    .gin(gin),
    .sub(sub),
    .rin(rin),
    .rout(rout),
    .gout(gout),
    .din_en(din_en),
    .ir_en(ir_en),
    .clear(clear),
    .done(done_wire)
);
/////////////////////////////////////////////

assign done = done_wire;
assign bus = buswires;
endmodule
