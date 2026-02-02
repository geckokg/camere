`timescale 1ns / 1ps


module uart_16bit(

        input sys_clk,
        input sys_rst_n,

        input uart_rxd,
        output uart_txd,

        input [15:0]send_data,
        input send_mark,         //上升沿开始发送数据
        output reg send_busy,   //正在发送数据时，高电平

        output reg [15:0]read_data,
        output reg uart_read_mark    //数据读出完成产生一个上升沿
    );

    
    reg [7:0]data_w;
    wire [7:0]data_r;
    reg s_enable;

    wire s_busy;
    wire r_mark;

    //初始化uart模块
    uart_module uart_module_u(
    .sys_clk(sys_clk),
    .sys_rst_n(sys_rst_n),

    .s_data(data_w),
    .s_enable(s_enable),
    .s_busy(s_busy),

    .r_data(data_r),
    .r_mark(r_mark),

    .uart_rxd(uart_rxd),
    .uart_txd(uart_txd)

    );
    //获取开始发送数据信号,send_mark产生一个上升沿时发送数据
    wire send_en;
    reg send_en_twmp0;
    reg send_en_twmp1;
    assign send_en = (!send_en_twmp1) && send_en_twmp0;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            send_en_twmp0 <= 1'b0;
            send_en_twmp1 <= 1'b0;
        end
        else begin
            send_en_twmp0 <= send_mark;
            send_en_twmp1 <= send_en_twmp0;
        end
    end


    //获取发送数据完成信号
    reg s_busy_temp0;
    reg s_busy_temp1;
    wire s_en_temp;
    assign s_en_temp = s_busy_temp1 && (!s_busy_temp0); //获得下降沿
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            s_busy_temp0 <= 1'b0;
            s_busy_temp1 <= 1'b0;
        end
        else begin
            s_busy_temp0 <= s_busy;
            s_busy_temp1 <= s_busy_temp0;
        end
    end
    //发送数据之间延时;在一个数据发送完成后，进行延时，再开始发送下一个数据
    reg [19:0]delay_cnt;
    reg cnt_mark;
    reg s_en;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            delay_cnt <= 20'd0;
            cnt_mark <= 1'b0;
            s_en <= 1'b0;
        end
        else if(s_en_temp) begin
            cnt_mark <= 1'b1;
            delay_cnt <= 20'd0;
        end
        else if(cnt_mark) begin
            if(delay_cnt >= 20'd500_000) begin
                cnt_mark <= 1'b0;
                s_en <= 1'b1;
                delay_cnt <= 20'b0;
            end
            else begin
                cnt_mark <= 1'b1;
                s_en <= 1'b0;
                delay_cnt <= delay_cnt + 1'b1;
            end
        end
        else begin
            delay_cnt <= 20'd0;
            cnt_mark <= 1'b0;
            s_en <= 1'b0;
        end
    end

    //发送数据，将send_data的数据依次发送出去
    reg [1:0]send_cnt;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            send_cnt <= 2'b0;
            s_enable <= 1'b0;
            data_w <= 8'b0;
            send_busy <= 1'b0;
        end
        else if(send_en) begin
            send_busy <= 1'b1;
            data_w <= 8'b0000_1010;
            send_cnt <= send_cnt + 1'b1;
            s_enable <= 1'b1;
        end
        else if(s_en) begin
            send_cnt <= send_cnt + 1'b1;
            if(send_cnt == 2'd2) begin
                data_w <= send_data[7:0];//回车键
                s_enable = 1;
            end
            else if(send_cnt == 2'd1) begin
                data_w <= send_data[15:8];
                s_enable = 1;
            end
            else begin
                s_enable = 0;
                send_busy <= 1'b0;
                send_cnt <= 2'b0;
            end
        end
        else begin
            s_enable <= 1'b0;
            send_cnt <= send_cnt;
            data_w <= data_w;
        end
    end
    //读取数据
    reg r_mark_temp0;
    reg r_mark_temp1;
    wire r_en;
    assign r_en = r_mark_temp0 && (!r_mark_temp1);//获得上升沿
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            r_mark_temp0 <= 1'b0;
            r_mark_temp1 <= 1'b0;
        end
        else begin
            r_mark_temp0 <= r_mark;
            r_mark_temp1 <= r_mark_temp0;
        end
    end

    reg [7:0]read_temp;
    reg [15:0]read_data_temp;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n ) begin
            read_temp <= 8'b0;
            uart_read_mark <= 1'b0;
            read_data <= 16'd0;
        end
        else if(r_en) begin
            if(data_r == 8'b0000_1101) begin
                read_data <= read_data_temp;
                uart_read_mark <= 1'b1;
                read_temp <= 8'b0;
            end
            else begin
                read_data_temp <= {read_temp,data_r};
                if(data_r != 8'b0000_1010) //换行符去掉
                    read_temp <= data_r;
                read_data <= read_data;
                uart_read_mark <= 1'b0;
            end
        end
        else begin
            read_data_temp <= read_data_temp;
            read_temp <= read_temp;
            read_data <= read_data;
            uart_read_mark <= 1'b0;
        end
    end

endmodule
