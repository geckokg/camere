`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/03/29 11:28:57
// Design Name: 
// Module Name: centroid_algo
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module centroid_algo(
    input i_clk,
    input i_rst,
    input i_frame_valid,
    input i_line_valid,
    input [9:0] i_data_in,
    input [9:0] i_threshold,
    output reg [20:0] o_centroid_X,
    output reg [20:0] o_centroid_Y,
    output reg o_data_valid
    );
reg [9:0] r_data_in;
reg [9:0]r_threshold;
reg r_frame_valid,r2_frame_valid,r3_frame_valid,r4_frame_valid,r5_frame_valid;
reg r_line_valid,r2_line_valid,r3_line_valid,r4_line_valid;
reg [10:0]r_line_cnt;
reg [10:0]r_column_cnt,r2_column_cnt;
reg [10:0]r_delt_data;
wire [21:0] w_mult_column_data,w_mult_line_data;
reg  [32:0]sum_x,sum_y;
reg  [21:0]sum_gray;
reg r_div_en;
wire m0_axis_dout_tvalid,m1_axis_dout_tvalid;
wire[71:0]m0_axis_dout_tdata,m1_axis_dout_tdata;
reg [20:0]r_centroid_X,r_centroid_Y;
reg r_axis_dout_tvalid,r2_axis_dout_tvalid;
//===========================================

always @(posedge i_clk)begin
    r_data_in      <= i_data_in;
    r_frame_valid  <= i_frame_valid;
    r2_frame_valid <= r_frame_valid;
    r3_frame_valid <= r2_frame_valid;
    r4_frame_valid <= r3_frame_valid;
    r5_frame_valid <= r4_frame_valid;
    r_axis_dout_tvalid <= m1_axis_dout_tvalid;
    r2_axis_dout_tvalid <= r_axis_dout_tvalid;
end

always @(posedge i_clk)begin
    r_line_valid  <= i_line_valid;
    r2_line_valid <= r_line_valid;
    r3_line_valid <= r2_line_valid;
    r4_line_valid <= r3_line_valid;
    r_threshold   <= i_threshold;
    r2_column_cnt <= r_column_cnt;
end

always @(posedge i_clk)begin
    if(r_line_valid)begin
        if(r_data_in >= r_threshold)
            r_delt_data <= r_data_in - r_threshold;
        else
           r_delt_data <= 0;     
    end       
    else begin
        r_delt_data <= 0;     
    end
end

always @(posedge i_clk)begin
   if(!r4_frame_valid)
       sum_gray <= 1;
   else if(r2_line_valid)
       sum_gray <= sum_gray + r_delt_data;
   else
       sum_gray <= sum_gray;
end


always @(posedge i_clk)begin
    if(!r_frame_valid)
         r_line_cnt <= 0;
    else if({r_line_valid,r2_line_valid} == 2'b01)   //negeposedge             
         r_line_cnt <= r_line_cnt + 1;
    else
          r_line_cnt <= r_line_cnt;
end

always @(posedge i_clk)begin
    if((!r_line_valid)||(!r_frame_valid))
         r_column_cnt <= 1;
    else if(r_line_valid)                
         r_column_cnt <= r_column_cnt + 1;
    else
         r_column_cnt <= r_column_cnt;
end

always @(posedge i_clk)begin
    if(!r4_frame_valid)begin
        sum_x <= 0;
        sum_y <= 0;
    end
    else if(r4_line_valid)begin
        sum_x <=  sum_x + w_mult_column_data;
        sum_y <=  sum_y + w_mult_line_data;
    end
    else begin
         sum_x <=  sum_x ;
         sum_y <=  sum_y ;
    end
end 

always @(posedge i_clk)begin
    if({r3_frame_valid,r4_frame_valid} == 2'b01)
        r_div_en <= 1'b1;
    else
        r_div_en <= 1'b0;
end

always @(posedge i_clk)begin
    if(m0_axis_dout_tvalid)
        r_centroid_X  <= m0_axis_dout_tdata[44:24];
        //r_centroid_X  <= m0_axis_dout_tdata[42:22];
    else
         r_centroid_X <= r_centroid_X;
end

always @(posedge i_clk)begin
    if(m1_axis_dout_tvalid)
        r_centroid_Y  <= m1_axis_dout_tdata[44:24];
        //r_centroid_Y  <= m1_axis_dout_tdata[42:22];
    else
         r_centroid_Y <= r_centroid_Y;
end

//数据有效持续时间延时
reg [15:0] o_data_valid_cnt;

always @(posedge i_clk)begin
    if(r2_axis_dout_tvalid)begin
        o_centroid_X <= r_centroid_X;
        o_centroid_Y <= r_centroid_Y;
        o_data_valid <= 1'b1;  
        o_data_valid_cnt <= 16'b0;  
    end
    else if(o_data_valid == 1'b1)begin
        if(o_data_valid_cnt > 16'd2000) begin
            o_data_valid <= 1'b0;
            o_data_valid_cnt <= 16'b0;
        end
        else begin
            o_data_valid_cnt <= o_data_valid_cnt + 1'b1;
        end
    end 
    else begin
//        o_centroid_X <= 0;
//        o_centroid_Y <= 0;
        o_centroid_X <= o_centroid_X;
        o_centroid_Y <= o_centroid_Y;
        o_data_valid <= o_data_valid;
        o_data_valid_cnt <= o_data_valid_cnt;
    end

end

mult_coordinate_date u0_mult_coordinate_date (
  .CLK(i_clk),  // input wire CLK
  .A(r2_column_cnt),      // input wire [10 : 0] A
  .B(r_delt_data),      // input wire [10 : 0] B
  .P(w_mult_column_data)      // output wire [21 : 0] P
);

mult_coordinate_date u1_mult_coordinate_date (
  .CLK(i_clk),  // input wire CLK
  .A(r_line_cnt),      // input wire [10 : 0] A
  .B(r_delt_data),      // input wire [10 : 0] B
  .P(w_mult_line_data)      // output wire [21 : 0] P
);

div_centroid u0_div_centroid (
  .aclk(i_clk),                                      // input wire aclk
  .s_axis_divisor_tvalid(r_div_en),    // input wire s_axis_divisor_tvalid
  .s_axis_divisor_tdata(sum_gray),      // input wire [23 : 0] s_axis_divisor_tdata
  .s_axis_dividend_tvalid(r_div_en),  // input wire s_axis_dividend_tvalid
  .s_axis_dividend_tdata({sum_x,10'd0}),    // input wire [47 : 0] s_axis_dividend_tdata
  .m_axis_dout_tvalid(m0_axis_dout_tvalid),          // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata(m0_axis_dout_tdata)            // output wire [71 : 0] m_axis_dout_tdata
);

div_centroid u1_div_centroid (
  .aclk(i_clk),                                      // input wire aclk
  .s_axis_divisor_tvalid(r_div_en),    // input wire s_axis_divisor_tvalid
  .s_axis_divisor_tdata(sum_gray),      // input wire [23 : 0] s_axis_divisor_tdata
  .s_axis_dividend_tvalid(r_div_en),  // input wire s_axis_dividend_tvalid
  .s_axis_dividend_tdata({sum_y,10'd0}),    // input wire [47 : 0] s_axis_dividend_tdata
  .m_axis_dout_tvalid(m1_axis_dout_tvalid),          // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata(m1_axis_dout_tdata)            // output wire [71 : 0] m_axis_dout_tdata
);
endmodule
