`timescale 1ns / 1ps

module tb_ALU();
    reg  [31:0] inA;
    reg  [31:0] inB;
    reg  [2:0]  opcode;
    reg         ext_func;
    wire [31:0] result;
    wire        overflow;
    wire        is_zero;

    ALU uut (
        .inA(inA),
        .inB(inB),
        .opcode(opcode),
        .ext_func(ext_func),
        .result(result),
        .overflow(overflow),
        .is_zero(is_zero)
    );

    initial begin
        $monitor ("Time=%0t | ext=%b | op=%b | inA=%h  inB=%h || result=%h | overflow=%b  is_zero=%b", 
                $time, ext_func, opcode, inA, inB, result, overflow, is_zero);

        // TEST 0: Khởi tạo ban đầu
        inA = 32'd0;
        inB = 32'd0;
        opcode = 3'b000;
        ext_func = 1'b0;
        #10;

        // TEST 1: Kiểm tra cờ is_zero và lệnh SKZ (001)
        opcode = 3'b001; 
        inA = 32'd0; inB = 32'd100;
        #10;
        inA = 32'd15;
        #10;

        // TEST 2: Lệnh ADD (010) - Bình thường & Tràn số
        opcode = 3'b010; ext_func = 1'b0;
        
        // Bình thường
        inA = 32'd150; inB = 32'd50; 
        #10;

        // Tràn số: 0xFFFFFFF0 + 0x00000020
        inA = 32'hFFFFFFF0; inB = 32'h00000020; 
        #10;

        // TEST 3: Lệnh AND (011) và XOR (100)
        inA = 32'h00FF00FF; inB = 32'h0F0F0F0F;
    
        opcode = 3'b011; #10; // AND
        opcode = 3'b100; #10; // XOR

        // TEST 4: Các lệnh thao tác dữ liệu (LDA, STO, HLT, JMP)
        inA = 32'hAAAAAAAA; inB = 32'hBBBBBBBB;

        opcode = 3'b101; #10; // LDA (Expect B)
        opcode = 3'b110; #10; // STO (Expect A)


        // TEST 5: Chế độ mở rộng (ext_func = 1) - MUL
        ext_func = 1'b1;
        opcode = 3'b010; // Đang bật ext_func, 010 thành MUL

        // Bình thường
        inA = 32'd1000; inB = 32'd25; 
        #10;

        // Tràn số
        inA = 32'd100000; inB = 32'd100000; 
        #10;
       

        // TEST 6: Chế độ mở rộng (ext_func = 1) - DIV
        opcode = 3'b011; // Đang bật ext_func, 011 thành DIV
        
        // Bình thường
        inA = 32'd100; inB = 32'd4; 
        #10;

        // Lỗi chia cho 0
        inA = 32'd100; inB = 32'd0; 
        #10;
       
        $finish;
    end
endmodule