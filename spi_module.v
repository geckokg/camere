`timescale 1ns / 1ps

//SPI寄存器控制模块


module spi_module(
    input sys_clk,
    input sys_rst_n,

    input spi_en,   //SPI读写开始信号,上升沿开始读写

    input [8:0]reg_addr,
    input [15:0]reg_data_i,
    input wren,    //读写控制信号，低读,高写

    output reg [15:0]reg_data_o,

    output reg spi_read_mark,

    output reg spi_sck,
    output reg spi_ss_n,
    output reg spi_mosi,
    input spi_miso

    );

    reg [8:0]reg_addr_l;
    reg [15:0]reg_data_i_l;
    reg wren_l;

    reg send_end;

    parameter spi_cnt = 9'd200;
		//parameter spi_cnt = 9'd50; 
    //获取SPI开始工作信号,检测spi_en信号上升沿
    reg spi_en_temp0;
    reg spi_en_temp1;
    wire spi_work;
    assign spi_work = spi_en_temp0 && (!spi_en_temp1);
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            spi_en_temp0 <= 1'b0;
            spi_en_temp1 <= 1'b0;
        end
        else begin
            spi_en_temp0 <= spi_en;
            spi_en_temp1 <= spi_en_temp0;
        end
    end

//判断是否开始发送数据
    always@(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            reg_addr_l <= 8'b0;
            reg_data_i_l <= 16'b0;
            wren_l <= 1'b0;
            spi_ss_n <= 1'b1;
        end
        else if(spi_ss_n) begin
            if(spi_work)begin
                spi_ss_n <= 1'b0;
                reg_addr_l <= reg_addr;
                reg_data_i_l <= reg_data_i;
                wren_l <= wren;
            end
            else begin
                spi_ss_n <= 1'b1;
                reg_addr_l <= reg_addr_l;
                reg_data_i_l <= reg_data_i_l;
                wren_l <= wren_l;
            end
        end
        else if(send_end) begin
            spi_ss_n <= 1'b1;
        end
        else begin
            spi_ss_n <= spi_ss_n;
        end
    end

//产生SPI时钟与计数
    reg [8:0]time_cnt;
    reg [4:0]num_cnt;

    always@(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            time_cnt <= 9'b0;
            num_cnt <= 5'b0;
            send_end <= 1'b0;
            spi_sck <= 1'b0;
            spi_read_mark <= 1'b0;
        end
        else if(spi_ss_n == 1'b0) begin //开始发送数据
            if(num_cnt == 5'b0) begin
                if(time_cnt > spi_cnt) begin
                    spi_sck <= ~spi_sck;
                    num_cnt <= num_cnt + 1'b1;
                    time_cnt <= 5'b0;
                end
                else begin
                    time_cnt <= time_cnt + 1'b1;
                end
                spi_read_mark <= 1'b0;
            end
            else if(num_cnt == 5'd27) begin
                spi_sck <= 1'b0;
                if(time_cnt > spi_cnt/2) begin
                    send_end <= 1'b1;
                end
                else begin
                    time_cnt <= time_cnt + 1'b1;
                end
                if(!wren_l) begin
                    spi_read_mark <= 1'b1;
                end
                else begin
                    spi_read_mark <= 1'b0;
                end
            end
            else begin
                if(time_cnt >spi_cnt) begin
                    num_cnt <= num_cnt + 1'b1;
                    if(num_cnt == 5'd26) begin
                        spi_sck <= 1'b0;
                    end
                    else begin
                        spi_sck <= ~spi_sck;
                    end
                    time_cnt <= 9'b0;
                end
                else begin
                    time_cnt <= time_cnt + 1'b1;
                end
                if(time_cnt == spi_cnt/2) begin
                    if(num_cnt == 5'd26) begin
                        spi_sck <= 1'b0;
                    end
                    else begin
                        spi_sck <= ~spi_sck;
                    end
                    
                end
                spi_read_mark <= 1'b0;
            end

        end
        else begin
            time_cnt <= 9'b0;
            num_cnt <= 5'b0;
            send_end <= 1'b0;
            spi_sck <= 1'b0;
            spi_read_mark <= 1'b0;
        end
    end

//发送和接收数据
    always@(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            spi_mosi <= 1'b0;
            reg_data_o <= 16'b0;
        end
        else if(spi_ss_n == 1'b0) begin
            if((num_cnt < 5'd9) && (time_cnt == spi_cnt/2)) begin
                spi_mosi <= reg_addr_l[5'd8 - num_cnt];
            end
            else if((num_cnt == 5'd9) && (time_cnt == spi_cnt/2)) begin
                spi_mosi <= wren_l;
            end
            else if((num_cnt > 5'd9) && (num_cnt < 5'd26) && wren_l && (time_cnt == spi_cnt/2)) begin
                spi_mosi <= reg_data_i_l[5'd25 - num_cnt];
            end
            else if((num_cnt > 5'd10) && (!wren_l) && (time_cnt == spi_cnt/2)) begin
                reg_data_o[5'd26 - num_cnt] <= spi_miso;
            end
        end
        else begin
            spi_mosi <= 1'b0;
            reg_data_o <= reg_data_o;
        end
    end

    
endmodule
