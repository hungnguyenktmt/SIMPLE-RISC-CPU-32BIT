`timescale 1ns / 1ps

module tb_Controller();
    //Khai báo các tín hiệu nối vào Controller
    //Đầu vào
    reg clk;
    reg reset;
    reg [2:0] opcode;
    reg is_zero;
    reg ext_switch;

    //Đầu ra
    wire sel, rd, wr, ld_ir, inc_pc, ld_pc, ld_ac, data_e, ext_func, halt;

    //Khởi tạo module Controller (Instantiate)
    Controller uut (
        .clk(clk),
        .reset(reset),
        .opcode(opcode),
        .is_zero(is_zero),
        .ext_switch(ext_switch),
        .sel(sel),
        .rd(rd),
        .wr(wr),
        .ld_ir(ld_ir),
        .inc_pc(inc_pc),
        .ld_pc(ld_pc),
        .ld_ac(ld_ac),
        .data_e(data_e),
        .ext_func(ext_func),
        .halt(halt)
    );

    //Tạo xung Clock (Chu kỳ 10ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // Kịch bản test 
    initial begin
        //KHỞI TẠO MẶC ĐỊNH 
        reset = 1;
        opcode = 3'b000;
        is_zero = 0;
        ext_switch = 0;
        
        //Đợi 2 chu kỳ clock rồi tắt reset
        #20 reset = 0; 
        
        //TEST1: Lệnh cơ bản (ADD - 010) & Chức năng ext_switch
        opcode = 3'b010; //Đặt mã lệnh ADD
        ext_switch = 1;  //Bật công tắc mở rộng (để xem ext_func có lên 1 không)
        //Chờ 8 chu kỳ (1 chu trình máy hoàn chỉnh)
        repeat(8) @(posedge clk); 
        
        //TEST2: Lệnh Ghi bộ nhớ (STO - 110)
        opcode = 3'b110; 
        ext_switch = 0;  //Tắt công tắc mở rộng
        repeat(8) @(posedge clk); //Ở chu kỳ 7 (STORE), wr và data_e phải lên 1

        //TEST3: Lệnh Nhảy (JMP - 111)
        opcode = 3'b111;
        repeat(8) @(posedge clk); //Ở chu kỳ 6 và 7, ld_pc phải lên 1

        //TEST4: Lệnh Skip if Zero (SKZ - 001) khi is_zero = 0
        opcode = 3'b001;
        is_zero = 0; //Điều kiện sai
        repeat(8) @(posedge clk); //Sẽ đi đủ 8 trạng thái tới STORE

        //TEST5: Lệnh Skip if Zero (SKZ - 001) khi is_zero = 1
        opcode = 3'b001;
        is_zero = 1; //Điều kiện đúng
        //FSM sẽ nhảy thẳng từ ALU_OP về INST_ADDR, rút ngắn 1 chu kỳ
        repeat(7) @(posedge clk); 

        //TEST6: Lệnh Dừng (HLT - 000)
        opcode = 3'b000;
        //FSM sẽ kẹt tại OP_ADDR mãi mãi, tín hiệu halt = 1
        repeat(5) @(posedge clk); 
        
        //Kết thúc mô phỏng
        #20 $finish;
    end
endmodule