`timescale 1ns / 1ps
`include "state_define.vh"

//上电状态

module power_module(
    input sys_clk,
    input sys_rst_n,

    input [2:0]state_now,   //当前状态
    input [2:0]state_target, //目标状态

    output reg state_end,     //状态完成产生一个上升沿

    output clock,
    output reg reset_n,
    output reg vdd_18_en,
    output reg vdd_33_en,
    output reg vdd_pix_en

    );

    wire run_start;
    assign run_start = ((state_now == state_target) && (state_now == `state_power_off))?1'b0:1'b1;

    reg [12:0]clk_cnt;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            clk_cnt <= 13'd0;
        end
        else if (run_start) begin
            if(state_now == `state_power_off) begin
                clk_cnt <= clk_cnt + 1'b1;
            end
            else begin
                clk_cnt <= clk_cnt;
            end
        end
        else begin
            clk_cnt <= 13'd0;
        end
        
    end
    //PLL初始化时钟

    // wire clock_LVDS;

    //     clk_wiz_0 clk_wiz_0_u
    // (
    //     // Clock out ports
    //     .clk_out1(clock_LVDS),     // output clk_out1
    //     // Status and control signals
    //     .resetn(sys_rst_n), // input resetn
    // // Clock in ports
    //     .clk_in1(sys_clk)      // input clk_in1
    // );

     
    //分频产生时钟
    reg [7:0]lvds_clk_cnt;
    reg clock_LVDS;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            lvds_clk_cnt <= 8'd0;
            clock_LVDS <= 1'b0;
        end
        else if(lvds_clk_cnt == 8'd4) begin
            lvds_clk_cnt <= 8'b0;
            clock_LVDS <= ~clock_LVDS;
            
        end
        else begin
            lvds_clk_cnt <= lvds_clk_cnt + 1'b1;
            clock_LVDS <= clock_LVDS;
        end
    end

    assign clock = (run_start)?((clk_cnt > 13'd3010)?clock_LVDS:0):0;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            reset_n    <= 1'b0;
            vdd_18_en  <= 1'b0;
            vdd_33_en  <= 1'b0;
            vdd_pix_en <= 1'b0;
            state_end <= 1'b0;
        end
        else if (run_start) begin
            if(state_now == `state_power_off)begin
                case (clk_cnt)
                    13'd10:     vdd_18_en <= 1'b1;
                    13'd1010:   vdd_33_en <= 1'b1;
                    13'd2010:   vdd_pix_en <= 1'b1;
                    13'd4010:   reset_n <= 1'b1;
                    13'd5010:   state_end <= 1'b1;
                    default:  begin
                        vdd_18_en <= vdd_18_en;
                        vdd_33_en <= vdd_33_en;
                        vdd_pix_en <= vdd_pix_en;
                        reset_n <= reset_n;
                        state_end <= 1'b0;
                    end
                endcase
            end
            else begin
                vdd_18_en <= vdd_18_en;
                vdd_33_en <= vdd_33_en;
                vdd_pix_en <= vdd_pix_en;
                reset_n <= reset_n;
                state_end <= 1'b0;
            end
        end
        else begin
            reset_n    <= 1'b0;
            vdd_18_en  <= 1'b0;
            vdd_33_en  <= 1'b0;
            vdd_pix_en <= 1'b0;
            state_end <= 1'b0;
        end
    end



endmodule
