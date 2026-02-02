`timescale 1ns / 1ps


//uart数据发送模块

module uart_module(
    input sys_clk,
    input sys_rst_n,

    input [7:0] s_data,
    input s_enable,      //产生一个上升沿开始发送数据
    output s_busy,       //为高电平的话，正在发送数据

    output reg [7:0] r_data,
    output reg r_mark,        //读完数据产生一个高电平

    input uart_rxd,
    output reg uart_txd

    );

    parameter CLK_FREQ = 50_000_000; //输入时钟
    parameter UART_BPS = 115200;    //波特率
    localparam BPS_CNT = CLK_FREQ/UART_BPS; //发送数据定时

    /*发送数据模块*/

    //检测到上升沿，发送数据使能
    reg s_enable_temp0;
    reg s_enable_temp1;
    wire send_en;//开始发送数据
    assign send_en = (!s_enable_temp1)&s_enable_temp0; //获取上升沿
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            s_enable_temp0 <= 1'b0;
            s_enable_temp1 <= 1'b0;
        end
        else begin
            s_enable_temp0 <= s_enable;
            s_enable_temp1 <= s_enable_temp0;
        end
    end

    //开始发送数据，将要发送的数据寄存
    reg [7:0]s_data_temp;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            s_data_temp <= 8'd0;
        end
        else if(send_en) begin
            s_data_temp <= s_data;
        end
        else begin
            s_data_temp <= s_data_temp;
        end
    end
    //开始发送数据，给出发送数据标志

    reg [3:0]s_data_cnt;
    reg [9:0]sys_clk_cnt;

    reg s_busy_temp;
    assign s_busy = s_busy_temp;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            s_busy_temp <= 1'b0;
        end
        else if(send_en) begin
            s_busy_temp <= 1'b1;
        end
        else if(s_data_cnt == 4'd9) begin
            s_busy_temp <= 1'b0;
        end
        else begin
            s_busy_temp <= s_busy_temp;
        end
    end

    //发送数据计时
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            s_data_cnt <= 4'b0;
            sys_clk_cnt <= 10'b0;
        end
        else if(send_en) begin
            s_data_cnt <= 4'b0;
            sys_clk_cnt <= 10'b0;
        end
        else if (s_busy_temp) begin
            if(sys_clk_cnt == BPS_CNT - 1'b1) begin
                s_data_cnt <= s_data_cnt + 1'b1;
                sys_clk_cnt <= 10'b0;
            end
            else begin
                sys_clk_cnt <= sys_clk_cnt + 1'b1;
                s_data_cnt <= s_data_cnt;
            end
        end
        else begin
            s_data_cnt <= 4'b0;
            sys_clk_cnt <= 10'b0;
        end
    end

    //发送数据
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            uart_txd <= 1'b1;
        end
        else if(s_busy_temp) begin
            case (s_data_cnt)
                4'd0: uart_txd <= 1'b0;
                4'd1: uart_txd <= s_data_temp[0];
                4'd2: uart_txd <= s_data_temp[1];
                4'd3: uart_txd <= s_data_temp[2];
                4'd4: uart_txd <= s_data_temp[3];
                4'd5: uart_txd <= s_data_temp[4];
                4'd6: uart_txd <= s_data_temp[5];
                4'd7: uart_txd <= s_data_temp[6];
                4'd8: uart_txd <= s_data_temp[7];
                4'd9: uart_txd <= 1'b1;
                default: uart_txd <= 1'b1;
            endcase
        end
        else begin
            uart_txd <= 1'b1;
        end
    end

    /*接收数据模块*/
    reg uart_rxd_temp0;
    reg uart_rxd_temp1;
    wire r_en;
    reg r_busy_temp;
    reg [3:0]r_data_cnt;
    reg [9:0]r_clk_cnt;
    assign r_en = (!uart_rxd_temp0) & uart_rxd_temp1; //获取下降沿
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            uart_rxd_temp0 <= 1'b1;
            uart_rxd_temp1 <= 1'b1;
        end
        else if(!r_busy_temp) begin
            uart_rxd_temp0 <= uart_rxd;
            uart_rxd_temp1 <= uart_rxd_temp0;
        end
        else begin
            uart_rxd_temp0 <= 1'b1;
            uart_rxd_temp1 <= 1'b1;
        end
    end

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            r_busy_temp <= 1'b0;
        end
        else if(r_en) begin
            r_busy_temp <= 1'b1;
        end
        else if(r_data_cnt == 4'd9) begin
            r_busy_temp <= 1'b0;
        end
        else begin
            r_busy_temp <= r_busy_temp;
        end
    end

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            r_data_cnt <= 4'b0;
            r_clk_cnt <= 10'd0;
        end
        else if(r_busy_temp) begin
            if(r_clk_cnt == BPS_CNT - 1'b1) begin
                r_data_cnt <= r_data_cnt + 1'b1;
                r_clk_cnt <= 10'd0;
            end
            else begin
                r_data_cnt <= r_data_cnt;
                r_clk_cnt <= r_clk_cnt + 1'b1;
            end
        end
        else begin
            r_data_cnt <= 4'b0;
            r_clk_cnt <= 10'd0;
        end
    end
    //接收数据
    reg [7:0]r_data_temp;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            r_data <= 8'b0;
            r_data_temp <= 8'b0;
            r_mark <= 1'b0;
        end
        else if(r_busy_temp) begin
            case (r_data_cnt)
                4'd1: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[0] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[0] <= r_data_temp[0];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd2: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[1] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[1] <= r_data_temp[1];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd3: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[2] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[2] <= r_data_temp[2];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd4: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[3] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[3] <= r_data_temp[3];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd5: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[4] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[4] <= r_data_temp[4];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd6: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[5] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[5] <= r_data_temp[5];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd7: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[6] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[6] <= r_data_temp[6];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd8: begin
                    if(r_clk_cnt == BPS_CNT/2) begin
                        r_data_temp[7] <= uart_rxd;
                    end
                    else begin
                        r_data_temp[7] <= r_data_temp[7];
                    end
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
                4'd9: begin
                    r_data <= r_data_temp;
                    r_mark <= 1'b1;
                end
                default: begin
                    r_data_temp <= r_data_temp;
                    r_data <= r_data;
                    r_mark <= 1'b0;
                end
            endcase
        end
        else begin
            r_data_temp <= r_data_temp;
            r_data <= r_data;
            r_mark <= 1'b0;
        end
    end


endmodule
