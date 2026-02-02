`timescale 1ns / 1ps

module lvds_to_cam(
        input                           sys_rst_n,
 
        input                           lvds_clk,
        input [7:0]                 lvds_sync,
        input [7:0]                 lvds_d0,
        input [7:0]                 lvds_d1,
        input [7:0]                 lvds_d2,
        input [7:0]                 lvds_d3,
        
        input                           lvds_clk_228m,//288M

        //CAM OUT
        output   reg [7:0]  cam_data_out,
        output   reg            cam_fs_out,
        output   reg            cam_hs_out,
        output   reg            cam_data_vld_out,
        output              cam_clk_out
        
    );
//clk_288m 
// (
//  // Clock out ports
//  .clk_out1 (cam_clk_out),
// // Clock in ports
//  .clk_in1  (lvds_clk)
// );
assign cam_clk_out = lvds_clk_228m;
    //获取同步数据
    reg [7:0] sync_data_d1,sync_data_d2;
    always@(posedge lvds_clk or negedge sys_rst_n)begin
        if(!sys_rst_n) begin
            sync_data_d1 <= 16'd0;
            sync_data_d2 <= 16'd0;
        end
        else begin
            sync_data_d1 <= lvds_sync;
            sync_data_d2 <= sync_data_d1;
        end
    end
    
    reg [3:0] sync_flag ;
    always@(posedge lvds_clk or negedge sys_rst_n)begin
        if(!sys_rst_n) begin
            sync_flag <= 'h0;
        end
        else if((sync_data_d2 == 'hE9) && (sync_data_d1 == 'hE9) && (lvds_sync == 'hE9)) begin
            sync_flag <= 'h0;
        end
        else if((sync_data_d2 == 'hD3) && (sync_data_d1 == 'hD3) && (lvds_sync == 'hD3)) begin
            sync_flag <= 'h7;
        end
        else if((sync_data_d2 == 'hA7) && (sync_data_d1 == 'hA7) && (lvds_sync == 'hA7)) begin
            sync_flag <= 'h6;
        end
        else if((sync_data_d2 == 'h4F) && (sync_data_d1 == 'h4F) && (lvds_sync == 'h4F)) begin
            sync_flag <= 'h5;
        end
        else if((sync_data_d2 == 'h9E) && (sync_data_d1 == 'h9E) && (lvds_sync == 'h9E)) begin
            sync_flag <= 'h4;
        end
        else if((sync_data_d2 == 'h3D) && (sync_data_d1 == 'h3D) && (lvds_sync == 'h3D)) begin
            sync_flag <= 'h3;
        end
        else if((sync_data_d2 == 'h7A) && (sync_data_d1 == 'h7A) && (lvds_sync == 'h7A)) begin
            sync_flag <= 'h2;
        end
        else if((sync_data_d2 == 'hF4) && (sync_data_d1 == 'hF4) && (lvds_sync == 'hF4)) begin
            sync_flag <= 'h1;
        end
        else  begin
            sync_flag <= sync_flag;
        end
    end
    
    //bitslip
    reg [7:0] lane0_data_d1,lane0_data_d2;
    reg [7:0] lane1_data_d1,lane1_data_d2;
    reg [7:0] lane2_data_d1,lane2_data_d2;
    reg [7:0] lane3_data_d1,lane3_data_d2;
    
    always@(posedge lvds_clk or negedge sys_rst_n)begin
        if(!sys_rst_n) begin
            lane0_data_d1 <= 8'd0;
            lane0_data_d2 <= 8'd0;
            lane1_data_d1 <= 8'd0;
            lane1_data_d2 <= 8'd0;
            lane2_data_d1 <= 8'd0;
            lane2_data_d2 <= 8'd0;
            lane3_data_d1 <= 8'd0;
            lane3_data_d2 <= 8'd0;
        end
        else begin
            lane0_data_d1 <= lvds_d0;
            lane0_data_d2 <= lane0_data_d1;
            lane1_data_d1 <= lvds_d1;
            lane1_data_d2 <= lane1_data_d1;
            lane2_data_d1 <= lvds_d2;
            lane2_data_d2 <= lane2_data_d1;
            lane3_data_d1 <= lvds_d3;
            lane3_data_d2 <= lane3_data_d1;
        end
    end
    
    
    //获取重新排序后的图像数据
    reg [7:0] image_data_lane0;
    reg [7:0] image_data_lane1;
    reg [7:0] image_data_lane2;
    reg [7:0] image_data_lane3;
    reg [7:0] image_sync_lane0;
    always@(posedge lvds_clk or negedge sys_rst_n)begin
        if(!sys_rst_n) begin
            image_data_lane0 <= 8'd0;
            image_data_lane1 <= 8'd0;
            image_data_lane2 <= 8'd0;
            image_data_lane3 <= 8'd0;
            image_sync_lane0 <= 8'd0;
        end
        else begin
            case(sync_flag)
                4'd1:begin
                image_data_lane0 <= {lane0_data_d2[6:0],lane0_data_d1[7]};
                image_data_lane1 <= {lane1_data_d2[6:0],lane1_data_d1[7]};
                image_data_lane2 <= {lane2_data_d2[6:0],lane2_data_d1[7]};
                image_data_lane3 <= {lane3_data_d2[6:0],lane3_data_d1[7]};
                image_sync_lane0 <= {sync_data_d2 [6:0],sync_data_d1 [7]};
              end
              4'd2:begin
                image_data_lane0 <= {lane0_data_d2[5:0],lane0_data_d1[7:6]};
                image_data_lane1 <= {lane1_data_d2[5:0],lane1_data_d1[7:6]};
                image_data_lane2 <= {lane2_data_d2[5:0],lane2_data_d1[7:6]};
                image_data_lane3 <= {lane3_data_d2[5:0],lane3_data_d1[7:6]};
                image_sync_lane0 <= {sync_data_d2 [5:0],sync_data_d1 [7:6]};
              end
              4'd3:begin
                image_data_lane0 <= {lane0_data_d2[4:0],lane0_data_d1[7:5]};
                image_data_lane1 <= {lane1_data_d2[4:0],lane1_data_d1[7:5]};
                image_data_lane2 <= {lane2_data_d2[4:0],lane2_data_d1[7:5]};
                image_data_lane3 <= {lane3_data_d2[4:0],lane3_data_d1[7:5]};
                image_sync_lane0 <= {sync_data_d2 [4:0],sync_data_d1 [7:5]};
              end
              4'd4:begin
                image_data_lane0 <= {lane0_data_d2[3:0],lane0_data_d1[7:4]};
                image_data_lane1 <= {lane1_data_d2[3:0],lane1_data_d1[7:4]};
                image_data_lane2 <= {lane2_data_d2[3:0],lane2_data_d1[7:4]};
                image_data_lane3 <= {lane3_data_d2[3:0],lane3_data_d1[7:4]};
                image_sync_lane0 <= {sync_data_d2 [3:0],sync_data_d1 [7:4]};
              end
              4'd5:begin
                image_data_lane0 <= {lane0_data_d2[2:0],lane0_data_d1[7:3]};
                image_data_lane1 <= {lane1_data_d2[2:0],lane1_data_d1[7:3]};
                image_data_lane2 <= {lane2_data_d2[2:0],lane2_data_d1[7:3]};
                image_data_lane3 <= {lane3_data_d2[2:0],lane3_data_d1[7:3]};
                image_sync_lane0 <= {sync_data_d2 [2:0],sync_data_d1 [7:3]};
              end
              4'd6:begin
                image_data_lane0 <= {lane0_data_d2[1:0],lane0_data_d1[7:2]};
                image_data_lane1 <= {lane1_data_d2[1:0],lane1_data_d1[7:2]};
                image_data_lane2 <= {lane2_data_d2[1:0],lane2_data_d1[7:2]};
                image_data_lane3 <= {lane3_data_d2[1:0],lane3_data_d1[7:2]};
                image_sync_lane0 <= {sync_data_d2 [1:0],sync_data_d1 [7:2]};
              end
            4'd7:begin                                                     
                           image_data_lane0 <= {lane0_data_d2[0],lane0_data_d1[7:1]}; 
                           image_data_lane1 <= {lane1_data_d2[0],lane1_data_d1[7:1]}; 
                           image_data_lane2 <= {lane2_data_d2[0],lane2_data_d1[7:1]}; 
                           image_data_lane3 <= {lane3_data_d2[0],lane3_data_d1[7:1]}; 
                           image_sync_lane0 <= {sync_data_d2 [0],sync_data_d1 [7:1]}; 
                        end                                                            

              default:begin
                image_data_lane0 <= lane0_data_d2;
                image_data_lane1 <= lane1_data_d2;
                image_data_lane2 <= lane2_data_d2;
                image_data_lane3 <= lane3_data_d2;
                image_sync_lane0 <= sync_data_d2 ;
              end
            endcase
        end
    end

    //还原相机行场同步信号
    reg [1:0]kernel_cnt;
    reg cam_hs;
    reg cam_fs;
    reg cam_data_valid;
    reg [63:0] cam_data;
    
    reg [7:0]cam_data_even0,cam_data_even1,cam_data_even2,cam_data_even3,cam_data_even4,cam_data_even5 ,cam_data_even6,cam_data_even7;
    reg [7:0]cam_data_odd0,cam_data_odd1,cam_data_odd2,cam_data_odd3,cam_data_odd4,cam_data_odd5 ,cam_data_odd6,cam_data_odd7;
    always@(posedge lvds_clk or negedge sys_rst_n)begin
        if(!sys_rst_n) begin
            cam_hs <= 1'b0;
            cam_fs <= 1'b0;
            cam_data_valid <= 1'b0;
            cam_data <= 64'd0;
            kernel_cnt<= 'h0;
        end
        else if(image_sync_lane0 == 8'h8A)begin //帧开始信???
            cam_hs <= 1'b0;
            cam_fs <= 1'b1;
            cam_data_valid <= 1'b0;
            cam_data <= 64'd0;
            kernel_cnt<= 'h0;
        end
        else if(image_sync_lane0 == 8'hEA)begin //帧结束信???
            cam_fs <= 1'b0;
            cam_hs <= 1'b0;
            cam_data_valid <= 1'b0;
            cam_data <= 64'd0;
        end
        else if(image_sync_lane0 == 8'h2A)begin //行开始信???//AA是BL 2A IMG
            cam_fs <= 1'b1;
            cam_hs <= 1'b1;
            cam_data_valid <= 1'b0;
            cam_data <= 64'd0;
        end
        else if(image_sync_lane0 == 8'h4A)begin //行结束信???
            cam_hs <= 1'b0;
            cam_fs <= 1'b1;
            cam_data_valid <= 1'b0;
            cam_data <= 64'd0;
            //kernel_odd_even_flag <= !kernel_odd_even_flag;
        end
        else if((image_sync_lane0 == 8'h0C)&&(kernel_cnt == 'h0))begin //数据有效信号
            cam_hs <= 1'b1;
            cam_fs <= 1'b1;
            cam_data_valid <= 1'b1;
            cam_data_odd7 <= image_data_lane0;
            cam_data_odd5 <= image_data_lane1;
            cam_data_odd3 <= image_data_lane2;
            cam_data_odd1 <= image_data_lane3;            
            kernel_cnt     <= 'h1;
        end
        else if((image_sync_lane0 == 8'h0C)&&(kernel_cnt == 'h1))begin //数据有效信号
            cam_hs <= 1'b1;
            cam_fs <= 1'b1;
            cam_data_valid <= 1'b1;
            cam_data_odd6 <= image_data_lane0;
            cam_data_odd4 <= image_data_lane1;
            cam_data_odd2 <= image_data_lane2;
            cam_data_odd0 <= image_data_lane3;            
            kernel_cnt     <= 'h2;
        end
       else if((image_sync_lane0 == 8'h0D)&&(kernel_cnt == 'h2))begin //数据有效信号
            cam_hs <= 1'b1;
            cam_fs <= 1'b1;
            cam_data_valid <= 1'b1;
            cam_data_even0 <= image_data_lane0;
            cam_data_even2 <= image_data_lane1;
            cam_data_even4 <= image_data_lane2;
            cam_data_even6 <= image_data_lane3;
            kernel_cnt     <= 'h3;
        end
        else if((image_sync_lane0 == 8'h0D)&&(kernel_cnt == 'h3))begin //数据有效信号
            cam_hs <= 1'b1;
            cam_fs <= 1'b1;
            cam_data_valid <= 1'b1;
            cam_data_even1 <= image_data_lane0;
            cam_data_even3 <= image_data_lane1;
            cam_data_even5 <= image_data_lane2;
            cam_data_even7 <= image_data_lane3;
            kernel_cnt     <= 'h0;
        end
        else begin
            cam_data_valid <= 1'b0;
        end
    end
 
    //4 to 1

    reg [3:0] cam_data_cnt;
    reg cam_hs_d1,cam_hs_d2,cam_hs_d3,cam_hs_d4 ;
    reg cam_fs_d1,cam_fs_d2,cam_fs_d3,cam_fs_d4 ; 
    always@(posedge cam_clk_out or negedge sys_rst_n)begin
        if(!sys_rst_n) begin
            cam_hs_d1                   <= 1'b0;
            cam_fs_d1                 <= 1'b0;
                        cam_hs_d2                   <= 1'b0;
            cam_fs_d2                 <= 1'b0;
            cam_hs_d3                   <= 1'b0;
            cam_fs_d3                 <= 1'b0;
            cam_hs_out                  <= 1'b0;
            cam_fs_out                <= 1'b0;
        end
        else  begin
            cam_hs_d1                   <= cam_hs;
            cam_hs_d2                   <= cam_hs_d1;
            cam_hs_d3                   <= cam_hs_d2;
            cam_hs_d4                   <= cam_hs_d3;
            cam_hs_out                  <= cam_hs_d4;
            cam_fs_d1                   <= cam_fs;
            cam_fs_d2                   <= cam_fs_d1;
            cam_fs_d3                   <= cam_fs_d2;  
            cam_fs_d4                   <= cam_fs_d3;
            cam_fs_out                  <= cam_fs_d4;
           
        end
    end
    reg start_one_flag;
    
    always@(posedge cam_clk_out or negedge sys_rst_n)begin
        if(!sys_rst_n) begin
                cam_data_cnt                <=  'h0;
            cam_data_out              <=  'h0;
            cam_data_vld_out    <=  'h0;
            start_one_flag          <=  1'b0;
        end
        else if ((kernel_cnt == 'h2) && (cam_data_valid == 1'b1)&&(cam_data_cnt == 4'd0)  )begin 
            // if(start_one_flag == 1'b0) begin
            //   cam_data_out <= 8'h55;
            //   start_one_flag <= 1'b1;
            // end else begin
             cam_data_out <= cam_data_odd0;
          // end
             cam_data_cnt   <= cam_data_cnt + 1; 
             cam_data_vld_out <= 1'b1;    
        end
        else if(cam_data_cnt == 4'd1) begin
           cam_data_out <= cam_data_odd1;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd2) begin
           cam_data_out <= cam_data_odd2;
           cam_data_cnt <= cam_data_cnt + 1;
        end         
        else if(cam_data_cnt == 4'd3) begin
           cam_data_out <= cam_data_odd3;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd4) begin
           cam_data_out <= cam_data_odd4;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd5) begin
           cam_data_out <= cam_data_odd5;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd6) begin
           cam_data_out <= cam_data_odd6;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd7) begin
           cam_data_out <= cam_data_odd7;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd8) begin
           cam_data_out <= cam_data_even0;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd9) begin
           cam_data_out <= cam_data_even1;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd10) begin
           cam_data_out <= cam_data_even2;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd11) begin
           cam_data_out <= cam_data_even3;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd12) begin
           cam_data_out <= cam_data_even4;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd13) begin
           cam_data_out <= cam_data_even5;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd14) begin
           cam_data_out <= cam_data_even6;
           cam_data_cnt <= cam_data_cnt + 1;
        end
        else if(cam_data_cnt == 4'd15) begin
           cam_data_out <= cam_data_even7;
           cam_data_cnt <= 'h0;
        end
        else begin
           cam_data_out <= cam_data_out;
           cam_data_cnt <= cam_data_cnt;
           if(cam_data_valid == 1'b0)begin
             cam_data_vld_out <=  1'b0;
             start_one_flag     <=  1'b0;
           end else begin
             cam_data_vld_out <=  cam_data_vld_out;
           end
        end
    end
      
   
    // ila_0 ila_0(
    //          .clk                                (cam_clk_out            ),
    //          .probe0                         (image_sync_lane0           ),
    //          .probe1                         (image_data_lane0           ));
   
/*           ila_1 ila_1(
                .clk                                (cam_clk_out            ),
                .probe0                         (cam_data_valid           ),
                .probe1                         (lvds_sync ),
                .probe2                         (lvds_d0   ),
                .probe3                         (lvds_d1   ),
                .probe4                         (lvds_d2   ),
                .probe5                         (lvds_d3     ),
                .probe6                         (cam_fs),
                .probe7                         (cam_hs         ),
                .probe8                         (cam_data_vld_out           ),
                .probe9                         (cam_data_out           ),
                
                .probe10                            (cam_data_even0           ),
                .probe11                            (image_sync_lane0 ),
                .probe12                            (image_data_lane0   ),
                .probe13                            (image_data_lane1   ),
                .probe14                            (image_data_lane2   ),
                .probe15                            (image_data_lane3     ),
                .probe16                            (cam_data_even6),
                .probe17                            (cam_data_even7         ),
                .probe18                            (cam_data_even0             ),
                .probe19                            (cam_data_odd7          ),
                
                .probe20                            (cam_data_odd1           ),
                .probe21                            (cam_data_odd2 ),
                .probe22                            (cam_data_odd3   ),
                .probe23                            (cam_data_odd4   ),
                .probe24                            (cam_data_odd5   ),
                .probe25                            (cam_data_odd6     ),
                .probe26                            (kernel_cnt),
                .probe27                            (sync_flag          ),
                .probe28                            (cam_fs_out             ),
                .probe29                            (cam_hs_out             )
        );  
 */
   

endmodule
