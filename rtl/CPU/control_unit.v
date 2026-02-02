module control_unit(
    input  wire        run,
    input  wire        resetn,
    input  wire [8:0]  ir,
    input  wire [1:0]  state,

    output reg         ain,
    output reg         gin,
    output reg         sub,
    output reg [7:0]   rin,
    output reg [2:0]   rout,
    output reg         gout,
    output reg         din_en,
    output reg         ir_en,
    output reg         clear,
    output reg         done
);

wire [2:0] opcode = ir[8:6];
wire [2:0] rx     = ir[5:3];
wire [2:0] ry     = ir[2:0];

// 3→8 decoder (tối ưu timing)
wire [7:0] rx_onehot = (8'b1 << rx);
wire [7:0] ry_onehot = (8'b1 << ry);

always @(*) begin
    // Default (rất quan trọng để giảm mux depth)
    ain    = 0;
    gin    = 0;
    sub    = 0;
    rin    = 0;
    rout   = 0;
    gout   = 0;
    din_en = 0;
    ir_en  = 0;
    clear  = 0;
    done   = 0;

    // RESET và RUN logic (rút gọn tối đa)
    if (!resetn) begin
        clear = 1;
        done  = 1;
    end else if (!run) begin
        clear = 1;
        done  = 1;
    end

    // ==========================
    //    CONTROL BY STATE
    // ==========================

    case (state)

        // ---------------------------------------
        // T0: IR_LOAD (fetch instruction)
        // ---------------------------------------
        2'b00: begin
            ir_en = 1;
            clear = 0; 
            done  = 0;
        end

        // ---------------------------------------
        // T1: DECODE, MV, MVI, start ADD/SUB
        // ---------------------------------------
        2'b01: begin
            case (opcode)

                3'b000: begin // MV  (Ry -> Rx)
                    rout = ry;
                    rin  = rx_onehot;
                    clear = 1;
                    done  = 1;
                end

                3'b001: begin // MVI (Immediate -> Rx)
                    din_en = 1;
                    rin    = rx_onehot;
                    clear  = 1;
                    done   = 1;
                end

                3'b010: begin // ADD (start: Rx -> A)
                    rout = rx;
                    ain  = 1;
                    done = 0;
                end

                3'b011: begin // SUB (start: Rx -> A)
                    rout = rx;
                    ain  = 1;
                    done = 0;
                end

            endcase
        end

        // ---------------------------------------
        // T2: ALU OPERAND LOAD (Ry -> B/G)
        // ---------------------------------------
        2'b10: begin
            case (opcode)

                3'b010: begin // ADD
                    rout = ry;
                    gin  = 1;
                    sub  = 0;
                end

                3'b011: begin // SUB
                    rout = ry;
                    gin  = 1;
                    sub  = 1;
                end

            endcase
        end

        // ---------------------------------------
        // T3: WRITE BACK (G -> Rx)
        // ---------------------------------------
        2'b11: begin
            case (opcode)
                3'b010, 3'b011: begin
                    gout  = 1;
                    rin   = rx_onehot;
                    clear = 1;
                    done  = 1;
                end
            endcase
        end

    endcase
end

endmodule
