`timescale 1ns / 1ps

module Instruction_Register (
    input  wire        clk,       // Xung nhịp hệ thống 
    input  wire        rst,       // Reset đồng bộ, tích cực mức cao 
    input  wire        ld_ir,     // Tín hiệu Load (Cho phép nạp lệnh từ Controller)
    input  wire [31:0] data_in,   // Dữ liệu 32-bit đọc từ Memory 
    output reg  [31:0] instr_out  // Lệnh 32-bit được lưu giữ để xuất ra 
);

    // Register phải hoạt động khi có xung lên của clk 
    always @(posedge clk) begin
        if (rst) begin
            instr_out <= 32'd0;       // Đặt lại thanh ghi về 0 khi có rst 
        end
        else if (ld_ir) begin
            instr_out <= data_in;     // Khi có tín hiệu load, giá trị đầu vào chuyển đến đầu ra 
        end
        // Ngược lại giá trị đầu ra sẽ không đổi (Hệ thống tự ngầm hiểu) 
    end
endmodule