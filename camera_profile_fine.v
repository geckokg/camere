`timescale 1ns / 1ps
`include "state_define.vh"

module camera_profile_fine(
	input			sys_clk				,
	input			sys_rst_n			,

	input	[15:0]	data_in				,//改变寄存器的值
	input	[8:0]	addr_in				,//寄存器地址
	input			write_en 			,//写入信号，高电平有效(1)

	input	[8:0]	addr_read			,
	output 	[15:0]	data_read			,
	input 			read_mark			,//高电平有效,高电平至少持续3个周期
	output 			spi_read_mark		,//数据读出时，产生一个上升沿

	output 			spi_sck 			,
	output 			spi_ss_n			,//当读取数据时，可以检测此信号的上升沿，来确定数据是否读出
	output 			spi_mosi			,
	input  			spi_miso			,

	//modify by trh
	input			cam_wr_sel     		,
	input			set_cam_wr_en  		,
	input	[8:0]   set_cam_wr_addr		,
	input	[15:0]  set_cam_wr_data		,
	input           set_cam_wr     		,

	output 			camera_lvds_clk 	,
	output 			camera_reset_n 		,
	output 			camera_vdd_18_en	,
	output 			camera_vdd_33_en	,
	output 			camera_vdd_pix_en 	,

	input 	[2:0]	state_target 		,
	output 	[2:0]	state_now 			,

//	output  [9:0]      cam_init_addr,
//	input   [15:0]     cam_init_data,

	//sdi的x和y轴
	output  reg [15:0]  x_num_start		,
	output  reg [15:0]  x_num_end		,
	output  reg [15:0]  y_num_start		,
	output  reg [15:0]  y_num_end
);

    wire state_end_t;
    assign state_end_t = state_end_1 | state_end_2 | state_end_3 | state_end_4 | state_end_5;
    //状态切换模块
    state_change state_change_u(
		.sys_clk(sys_clk),
		.sys_rst_n(sys_rst_n),
		.state_end(state_end_t),
		.state_target(state_target),
		.state_now(state_now)
	);

    //上电状态
    wire 		camera_lvds_clk1	;
    wire 		camera_reset_n1		;
    wire 		camera_vdd_18_en1	;
    wire 		camera_vdd_33_en1	;
    wire 		camera_vdd_pix_en1	;
    wire 		state_end_1			;
    power_module power_module_u(
		.sys_clk		(sys_clk			),
		.sys_rst_n		(sys_rst_n			),

		.state_now		(state_now			),//当前状态
		.state_target	(state_target		),

		.state_end 		(state_end_1		),//状态完成产生一个上升沿

		.clock			(camera_lvds_clk1	),
		.reset_n 		(camera_reset_n1	),
		.vdd_18_en 		(camera_vdd_18_en1	),
		.vdd_33_en 		(camera_vdd_33_en1	),
		.vdd_pix_en 	(camera_vdd_pix_en1	)
    );

    //低功耗状态
    wire 			state_end_2	;
    wire	[8:0]	addr_1		;
    wire 			spi_en_1	;
    wire 			up_down_1	;
    wire 	[12:0]	clk_cnt		;
    low_power low_power_u(
		.sys_clk		(sys_clk		),
		.sys_rst_n 		(sys_rst_n		),
		.state_now		(state_now		),//当前状态
		.state_target	(state_target	),//目标状态
		.state_end 		(state_end_2	),//状态完成产生一个上升沿
		.spi_ss_n		(spi_ss_n		),//当此信号为高时，SPI空闲，可以写入或者读出数据
		.addr 			(addr_1			),
		.spi_en 		(spi_en_1		),//spi读写使能信号，产生一个高电平，SPI开始读写
		.up_down 		(up_down_1		),//目标状态向前还是向后
		.clk_cnt		(clk_cnt		)
    );

    //从低功耗模式进入掉电状态
    wire 	change_mark;
    assign change_mark 			= ((state_now == `state_low_power) && (up_down_1==1'b0)) ? 1'b1:1'b0;
    assign camera_lvds_clk 		= change_mark ? ((clk_cnt>13'd1010) ? 1'b0:camera_lvds_clk1):camera_lvds_clk1;
    assign camera_reset_n 		= change_mark ? ((clk_cnt>13'd10) ? 1'b0:camera_reset_n1):camera_reset_n1;
    assign camera_vdd_pix_en 	= change_mark ? ((clk_cnt>13'd2010) ? 1'b0:camera_vdd_pix_en1):camera_vdd_pix_en1;
    assign camera_vdd_33_en 	= change_mark ? ((clk_cnt>13'd3010) ? 1'b0:camera_vdd_33_en1):camera_vdd_33_en1;
    assign camera_vdd_18_en 	= change_mark ? ((clk_cnt>13'd4010) ? 1'b0:camera_vdd_18_en1):camera_vdd_18_en1;


    //stadby状态
    wire 			state_end_3	;
    wire 	[8:0]	addr_2		;
    wire 			spi_en_2	;
    wire 			up_down_2	;
    lstadby_state lstadby_state_u(
		.sys_clk		(sys_clk		),
		.sys_rst_n		(sys_rst_n		),
		.state_now		(state_now		),//当前状态
		.state_target	(state_target	),//目标状态
		.state_end 		(state_end_3	),//状态完成产生一个上升沿
		.spi_ss_n 		(spi_ss_n		),//当此信号为高时，SPI空闲，可以写入或者读出数据
		.addr 			(addr_2			),
		.spi_en 		(spi_en_2		),//spi读写使能信号，产生一个高电平，SPI开始读写
		.up_down 		(up_down_2		) //目标状态向前还是向后
    );

    //ldle状态
    wire 			state_end_4	;
    wire 	[8:0]	addr_3		;
    wire 			spi_en_3	;
    wire 			up_down_3	;
    ldle_state ldle_state_u(
		.sys_clk		(sys_clk		),
		.sys_rst_n		(sys_rst_n		),
		.state_now		(state_now		),//当前状态
		.state_target	(state_target	),//目标状态
		.state_end 		(state_end_4	),//状态完成产生一个上升沿
		.spi_ss_n		(spi_ss_n		),//当此信号为高时，SPI空闲，可以写入或者读出数据
		.addr 			(addr_3			),
		.spi_en 		(spi_en_3		),//spi读写使能信号，产生一个高电平，SPI开始读写
		.up_down 		(up_down_3		) //目标状态向前还是向后
    );

    //runing状态
    wire 			state_end_5	;
    wire 	[8:0] 	addr_4		;
    wire 			spi_en_4	;
    wire 			up_down_4	;

    runing_state runing_state_u(
		.sys_clk		(sys_clk		),
		.sys_rst_n		(sys_rst_n		),
		.state_now		(state_now		),//当前状态
		.state_target	(state_target	),//目标状态
		.state_end 		(state_end_5	),//状态完成产生一个上升沿
		.spi_ss_n 		(spi_ss_n		),//当此信号为高时，SPI空闲，可以写入或者读出数据
		.addr 			(addr_4			),
		.spi_en 		(spi_en_4		),//spi读写使能信号，产生一个高电平，SPI开始读写
		.up_down 		(up_down_4		) //目标状态向前还是向后
    );

    //改变寄存器的值并写入,当write_en为高电平时，将改变的值写入RAM,在产生一个下降沿后，将改变后的值写入SPI
    reg 	write_en_temp0	;
    reg 	write_en_temp1	;
    wire 	write_en_neg	;
    assign write_en_neg = write_en_temp1 && (!write_en_temp0);
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            write_en_temp0 = 1'b0;
            write_en_temp1 = 1'b0;
        end else begin
            write_en_temp0 <= write_en;
            write_en_temp1 <= write_en_temp0;
        end
    end

    //写入寄存器延时
	wire spi_en_t;
	assign spi_en_t = spi_en_1 | spi_en_2 | spi_en_3 | spi_en_4;
	reg [19:0]cnt;
	reg cnt_start;
	always @(posedge sys_clk or negedge sys_rst_n) begin
		if(!sys_rst_n) begin
			cnt <= 20'd0;
			cnt_start <= 1'b0;
		end else if(spi_en_t) begin
			cnt_start <= 1'b1;
			cnt <= 20'd0;
		end else if(cnt_start) begin
			if(cnt > 20'd1000_005) begin
				cnt_start <= 1'b0;
				cnt <= 20'd0;
			end else begin
				cnt <= cnt + 1'b1;
				cnt_start <= cnt_start;
			end
		end else begin
			cnt <= cnt;
			cnt_start <= cnt_start;
		end
	end

    //输出和改变寄存器的值
    wire 	[8:0]	addr_t		;
    assign addr_t = addr_1 | addr_in | addr_2 | addr_3 | addr_4;
    wire 			read_en		;
    assign read_en = write_en_neg | read_mark | (cnt > 20'd1000_000);
    wire 			up_down_t	;
    assign up_down_t = up_down_1 | up_down_2 | up_down_3 | up_down_4;
    wire [15:0]data_out;
    ram_data_fine ram_data_fine0(
		.sys_clk	(sys_clk	),
		.sys_rst_n	(sys_rst_n	),
		.addr 		(addr_t		),//输入地址
		.data_in	(data_in	),//输入数据
		.read_en 	(read_en	),//输出数据使能，高电平有效
		.write_en 	(write_en 	),//输入数据使能，高电平有效
		.up_down 	(up_down_t	),
		.data_out	(data_out	) //输出数据
    );
    //输出寄存器的地址
    wire 	[8:0]	reg_addr;
    ram_addr ram_addr_fine0(
		.sys_clk	(sys_clk	),
		.sys_rst_n	(sys_rst_n	),
		.addr 		(addr_t		),//输入地址
		.read_en 	(read_en	),//输入使能，高电平有效
		.reg_addr	(reg_addr	) //输出需要配置的寄存器地址
    );
    
//    assign  cam_init_addr[9:0] = {read_en, addr_t[8:0]};
//    assign  data_out[15:0] = cam_init_data[15:0];
    
    //SPI输出模块
    reg 	[2:0]	spi_en 	;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            spi_en <= 3'b0;
        end else begin
            spi_en <= {spi_en[1:0],read_en};
        end
    end

    wire 			wren 	;
    assign wren = read_mark?1'b0:1'b1;
    wire 	[8:0]	spi_addr;
    assign spi_addr = read_mark?addr_read:reg_addr;

    //直接控制SPI
    wire            cam_wr_en   ;
    wire    [8:0]   cam_wr_addr ;
    wire    [15:0]  cam_wr_data ;
    //AEC的打开区域
//    reg     [15:0]  aec_x       ;
//    reg     [15:0]  aec_y_start ;
//    reg     [15:0]  aec_y_end   ;
    //RIO0的打开区域
    reg     [15:0]  rio0_x      ;
    reg     [15:0]  rio0_y_start;
    reg     [15:0]  rio0_y_end  ;
    
//    reg     [7:0]   aec_x_start;
//    reg     [7:0]   aec_x_end;
    reg     [7:0]   rio0_x_start;
    reg     [7:0]   rio0_x_end;
//    reg     [12:0]  x_num_ll;
    
    // assign cam_wr_sel = 0;
    wire    cam_wr;
    wire    [8:0]   cam_wr_addr1;
    assign cam_wr_en    = cam_wr_sel? set_cam_wr_en     : spi_en[2];
    assign cam_wr_addr1 = cam_wr_sel? set_cam_wr_addr   : spi_addr;
    assign cam_wr_data  = cam_wr_sel? set_cam_wr_data   : data_out;
    assign cam_wr       = cam_wr_sel? 1        : wren;
    assign cam_wr_addr  = cam_wr? cam_wr_addr1:addr_read;

    //读取SPI输出的AEC信息
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
//            aec_x [15:0] <= 0;  
//            aec_y_start [15:0] <= 0;    
//            aec_y_end [15:0] <= 0;
//            rio0_x[15:0] <= 0;
//            rio0_y_start[15:0] <= 0;
//            rio0_y_end[15:0] <= 0;
        end else if(cam_wr_en) begin
            case(cam_wr_addr1)
//                9'd253 : aec_x          [15:0]  <=  cam_wr_data;
//                9'd254 : aec_y_start    [15:0]  <=  cam_wr_data;
//                9'd255 : aec_y_end      [15:0]  <=  cam_wr_data;
                9'd256 : rio0_x         [15:0]  <=  cam_wr_data;
                9'd257 : rio0_y_start   [15:0]  <=  cam_wr_data;
                9'd258 : rio0_y_end     [15:0]  <=  cam_wr_data;
                default: begin
//                    aec_x       [15:0]  <=  aec_x       [15:0]  ;
//                    aec_y_start [15:0]  <=  aec_y_start [15:0]  ;
//                    aec_y_end   [15:0]  <=  aec_y_end   [15:0]  ;
                    rio0_x      [15:0]  <=  rio0_x      [15:0]  ;
                    rio0_y_start[15:0]  <=  rio0_y_start[15:0]  ;
                    rio0_y_end  [15:0]  <=  rio0_y_end  [15:0]  ;
                end
            endcase
        end else begin
//            aec_x       [15:0]  <=  aec_x       [15:0]  ;
//            aec_y_start [15:0]  <=  aec_y_start [15:0]  ;
//            aec_y_end   [15:0]  <=  aec_y_end   [15:0]  ;
            rio0_x      [15:0]  <=  rio0_x      [15:0]  ;
            rio0_y_start[15:0]  <=  rio0_y_start[15:0]  ;
            rio0_y_end  [15:0]  <=  rio0_y_end  [15:0]  ;
        end
    end

    always@(*)begin
//        aec_x_start[7:0] <= aec_x[7:0];
//        aec_x_end[7:0] <= aec_x[15:8];
        rio0_x_start[7:0] <= rio0_x[7:0];
        rio0_x_end[7:0] <= rio0_x[15:8];
    end

//    always@(posedge sys_clk or negedge sys_rst_n)begin
//        if(!sys_rst_n)begin
//            x_num_ll <= 13'd0;
//        end else if(aec_x_end > aec_x_start)begin
////            x_num_ll[12:0] <= aec_x_end[7:0] - aec_x_start[7:0] - 1;
//            x_num_ll[12:0] <= rio0_x_end[7:0] - rio0_x_start[7:0] - 1;
//        end
//    end

//    always @(posedge sys_clk or negedge sys_rst_n) begin
//        if(!sys_rst_n) begin
//            x_num_start <= 16'd0;
//            x_num_end <= 16'd0;
//            y_num_start <= 16'd0;
//            y_num_end <= 16'd0;
//        end else begin
//            y_num_start[15:0] <= rio0_y_end[15:0] - rio0_y_start[15:0] + 1;
//            x_num <= {x_num_ll,3'b000};
//        end
//    end
	always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            x_num_start <= 16'd0;
            x_num_end <= 16'd0;
            y_num_start <= 16'd0;
            y_num_end <= 16'd0;
        end else begin
            y_num_start[15:0] <= rio0_y_start[15:0];
            y_num_end[15:0] <= rio0_y_end[15:0] + 1;
            x_num_start[15:0] <= {rio0_x_start,3'b000};
            x_num_end[15:0] <= {rio0_x_end - 1,3'b000};
        end
    end

    spi_module spi_module_u(
		.sys_clk		(sys_clk		),
		.sys_rst_n		(sys_rst_n		),
		.spi_en 		(cam_wr_en 		),//SPI读写开始信号,上升沿开始读写
		.reg_addr 		(cam_wr_addr 	),
		.reg_data_i		(cam_wr_data 	),
		.spi_read_mark	(spi_read_mark 	),
		.wren 			(cam_wr 		),//读写控制信号，低读,高写
		.reg_data_o 	(data_read 		),

		.spi_sck		(spi_sck 		),
		.spi_ss_n		(spi_ss_n 		),
		.spi_mosi		(spi_mosi		),
		.spi_miso		(spi_miso		)
    );

/*
ila_cam ila_cam (
	.clk 		(sys_clk		), // input wire clk
	.probe0		(data_read		), // input wire [15:0]  probe0  
	.probe1		(x_num_end		), // input wire [15:0]  probe1 
	.probe2		(y_num_start)	, // input wire [15:0]  probe2 
	.probe3		(y_num_end		) // input wire [15:0]  probe35
);
*/

    


endmodule
