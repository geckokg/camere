`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: trh
// 
//////////////////////////////////////////////////////////////////////////////////
`include "top_define.v"

module image_seq_gen
(
 input						clk,
 input						reset,
  
 input						init_done,
 input						sync_en,
 input						vd_in,
 input						source_sel,
 
 output reg [18:0]   		ram_out_addr,  
 input      [ 7:0]   		ram_out_data, 
 output reg    				rd_pp_flag,

 output reg                 vsync,
 output reg                 hsync,
 output reg                 de,
 output reg [19:0]          data,

// input   [15:0]			x_num,
// input	 [15:0]			y_num
 	//改变sdi打开的窗口
 	input	[15:0]		x_num_start,
 	input	[15:0]		x_num_end,
	input	[15:0]		y_num_start,
	input	[15:0]		y_num_end
);

reg [2:0]  current_state;
reg [2:0]  next_state;
reg [15:0] pix_cnt;
reg [15:0] line_cnt; 
reg        pix_cnt_en;
reg        line_temp;
reg        line_temp_d0;
reg        line_temp_d1;
reg        line_temp_d2;
reg        line_temp_d3;
reg        line_temp_d4;
reg        field_temp; 

reg        vd_reg0;  
reg        vd_reg1;
reg        vd_reg2;
reg        vd_reg3;
reg        vd_reg4;
reg        vd_pos;

  localparam      state_reset   =   3'b001,
                  state_hd      =   3'b010;

  always@(posedge clk)
    begin
      vd_reg0   <=  vd_in;
      vd_reg1   <=  vd_reg0;
      vd_reg2   <=  vd_reg1;
      vd_reg3   <=  vd_reg2;
      vd_reg4   <=  vd_reg3;
    end

  always@(posedge clk or posedge reset)
    if(reset)
      current_state <= state_reset;
    else
      current_state <= next_state;
      
  always@( * )
    case(current_state)
      state_reset:
        begin
          if ((init_done) && (((sync_en)&&(!vd_reg3)&&(vd_reg4)) || (!sync_en)))
            next_state = state_hd;
          else
            next_state = state_reset;
        end
      state_hd:
        begin
          if((pix_cnt == `PIX_ALL_NUM) && (line_cnt == `LINE_ALL_NUM)) 
            next_state = state_reset;
          else 
            next_state = state_hd;
        end
      default:next_state = state_reset;
    endcase
  
  always@(posedge clk or posedge reset)
    if(reset)
      pix_cnt <= 16'd1;
    else
      case(next_state)
        state_hd:
          begin 
            if(pix_cnt == `PIX_ALL_NUM) 
              pix_cnt <= 16'd1;
            else
              pix_cnt <= pix_cnt + 16'd1; 
          end     
        default: pix_cnt <= 16'd1;
      endcase 
    
//�м���    
always@(posedge clk or posedge reset)
    if(reset)
      line_cnt <= 16'd1;
    else
      case(next_state)
        state_hd: 
          begin
            if(pix_cnt == `PIX_ALL_NUM)
              line_cnt <= line_cnt + 16'd1; 
            else
              line_cnt <= line_cnt;
          end
        default:  line_cnt <= 16'd1;
      endcase

  always@(posedge clk or posedge reset)  
    if(reset)
      hsync <= 1'd0;
    else if ((pix_cnt >= `LINE_XHS_START_NUM) && (pix_cnt < `LINE_XHS_END_NUM)) 
      hsync <= 1'd1;
    else
      hsync <= 1'd0;
    
  always@(posedge clk or posedge reset) 
    if(reset)
      vsync <= 1'd0;
    else if ((line_cnt == `LINE_ALL_NUM)&&(pix_cnt == `PIX_ALL_NUM ) )
      vsync <= 1'h1;
    else if( (line_cnt == `LINE_XVS_END_NUM  )&&(pix_cnt == `PIX_ALL_NUM  ))
      vsync <= 1'h0;  
		else
			vsync <= vsync;
//			wire [9:0] cr,cb;
always@(posedge clk or posedge reset)begin
	if(reset)begin
		de <= 1'b0;
		data <= 20'hfffff;
		rd_pp_flag <= 1'b1;
		ram_out_addr <= 'h1;
	end else begin
		if((pix_cnt >= `PIX_VLD_START_NUM) &&(pix_cnt <  `PIX_VLD_START_NUM +`PIX_VLD_NUM ) && (line_cnt >= `LINE_VLD_START_NUM) && (line_cnt < `LINE_VLD_START_NUM + `LINE_VLD_NUM))
		begin
			de <= 1'b1;			
			if(source_sel) begin
				if(pix_cnt[8] == line_cnt[8] )
					data <= {10'h200,10'h3ff};
				else
					data <= {10'h200,10'h000};
			end
			else begin
				if((pix_cnt >= `PIX_VLD_START_NUM +895+x_num_start) &&(pix_cnt < `PIX_VLD_START_NUM + 895 + x_num_end) && (line_cnt >= `LINE_VLD_START_NUM + 476+y_num_start) && (line_cnt < `LINE_VLD_START_NUM + 476 + y_num_end))begin
							ram_out_addr <= ram_out_addr + 1;
							  if(ram_out_data[7:0] >= 'hf0)
		          			 data <= {10'h200,8'hf0,2'b10}; 
		     			 else if(ram_out_data[7:0] <= 'h08)
		          			 data <= {10'h200,8'h08,2'b10}; 
		           else
										 data <= {10'h200,ram_out_data,2'b10};
			  end else begin
					data <= {10'h200,8'h08,2'b10};//{10'h200,pix_cnt[9:0]};
				end
			end
		end
		else if (line_cnt == (`LINE_VLD_START_NUM + `LINE_VLD_NUM) && (pix_cnt == `PIX_VLD_START_NUM))
		begin
			rd_pp_flag <= !rd_pp_flag;
			ram_out_addr <= 'h0;
		end
		else
		begin
			de   <= 1'b0;
			data <= data;
		end
	end
end



/*
vio_5 vio_5(
.clk            (clk),
                
.probe_out0     (cr       		),
.probe_out1     (source_sel1    ));*/
//ila_2 ila_2 (
//.clk					(clk),
//.probe0      (vsync),
//.probe1      (hsync),
//.probe2      (de),
//.probe3      (init_done),
//.probe4      (data),
//.probe5      (pix_cnt),
//.probe6      (line_cnt),
//.probe7      (x_num), // input wire [15:0]  probe7 
//.probe8      (y_num) // input wire [15:0]  probe8
//);
endmodule
