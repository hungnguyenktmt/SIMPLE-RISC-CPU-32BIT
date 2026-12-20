`timescale 1ns / 1ps

module tb_InstructionRegister;
    //Khai báo biến 
    reg clk;
    reg rst;
    reg ld_ir;            
    reg [31:0] data_in;
    wire [31:0] instr_out; 

    //Khởi tạo module
    Instruction_Register uut (
        .clk(clk),
        .rst(rst),
        .ld_ir(ld_ir),
        .data_in(data_in),
        .instr_out(instr_out)
    );

    //Tạo clock (Chỉ cần khởi tạo 1 lần)
    initial clk = 0;
    always #5 clk = ~clk; //Chu kỳ 10ns

    initial begin
        //Khởi tạo giá trị ban đầu
        rst = 0;
        ld_ir = 0;
        data_in = 0;

        //Test Reset
        #10 rst = 1;
        #10 rst = 0;

        //Test nạp dữ liệu bình thường
        #10;
        data_in = 32'hFFFFFFFF;
        ld_ir = 1;
        #10;
        ld_ir = 0;

        //Test chức năng Hold (Giữ nguyên dữ liệu cũ khi không có cờ nạp)
        #10;
        data_in = 32'hABCDEEFF;

        //Test Quyền ưu tiên (Xung đột Reset và Load)
        //Bật cả 2 cùng lúc, kỳ vọng instr_out phải bị xóa về 0
        #20;
        rst = 1;
        ld_ir = 1;
        data_in = 32'h11223344;
        
        #10;
        rst = 0;
        ld_ir = 0;

        //Kết thúc
        #50 $stop;
    end

    //Màn hình theo dõi
    initial begin 
        $monitor("Time: %0t | rst: %b | ld_ir: %b | data_in: %h | instr_out: %h", 
                 $time, rst, ld_ir, data_in, instr_out);
    end
endmodule