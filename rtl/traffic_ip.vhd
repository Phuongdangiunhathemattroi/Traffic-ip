`timescale 1ns / 1ps
module traffic_ip #(
    parameter CLK_FREQ_HZ = 100_000_000,   // t?n s? clock
    parameter W           = 8               // ?? r?ng thanh ghi th?i gian
)(
    input  wire           clk,
    input  wire           rst_n,
    input  wire           night_mode,
    input  wire [W-1:0]   t_green_ns,
    input  wire [W-1:0]   t_green_ew,
    input  wire [W-1:0]   t_yellow,
    input  wire [W-1:0]   t_allred,
    output reg            ns_r, ns_y, ns_g,
    output reg            ew_r, ew_y, ew_g,
    output wire [2:0]     state_dbg,
    output wire [W-1:0]   remain
);
    // ---------- Mã hoá tr?ng thái ----------
    localparam [2:0] S_NS_G  = 3'd0,
                     S_NS_Y  = 3'd1,
                     S_AR1   = 3'd2,
                     S_EW_G  = 3'd3,
                     S_EW_Y  = 3'd4,
                     S_AR2   = 3'd5,
                     S_NIGHT = 3'd6;

    reg [2:0]   state, nxt;
    reg [W-1:0] cnt;                 // s? giây còn l?i
    reg         blink;

    assign state_dbg = state;
    assign remain    = cnt;

    // ---------- B? t?o tick 1 giây ----------
    localparam TICK_MAX = CLK_FREQ_HZ - 1;
    reg [31:0] div;
    wire tick = (div == TICK_MAX);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)      div <= 0;
        else if (tick)   div <= 0;
        else             div <= div + 1'b1;
    end

    // ---------- Th?i l??ng m?i tr?ng thái (ch?n giá tr? 0) ----------
    function [W-1:0] nz(input [W-1:0] v);
        nz = (v == 0) ? {{(W-1){1'b0}},1'b1} : v;
    endfunction

    function [W-1:0] dur(input [2:0] s);
        case (s)
            S_NS_G : dur = nz(t_green_ns);
            S_EW_G : dur = nz(t_green_ew);
            S_NS_Y,
            S_EW_Y : dur = nz(t_yellow);
            S_AR1,
            S_AR2  : dur = nz(t_allred);
            default: dur = {W{1'b0}};
        endcase
    endfunction

    // ---------- Tr?ng thái k? ti?p ----------
    always @(*) begin
        case (state)
            S_NS_G : nxt = S_NS_Y;
            S_NS_Y : nxt = S_AR1;
            S_AR1  : nxt = S_EW_G;
            S_EW_G : nxt = S_EW_Y;
            S_EW_Y : nxt = S_AR2;
            S_AR2  : nxt = S_NS_G;
            default: nxt = S_AR1;
        endcase
    end

    // ---------- FSM + b? ??m ----------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_AR2;          // sau AR2 s? sang NS_G
            cnt   <= {{(W-1){1'b0}},1'b1};
            blink <= 1'b0;
        end else begin
            if (state == S_NIGHT) begin
                if (tick) blink <= ~blink;
                if (!night_mode) begin
                    state <= S_AR1;
                    cnt   <= dur(S_AR1);
                end
            end else if (night_mode) begin
                state <= S_NIGHT;
                cnt   <= {W{1'b0}};
                blink <= 1'b1;
            end else if (tick) begin
                if (cnt <= 1) begin
                    state <= nxt;
                    cnt   <= dur(nxt);   // n?p c?u hình m?i t?i ??u m?i pha
                end else begin
                    cnt <= cnt - 1'b1;
                end
            end
        end
    end

    // ---------- Gi?i mã ??u ra ----------
    always @(*) begin
        {ns_r, ns_y, ns_g} = 3'b100;
        {ew_r, ew_y, ew_g} = 3'b100;
        case (state)
            S_NS_G : begin {ns_r,ns_y,ns_g} = 3'b001; {ew_r,ew_y,ew_g} = 3'b100; end
            S_NS_Y : begin {ns_r,ns_y,ns_g} = 3'b010; {ew_r,ew_y,ew_g} = 3'b100; end
            S_EW_G : begin {ns_r,ns_y,ns_g} = 3'b100; {ew_r,ew_y,ew_g} = 3'b001; end
            S_EW_Y : begin {ns_r,ns_y,ns_g} = 3'b100; {ew_r,ew_y,ew_g} = 3'b010; end
            S_NIGHT: begin {ns_r,ns_y,ns_g} = {2'b00, 1'b0}; ns_y = blink;
                           {ew_r,ew_y,ew_g} = {2'b00, 1'b0}; ew_y = blink; end
            default: ; // AR1, AR2: c? hai ??
        endcase
    end
endmodule