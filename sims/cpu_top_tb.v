`timescale 1ns / 1ps

module tb_cpu_top();

    // 1. Khai báo tín hiệu
    reg clk;
    reg reset;
    reg ext_switch;
    wire halt_led;
    wire ovf_led;

    // 2. Khởi tạo CPU (Unit Under Test)
    cpu_top uut (
        .clk(clk),
        .reset(reset),
        .ext_switch(ext_switch),
        .halt_led(halt_led),
        .ovf_led(ovf_led)
    );

    // 3. Tạo xung Clock (Chu kỳ 10ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // 4. Kịch bản nạp ROM và chạy mô phỏng
    initial begin

        // BƯỚC 1: ĐƯA HỆ THỐNG VỀ TRẠNG THÁI RESET
        reset = 1;
        ext_switch = 0;
        
        // BƯỚC 2: NẠP CHƯƠNG TRÌNH VÀO BỘ NHỚ
        
        // Khởi tạo dữ liệu tại các ô nhớ cuối
        uut.Mem_Unit.mem[20] = 32'd10;          // Toán hạng A = 10
        uut.Mem_Unit.mem[21] = 32'd5;           // Toán hạng B = 5
        uut.Mem_Unit.mem[22] = 32'd0;           // Toán hạng Zero = 0
        uut.Mem_Unit.mem[23] = 32'hFFFFFFFF;    // Giá trị cực đại để ép Tràn số
        
        // Nạp lệnh máy 
        // Lệnh 0-2: Test cơ bản (Load, Cộng, Store)
        uut.Mem_Unit.mem[0]  = 32'hA0000014; // LDA 20  -> Nạp 10 vào Acc
        uut.Mem_Unit.mem[1]  = 32'h40000015; // ADD 21  -> Acc = 10 + 5 = 15
        uut.Mem_Unit.mem[2]  = 32'hC0000019; // STO 25  -> Lưu giá trị 15 vào ô nhớ 25

        // Lệnh 3-5: Test ngoại lệ Tràn số (Overflow)
        uut.Mem_Unit.mem[3]  = 32'hA0000017; // LDA 23  -> Nạp 0xFFFFFFFF vào Acc
        uut.Mem_Unit.mem[4]  = 32'h40000014; // ADD 20  -> Cộng thêm 10 -> Ép tràn số! OVF bật.
        uut.Mem_Unit.mem[5]  = 32'hC000001A; // STO 26  -> Lưu giá trị bão hòa vào ô nhớ 26

        // Lệnh 6-8: Test công tắc Mở rộng (Nhân / Lỗi chia cho 0)
        uut.Mem_Unit.mem[6]  = 32'hA0000014; // LDA 20  -> Nạp lại 10 vào Acc
        uut.Mem_Unit.mem[7]  = 32'h40000015; // ADD 21  -> Bị bóp méo thành MUL do công tắc ext_switch -> Acc = 50
        uut.Mem_Unit.mem[8]  = 32'h60000016; // AND 22  -> Bị bóp méo thành DIV cho ô nhớ 22 (giá trị 0) -> Lỗi OVF!

        // Lệnh 9-12: Test Nhảy cóc (SKZ) và Nhảy tử thần (JMP sai)
        uut.Mem_Unit.mem[9]  = 32'hA0000016; // LDA 22  -> Nạp 0 vào Acc (Cờ is_zero sẽ bật)
        uut.Mem_Unit.mem[10] = 32'h20000000; // SKZ 0   -> Lệnh này thấy is_zero = 1, sẽ bắt CPU nhảy qua lệnh kế tiếp
        uut.Mem_Unit.mem[11] = 32'hE0000000; // JMP 0   -> Lệnh này mang tính "chí mạng". Nếu SKZ hỏng, PC sẽ bị reset về 0 tạo vòng lặp vô hạn.
        uut.Mem_Unit.mem[12] = 32'h80000014; // XOR 20  -> Lệnh này mới là lệnh thực sự được chạy. Acc = 0 ^ 10 = 10.
        
        // Lệnh 13: Dừng hệ thống
        uut.Mem_Unit.mem[13] = 32'h00000000; // HLT 0   -> Đóng băng CPU, bật đèn halt_led

        #20 reset = 0; // Thả reset để CPU bắt đầu chạy

        // BƯỚC 3: ĐIỀU KHIỂN EXT_SWITCH TỪ BÊN NGOÀI 
        // Ta sẽ canh lúc Program Counter trỏ tới lệnh số 7 để bật cầu dao
        wait(uut.PC_Unit.pc_out == 32'd7); 
        @(posedge clk);
        ext_switch = 1; // Bật tính năng Nhân/Chia
        
        // Chờ CPU chạy qua lệnh số 8 (lệnh chia cho 0) xong thì tắt đi
        wait(uut.PC_Unit.pc_out == 32'd9); 
        @(posedge clk);
        ext_switch = 0; 

        // --- BƯỚC 4: CHỜ CPU CHẠY XONG VÀ TỰ ĐỘNG DỪNG ---
        // Thay vì dùng lệnh # thủ công, ta dùng hàm wait() để testbench tự ngắt
        // ngay khi phát hiện đèn LED Halt sáng lên.
        wait(halt_led == 1'b1);
        $display("\n[HETHONG] Phat hien lenh HLT. Chuong trinh dung an toan.");
        
        // --- BƯỚC 5: CHẤM ĐIỂM NGHIỆM THU ---
        $display("         KET QUA KIEM TRA BO NHO             ");
        
        // Kiểm tra xem lệnh ADD và STO có hoạt động đúng không
        if (uut.Mem_Unit.mem[25] == 32'd15) 
            $display(" [PASS] Phep ADD co ban (10 + 5) = %0d", uut.Mem_Unit.mem[25]);
        else 
            $display(" [FAIL] Phep ADD sai. Gia tri: %h", uut.Mem_Unit.mem[25]);

        // Kiểm tra xem mạch bảo vệ tràn số có làm việc không
        if (uut.Mem_Unit.mem[26] == 32'hFFFFFFFF) 
            $display(" [PASS] Phep ADD Tran so (Ovf) bao hoa thanh cong: %h", uut.Mem_Unit.mem[26]);
        else 
            $display(" [FAIL] Phep ADD Tran so sai. Gia tri: %h", uut.Mem_Unit.mem[26]);

        // Kiểm tra xem lệnh SKZ có thực sự "nhảy cóc" qua lệnh JMP 0 hay không
        // Nếu không nhảy qua được, hệ thống đã bị kẹt ở vòng lặp vô hạn và không bao giờ in ra dòng này.
        if (uut.Acc_Unit.acc_out == 32'd10)
            $display(" [PASS] SKZ hoat dong chuan xac, da nhay coc qua lenh JMP an toan.");
        else
            $display(" [FAIL] SKZ that bai, CPU co the da bi treo hoac chay sai lech.");

        $display("==================================================\n");
        $stop;
    end

    // 5. THEO DÕI LOG THỜI GIAN THỰC (MONITOR)
    initial begin
        $monitor("Time=%0t | PC=%0d | Opcode=%b | Acc=%h | OVF_LED=%b | HALT_LED=%b", 
                 $time, uut.PC_Unit.pc_out, uut.IR_Unit.instr_out[31:29], uut.Acc_Unit.acc_out, ovf_led, halt_led);
    end

endmodule