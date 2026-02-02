//////////////////////////////////////////////////////////////////////////////


// TRH
//////////////////////////////////////////////////////////////////////////////

`timescale 1ps/1ps

module rx_clkgen_1to8 # (
      parameter real    CLKIN_PERIOD = 3.472,        // Clock period (ns) of input clock on clkin_p
      parameter real    REF_FREQ     = 300.0,        // Reference clock frequency for idelay control
      parameter         DIFF_TERM    = "FALSE",      // Enable internal LVDS termination
      parameter         USE_PLL      = "FALSE",      // Selects either PLL or MMCM for clocking
      parameter         CLK_PATTERN  = 7'b1100011,   // Clock pattern for alignment
      parameter         SIM_DEVICE   = "ULTRASCALE_PLUS"  // Set for the family <ULTRASCALE | ULTRASCALE_PLUS>
   )
   (
      input             clkin_p,              // Clock input LVDS P-side
      input             clkin_n,              // Clock input LVDS N-side
      input             reset,                // Asynchronous interface reset
      input             idelay_rdy,           // Asyncrhonous IDELAYCRL ready
      //
      output            rx_clkdiv2,           // RX clock div2 output
      output            rx_clkdiv8,           // RX clock div8 output
      output            cmt_locked,           // PLL/MMCM locked output
      output     [4:0]  rx_wr_addr,           // RX write_address output
      output reg [8:0]  rx_cntval,            // RX input delay count value output
      output reg        rx_dlyload,           // RX input delay load output
      output            rx_reset,             // RX reset output
      output reg        rx_ready,             // RX ready output
      //
      output            px_clk,               // Pixel clock output
      output     [4:0]  px_rd_addr,           // Pixel read address output
      output reg [2:0]  px_rd_seq,            // Pixel read sequence output
      output reg        px_ready              // Pixel data ready output
   );

//
// Set VCO multiplier for PLL/MMCM 
//  2  - if clock_period is greater than 600 MHz/8
//  1  - if clock period is <= 600 MHz/8 
//
localparam VCO_MULTIPLIER = (CLKIN_PERIOD >11.666) ? 2 : 1 ;
localparam DELAY_VALUE    = ((CLKIN_PERIOD*1000)/8 <= 1250.0) ? (CLKIN_PERIOD*1000)/8 : 1250.0;


wire       clkin_p_i;
wire       clkin_n_i;
wire       clkin_p_d;
wire       clkin_n_d;
wire       px_pllmmcm;
wire       rx_pllmmcm_div2;

wire       locked_and_idlyrdy;
reg  [3:0] rx_reset_sync;
reg  [3:0] px_reset_sync;
wire       px_reset;

reg        Mstr_Load;
reg        Mstr_IdlyRst;
reg  [8:0] Mstr_CntVal_In;
wire [8:0] Mstr_CntVal_Out;
wire [7:0] Mstr_Data;
reg        Slve_Load;
reg  [8:0] Slve_CntVal_In;
wire [7:0] Slve_Data;
wire [7:0] Slve_Data_inv;
reg        Slve_Less;

reg  [8:0] BitTime_Val;
reg  [5:0] rx_state;
reg  [7:0] Delay_Change;
reg  [4:0] pd_count;
reg        pd_ovflw_up;
reg        pd_ovflw_down;
wire       PhaseDet_Inc;
wire       PhaseDet_Dec;
reg        MstrCnt_GE_BTval;
reg        MstrCnt_LE_Seven;
reg        MstrCnt_GE_HalfBT;
reg  [7:0] Update_Seq;

reg  [4:0] rx_wr_count;
reg  [7:0] rx_wr_data;

reg  [3:0] px_rx_ready_sync;
wire       px_rx_ready;
reg  [4:0] px_rd_count;
wire [7:0] px_rd_curr;
reg  [7:1] px_rd_last;
reg  [6:0] px_data;
reg  [2:0] px_state;
reg  [2:0] px_correct;
reg        px_rd_enable;
wire [3:0] px_rd_addr_int;
reg        px_ready_int;

//
// Clock input
//
IBUFGDS_DIFF_OUT # ( 
      .DIFF_TERM        (DIFF_TERM)
   )
   iob_clk_in (
      .I                (clkin_p),
      .IB               (clkin_n),
      .O                (clkin_p_O),
      .OB               (clkin_n_i)
   );

 BUFG BUFG_inst (
      .O(clkin_p_i), // 1-bit output: Clock output.
      .I(clkin_p_O)  // 1-bit input: Clock input.
   );
//
// Instantitate a PLL or a MMCM

generate
if (USE_PLL == "FALSE") begin    // use an MMCM
   MMCME3_BASE # (
         .CLKIN1_PERIOD      (CLKIN_PERIOD),
         .BANDWIDTH          ("OPTIMIZED"),
         .CLKFBOUT_MULT_F    (4*VCO_MULTIPLIER),
         .CLKFBOUT_PHASE     (0.0),
         .CLKOUT0_DIVIDE_F   (4*VCO_MULTIPLIER),
         .CLKOUT0_DUTY_CYCLE (0.5),
         .CLKOUT0_PHASE      (0.0),
         .DIVCLK_DIVIDE      (1),
         .REF_JITTER1        (0.100)
      )
      rx_mmcm_adv_inst (
         .CLKFBOUT       (px_pllmmcm),
         .CLKFBOUTB      (),
         .CLKOUT0        (rx_pllmmcm_div2),
         .CLKOUT0B       (),
         .CLKOUT1        (),
         .CLKOUT1B       (),
         .CLKOUT2        (),
         .CLKOUT2B       (),
         .CLKOUT3        (),
         .CLKOUT3B       (),
         .CLKOUT4        (),
         .CLKOUT5        (),
         .CLKOUT6        (),
         .LOCKED         (cmt_locked),
         .CLKFBIN        (px_clk),
         .CLKIN1         (clkin_p_i),
         .PWRDWN         (1'b0),
         .RST            (reset)
     );
   end
   else begin           // Use a PLL
   PLLE3_BASE # (
         .CLKIN_PERIOD       (CLKIN_PERIOD),
         .CLKFBOUT_MULT      (8*VCO_MULTIPLIER),
         .CLKFBOUT_PHASE     (0.0),
         .CLKOUT0_DIVIDE     (8*VCO_MULTIPLIER),
         .CLKOUT0_DUTY_CYCLE (0.5),
         .REF_JITTER         (0.100),
         .DIVCLK_DIVIDE      (1)
      )
      rx_plle2_adv_inst (
          .CLKFBOUT       (px_pllmmcm),
          .CLKOUT0        (rx_pllmmcm_div2),
          .CLKOUT0B       (),
          .CLKOUT1        (),
          .CLKOUT1B       (),
          .CLKOUTPHY      (),
          .LOCKED         (cmt_locked),
          .CLKFBIN        (px_clk),
          .CLKIN          (clkin_p_i),
          .CLKOUTPHYEN    (1'b0),
          .PWRDWN         (1'b0),
          .RST            (reset)
      );
   end
endgenerate
//assign rx_pllmmcm_div2 = clkin_p_i;
//assign cmt_locked = 1'b1;
//
// Global Clock Buffers
//
BUFG  bg_px     (.I(px_pllmmcm),      .O(px_clk)) ;
BUFG  bg_rxdiv2 (.I(rx_pllmmcm_div2), .O(rx_clkdiv2)) ;
BUFGCE_DIV  # (
       .BUFGCE_DIVIDE(4)
     )
     bg_rxdiv8 (
       .I(rx_pllmmcm_div2),
       .CLR(!cmt_locked),
       .CE(1'b1),
       .O(rx_clkdiv8)
      );

//
// Synchronize locked to rx_clkdiv8




endmodule
