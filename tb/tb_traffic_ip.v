`timescale 1ns / 1ps
module tb_traffic_ip;
    localparam W = 8;
    reg clk = 0, rst_n = 0, night_mode = 0;
    reg [W-1:0] t_green_ns = 5, t_green_ew = 4, t_yellow = 2, t_allred = 1;
    wire ns_r, ns_y, ns_g, ew_r, ew_y, ew_g;
    wire [2:0] state_dbg;
    wire [W-1:0] remain;

    // CLK_FREQ_HZ = 100 -> 1 "giây" = 100 chu k? clock = 1000 ns (mô ph?ng nhanh)
    traffic_ip #(.CLK_FREQ_HZ(100), .W(W)) dut (
        .clk(clk), .rst_n(rst_n), .night_mode(night_mode),
        .t_green_ns(t_green_ns), .t_green_ew(t_green_ew),
        .t_yellow(t_yellow), .t_allred(t_allred),
        .ns_r(ns_r), .ns_y(ns_y), .ns_g(ns_g),
        .ew_r(ew_r), .ew_y(ew_y), .ew_g(ew_g),
        .state_dbg(state_dbg), .remain(remain)
    );

    always #5 clk = ~clk;   // 100 MHz

    // Ki?m tra an toàn: không bao gi? có xung ??t
    always @(posedge clk) begin
        if (rst_n) begin
            if (ns_g && (ew_g || ew_y)) $display("LOI: xung dot NS xanh / EW @%0t", $time);
            if (ew_g && (ns_g || ns_y)) $display("LOI: xung dot EW xanh / NS @%0t", $time);
        end
    end

    initial begin
        #50 rst_n = 1;

        // 1) Ch?y bình th??ng 2 chu k? (~ 2 x 15 s)
        #(35_000);

        // 2) ??i c?u hình trong lúc ch?y
        t_green_ns = 8; t_green_ew = 3;
        #(30_000);

        // 3) B?t ch? ?? ?êm
        night_mode = 1;
        #(8_000);

        // 4) T?t ch? ?? ?êm -> v? all-red r?i ch?y l?i
        night_mode = 0;
        #(30_000);

        // 5) Test c?u hình = 0 (ph?i ???c ch?n thành 1)
        t_yellow = 0;
        #(20_000);

        $display("MO PHONG XONG");
        $finish;
    end
endmodule