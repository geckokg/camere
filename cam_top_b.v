`include "state_define.vh"
`timescale 1ns / 1ps

module cam_top_b(
        input 				clk_300m, 
        input 				clk_50m,
        input 				clk_25m,
        input 				sys_rst_n,

        output 				spi_sck,
        output 				spi_ss_n, //当读取数据时，可以检测此信号的上升沿，来确定数据是否读出
        output 				spi_mosi,
        input  				spi_miso,

        output 				camera_lvds_clk,
        output 				camera_reset_n,
        output 				camera_vdd_18_en,
        output 				camera_vdd_33_en,
        output 				camera_vdd_pix_en,
	input              	        idelay_rdy,
        output 				clk_pll,               								
        output 				trigger_0,
	output 				o_cam_clk_288m, 
	output 				o_cam_clk_72m,

        input 				lvds_clk0_p,
        input 				lvds_clk0_n,
        input 				lvds_d0_p,
        input 				lvds_d0_n,
        input 				lvds_d1_p,
        input 				lvds_d1_n,
        input 				lvds_d2_p,
        input 				lvds_d2_n,
        input 				lvds_d3_p,
        input 				lvds_d3_n,
        input 				lvds_sync_p,
        input 				lvds_sync_n,


        input 				uart_rxd,
        output 				uart_txd,

 				//CAM OUT
        output [7:0]  		        cam_data_out,
        output       		        cam_fs_out,
        output      		        cam_hs_out,
        output     		        cam_data_vld_out,
        output              	        cam_clk_out,

        output  [15:0]                  x_num_start			,
	output  [15:0]                  x_num_end			,
	output  [15:0]                  y_num_start			,
	output  [15:0]                  y_num_end			,

        //相机配置接口
        input                           cam_wr_sel,
        input                           set_cam_wr_en,
        input [8:0 ]                    set_cam_wr_addr,
        input [15:0]                    set_cam_wr_data
);

        //相机触发信号,1us
        tri_module  #(
                .fre(5),
                .duty(1000)
        ) tri_module_u(   
                .sys_clk(clk_50m),
                .sys_rst_n(sys_rst_n),
                .tri_0(trigger_0)
        );

         wire cam_wr_sel;
         wire set_cam_wr_en;
         wire [8:0]set_cam_wr_addr;
         wire [15:0]set_cam_wr_data;
 
//  vio_3 vio_3(
// .clk  (clk_50m),

