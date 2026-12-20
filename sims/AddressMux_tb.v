`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.05.2026 13:16:12
// Design Name: 
// Module Name: tb_AddressMux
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

module tb_AddressMux;

    // Khai báo các tín hiệu đầu vào
    reg sel;
    reg [31:0] inst_addr;
    reg [31:0] pc_addr;

    // Khai báo tín hiệu ngõ ra
    wire [31:0] mux_out;

    // Khởi tạo khối Unit Under Test (UUT)
    AddressMux #(
        .WIDTH(32) // Chuyền parameter 32-bit vào
    ) uut (
        .sel(sel),
        .inst_addr(inst_addr),
        .pc_addr(pc_addr),
        .mux_out(mux_out)
    );

    initial begin
        // Khởi tạo các tín hiệu đầu vào với 2 địa chỉ phân biệt dễ nhìn
        sel = 0;
        inst_addr = 32'hAAAA_AAAA; // Địa chỉ từ lệnh
        pc_addr   = 32'hBBBB_BBBB; // Địa chỉ từ PC

        #100; // Đợi ổn định
        
        // Kịch bản 1: sel = 0 (Chỉ định đọc instruction register) [cite: 105]
        sel = 0; 
        #20;     // mux_out phải bằng hAAAA_AAAA
        
        // Kịch bản 2: sel = 1 (Chỉ định đọc PC address) [cite: 105]
        sel = 1;
        #20;     // mux_out phải bằng hBBBB_BBBB

        // Kịch bản 3: Thay đổi dữ liệu đầu vào trong lúc đang chọn
        inst_addr = 32'h1111_1111;
        pc_addr   = 32'h2222_2222;
        sel = 0;
        #20;     // mux_out phải lật về h1111_1111

        sel = 1;
        #20;     // mux_out phải lật về h2222_2222

        // Kết thúc mô phỏng
        $stop;
    end

endmodule