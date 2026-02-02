// --------------------------------------------------------------------
//cam lvds 顶层文件，包括时钟处理模块
// --------------------------------------------------------------------
`timescale 1ns / 1ps

module cam_lvds_top (
        input                           i_clk,                          //25MHz时钟输入
        
        input                           i_rst_n,
		input                           clk_300m,
        input                           state_stable,
        input                           i_lclk1_p_1,                    //一对576m时钟输入信号
        input                           i_lclk1_n_1,
                
        //第1芯片，第1路输入
        input                           i_d0n,                       //对输入端口信号定义，每对输入信号是1bit
        input                           i_d0p,
        input                           i_d1n,
        input                           i_d1p,
        input                           i_d2n,
        input                           i_d2p,
        input                           i_d3n,
        input                           i_d3p,
        input                           i_d4n,
        input                           i_d4p,
        input              			    idelay_rdy,
        output              			o_cam_clk_288m,
        output 							o_cam_clk_72m,
        output [7:0]                    o_cam_s0,
        output [7:0]                    o_cam_s1,
        output [7:0]                    o_cam_s2,
        output [7:0]                    o_cam_s3,
        output [7:0]                    o_cam_s4
);
// --------------------------------------------------------------------
assign   o_cam_clk_288m = w_cam_bitclk;

// --------------------------------------------------------------------
        wire							i_rst_n;
        
        wire                            w_cam_bitclk;
        wire                            w_cam_divclk;
        wire                            w_delay_clk;  
        wire                            w_clk_locked;
        
        wire                            w_sync_reset_n;
        
        wire							w_cam_ready;
        
        wire [7:0]						w_cam_s0;
        wire [7:0]						w_cam_s1;
        wire [7:0]						w_cam_s2;
        wire [7:0]						w_cam_s3;
        wire [7:0]						w_cam_s4;

        
 // --------------------------------------------------------------------                     
       assign  o_cam_s0 = w_cam_s0;
       assign  o_cam_s1 = w_cam_s1;
       assign  o_cam_s2 = w_cam_s2;
       assign  o_cam_s3 = w_cam_s3;
       assign  o_cam_s4 = w_cam_s4;
// IDELAYCTRL # (
//       .SIM_DEVICE("ULTRASCALE")  //Set the device version for simulation functionality (ULTRASCALE)
//    )
//     IDELAYCTRL(
//       .RDY(idelay_rdy),       // 1-bit output: Ready output
//       .REFCLK(clk_300m), // 1-bit input: Reference clock input
//       .RST(!state_stable)        //1-bit input: Active-High reset input. Asynchronous assert, synchronous deassert to

//    );
// --------------------------------------------------------------------
  // Clock input 

//
// Clock Input and Generation
//
    rx_clkgen_1to8 # (
          .CLKIN_PERIOD (3.472),      // Clock period (ns) of input clock on clkin_p
          .REF_FREQ     (300),          // Reference clock frequency for idelay control
          .DIFF_TERM    ("FALSE"),         // Enable internal differential termination
          .CLK_PATTERN  (7'b1100011),       // Expected clock pattern
          .USE_PLL      ("FALSE"),           // Enable PLL use rather than MMCM
          .SIM_DEVICE   ("ULTRASCALE")  // Set for the family <ULTRASCALE | ULTRASCALE_PLUS>
       )
       rxc_gen_fine
       (
          .clkin_p   (i_lclk1_p_1),      // Input from LVDS clock receiver pin
          .clkin_n   (i_lclk1_n_1),      // Input from LVDS clock receiver pin
          .reset     (!i_rst_n),        // Reset 
          .rx_clkdiv2(w_cam_bitclk),   // RX clock div2 output
          .rx_clkdiv8(w_cam_divclk),   // RX clock div8 output
          .idelay_rdy(idelay_rdy),   // Idelay control ready
          .cmt_locked(cmt_locked)
    );
 
// --------------------------------------------------------------------      

// --------------------------------------------------------------------
        assign          o_cam_clk_72m   = w_cam_divclk;
        assign          o_clk_locked    = w_clk_locked;
// --------------------------------------------------------------------
cam_lvds_interface U_cam_lvds_interface_fine(
				.i_rst_n               			(i_rst_n      	),
				.idelay_rdy                     (idelay_rdy),                       	 
				.i_bitclk                       (w_cam_bitclk 	),
				.i_divclk                       (w_cam_divclk 	),
				
                .i_delay_clk                    (w_delay_clk    ),
				.i_clk_locked                   (w_clk_locked 	),
				.i_sync_reset                   (!i_rst_n	    ),
				                                              	 
				.i_d0n                          (i_d0n        	),
				.i_d0p                          (i_d0p        	),
				.i_d1n                          (i_d1n        	),
				.i_d1p                          (i_d1p        	),
				.i_d2n                          (i_d2n        	),
				.i_d2p                          (i_d2p        	),
				.i_d3n                          (i_d3n        	),
				.i_d3p                          (i_d3p        	),
				.i_d4n                          (i_d4n        	),
				.i_d4p                          (i_d4p        	),
				                                              	 			
				                                              	 
				.o_cam_s0                       (w_cam_s0     	),
				.o_cam_s1                       (w_cam_s1     	),
				.o_cam_s2                       (w_cam_s2     	),
				.o_cam_s3                       (w_cam_s3     	),
				.o_cam_s4                       (w_cam_s4     	)
								
);
/*
 ila_1 ila_1(
				.clk								(w_cam_divclk			),
				.probe0							(i_rst_n           ),
				.probe1							(w_cam_s4 ),
				.probe2							(w_cam_s0   ),
				.probe3							(w_cam_s1   ),
				.probe4							(w_cam_s2   ),
				.probe5							(w_cam_s3     ),
				.probe6							(r_rst_n),
				.probe7							(i_rst_n			),
				.probe8							(i_rst_n 			)
		);
*/

endmodule
