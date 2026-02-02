`timescale 1ns / 1ps
`include "state_define.vh"
/*
standby状态
*/


module lstadby_state(
    input sys_clk,
    input sys_rst_n,

    input [2:0]state_now,   //当前状态
    input [2:0]state_target, //目标状态
    output state_end,     //状态完成产生一个上升沿

    input spi_ss_n,     //当此信号为高时，SPI空闲，可以写入或者读出数据

    output [8:0]addr,

    output spi_en,  //spi读写使能信号，产生一个高电平，SPI开始读写

    output up_down //目标状态向前还是向后


    );
    //确定状态是向前变化还是向后变化
    assign up_down = (state_now == `state_standby)?((state_now < state_target)?1'b1:1'b0):1'b0; 
    //当前状态是此模块，且目标状态与当前状态不一样，开始在此状态下的变化
    wire state_start;
    assign state_start = (state_now == `state_standby)?((state_now != state_target)?1'b1:1'b0):1'b0;

    

    //获取SPI发送完成标志,spi_ss_n信号上升沿
    reg spi_ss_n_temp0;
    reg spi_ss_n_temp1;
    wire spi_end;
    assign spi_end = spi_ss_n_temp0 && (!spi_ss_n_temp1);
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            spi_ss_n_temp0 <= 1'b1;
            spi_ss_n_temp1 <= 1'b1;
        end
        else begin
            spi_ss_n_temp0 <= spi_ss_n;
            spi_ss_n_temp1 <= spi_ss_n_temp0;
        end
    end

    //变化到下一个状态
    reg send_wite;
    reg [8:0]data_cnt;
    reg state_end1;
    reg spi_en1;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            send_wite <= 1'b0;
            spi_en1 <= 1'b0;
            data_cnt <= 9'd7;
            state_end1 <= 1'b0;
        end
        else if(state_start && up_down) begin
            if((send_wite == 1'b0)&&(spi_ss_n == 1'b1)) begin
                data_cnt <= data_cnt + 1'b1;
                if(data_cnt == 9'd89) begin
                    state_end1 <= 1'b1;
                    spi_en1 <= 1'b0;
                    send_wite <= 1'b1;
                end
                else begin
                    state_end1 <= 1'b0;
                    send_wite <= 1'b1;
                    spi_en1 <= 1'b1;
                end
                
            end
            else if(spi_end) begin
                send_wite <= 1'b0;
                spi_en1 <= 1'b0;
                data_cnt <= data_cnt;
                state_end1 <= 1'b0;
            end
            else begin
                send_wite <= send_wite;
                data_cnt <= data_cnt;
                spi_en1 <= 1'b0;
                state_end1 <= 1'b0;
            end
        end
        else begin
            send_wite <= 1'b0;
            spi_en1 <= 1'b0;
            data_cnt <= 9'd7;
            state_end1 <= 1'b0;
        end
        
    end


    //变化到上一个状态
    reg send_wite2;
    reg [8:0]data_cnt2;
    reg state_end2;
    reg spi_en2;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            send_wite2 <= 1'b0;
            spi_en2 <= 1'b0;
            data_cnt2 <= 9'd8;
            state_end2 <= 1'b0;
        end
        else if(state_start && (!up_down)) begin
            if((send_wite2 == 1'b0)&&(spi_ss_n == 1'b1)) begin
                data_cnt2 <= data_cnt2 - 1'b1;
                if(data_cnt2 == 9'd1) begin
                    state_end2 <= 1'b1;
                    spi_en2 <= 1'b0;
                    send_wite2 <= 1'b1;
                end
                else begin
                    state_end2 <= 1'b0;
                    send_wite2 <= 1'b1;
                    spi_en2 <= 1'b1;
                end
                
            end
            else if(spi_end) begin
                send_wite2 <= 1'b0;
                spi_en2 <= 1'b0;
                data_cnt2 <= data_cnt2;
                state_end2 <= 1'b0;
            end
            else begin
                send_wite2 <= send_wite2;
                data_cnt2 <= data_cnt2;
                spi_en2 <= 1'b0;
                state_end2 <= 1'b0;
            end
        end
        else begin
            send_wite2 <= 1'b0;
            spi_en2 <= 1'b0;
            data_cnt2 <= 9'd8;
            state_end2 <= 1'b0;
        end
        
    end

    //信号输出
    assign state_end = state_end2 || state_end1;
    assign addr = state_start?(up_down ? data_cnt:data_cnt2):9'd0;
    assign spi_en = spi_en1 || spi_en2;




endmodule
