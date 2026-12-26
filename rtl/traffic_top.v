`timescale 1ns / 1ps
module traffic_top(
    input  clk,
    input  btn0,        // reset (tích c?c m?c cao)
    input  sw0,         // night mode
    output led0_r, led0_g,   // NS
    output led1_r, led1_g,   // EW
    output led_night
);
    wire ns_r, ns_y, ns_g, ew_r, ew_y, ew_g;

    traffic_ip #(.CLK_FREQ_HZ(100_000_000)) u (
        .clk(clk), .rst_n(~btn0), .night_mode(sw0),
        .t_green_ns(8'd10), .t_green_ew(8'd8),
        .t_yellow(8'd3),    .t_allred(8'd1),
        .ns_r(ns_r), .ns_y(ns_y), .ns_g(ns_g),
        .ew_r(ew_r), .ew_y(ew_y), .ew_g(ew_g),
        .state_dbg(), .remain());

    // Vàng = ?? + xanh lá cùng sáng
    assign led0_r = ns_r | ns_y;
    assign led0_g = ns_g | ns_y;
    assign led1_r = ew_r | ew_y;
    assign led1_g = ew_g | ew_y;
    assign led_night = sw0;
endmodule