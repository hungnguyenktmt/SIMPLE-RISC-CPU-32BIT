/*
    Module: ALU - Arithmetic Logic Unit 32-bit (Mở rộng phép nhân và chia)
    - Biến ext_func là "công tắc" mở chế độ mở rộng chức năng 
    - ext_func = 0: Chạy 8 lệnh RISC cơ bản
    - ext_func = 1: 010 thành MUL, 011 thành DIV
*/
`timescale 1ns / 1ps

module ALU (
    input  wire [31:0] inA,      // Dữ liệu từ Accumulator
    input  wire [31:0] inB,      // Dữ liệu từ Memory / Instruction
    input  wire [2:0]  opcode,   // Mã lệnh 3-bit 
    input  wire        ext_func, // Công tắc bật chế độ mở rộng
    output reg  [31:0] result,   // Kết quả trả về
    output reg         overflow, // Cờ báo tràn số / Lỗi chia 0
    output wire        is_zero   // Cờ kiểm tra inA == 0
);

    reg [63:0] result_tmp;      //Biến kết quả tạm để kiểm tra nếu có tràn số       

    // is_zero luôn kiểm tra inA có bằng 0 hay không
    assign is_zero = (inA == 32'd0);

    always @(*) begin
        // Khởi tạo giá trị mặc định
        overflow = 1'b0;
        result = 32'd0;
        result_tmp = 64'd0;

        case (opcode)
            3'b000: result = inA;               // HLT
            3'b001: result = inA;               // SKZ
            
            3'b010: begin                       // ADD hoặc MUL

                // Lựa chọn phép toán dựa trên ext_func
                if (ext_func) result_tmp = {32'd0, inA} * {32'd0, inB};      //Zero-extend inA, inB thành 64bit
                else          result_tmp = {32'd0, inA} + {32'd0, inB};
                
                //Kiểm tra tràn số & bão hòa kết quả
                if (result_tmp > 64'h00000000FFFFFFFF) begin    //64'h00000000FFFFFFFF là số lớn nhất mà biến 32bit chứa được
                    overflow = 1'b1;                            //Bật cờ báo tràn số       
                    result = 32'hFFFFFFFF;                      //Bão hòa kết quả bằng giá trị tối đa
                end 
                else begin
                    result = result_tmp[31:0];                  //Lấy 32bit thấp nhất của biến tạm gán vào biến kết quả cuối nếu không bị tràn số
                end
            end
            
            3'b011: begin                       // AND hoặc DIV
                if (ext_func) begin
                    if (inB == 32'd0) begin     // Lỗi chia cho 0
                        overflow = 1'b1;
                        result = 32'hFFFFFFFF;
                    end else begin
                        result = inA / inB;
                    end
                end 
                else begin
                    result = inA & inB;         // Phép AND cơ bản
                end
            end

            3'b100: result = inA ^ inB;         // XOR
            3'b101: result = inB;               // LDA
            3'b110: result = inA;               // STO
            3'b111: result = inA;               // JMP
            default: result = 32'd0;
        endcase
    end
endmodule