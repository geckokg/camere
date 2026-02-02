`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
//
// 
//////////////////////////////////////////////////////////////////////////////////


module i_deserializer(
 				input                           datain_p,
        input                           datain_n,
        input                           rxioclk,
        input	[8:0]											w_delay_cnt,

        input                           reset,                          // reset line
        input                           gclk,                           // Global clock 一个数据传输开始时刻时钟（DivClk）
        output [7:0]                    data_out
);

//----------------------------------------------------------------------------
//Define some internal signals

        wire [7:0]                      mdataout;
        wire                            get_datain;
        wire                            Dlyget_datain_m;

//----------------------------------------------------------------------------
        IBUFGDS #(
                .DIFF_TERM("TRUE"),             // Differential Termination
                .IBUF_LOW_PWR("TRUE"),          // Low power="TRUE", Highest performance="FALSE"
                .IOSTANDARD("LVDS")          // Specify the input I/O standard
        )IBUFGDS_Data(
                .I(datain_p),
                .IB(datain_n),
                .O(get_datain));

//----------------------------------------------------------------------------


	 IDELAYE3 #(
	      .CASCADE("NONE"),               // Cascade setting (MASTER, NONE, SLAVE_END, SLAVE_MIDDLE)
	      .DELAY_FORMAT("TIME"),          // Units of the DELAY_VALUE (COUNT, TIME)
	      .DELAY_SRC("IDATAIN"),          // Delay input (DATAIN, IDATAIN)
	      .DELAY_TYPE("VAR_LOAD"),           // Set the type of tap delay line (FIXED, VARIABLE, VAR_LOAD)
	      .DELAY_VALUE(0),                // Input delay value setting  0
	      .IS_CLK_INVERTED(1'b0),         // Optional inversion for CLK
	      .IS_RST_INVERTED(1'b0),         // Optional inversion for RST
	      .REFCLK_FREQUENCY(300.0),       // IDELAYCTRL clock input frequency in MHz (200.0-800.0)(200)
	      .SIM_DEVICE("ULTRASCALE_PLUS"), // Set the device version for simulation functionality (ULTRASCALE,
	                                      // ULTRASCALE_PLUS, ULTRASCALE_PLUS_ES1, ULTRASCALE_PLUS_ES2)
	      .UPDATE_MODE("ASYNC")           // Determines when updates to the delay will take effect (ASYNC, MANUAL,
	                                      // SYNC)
	   )
	   IDELAYE3_inst (
	      .CASC_OUT(),       // 1-bit output: Cascade delay output to ODELAY input cascade
	      .CNTVALUEOUT(), // 9-bit output: Counter value output
	      .DATAOUT(Dlyget_datain_m),         // 1-bit output: Delayed data output
	      .CASC_IN(1'b0),         // 1-bit input: Cascade delay input from slave ODELAY CASCADE_OUT
	      .CASC_RETURN(1'b0), // 1-bit input: Cascade delay returning from slave ODELAY DATAOUT
	      .CE(1'b0),                   // 1-bit input: Active-High enable increment/decrement input
	      .CLK(gclk),                 // 1-bit input: Clock input			(gclk)
	      .CNTVALUEIN(w_delay_cnt),   // 9-bit input: Counter value input
	      .DATAIN(1'b0),           // 1-bit input: Data input from the logic	1'b0
	      .EN_VTC(1'b1),           // 1-bit input: Keep delay constant over VT
	      .IDATAIN(get_datain),         // 1-bit input: Data input from the IOBUF   get_datain
	      .INC(1'b0),                 // 1-bit input: Increment / Decrement tap delay input
	      .LOAD(1'b0),               // 1-bit input: Load DELAY_VALUE input (1'b1)
	      .RST(1'b0)            // 1-bit input: Asynchronous Reset to the DELAY_VALUE  1'b0

	      );

//----------------------------------------------------------------------------

	ISERDESE3 #(
	      .DATA_WIDTH(8),                 // Parallel data width (4,8)
	      .FIFO_ENABLE("FALSE"),          // Enables the use of the FIFO
	      .FIFO_SYNC_MODE("FALSE"),       // Always set to FALSE. TRUE is reserved for later use.
	      .IS_CLK_B_INVERTED(1'b0),       // Optional inversion for CLK_B
	      .IS_CLK_INVERTED(1'b0),         // Optional inversion for CLK
	      .IS_RST_INVERTED(1'b0),         // Optional inversion for RST
	      .SIM_DEVICE("ULTRASCALE_PLUS")  // Set the device version for simulation functionality (ULTRASCALE,
	                                      // ULTRASCALE_PLUS, ULTRASCALE_PLUS_ES1, ULTRASCALE_PLUS_ES2)
	   )
	   ISERDESE3_inst (
	      .FIFO_EMPTY(),           // 1-bit output: FIFO empty flag
	      .INTERNAL_DIVCLK(), // 1-bit output: Internally divided down clock used when FIFO is
	                                         // disabled (do not connect)
	
	      .Q(mdataout),                             // 8-bit registered output
	      .CLK(rxioclk),                         // 1-bit input: High-speed clock
	      .CLKDIV(gclk),                   // 1-bit input: Divided Clock
	      .CLK_B(~ rxioclk),                     // 1-bit input: Inversion of High-speed clock CLK
	      .D(Dlyget_datain_m),                             // 1-bit input: Serial Data Input
	      .FIFO_RD_CLK(1'b0),         // 1-bit input: FIFO read clock
	      .FIFO_RD_EN(1'b0),           // 1-bit input: Enables reading the FIFO when asserted
	      .RST(reset)                          // 1-bit input: Asynchronous Reset
	   );


//----------------------------------------------------------------------------
        assign data_out       = {mdataout[0],mdataout[1] ,mdataout[2] ,mdataout[3] ,mdataout[4] ,mdataout[5] ,mdataout[6],mdataout[7]} ;
//----------------------------------------------------------------------------
endmodule

