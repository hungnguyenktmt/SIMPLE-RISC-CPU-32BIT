`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.05.2026 13:07:24
// Design Name: 
// Module Name: tb_ProgramCounter
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module tb_ProgramCounter;

    // Khai báo các tín hiệu đầu vào (dạng reg để gán giá trị trong initial block)
    reg clk;
    reg rst;
    reg inc_pc;
    reg ld_pc;
    reg [31:0] pc_in;

    // Khai báo tín hiệu ngõ ra (dạng wire)
    wire [31:0] pc_out;

    // Khởi tạo khối Unit Under Test (UUT)
    ProgramCounter uut (
        .clk(clk),
        .rst(rst),
        .inc_pc(inc_pc),
        .ld_pc(ld_pc),
        .pc_in(pc_in),
        .pc_out(pc_out)
    );

    // Tạo xung nhịp Clock (chu kỳ 10ns -> tần số 100MHz)
    always #5 clk = ~clk;

    initial begin
        // Khởi tạo các tín hiệu ban đầu
        clk = 0;
        rst = 0;
        inc_pc = 0;
        ld_pc = 0;
        pc_in = 32'b0;

        // Đợi 100ns cho hệ thống ổn định
        #100;
        
        // Kịch bản 1: Kiểm tra tín hiệu Reset
        rst = 1;
        #10;
        rst = 0; // pc_out phải về 0
        #10;

        // Kịch bản 2: Kiểm tra chức năng đếm (inc_pc = 1)
        inc_pc = 1;
        #30; // Đợi 3 chu kỳ xung nhịp, pc_out sẽ đếm 1, 2, 3
        inc_pc = 0;

        // Kịch bản 3: Kiểm tra chức năng Load giá trị mới (ld_pc = 1)
        pc_in = 32'h0000_00FF; // Nạp giá trị 255
        ld_pc = 1;
        #10; // Đợi 1 chu kỳ để load dữ liệu
        ld_pc = 0;

        // Kịch bản 4: Đếm tiếp từ giá trị vừa Load
        inc_pc = 1;
        #20; // pc_out sẽ đếm lên 256, 257...
        inc_pc = 0;

        // Kịch bản 5: Không load, không đếm (Hold state)
        #20; // pc_out phải giữ nguyên giá trị cuối cùng
        
        // Kết thúc mô phỏng
        $stop;
    end

endmodule