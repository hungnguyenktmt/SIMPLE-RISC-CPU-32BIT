`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.05.2026 12:54:32
// Design Name: 
// Module Name: ProgramCounter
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


module ProgramCounter (
    input wire clk,
    input wire rst,
    input wire inc_pc,          // Tín hiệu cho phép đếm lên
    input wire ld_pc,           // Tín hiệu cho phép load dữ liệu mới
    input wire [31:0] pc_in,    // Dữ liệu đầu vào để load
    output reg [31:0] pc_out    // Giá trị hiện tại của bộ đếm
);

    always @(posedge clk) begin
        if (rst) begin
            pc_out <= 32'b0;    // Reset mức cao, đưa bộ đếm về 0
        end 
        else if (ld_pc) begin
            pc_out <= pc_in;    // Load một số bất kỳ vào bộ đếm
        end 
        else if (inc_pc) begin
            pc_out <= pc_out + 1'b1; // Bộ đếm hoạt động bình thường (tăng 1)
        end
        // Nếu không có tín hiệu ld_pc hoặc inc_pc, giữ nguyên giá trị
    end

endmodule
