`timescale 1ns / 1ps

module tb_Accumulator_Register();
    reg         clk;
    reg         rst;
    reg         load;
    reg  [31:0] data_in;
    wire [31:0] acc_out;

    Accumulator_Register uut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .data_in(data_in),
        .acc_out(acc_out)
    );

    // Tạo xung clock với chu kỳ 10ns (Tần số 100MHz)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $monitor("Time=%0t | clk=%b | rst=%b | load=%b | data_in=%h | acc_out=%h", 
                $time, clk, rst, load, data_in, acc_out);

        // TEST 0: Khởi tạo và Reset ban đầu
        // Đưa rst lên 1 để xóa rác trong thanh ghi
        rst = 1'b1; 
        load = 1'b0; 
        data_in = 32'd0;
        #10; // Đợi qua 1 chu kỳ clock

        // TEST 1: Nạp dữ liệu (Load = 1)
        rst = 1'b0;                 // Tắt reset
        load = 1'b1;                // Bật công tắc cho phép ghi
        data_in = 32'hAAAA_BBBB;    // Dữ liệu từ ALU trả về
        #10;

        // TEST 2: Giữ dữ liệu (Load = 0)
        // Dù ngõ vào data_in có bị đổi thành số khác, nhưng load = 0 thì thanh ghi phải giữ nguyên giá trị cũ (AAAABBBB)
        load = 1'b0;                // Tắt công tắc ghi
        data_in = 32'h1234_5678;    
        #10;

        // TEST 3: Nạp dữ liệu mới
        load = 1'b1;                // Bật lại công tắc ghi
        data_in = 32'hDEAD_BEEF; 
        #10;

        // TEST 4: Kiểm tra độ ưu tiên của Reset (Synchronous Reset Priority)
        // Nếu vừa có lệnh nạp (load=1), vừa bị bấm nút Reset (rst=1) thì rst được ưu tiên
        load = 1'b1;
        data_in = 32'hFFFF_FFFF;
        rst = 1'b1;                 // Bấm reset
        #10;

        // Kết thúc mô phỏng
        $finish;
    end
endmodule