`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: trh
// 
// 
//////////////////////////////////////////////////////////////////////////////////


module cam_sdi(

	//CAMa IN
    input [7:0]  		   cam_data_in			,
    input       		   cam_fs_in			,
    input      			   cam_hs_in			,
    input     			   cam_data_vld_in		,
    input              cam_clk_in			,

    // //CAMb IN
    // input [7:0]  		cam_data_in1		,
    // input       		cam_fs_in1			,
    // input      			cam_hs_in1			,
    // input     			cam_data_vld_in1	,
    // input              	cam_clk_in1			,
    
    // input				cam_change			,

	  input 				      sdi_clk				,
	  input               sys_rst_n			,
	  input               source_sel      	,
		
    output 				      SDI_VSYNC       	,
    output 				      SDI_HSYNC       	,
    output 				      SDI_F_DE        	,
 	  output    [19:0]    SDI_D 				,   

 	//改变sdi打开的窗口
 	  input	[15:0]		   x_num_start			,
 	  input	[15:0]		   x_num_end			,
	  input	[15:0]		   y_num_start         ,
	  input	[15:0]		   y_num_end
);

	// assign cam_change = 1'b1;
	// assign cam_data_out_all 	= cam_change ? cam_data_in:cam_data_in1;
    // assign cam_fs_out_all		= cam_change ? cam_fs_in:cam_fs_in1;
    // assign cam_hs_out_all 		= cam_change ? cam_hs_in:cam_hs_in1;
    // assign cam_data_vld_out_all	= cam_change ? cam_data_vld_in:cam_data_vld_in1;
    // assign cam_clk_out_all		= cam_change ? cam_clk_in:cam_clk_in1;
//wire    [15:0]  x_num_  ;
//wire    [15:0]  y_num_vio;
//wire            xy_ch;
//wire    [15:0]  x_num_1;
//wire    [15:0]  y_num_1;
//vio_xy vio_xy (
//  .clk(sdi_clk),                // input wire clk
//  .probe_out0(x_num_vio),  // output wire [15 : 0] probe_out0
//  .probe_out1(y_num_vio),  // output wire [15 : 0] probe_out1
//  .probe_out2(xy_ch)  // output wire [0 : 0] probe_out2
//);

//assign  x_num_1 = xy_ch? x_num_vio:x_num;
//assign  y_num_1 = xy_ch? y_num_vio:y_num;

  reg         cam_fs_in_d1,cam_hs_in_d1;
  always@(posedge cam_clk_in or negedge sys_rst_n)begin
	  if(!sys_rst_n) begin
	      cam_fs_in_d1 				<= 1'b0 ;
	  end else begin
	  		cam_fs_in_d1 				<= cam_fs_in  			;
	  end
	end  
//相机接收信号写入RAM    
reg  				cam_wr_en		;
reg  				wr_pp_flag	;
reg  [18:0] cam_wr_addr	;   
reg  [7:0]  cam_wr_data	;
always@(posedge cam_clk_in or negedge sys_rst_n)begin
  if(!sys_rst_n) begin
      cam_wr_addr <= 16'd0 ;
      cam_wr_en   <= 1'b0  ;
      wr_pp_flag  <= 1'd0  ;
      cam_wr_data <= 7'd0  ;
  end
  else if( cam_fs_in_d1 == 1'b0 &&  cam_fs_in == 1'b1 && rd_pp_flag == 1'b1 )begin //帧开始信号
      wr_pp_flag   <= 1'b0  ;
      cam_wr_en    <= 1'b1  ;
      cam_wr_addr  <=  'h0  ;
      cam_wr_data  <= 8'd0  ;      
  end
  else if( cam_fs_in_d1 == 1'b0 &&  cam_fs_in == 1'b1 && rd_pp_flag == 1'b0 )begin //帧开始信号
      wr_pp_flag   <= 1'b1  ;
      cam_wr_en    <= 1'b1  ;
      cam_wr_addr  <=  'h0  ;
      cam_wr_data  <= 8'd0  ;      
  end
  else if((cam_wr_en ==  1'b1) && (cam_data_vld_in == 1'b1)) begin   
//      wr_pp_flag   <= 1'b0  ;
      cam_wr_en    <= 1'b1  ;
      cam_wr_addr  <= cam_wr_addr +  1  ;
      cam_wr_data  <= cam_data_in ; 
  end
  else if(cam_fs_in_d1 == 1'b1 &&  cam_fs_in == 1'b0 ) begin //帧结束信号
      wr_pp_flag   <= !wr_pp_flag  ;
      cam_wr_en    <= 1'b0  ;
      cam_wr_addr  <=  'h0  ;
      cam_wr_data  <= 7'd0  ;
  end
  else begin
      wr_pp_flag   <=  wr_pp_flag  ;
      cam_wr_en    <= cam_wr_en  ;
      cam_wr_addr  <= cam_wr_addr  ;
      cam_wr_data  <= 7'd0 ;
  end
end
    
wire [18:0]    ram_out_addr;
wire [ 7:0]    ram_out_data,ram_data_outa,ram_data_outb;
 blk_mem_gen_0 blk_mem_gen_1_pp0 (
      .clka						(cam_clk_in				),    // input wire clka
      .wea						(cam_wr_en				),      // input wire [0 : 0] wea
      .addra					(cam_wr_addr			),  // input wire [18 : 0] addra
      .dina						(cam_wr_data			),    // input wire [7 : 0] dina
      
      .clkb						(sdi_clk     			),    // input wire clkb
      .enb						(1'b1           	),      // input wire [0 : 0] web
      .addrb					(ram_out_addr			),  // input wire [18 : 0] addrb
      .doutb					(ram_data_outa			)  // output wire [7 : 0] doutb
  );    
    
/*blk_mem_gen_0 blk_mem_gen_1_pp1 (
      .clka						(cam_clk_in				),    // input wire clka
      .wea						(cam_wr_en&(wr_pp_flag == 1'b1)				),      // input wire [0 : 0] wea
      .addra					(cam_wr_addr			),  // input wire [15 : 0] addra
      .dina						(cam_wr_data			),    // input wire [63 : 0] dina
      
      .clkb						(sdi_clk     			),    // input wire clkb
      .enb						(1'b1           	),      // input wire [0 : 0] web
      .addrb					(ram_out_addr			),  // input wire [15 : 0] addrb
      .doutb					(ram_data_outb		)  // output wire [63 : 0] doutb
  );        */

assign ram_out_data = ram_data_outa; ///rd_pp_flag ? ram_data_outb : ram_data_outa;


  	image_seq_gen image_seq_gen(
	 	.clk			(sdi_clk),
	 	.reset			(!sys_rst_n),
	 
	 	.init_done		(sys_rst_n),
	 	.sync_en		(1'b0),
	 	.vd_in			(1'b0),
	  .source_sel		(source_sel),
	    
	  .ram_out_addr	(ram_out_addr),  
 		.ram_out_data	(ram_out_data), 
		.rd_pp_flag     (rd_pp_flag  ),
	    
	 	.vsync		(SDI_VSYNC),
	 	.hsync		(SDI_HSYNC), 
	 	.de				(SDI_F_DE),
	 	.data			({SDI_D[9:0],SDI_D[19:10]}),

//		.x_num			(x_num),
//		.y_num			(y_num)
 	//改变sdi打开的窗口
 	    .x_num_start     ( x_num_start  ),
 	    .x_num_end       ( x_num_end    ),
	    .y_num_start     ( y_num_start ),
	    .y_num_end       ( y_num_end)
	);  

  // ila_3 ila_3 (
  //   .clk					(cam_clk_in),
  //   .probe0       (cam_data_in			),
  //   .probe1       (cam_fs_in				),
  //   .probe2       (cam_hs_in				),
  //   .probe3       (cam_data_vld_in	),
  //   .probe4       (rd_pp_flag			),
  //   .probe5       ( cam_wr_addr		),
  //   .probe6       ( cam_wr_en  		),
  //   .probe7       ( wr_pp_flag 		),
  //   .probe8       ( cam_wr_data		),
  //   .probe9       (	ram_out_addr	),
  //   .probe10      (	ram_out_data	)
   
  // );

endmodule
