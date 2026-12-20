`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/07/2026 09:56:35 AM
// Design Name: 
// Module Name: Memory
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

/*
clk la dong ho
data là thông tin được nhập hoặc xuất
addr là địa chỉ cho từng phần data*/

module Memory(
    input wire clk,
    inout wire [31:0] data,
    input wire [31:0] addr,
    input wire wr, //nếu wr bằng 1 thì sẽ là nhập giá trị vào còn nếu wr bằng 0 thì sẽ truyền giá trị ra
    input wire rd // cho phép đoc hoặc không cho theo yêu cầu
);
    reg [31:0] read_data; //data đầu ra
    reg [31:0] mem [0:31]; //lưu trữ tạm thông tin
    integer i;
initial begin
    for(i=0;i<32;i=i+1) begin 
        mem[i]=32'b0;
    end
end

// khi xuất thông tin ra
assign data = (rd && !wr)? read_data : 32'bz; // xét xem rd có phả là 1 và wr phải là 0 để xuất thông tin ra nếu không thì data =32'bz có kháng trở cao nên tín hiệu không vào

always@(posedge clk) begin 
    if (wr) begin // khi cần nhập thông tin vào
    /*để mạch non-blocking để nó chạy ngay lập tức với mạch ở trên có nghĩa giá trị liên tục ra vào theo điều kiện chứ không bị delay*/
        mem[addr[4:0]] <= data; //nhập data vào 
    end
    else if (rd) begin
        read_data<= mem[addr[4:0]]; //trường hợp cho đọc 
    end
end
endmodule
 
 
