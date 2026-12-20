`timescale 1ns / 1ps

module cpu_top (
    input  wire clk,
    input  wire reset,
    input  wire ext_switch, // Công tắc bật chế độ Nhân/Chia từ bên ngoài
    output wire halt_led,   // Đèn LED báo hiệu chương trình đã dừng
    output wire ovf_led     // Đèn LED báo hiệu tràn số từ ALU
);

    // 1. KHAI BÁO CÁC ĐƯỜNG TRUYỀN TÍN HIỆU (WIRES)
    
    // Đường truyền dữ liệu dùng chung (Shared Data Bus)
    wire [31:0] data_bus;
    
    // Các đường dây dữ liệu nội bộ
    wire [31:0] pc_out;         // Ngõ ra của Program Counter
    wire [31:0] mux_out;        // Ngõ ra của Address Mux
    wire [31:0] instr_out;      // Ngõ ra của Instruction Register
    wire [31:0] alu_result;     // Kết quả tính toán từ ALU
    wire [31:0] acc_out;        // Dữ liệu từ Accumulator
    
    // Các đường dây điều khiển từ Controller
    wire sel, rd, wr, ld_ir, inc_pc, ld_pc, ld_ac, data_e, ext_func, halt;
    wire is_zero, overflow;

    // Gắn tín hiệu trạng thái ra đèn LED
    assign halt_led = halt;
    assign ovf_led  = overflow;

    // 2. KẾT NỐI CÁC PHÂN XƯỞNG LINH KIỆN (INSTANTIATION)

    // 1. Program Counter
    ProgramCounter PC_Unit (
        .clk(clk),
        .rst(reset),
        .inc_pc(inc_pc),
        .ld_pc(ld_pc),
        .pc_in({27'd0, instr_out[4:0]}), // Lấy 5 bit địa chỉ từ mã lệnh (zero-extend)
        .pc_out(pc_out)
    );

    // 2. Address Multiplexer
    AddressMux #(.WIDTH(32)) AddrMux_Unit (
        .sel(sel),
        .inst_addr({27'd0, instr_out[4:0]}), // Địa chỉ toán hạng (sel = 0)
        .pc_addr(pc_out),                    // Địa chỉ mã lệnh (sel = 1)
        .mux_out(mux_out)
    );

    // 3. Bộ nhớ dùng chung (Memory) 
    Memory Mem_Unit (
        .clk(clk),
        .data(data_bus),     // Kết nối trực tiếp vào Data Bus 2 chiều
        .addr(mux_out),      // Địa chỉ đã được chọn qua Mux
        .wr(wr),
        .rd(rd)
    );

    // 4. Thanh ghi chứa mã lệnh (Instruction Register)
    Instruction_Register IR_Unit (
        .clk(clk),
        .rst(reset),
        .ld_ir(ld_ir),
        .data_in(data_bus),  // Nạp lệnh từ Data Bus
        .instr_out(instr_out)
    );

    // 5. Bộ điều khiển trung tâm (Controller)
    Controller Ctrl_Unit (
        .clk(clk),
        .reset(reset),
        .opcode(instr_out[31:29]), // 3 bit cao nhất là mã lệnh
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

    // 6. Bộ tính toán số học & Logic (ALU) 
    ALU ALU_Unit (
        .inA(acc_out),              // Toán hạng 1 là giá trị hiện tại của Accumulator
        .inB(data_bus),             // Toán hạng 2 lấy trực tiếp từ Memory thông qua Data Bus
        .opcode(instr_out[31:29]),  // Truyền mã lệnh để ALU biết cần tính gì
        .ext_func(ext_func),        // Bật/tắt chế độ nâng cao (Nhân/Chia)
        .result(alu_result),        // Kết quả trả về
        .overflow(overflow),        // Cờ báo tràn
        .is_zero(is_zero)           // Cờ báo Accumulator bằng 0
    );

    // 7. Thanh ghi tích lũy (Accumulator Register) 
    Accumulator_Register Acc_Unit (
        .clk(clk),
        .rst(reset),
        .load(ld_ac),
        .data_in(alu_result), // Chứa kết quả vừa tính xong từ ALU
        .acc_out(acc_out)     // Xuất dữ liệu ngược lại cho ALU hoặc ghi ra Memory
    );

    // 3. ĐIỀU CHẾ BUS DỮ LIỆU (TRI-STATE BUFFER)
    
    // Đây là "người gác cổng" của Accumulator. Nó chỉ mở cửa
    // đẩy dữ liệu ra Data Bus khi có lệnh Ghi vào Memory (STO -> data_e = 1).
    assign data_bus = (data_e) ? acc_out : 32'hZZZZZZZZ;

endmodule