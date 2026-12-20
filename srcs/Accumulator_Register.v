/*
Module: Accumulator Register
Dữ liệu 32 bit
*/
`timescale 1ns / 1ps

module Accumulator_Register (
    input  wire        clk,             // Xung nhịp hệ thống
    input  wire        rst,             // Reset đồng bộ, tích cực mức cao
    input  wire        load,            // Tín hiệu cho phép ghi (Nối với ld_ac của Controller)
    input  wire [31:0] data_in,         // Dữ liệu đầu vào (Thường nối với ngõ ra result của ALU)
    output reg  [31:0] acc_out          // Dữ liệu lưu trữ (Nối với ngõ inA của ALU)
);

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            // Khi rst mức cao, xóa sạch thanh ghi về 0
            acc_out <= 32'd0;
        end 
        else if (load == 1'b1) begin
            // Khi có lệnh load, nạp giá trị mới từ ALU vào thanh ghi
            acc_out <= data_in;
        end
    end
endmodule