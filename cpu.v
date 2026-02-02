module cpu (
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
wire [2:0] rout;
wire din_en,gout;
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
module control_unit(
    input wire run,
    input wire resetn,
    input wire [8:0]ir,
    input wire [1:0]state,
    output reg ain,
    output reg gin,
    output reg sub,
    output reg [7:0]rin,
    output reg [7:0]rout,
    output reg gout,
    output reg din_en,
    output reg ir_en,
    output reg clear,
    output reg done
);

always @(*) begin
    //default value  
    ain = 0 ;
    gin = 0 ;
    sub  = 0 ;
    rin  = 8'd0 ;
    rout  = 8'd0 ;
    gout  = 0 ;
    din_en  = 0 ;
    ir_en  = 0;
    clear  = 1 ;
    done  = 1;
    if (!resetn) begin
        clear  = 1 ;// reset counter 
        done  = 1;
        ir_en  = 0;
    end else begin
        if (run) begin
            if (ir != 0) begin
                clear  = 0;
                done  = 0;
                //ir_en  = 1;
            end 
        end else begin
            clear  = 1;
            done  = 1;
        end
    end
    case(state)
        2'b00: begin //T0 
            ir_en  = 1;
        end
        2'b01: begin //T1
        ir_en  = 0;
            if (ir[8:6] == 3'b000) begin // mv
                case (ir[5:3])//rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase
                case (ir[2:0])//ry_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :;                  
                endcase
                clear  = 1 ;// reset counter 
                done  = 1;
            end else if (ir[8:6] == 3'b001)begin //mvi
                din_en  = 1; 
                case (ir[5:3])//load in rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase
                clear  = 1 ;// reset counter 
                done  = 1;
            end else if (ir[8:6] == 3'b010)begin // add
                case (ir[5:3])//rx_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :rout  = 3'b000;                 
                endcase
                ain  = 1; // Ain
                done  = 0;
            end else if (ir[8:6] == 3'b011)begin //sub
                case (ir[5:3])//rx_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :;                  
                endcase     
                ain  = 1; // Ain
                done  = 0;
            end
        end
        2'b10: begin //T2
        ir_en  = 0;
            if (ir[8:6] == 3'b010)begin //add 
                case (ir[2:0])//ry_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :rout  = 3'b000;                  
                endcase     
                gin  = 1;
                done  = 0;
            end else if (ir[8:6] == 3'b011)begin // sub    
                case (ir[2:0])//ry_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :;                  
                endcase     
                gin  = 1;
                sub  = 1;
                done  = 0;
            end
        end
        2'b11: begin //T3
        ir_en  = 0;
            if (ir[8:6] == 3'b010)begin //add
                
                gout  = 1;
                case (ir[5:3])//rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase
                done  = 1;
                clear  = 1;
                
            end else if (ir[8:6] == 3'b011)begin //sub
                gout  = 1;
                case (ir[5:3])//rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase                
                done  = 1;
                clear  = 1;
            end
        end
    endcase
end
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