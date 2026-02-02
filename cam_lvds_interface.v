`timescale 1ns / 1ps
// --------------------------------------------------------------------

// --------------------------------------------------------------------
//
module cam_lvds_interface (
        input                           i_rst_n,
        input                           idelay_rdy,
        input                           i_bitclk,
        input                           i_divclk,
        input                           i_delay_clk,
        input                           i_clk_locked,
        input                           i_sync_reset,

        //cam数据输入
        input                           i_d0n,                 //5对输入端口信号定义，每对输入信号是1bit
        input                           i_d0p,
        input                           i_d1n,
        input                           i_d1p,
        input                           i_d2n,
        input                           i_d2p,
        input                           i_d3n,
        input                           i_d3p,
        
        input                           i_d4n,
        input                           i_d4p,


        output reg                      o_cam_ready,            //一个数据输出稳定、有效信号时刻信号
        //cam输出
        output reg [7:0]                o_cam_s0,              //8个数据输出，每个是8个bit数据输出，每一个数据传输速率62.5bps（500/8=62.5）。
        output reg [7:0]                o_cam_s1,
        output reg [7:0]                o_cam_s2,
        output reg [7:0]                o_cam_s3,
        output reg [7:0]                o_cam_s4

);

// --------------------------------------------------------------------

        wire [7:0]                      w_rawdata_0;
        wire [7:0]                      w_rawdata_1;
        wire [7:0]                      w_rawdata_2;
        wire [7:0]                      w_rawdata_3;
        wire [7:0]                      w_rawdata_4;
        wire [8:0] io_delay_1,io_delay_2,io_delay_3,io_delay_4,io_delay_5;
// --------------------------------------------------------------------
//对数据进行拼接，把8组数据每一组中相同位1bit数（00000000-7777777）拼接成一个8bit数，串转并处理，然后输出给下一个模块。
        vio_1 vio_1(
                .clk                    (i_divclk),
                .probe_out0             (io_delay_1),
                .probe_out1             (io_delay_2),
                .probe_out2             (io_delay_3),
                .probe_out3             (io_delay_4),
                .probe_out4             (io_delay_5)
        );

        i_deserializer U_deserializer_C1 (
                .datain_n                       (i_d0n),               //输入端口信号
                .datain_p                       (i_d0p),
                .rxioclk                        (i_bitclk),             //输入时钟
                .reset                          (i_sync_reset),
                .w_delay_cnt                    (io_delay_1),


                .gclk                           (i_divclk),             //一个数据传输开始时刻时钟（divclk）
                .data_out                       (w_rawdata_0));

        i_deserializer U_deserializer_C2 (
                .datain_n                       (i_d1n),
                .datain_p                       (i_d1p),
                .rxioclk                        (i_bitclk),
                .reset                          (i_sync_reset),
                .w_delay_cnt                    (io_delay_2),


                .gclk                           (i_divclk),
                .data_out                       (w_rawdata_1));

        i_deserializer  U_deserializer_C3 (
                .datain_n                       (i_d2n),
                .datain_p                       (i_d2p),
                .rxioclk                        (i_bitclk),
                .reset                          (i_sync_reset),
                .w_delay_cnt                    (io_delay_3),


                .gclk                           (i_divclk),
                .data_out                       (w_rawdata_2));

        i_deserializer U_deserializer_C4 (
                .datain_n                       (i_d3n),
                .datain_p                       (i_d3p),
                .rxioclk                        (i_bitclk),
                .reset                          (i_sync_reset),
                .w_delay_cnt                    (io_delay_4),


                .gclk                           (i_divclk),
                .data_out                       (w_rawdata_3));

       i_deserializer U_deserializer_C5 (
                .datain_n                       (i_d4n),
                .datain_p                       (i_d4p),
                .rxioclk                        (i_bitclk),
                .reset                          (i_sync_reset),
                .w_delay_cnt                    (io_delay_5),


                .gclk                           (i_divclk),
                .data_out                       (w_rawdata_4));
// --------------------------------------------------------------------
        always @(posedge i_divclk) begin               
                o_cam_s4               <= w_rawdata_4;
                o_cam_s3               <= w_rawdata_3;
                o_cam_s2               <= w_rawdata_2;
                o_cam_s1               <= w_rawdata_1;
                o_cam_s0               <= w_rawdata_0;
                o_cam_ready            <= i_clk_locked;
        end

// --------------------------------------------------------------------

endmodule

