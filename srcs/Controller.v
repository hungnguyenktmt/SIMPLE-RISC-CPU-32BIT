`timescale 1ns / 1ps

module Controller(
    input wire clk,
    input wire reset,         
    input wire [2:0] opcode,
    input wire is_zero,
    input wire ext_switch,    // Nút gạt vật lý từ board nhận tín hiệu Nhân/Chia

    output reg sel,       // Address Mux
    output reg rd,        // Memory read
    output reg wr,        // Memory write
    output reg ld_ir,     // Load Instruction Register
    output reg inc_pc,    // Increment PC
    output reg ld_pc,     // Load PC (cho JMP)
    output reg ld_ac,     // Load Accumulator
    output reg data_e,   
    output reg ext_func,  // Xuất cờ mở rộng sang ALU
    output reg halt         
);
    reg [2:0] state, next_state;    //Biến chứa trạng thái hiện tại & kế tiếp
    
    // Các tín hiệu điều khiển trung gian (Next State Logic)
    reg next_sel, next_rd, next_wr, next_ld_ir, next_inc_pc, next_ld_pc;
    reg next_ld_ac, next_data_e, next_ext_func, next_halt;

    // Định nghĩa 8 Trạng thái FSM
    localparam INST_ADDR  = 3'd0;   // Lấy địa chỉ từ PC
    localparam INST_FETCH = 3'd1;   // Đọc mã lệnh từ memory
    localparam INST_LOAD  = 3'd2;   // Nạp mã lệnh vào thanh ghi IR
    localparam IDLE       = 3'd3;   // Giải mã mã lệnh để chuẩn bị thực thi
    localparam OP_ADDR    = 3'd4;   // Lấy địa chỉ toán hạng
    localparam OP_FETCH   = 3'd5;   // Đọc dữ liệu toán hạng từ Memory
    localparam ALU_OP     = 3'd6;   // Thực thi lệnh ở ALU
    localparam STORE      = 3'd7;   // Lưu trữ kết quả vào ACC hoặc ghi vào Memory

    // Định nghĩa Opcode cho dễ đọc code
    localparam HLT = 3'b000;
    localparam SKZ = 3'b001;
    localparam ADD = 3'b010;
    localparam AND = 3'b011;
    localparam XOR = 3'b100;
    localparam LDA = 3'b101;
    localparam STO = 3'b110;
    localparam JMP = 3'b111;

    // FSM: CẬP NHẬT TRẠNG THÁI TUẦN TỰ
    always @(posedge clk) begin
        if (reset) begin
            // Reset về 0 và state ban đầu khi có reset mức cao
            sel <= 0; rd <= 0; ld_ir <= 0; halt <= 0;
            inc_pc <= 0; ld_ac <= 0; ld_pc <= 0; wr <= 0; 
            data_e <= 0; ext_func <= 0;
            state <= INST_ADDR;
        end
        else begin
            // reset mức thấp, clk kích cạnh lên thì cập nhật lại giá trị ở trạng thái hiện tại
            sel      <= next_sel;
            rd       <= next_rd;
            ld_ir    <= next_ld_ir;
            halt     <= next_halt;
            inc_pc   <= next_inc_pc;
            ld_ac    <= next_ld_ac;
            ld_pc    <= next_ld_pc;
            wr       <= next_wr;
            data_e   <= next_data_e;
            ext_func <= next_ext_func;
            state    <= next_state; // Nhảy sang trạng thái kế tiếp
        end
    end

    // FSM: LOGIC CHUYỂN TRẠNG THÁI (State Transfer Logic)
    // Duyệt xem đang ở state để xác định next_state
    always @(*) begin
        case (state)
            INST_ADDR:  next_state = INST_FETCH;
            INST_FETCH: next_state = INST_LOAD;
            INST_LOAD:  next_state = IDLE;
            IDLE:       next_state = OP_ADDR;               
            
            OP_ADDR: begin
                if (opcode == HLT) next_state = state;      // Giữ nguyên trạng thái để Halt
                else               next_state = OP_FETCH;
            end
            
            OP_FETCH:   next_state = ALU_OP;
            
            ALU_OP: begin
                if (opcode == SKZ && is_zero) next_state = INST_ADDR; // Nhảy qua 1 lệnh 
                else                          next_state = STORE;     // next_state theo đúng thứ tự nếu không thỏa SKZ
            end
            
            STORE:      next_state = INST_ADDR;
            default:    next_state = INST_ADDR;     //Mặc định là trạng thái đầu tiên
        endcase
    end
    
    // LOGIC TẠO TÍN HIỆU ĐIỀU KHIỂN (Control Signal Logic)
    // Kiểm tra đang ở state nào để điều khiển đúng yêu cầu đề bài
    always @(*) begin
        // Reset mặc định mọi tín hiệu trung gian về 0
        next_sel      = 0;
        next_rd       = 0;
        next_ld_ir    = 0;
        next_halt     = 0;
        next_inc_pc   = 0;
        next_ld_ac    = 0;
        next_ld_pc    = 0;
        next_wr       = 0;
        next_data_e   = 0;
        next_ext_func = ext_switch; //Kiểm tra xem công tắc mở rộng chức năng có được bật không 

        case (state)
            INST_ADDR: begin
                next_sel = 1;
            end
            INST_FETCH: begin
                next_sel = 1; 
                next_rd = 1;
            end
            INST_LOAD: begin
                next_sel = 1;
                next_rd = 1;
                next_ld_ir = 1;
            end
            IDLE: begin
                next_sel = 1;
                next_rd = 1; 
                next_ld_ir = 1;
            end
            OP_ADDR: begin
                if (opcode == HLT) next_halt = 1;
                else               next_inc_pc = 1;
            end
            OP_FETCH: begin
                if (opcode == ADD || opcode == AND || opcode == XOR || opcode == LDA) 
                    next_rd = 1;
            end
            ALU_OP: begin
                if (opcode == ADD || opcode == AND || opcode == XOR || opcode == LDA)
                    next_rd = 1;
                else if (opcode == SKZ && is_zero) next_inc_pc = 1;
                else if (opcode == JMP)            next_ld_pc = 1;
                else if (opcode == STO)            next_data_e = 1;
            end
            STORE: begin
                if (opcode == ADD || opcode == AND || opcode == XOR || opcode == LDA) begin
                    next_rd = 1; next_ld_ac = 1;
                end 
                else if (opcode == JMP) begin
                    next_ld_pc = 1;
                end 
                else if (opcode == STO) begin
                    next_data_e = 1; next_wr = 1;
                end
            end
        endcase
    end
endmodule