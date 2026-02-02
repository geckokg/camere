`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 
// Create Date: 2024/06/28
// Module Name: frame_rate
// Description: 帧率统计 (统计 1s 内 vs 上升沿数量)
//
//////////////////////////////////////////////////////////////////////////////////

module frame_rate#(
    parameter clk_freq = 300_000_000   // 输入时钟频率 Hz
)(
    input  wire        i_clk,          // 输入时钟
    input  wire        i_rst_n,        // 异步复位，低有效
    input  wire        i_vs,           // 帧有效信号
    output reg  [15:0] o_frame_rate    // 输出帧率
);

    localparam CNT_WIDTH = $clog2(clk_freq);
    reg [CNT_WIDTH-1:0] clk_cnt;
    reg [15:0] frame_cnt;

    reg [1:0] vs_r;
    wire vs_posedge;

    // vs上升沿检测
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n)
            vs_r <= 2'b00;
        else
            vs_r <= {vs_r[0], i_vs};
    end
    assign vs_posedge = (vs_r == 2'b01);

    wire sec_tick = (clk_cnt == clk_freq-1);
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n)
            clk_cnt <= 0;
        else if (sec_tick)
            clk_cnt <= 0;
        else
            clk_cnt <= clk_cnt + 1'b1;
    end

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n)
            frame_cnt <= 0;
        else if (sec_tick)
            frame_cnt <= 0;
        else if (vs_posedge)
            frame_cnt <= frame_cnt + 1'b1;
    end

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n)
            o_frame_rate <= 0;
        else if (sec_tick)
            o_frame_rate <= frame_cnt;
    end

endmodule
