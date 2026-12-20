`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/07/2026 10:52:41 AM
// Design Name: 
// Module Name: Memmory_tb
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


module Memory_tb;
reg clk;
reg rd;
reg wr;
reg [31:0] addr;

wire [31:0] data;
reg [31:0] data_drive;

assign data = (wr) ? data_drive : 32'bz;

Memory uut (
        .clk(clk),
        .addr(addr),
        .data(data),
        .wr(wr),
        .rd(rd)
    );

initial begin
clk = 0;
forever #5 clk  = ~clk;
end

initial begin
        // Khởi tạo trạng thái ban đầu
        clk = 0;
        addr = 0;
        rd = 0;
        wr = 0;
        data_drive= 0;

        #20;

        // --- Case 1: Kiểm tra đọc chương trình đã nạp sẵn (mem[0]) ---
        // Theo code trước, mem[0] chứa lệnh JMP 30 (8'b111_11110)
        addr = 32'h00000000;
        rd = 1;
        wr = 0;
        #10; // Chờ 1 cạnh lên clock
        $display("At Address 0, Data Read: %h", data);

        // --- Case 2: Kiểm tra đọc dữ liệu tại địa chỉ 26 (DATA_1) ---
        addr = 32'd15; // Dịch trái 2 vì mình dùng addr[11:2] trong module
        rd = 1;
        wr = 0;
        #10;
        $display("At Address 26, Data Read: %h", data);

        #10;
        rd = 0; // Nghỉ đọc

        // --- Case 3: Kiểm tra GHI dữ liệu mới vào Memory (STO) ---
        // Ghi giá trị 0xDEADBEEF vào địa chỉ 50
        addr = 32'd50 << 2; 
        wr = 1;
        rd = 0;
        data_drive = 32'hDEADBEEF; // Testbench lái giá trị này lên bus
        #10;
        wr = 0; // Sau khi ghi xong phải nhả wr ngay
        $display("Wrote 0xDEADBEEF to Address 50");

        // --- Case 4: Đọc lại giá trị vừa ghi để kiểm chứng ---
        addr = 32'd50 << 2;
        rd = 1;
        wr = 0;
        data_drive = 32'bz; // Đảm bảo testbench đã nhả bus
        #10;
        if (data == 32'hDEADBEEF)
            $display("SUCCESS: Data at Address 50 is correct!");
        else
            $display("FAILED: Expected DEADBEEF, got %h", data);

        #100;
        $finish;
    end
initial begin
        $monitor("Time: %0t | Addr: %h | Data Bus: %h | RD: %b | WR: %b",
              $time, addr, data, rd, wr);
end

endmodule