// .probe_out0(cam_wr_sel),//SEL�?1可以单独实时配置相机寄存�?
// .probe_out1(set_cam_wr_en),// 单独实时配置相机寄存器的写使�?
// .probe_out2(set_cam_wr_addr),//单独实时配置相机寄存器的地址
// .probe_out3(set_cam_wr_data)//单独实时配置相机寄存器的数据
// );

        wire [15:0] data_in;
	wire  [8:0]addr_read1,addr_in;
        wire read_mark1;
        //图像传感器配置模�?
        //读数�?
        wire  [8:0]addr_read;
        wire [15:0]data_read;
        reg read_mark;
        //状�?�信�?
        wire [2:0]state_target;
        wire [2:0]state_now;
        wire spi_read_mark;
        //�?终状态设`
        assign state_target = `stste_running;
        camera_profile camera_profile_coarse(
                .sys_clk                (clk_50m),
                .sys_rst_n              (sys_rst_n),

                .data_in                (data_in),  //改变寄存器的�?
                .addr_in                (addr_in),   //寄存器地�?
                .write_en               (write_en), //写入信号，高电平有效(1)
                //读取寄存器的�?
                .addr_read              (addr_read1),
                .data_read              (data_read),
                .read_mark              (1'b0),   //高电平有�?,高电平至少持�?3个周�?
                .spi_read_mark          (spi_read_mark),  //数据读出时产生一个上升沿

                .spi_sck                (spi_sck),
                .spi_ss_n               (spi_ss_n), //当读取数据时，可以检测此信号的上升沿，来确定数据是否读出
                .spi_mosi               (spi_mosi),
                .spi_miso               (spi_miso),
                //modify by trh
		.cam_wr_sel		(cam_wr_sel	),
	 	.set_cam_wr_en		(set_cam_wr_en	),
	 	.set_cam_wr_addr	(set_cam_wr_addr),
	 	.set_cam_wr_data	(set_cam_wr_data),
			 					
                .camera_lvds_clk(camera_lvds_clk ),
                .camera_reset_n(camera_reset_n),
                .camera_vdd_18_en       (camera_vdd_18_en),
                .camera_vdd_33_en       (camera_vdd_33_en),
                .camera_vdd_pix_en(camera_vdd_pix_en),

                .state_target           (state_target),
                .state_now              (state_now),
                .x_num_start		(x_num_start	),
		.x_num_end	        (x_num_end	),
		.y_num_start		(y_num_start	),
		.y_num_end		(y_num_end	)

        );

        assign clk_pll = camera_lvds_clk;
        
// vio_0 vio_0(
// .clk  (clk_50m),
// .probe_in0(data_read),
// .probe_in1(state_stable),
// .probe_out0(state_target),
// .probe_out1(addr_read1),
// .probe_out2(read_mark1),
// .probe_out3(data_in),
// .probe_out4(addr_in),
// .probe_out5(write_en)
// );
        //图像传感器状态稳定标�?
        wire state_stable;
        assign state_stable = (state_target == state_now)? 1'b1:1'b0;

        //uart数据传输模块
        wire [15:0]uart_add;
        wire read_start_en;
        uart_16bit uart_16bit_coarse(

                .sys_clk(clk_50m),
                .sys_rst_n(sys_rst_n),
                .uart_rxd(uart_rxd),
                .uart_txd(uart_txd),
                .send_data(data_read),
                .send_mark(spi_read_mark),
                .read_data(uart_add),
                .uart_read_mark(read_start_en)

        );


        

        //读取数据测试，读取ID
        //读取标志位持续时间计�?
        reg [3:0]mark_cnt;
        always @(posedge clk_50m or negedge sys_rst_n) begin
                if(!sys_rst_n) begin
                        mark_cnt <= 4'd0;
                end
                else if(read_mark) begin
                        mark_cnt <= mark_cnt + 1'b1;
                end
                else begin
                        mark_cnt <= 4'd0;
                end
        end

        //读取标志位产生模�?
        assign addr_read = uart_add[8:0];
        reg read_start;
        always @(posedge clk_50m or negedge sys_rst_n) begin
                if(!sys_rst_n) begin
                        read_mark <= 1'b0;
                        read_start <= 1'b1;
                end
                else if((state_stable && (read_start)) || (read_mark)) begin      
                        read_start <= 1'b0;
                        if(mark_cnt > 4'd10) begin
                                read_mark <= 1'b0;
                        end
                        else begin
                                read_mark <= 1'b1;
                        end
                end
                else begin
                        if(read_start_en) begin
                                read_start <= 1'b1;
                        end
                        else begin
                                read_start <= read_start;
                        end
                        read_mark <= 1'b0;
                end
        end


        //相机数据LVDS TO CAM
        wire [7:0]                    o_cam_s0;
        wire [7:0]                    o_cam_s1;
        wire [7:0]                    o_cam_s2;
        wire [7:0]                    o_cam_s3;
        wire [7:0]                    o_cam_s4;

        cam_lvds_top_b cam_lvds_coarse(
               .i_clk			(clk_25m	),                          //25MHz时钟输入
               .i_rst_n			(sys_rst_n	),
               .clk_300m		(clk_300m	), 
               .state_stable	        (state_stable      ),
               .idelay_rdy  		(idelay_rdy	),                
               .i_lclk1_p_1								(lvds_clk0_p			),                    //�?对时钟输入信�?
               .i_lclk1_n_1               (lvds_clk0_n	),				        				        
               .i_d0p                     (lvds_d0_p	),                       //对输入端口信号定义，每对输入信号�?1bit
               .i_d0n                     (lvds_d0_n	),
               .i_d1p                     (lvds_d1_p	),
               .i_d1n                     (lvds_d1_n	),
               .i_d2p                     (lvds_d2_p	),
               .i_d2n                     (lvds_d2_n	),
               .i_d3p                     (lvds_d3_p	),
               .i_d3n                     (lvds_d3_n	),
               .i_d4p                     (lvds_sync_p	),
               .i_d4n                     (lvds_sync_n	),
                
               .o_cam_clk_288m            (o_cam_clk_288m),
               .o_cam_clk_72m             (o_cam_clk_72m),
               .o_cam_s0                  (o_cam_s0),
               .o_cam_s1                  (o_cam_s1),
               .o_cam_s2                  (o_cam_s2),
               .o_cam_s3                  (o_cam_s3),
               .o_cam_s4                  (o_cam_s4)
        );

 
        lvds_to_cam lvds2cam_crouse(
                .sys_rst_n			(sys_rst_n),
                .lvds_clk			(o_cam_clk_72m),
                .lvds_sync			(o_cam_s4),
                .lvds_d0			(o_cam_s0),
                .lvds_d1			(o_cam_s1),
                .lvds_d2			(o_cam_s2),
                .lvds_d3			(o_cam_s3),
                 
                .lvds_clk_228m			(o_cam_clk_288m   ),//288M
                .cam_data_out			(cam_data_out     ),
                .cam_fs_out			(cam_fs_out       ),
                .cam_hs_out			(cam_hs_out       ),
                .cam_data_vld_out		(cam_data_vld_out ),
                .cam_clk_out			(cam_clk_out)	        
        );



endmodule