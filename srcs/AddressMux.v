`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.05.2026 13:01:05
// Design Name: 
// Module Name: AddressMux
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


module AddressMux #(
    parameter WIDTH = 32      // Sử dụng parameter để thay đổi độ rộng nếu cần
)(
    input wire sel,                     // Tín hiệu chọn từ Controller
    input wire [WIDTH-1:0] inst_addr,   // Địa chỉ từ câu lệnh (sel = 0)
    input wire [WIDTH-1:0] pc_addr,     // Địa chỉ chương trình từ PC (sel = 1)
    output wire [WIDTH-1:0] mux_out     // Địa chỉ ngõ ra
);

    // sel = 1 chọn PC address, sel = 0 chọn instruction register
    assign mux_out = (sel) ? pc_addr : inst_addr;

endmodule
