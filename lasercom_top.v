`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: XM
// Engineer: TRH
// 
//////////////////////////////////////////////////////////////////////////////////
module lasercom_top (
        input                       sys_clk_p           ,  //100M       
        input                       sys_clk_n           ,
        // NOIP1SN1300A ��1·
        input                       i_lvds_clk_p        ,
        input                       i_lvds_clk_n        ,
                                    
        input                       i_lvds_sync_p       ,
        input                       i_lvds_sync_n       ,
                                    
        input                       i_lvds_data0_p      ,
        input                       i_lvds_data0_n      ,
        input                       i_lvds_data1_p      ,
        input                       i_lvds_data1_n      ,
        input                       i_lvds_data2_p      ,
        input                       i_lvds_data2_n      ,
        input                       i_lvds_data3_p      ,
        input                       i_lvds_data3_n      ,
  

        // camera spi config port 
        output                      spi_sck             ,
        output                      spi_ss_n            , //����ȡ����ʱ�����Լ����źŵ������أ���ȷ�������Ƿ����
        output                      spi_mosi            ,
        input                       spi_miso            ,
                                    
        output                      camera_lvds_clk     ,
        output                      camera_reset_n      ,
        output                      camera_vdd_18_en    ,
        output                      camera_vdd_33_en    ,
        output                      trigger_0           ,
 
        // NOIP1SN1300A  ��2·
        input                       i_lvds_clk_p1       ,
        input                       i_lvds_clk_n1       ,
                                    
        input                       i_lvds_sync_p1      ,
        input                       i_lvds_sync_n1      ,
                                    
        input                       i_lvds_data0_p1     ,
        input                       i_lvds_data0_n1     ,
        input                       i_lvds_data1_p1     ,
        input                       i_lvds_data1_n1     ,
        input                       i_lvds_data2_p1     ,
        input                       i_lvds_data2_n1     ,
        input                       i_lvds_data3_p1     ,
        input                       i_lvds_data3_n1     ,


        // camera spi config port 
        output                      spi_sck1            ,
        output                      spi_ss_n1           , //����ȡ����ʱ�����Լ����źŵ������أ���ȷ�������Ƿ����
        output                      spi_mosi1           ,
        input                       spi_miso1           ,
                                    
        output                      camera_lvds_clk1    ,
        output                      camera_reset_n1     ,
        output                      camera_vdd_18_en1   ,
        output                      camera_vdd_33_en1   ,
        output                      trigger_1           ,
 
//         output                   UART_TEST      ,
        // SDI����ӿ�
 
        output                      SDI_F_DE            ,
        output                      SDI_VSYNC           , 
        output                      SDI_HSYNC           ,
        output                      SDI_PCLK            ,
                                    
        output  [19:0]              SDI_D               ,//��������

        input                       SDI_LOCK                    ,
        output                      SDI_RESET                   ,//1'B1
        
        input                       SDI_AUDIO_INT       ,//no use
        output                      SDI_GRP1_EN_DIS     ,// 0
        output                      SDI_ACLK1           ,// 0
        output                      SDI_WCLK1           ,// 0
        output                      SDI_AIN1_2                  ,// 0
        output                      SDI_AIN3_4                  ,// 0
        output                      SDI_GRP2_EN_DIS     ,// 0
        output                      SDI_ACLK2           ,// 0
        output                      SDI_WCLK2           ,// 0 
        output                      SDI_AIN5_6                  ,// 0
        output                      SDI_AIN7_8                  ,// 0 
        
        
        output                      SDI_SCLK_TCK                ,//1
        input                       SDI_SDOUT_TDO       ,
        output                      SDI_SDOUT_TDI       ,
        output                      SDI_SDOUT_TMS       ,//1
        
        output                      SDI_STANDBY             ,//0
        output                      SDI_SMPTE_BYPASS        ,//1
        output                      SDI_TIM861                  ,//1
        output                      SDI_DETECT_TRS          ,//0
        output                      SDI_RATE_SEL0               ,//0
        output                      SDI_RATE_SEL1               ,//0
        output                      SDI_20BIT                       ,//1
        output                      SDI_IOPROC_EN_DIS       ,//0
        output                      SDI_ANC_BLANK               ,//1
        output                      SDI_DVB_AS                  , 
        output                      SDI_JTAG_HOST       ,//0
        output                      SDI_SDO_EN_DIS          ,//1

       //�����������
       //����������������
       input       [9:0]            w_threshold_a , //��������ź�
       output      [20:0]           w_centroid_X_a,//����X ����
       output      [20:0]           w_centroid_Y_a,//����Y ����
       output                       w_data_valid_a, //������Ч�źţ����ж��źŸ�PS��
       //�����������������
       input                        cam_wr_sel_a,
       input                        set_cam_wr_en_a,
       input [8:0]                  set_cam_wr_addr_a,
       input [15:0]                 set_cam_wr_data_a,
       //���������֡�����
       output [15:0]                fine_frame_rate,

       //�ָ�������������
      input       [9:0]             w_threshold_b , //��������ź�
      output      [20:0]            w_centroid_X_b,//����X ����
      output      [20:0]            w_centroid_Y_b,//����Y ����
      output                        w_data_valid_b      , //������Ч�źţ����ж��źŸ�PS��
      //�ָ��������������
       input                        cam_wr_sel_b,
       input                        set_cam_wr_en_b,
       input [8:0]                  set_cam_wr_addr_b,
       input [15:0]                 set_cam_wr_data_b,
       //�ָ������֡�����
       output [15:0]                coaser_frame_rate,

      //��Ļ��ʾѡ��0�ָ��������1���������
      input                         vio_sdi_mux
);


    wire sys_rst_n;
    clk_wiz_0 clk_wiz_0(
      // Clock out ports
          .clk_out1             (clk_out300m        ),
          .clk_out2             (clk_out50m        ),
          //.clk_out3             (clk_out25m_rata         ),
          // Status and control signals
          .locked               (sys_rst_n          ),
         // Clock in ports
          .clk_in1_p            (sys_clk_p          ),
          .clk_in1_n            (sys_clk_n          )
         );
        //assign camera_lvds_clk = clk_out25m;
        //assign camera_lvds_clk1 = clk_out25m;
        clk_288m clk_288m_clk_wiz(
              // Clock out ports  
          .clk_out1                           (clk_74p25m       ),
          .clk_out2                           (clk_out25m       ),
          // Status and control signals  
          .resetn(1'b1),             
          .locked( ),
         // Clock in ports
          .clk_in1                              (clk_out300m                )
        ); 
              
              
//      OBUFDS BUFG_inst (
//      .O(clk_288m_p0), // 1-bit output: Clock output.
//      .OB(clk_288m_n0), // 1-bit output: Clock output.
//      .I(clk_288m)  // 1-bit input: Clock input.
//   );
//   
//   OBUFDS BUFG_inst1 (
//      .O(clk_288m_p1), // 1-bit output: Clock output.
//      .OB(clk_288m_n1), // 1-bit output: Clock output.
//      .I(clk_288m)  // 1-bit input: Clock input.
//   );
//
//    reg clk_out25m_rata;
//    always@(posedge clk_out25m or negedge sys_rst_n) begin
//      if(!sys_rst_n ) begin
//          clk_out25m_rata  <= 'h0;
//          end
//      else begin
//          clk_out25m_rata <= ~clk_out25m_rata;
//      end
//  end   

    IDELAYCTRL # (
       .SIM_DEVICE("ULTRASCALE")  //Set the device version for simulation functionality (ULTRASCALE)
    )
     IDELAYCTRL(
       .RDY(idelay_rdy),       // 1-bit output: Ready output
       .REFCLK(clk_out300m), // 1-bit input: Reference clock input
       .RST(!Rst_n)        //1-bit input: Active-High reset input. Asynchronous assert, synchronous deassert to
    );

    reg Rst_n;
    parameter INNER_CNT_END = 9'd128;
    reg [8:0]rst_inner_cnt;
    always @(posedge clk_out300m)begin
        if(rst_inner_cnt<INNER_CNT_END)begin
            rst_inner_cnt <= rst_inner_cnt +1'd1;
        end else if(rst_inner_cnt==INNER_CNT_END) begin
            rst_inner_cnt <= rst_inner_cnt;
        end else begin
            rst_inner_cnt <=0;
        end
     end
    always @(posedge clk_out300m)begin
        if(rst_inner_cnt==INNER_CNT_END)begin
            Rst_n <= 1;
        end else begin
            Rst_n <= 0;
        end
    end

    reg [15:0]    delay_cnt;
    always@(posedge clk_out25m or negedge sys_rst_n) begin
        if(!sys_rst_n ) begin
            delay_cnt  <= 'h0;
        end else if(delay_cnt  <= 'd65501) begin            
            delay_cnt  <=delay_cnt +  1'b1;
        end else begin
            delay_cnt <= delay_cnt;
        end
    end   
        reg sdi_rst_delay;    
    always@(posedge clk_out25m or negedge sys_rst_n ) begin
        if(!sys_rst_n ) begin
            sdi_rst_delay  <= 1'b0;
        end else if(delay_cnt == 'd65500) begin         
            sdi_rst_delay  <= 1'b1;
        end else begin
            sdi_rst_delay <= sdi_rst_delay;
        end
    end

    wire [7:0]          cam_data_out     ;    
    wire                cam_fs_out       ;      
    wire                cam_hs_out       ;      
    wire                cam_data_vld_out ;
    wire                cam_clk_out      ;

    ila_cam_fine ila_cam_fine (
        .clk        (cam_clk_out), // input wire clk
        .probe0     (cam_data_out), // input wire [7:0]  probe0  
        .probe1     (cam_fs_out), // input wire [0:0]  probe1 
        .probe2     (cam_hs_out), // input wire [0:0]  probe2 
        .probe3     (cam_data_vld_out) // input wire [0:0]  probe3
    );
//���������
 
    wire  [15:0]  x_num_start_fine;
    wire  [15:0]  x_num_end_fine;
    wire  [15:0]  y_num_start_fine;
    wire  [15:0]  y_num_end_fine;


    cam_top cam_top_fine(
        .clk_300m               (clk_out300m        ),
        .clk_50m                (clk_out50m         ),
        .clk_25m                (clk_out25m         ),
        .sys_rst_n              (sys_rst_n          ),
        
        .spi_sck                (spi_sck            ),
        .spi_ss_n               (spi_ss_n           ), //����ȡ����ʱ�����Լ����źŵ������أ���ȷ�������Ƿ����
        .spi_mosi               (spi_mosi           ),
        .spi_miso               (spi_miso           ),
              
        .camera_lvds_clk        (     ),
        .camera_reset_n         (camera_reset_n     ),
        .camera_vdd_18_en       (camera_vdd_18_en   ),
        .camera_vdd_33_en       (camera_vdd_33_en   ),
        .camera_vdd_pix_en      (camera_vdd_pix_en  ),
        .idelay_rdy             (idelay_rdy         ), 
        .trigger_0              (trigger_0          ),
        .o_cam_clk_288m         (o_cam_clk_288m     ),
        .o_cam_clk_72m          (o_cam_clk_72m      ),
        .lvds_clk0_p            (i_lvds_clk_p       ),
        .lvds_clk0_n            (i_lvds_clk_n       ),
        .lvds_d0_p              (i_lvds_data0_p     ),
        .lvds_d0_n              (i_lvds_data0_n     ),
        .lvds_d1_p              (i_lvds_data1_p     ),
        .lvds_d1_n              (i_lvds_data1_n     ),
        .lvds_d2_p              (i_lvds_data2_p     ),
        .lvds_d2_n              (i_lvds_data2_n     ),
        .lvds_d3_p              (i_lvds_data3_p     ),
        .lvds_d3_n              (i_lvds_data3_n     ),
        .lvds_sync_p            (i_lvds_sync_p      ),
        .lvds_sync_n            (i_lvds_sync_n      ),
                                
        .uart_rxd               (UART_RX            ),
        .uart_txd               (UART_TX            ),
        
        .cam_data_out           (cam_data_out       ),
        .cam_fs_out             (cam_fs_out         ),
        .cam_hs_out             (cam_hs_out         ),
        .cam_data_vld_out       (cam_data_vld_out   ),
        .cam_clk_out            (cam_clk_out        ),

        .x_num_start            (x_num_start_fine),
        .x_num_end              (x_num_end_fine),
        .y_num_start            (y_num_start_fine),
        .y_num_end              (y_num_end_fine),

        //������ýӿ�
        .cam_wr_sel             (cam_wr_sel_a),
        .set_cam_wr_en          (set_cam_wr_en_a),
        .set_cam_wr_addr        (set_cam_wr_addr_a),
        .set_cam_wr_data        (set_cam_wr_data_a)
    );  

    wire [9:0]  w_data_in   ; //�����ź�
    wire [9:0]  w_threshold_a ; //��������ź�
    wire [20:0] w_centroid_X_a; //����X ����
    wire [20:0] w_centroid_Y_a; //����Y ����
    wire        w_data_valid_a; //������Ч�źţ����ж��źŸ�PS��

  centroid_algo u0_centroid_algo_fine(
      .i_clk                    (cam_clk_out            ),
      .i_rst                    (!sys_rst_n             ),
      .i_frame_valid            (cam_fs_out             ),
      .i_line_valid             (cam_data_vld_out       ),
      .i_data_in                ({2'b0,cam_data_out}  ),
      .i_threshold              (w_threshold_a        ),
     //.i_threshold              (10'd200        ),
      .o_centroid_X             (w_centroid_X_a       ),
      .o_centroid_Y             (w_centroid_Y_a       ),
      .o_data_valid             (w_data_valid_a       )
    );  

////�������������֡��
    wire [15:0] fine_frame_rate;
    
     frame_rate#(
       .clk_freq(288_000_000)
       )
     frame_rate_fine (
         .i_clk         (cam_clk_out),
         .i_rst_n       (sys_rst_n),
         .i_vs          (cam_fs_out),
         .o_frame_rate  (fine_frame_rate)
     );


    // ila_fps ila_fps_f (
    //     .clk    (clk_out25m), // input wire clk
    //     .probe0 (cam_fs_out), // input wire [0:0]  probe0  
    //     .probe1 (fine_frame_rate) // input wire [15:0]  probe1
    // );

    
wire [7:0]          cam_data_out1     ;    
wire                cam_fs_out1       ;      
wire                cam_hs_out1       ;      
wire                cam_data_vld_out1 ;
wire                cam_clk_out1      ;

//�ָ������

wire  [15:0]  x_num_start_coaser        ;
wire  [15:0]  x_num_end_coaser          ;
wire  [15:0]  y_num_start_coaser        ;
wire  [15:0]  y_num_end_coaser          ;



    cam_top_b  cam_top_coarse(
        .clk_300m               (clk_out300m        ),
        .clk_50m                (clk_out50m         ),
        .clk_25m                (clk_out25m         ),
        .sys_rst_n              (sys_rst_n          ),
        
        .spi_sck                (spi_sck1         ),
        .spi_ss_n               (spi_ss_n1        ), //����ȡ����ʱ�����Լ����źŵ������أ���ȷ�������Ƿ����
        .spi_mosi               (spi_mosi1        ),
        .spi_miso               (spi_miso1        ),
     
        .idelay_rdy             (idelay_rdy         ),
        .camera_reset_n         (camera_reset_n1    ),
        .camera_vdd_18_en       (camera_vdd_18_en1  ),
        .camera_vdd_33_en       (camera_vdd_33_en1  ),
        .camera_vdd_pix_en      (camera_vdd_pix_en1 ),
        .trigger_0              (trigger_1          ),
                               
        .lvds_clk0_p            (i_lvds_clk_p1      ),
        .lvds_clk0_n            (i_lvds_clk_n1      ),
        .lvds_d0_p              (i_lvds_data0_p1    ),
        .lvds_d0_n              (i_lvds_data0_n1    ),
        .lvds_d1_p              (i_lvds_data1_p1    ),
        .lvds_d1_n              (i_lvds_data1_n1    ),
        .lvds_d2_p              (i_lvds_data2_p1    ),
        .lvds_d2_n              (i_lvds_data2_n1    ),
        .lvds_d3_p              (i_lvds_data3_p1    ),
        .lvds_d3_n              (i_lvds_data3_n1    ),
        .lvds_sync_p            (i_lvds_sync_p1     ),
        .lvds_sync_n            (i_lvds_sync_n1     ),
                                
//        .uart_rxd               (UART_RX            ),
//        .uart_txd               (UART_TX            ),
        
        .cam_data_out           (cam_data_out1      ),
        .cam_fs_out             (cam_fs_out1        ),
        .cam_hs_out             (cam_hs_out1        ),
        .cam_data_vld_out       (cam_data_vld_out1  ),
        .cam_clk_out            (cam_clk_out1       ),

        .x_num_start            (x_num_start_coaser),
        .x_num_end              (x_num_end_coaser),
        .y_num_start            (y_num_start_coaser),
        .y_num_end              (y_num_end_coaser),
        
        //������ýӿ�
        .cam_wr_sel             (cam_wr_sel_b),
        .set_cam_wr_en          (set_cam_wr_en_b),
        .set_cam_wr_addr        (set_cam_wr_addr_b),
        .set_cam_wr_data        (set_cam_wr_data_b)
    );  

    wire [9:0]  w_threshold_b ; //��������ź�
    wire [20:0] w_centroid_X_b; //����X ����
    wire [20:0] w_centroid_Y_b; //����Y ����
    wire        w_data_valid_b; //������Ч�źţ����ж��źŸ�PS��
 
    centroid_algo u0_centroid_algo_coaser(
      .i_clk                    (cam_clk_out1           ),
      .i_rst                    (!sys_rst_n             ),
      .i_frame_valid            (cam_fs_out1            ),
      .i_line_valid             (cam_data_vld_out1      ),
      .i_data_in                ({2'b0,cam_data_out1} ),
      .i_threshold              (w_threshold_b        ),
      .o_centroid_X             (w_centroid_X_b       ),
      .o_centroid_Y             (w_centroid_Y_b       ),
      .o_data_valid             (w_data_valid_b       )
    );   

    //�ָ����������֡��
  wire [15:0] coaser_frame_rate;
     frame_rate #(
       .clk_freq(288_000_000)
       )
     frame_rate_coaser (
         .i_clk         (cam_clk_out1),
         .i_rst_n       (sys_rst_n),
         .i_vs          (cam_fs_out1),
         .o_frame_rate  (coaser_frame_rate)
     );

    // ila_fps ila_fps_c (
    //     .clk    (clk_out25m), // input wire clk
    //     .probe0 (cam_fs_out1), // input wire [0:0]  probe0  
    //     .probe1 (coaser_frame_rate) // input wire [15:0]  probe1
    // );

//sdi  

        assign  SDI_RESET               = sdi_rst_delay;
        assign  SDI_GRP1_EN_DIS   = 1'b0;
        assign  SDI_ACLK1         = 1'b0;
        assign  SDI_WCLK1         = 1'b0;
        assign  SDI_AIN1_2              = 1'b0;
        
        assign  SDI_AIN3_4              = 1'b0;
        assign  SDI_GRP2_EN_DIS   = 1'b0;
        assign  SDI_ACLK2         = 1'b0;
        assign  SDI_WCLK2         = 1'b0; 
        assign  SDI_AIN5_6              = 1'b0;
        
        assign  SDI_AIN7_8              = 1'b0; 
        
        
        assign  SDI_SCLK_TCK            = 1'b1; //1'b1;
        assign  SDI_SDOUT_TDI           = 1'b0; 
        assign  SDI_SDOUT_TMS           = 1'b1; //1'b1;
        
        assign  SDI_STANDBY         = 1'b0;
        assign  SDI_SMPTE_BYPASS    = 1'b1;
        assign  SDI_TIM861              = 1'b1;
        assign  SDI_DETECT_TRS      = 1'b0;
        
        assign  SDI_RATE_SEL0           = 1'b0;
        assign  SDI_RATE_SEL1           = 1'b0;
        assign  SDI_20BIT                   = 1'b1;
        assign  SDI_IOPROC_EN_DIS   = 1'b1;
        assign  SDI_ANC_BLANK           = 1'b0;
        
        assign  SDI_DVB_AS            = 1'b0;
        assign  SDI_SDO_EN_DIS      = 1'b1;
        assign  SDI_JTAG_HOST      = 1'b0;
        assign  SDI_PCLK                    = clk_74p25m; 

    wire source_sel;
    wire sdi_mux;
    // vio_2 vio_2(
    //     .clk            (clk_out50m),
    //     .probe_out0     (source_sel),
    //     .probe_out1     (sdi_mux)
    // );


 //    reg sdi_mux;
 //   always@(posedge clk_out25m or negedge sys_rst_n) begin
 //     if(!sys_rst_n ) begin
 //         sdi_mux  <= 'h0;
 //     end else if(cam_fs_out  == 1'b1) begin          
 //         sdi_mux  <= vio_sdi_mux;
 //     end else begin
 //         sdi_mux <= sdi_mux;
 //     end
 // end  
  
    wire [19:0]         SDI_D_A,SDI_D_B     ;    
    wire                SDI_VSYNC_A,SDI_VSYNC_B;      
    wire                SDI_HSYNC_A,SDI_HSYNC_B;      
    wire                SDI_F_DE_A ,SDI_F_DE_B ;
    wire sdi_mux_final;
    wire sdi_mux_en;

//    vio_2 vio_2 (
//      .clk(clk_out50m),                // input wire clk
//      .probe_out0(source_sel),  // output wire [0 : 0] probe_out0
//      .probe_out1(sdi_mux),  // output wire [0 : 0] probe_out1
//      .probe_out2(sdi_mux_en)  // output wire [0 : 0] probe_out2
//    );

// vio_fpsandsel vio_fps_camsel_srcsel (
//   .clk          (clk_out50m),                
//   .probe_out0   (vio_sdi_mux), 
//   .probe_out1   (probe_out3)
// );

    ila_0 ila_0 (
        .clk        (cam_clk_out1), // input wire clk
        .probe0     (coaser_frame_rate), // input wire [0:0]  probe0  
        .probe1     (fine_frame_rate) // input wire [0:0]  probe1
    );

    // assign SDI_VSYNC =  vio_sdi_mux ? SDI_VSYNC_A  :  SDI_VSYNC_B;
    // assign SDI_HSYNC =  vio_sdi_mux ? SDI_HSYNC_A  :  SDI_HSYNC_B;
    // assign SDI_F_DE  =  vio_sdi_mux ? SDI_F_DE_A   :  SDI_F_DE_B;
    // assign SDI_D     =  vio_sdi_mux ? SDI_D_A      :  SDI_D_B;

    // assign SDI_VSYNC =  sdi_mux ? SDI_VSYNC_A  :  SDI_VSYNC_B;
    // assign SDI_HSYNC =  sdi_mux ? SDI_HSYNC_A  :  SDI_HSYNC_B;
    // assign SDI_F_DE  =  sdi_mux ? SDI_F_DE_A   :  SDI_F_DE_B;
    // assign SDI_D     =  sdi_mux ? SDI_D_A      :  SDI_D_B;

    // sdi_mux_final ����ʹ�� PL VIO����� sdi_mux_en=1
    assign sdi_mux_final = sdi_mux_en ? sdi_mux : vio_sdi_mux;    
    // SDI ����л�
    assign SDI_VSYNC =  sdi_mux_final ? SDI_VSYNC_A  :  SDI_VSYNC_B;
    assign SDI_HSYNC =  sdi_mux_final ? SDI_HSYNC_A  :  SDI_HSYNC_B;
    assign SDI_F_DE  =  sdi_mux_final ? SDI_F_DE_A   :  SDI_F_DE_B;
    assign SDI_D     =  sdi_mux_final ? SDI_D_A      :  SDI_D_B;

//    ila_cam_sel ila_cam_sel (
//        .clk        (clk_out50m), // input wire clk
//        .probe0     (vio_sdi_mux), // input wire [0:0]  probe0  
//        .probe1     (sdi_mux_en), // input wire [0:0]  probe1 
//        .probe2     (sdi_mux_final) // input wire [0:0]  probe2
//    );

    cam_sdi  cam_sdi_a(

        //CAM IN
        .cam_data_in                (cam_data_out1       ),
        .cam_fs_in                  (cam_fs_out1         ),
        .cam_hs_in                  (cam_hs_out1         ),
        .cam_data_vld_in            (cam_data_vld_out1   ),
        .cam_clk_in                 (cam_clk_out1        ), 
     
        .sdi_clk                    (clk_74p25m               ),
        .sys_rst_n                  (sys_rst_n                ),
        .source_sel                 (source_sel               ),               
        .SDI_VSYNC                  (SDI_VSYNC_A                 ),               
        .SDI_HSYNC                  (SDI_HSYNC_A                 ),               
        .SDI_F_DE                   (SDI_F_DE_A                  ),                
        .SDI_D                      (SDI_D_A                     ),

        .x_num_start                (x_num_start_coaser),
        .x_num_end                  (x_num_end_coaser),
        .y_num_start                (y_num_start_coaser),
        .y_num_end                  (y_num_end_coaser)

    ); 
    
    cam_sdi  cam_sdi_b(

        //CAM IN
        .cam_data_in                (cam_data_out       ),
        .cam_fs_in                  (cam_fs_out         ),
        .cam_hs_in                  (cam_hs_out         ),
        .cam_data_vld_in            (cam_data_vld_out   ),
        .cam_clk_in                 (cam_clk_out        ), 
     
        .sdi_clk                    (clk_74p25m         ),
        .sys_rst_n                  (sys_rst_n          ),
        .source_sel                 (source_sel                  ),               
        .SDI_VSYNC                  (SDI_VSYNC_B        ),               
        .SDI_HSYNC                  (SDI_HSYNC_B        ),               
        .SDI_F_DE                   (SDI_F_DE_B         ),                
        .SDI_D                      (SDI_D_B            ),
        .x_num_start                (x_num_start_fine),
        .x_num_end                  (x_num_end_fine),
        .y_num_start                (y_num_start_fine),
        .y_num_end                  (y_num_end_fine)
    );  




endmodule

    
