`timescale 1ns/1ps
module tb_cpu;
    reg clock, resetn, run;
    reg [15:0] din;
    wire [15:0] bus;
    wire done;

    // Kết nối CPU
    cpu uut(
        .clock(clock),
        .resetn(resetn),
        .run(run),
        .din(din),
        .bus(bus),
        .done(done)
    );

    // Tạo clock 10ns
    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    // Giám sát tín hiệu
    initial begin
        $monitor("t=%0t | run=%b resetn=%b | din=%b | bus=%h | done=%b", 
                  $time, run, resetn, din, bus, done);
    end

    // Chuỗi kiểm tra mô phỏng
    initial begin
        // Bắt đầu
        resetn = 0; run = 0; din = 0;
        @(posedge clock);
        resetn = 1; 

        #5
        
        move_data();
        copy_data();
        add_data();
        sub_data();
        //
        
       
       
        // Kết thúc mô phỏng
        $display("CPU simulation done !");
        #200;
        $finish;
    end
    task mv(input [15:0]data); begin
        run = 1;
        din = data;
        @(posedge clock);//T1
        run = 0;
        @(posedge clock);//T2
    end
    endtask
    task mvi(input [15:0]a,input [15:0]b);begin //din = 16'b0000000_001_010_000; // mvi r2
        run = 1;
        din = a;
        wait (done == 0);
        @(posedge clock); //T1
        din = b;
        @(posedge clock);//T2
        run = 0;
        //16'd20;
        ///////////////////
    end
    endtask
    task add(input [15:0]data);begin
        run = 1;
        din = data;
        @(posedge clock);
        @(posedge clock);
        @(posedge clock);
        @(posedge clock);
        run = 0;
        @(posedge clock);
    end
    endtask
    task sub(input [15:0]data);begin
        run = 1;
        din = data;
        @(posedge clock);
        @(posedge clock);
        @(posedge clock);
        @(posedge clock);
        run = 0;
        @(posedge clock);
    end
    endtask
    task move_data();begin
        mvi(16'b0000000_001_000_000,16'h000A);//mvi r0,A
        mvi(16'b0000000_001_001_000,16'h0008);//mvi r1,8
        mvi(16'b0000000_001_010_000,16'h0006);//mvi r2,6
        mvi(16'b0000000_001_011_000,16'h0002);//mvi r3,2
        mvi(16'b0000000_001_100_000,16'hFFFF);//mvi r4,FFFF
        mvi(16'b0000000_001_101_000,16'hEEEE);//mvi r5,EEEE
        mvi(16'b0000000_001_110_000,16'hCCCC);//mvi r6,CCCC
        mvi(16'b0000000_001_111_000,16'hDDDD);//mvi r7,DDDD
    end
    endtask
    task copy_data(); begin
        mv(16'b0000000_000_111_000);// mv r7,r0
        mv(16'b0000000_000_110_001);// mv r6,r1
        mv(16'b0000000_000_101_010);// mv r5,r2
        mv(16'b0000000_000_100_011);// mv r4,r3
        mv(16'b0000000_000_011_111);// mv r3,r7
        mv(16'b0000000_000_010_110);// mv r2,r6
        mv(16'b0000000_000_001_101);// mv r1,r5
        mv(16'b0000000_000_000_100);// mv r0,r4

    end
    endtask
    task add_data();begin
        add(16'b0000000_010_000_001);// add r0,r1
        add(16'b0000000_010_001_010);// add r1,r2
        add(16'b0000000_010_010_011);// add r2,r3
        add(16'b0000000_010_011_100);// add r3,r4
        add(16'b0000000_010_100_101);// add r4,r5
        add(16'b0000000_010_101_110);// add r5,r6
        add(16'b0000000_010_110_111);// add r6,r7
        add(16'b0000000_010_111_000);// add r7,r0
    end
    endtask
    task sub_data();begin
        sub(16'b0000000_011_111_110);// sub r7,r6
        sub(16'b0000000_011_110_101);// sub r6,r5
        sub(16'b0000000_011_101_100);// sub r5,r4
        sub(16'b0000000_011_011_100);// sub r3,r4
        sub(16'b0000000_011_100_011);// sub r4,r3
        sub(16'b0000000_011_010_011);// sub r2,r3
        sub(16'b0000000_011_001_000);// sub r1,r0
        sub(16'b0000000_011_000_001);// sub r0,r1
    end
    endtask
   initial begin
        $dumpfile("cpu.vcd");
        $dumpvars(0, tb_cpu);
    end
        
endmodule
