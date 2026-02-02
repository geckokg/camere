`timescale 1ns / 1ps
/*
次模块为储存寄存器数据RAM???
*/

module ram_data(

    input               sys_clk     ,
    input               sys_rst_n   ,

    input       [8:0]   addr        ,   //输入地址

    input       [15:0]  data_in     ,   //输入数据
    input               read_en     ,   //输出数据使能，高电平有效
    input               write_en    ,   //输入数据使能，高电平有效

    input               up_down     ,

    output  reg [15:0]  data_out        //输出数据

 );
    
    reg [15:0]data_memory[100:0];
    
    assign o_reg_wirte = write_en;

    //系统默认数据
    reg [15:0]data_memory1[100:0];
    always @(posedge sys_clk) begin
        data_memory1[0]   <= 16'd0;
        //low_power
        data_memory1[1]   <= 16'd0      ;//chip_configuration
        data_memory1[2]   <= 16'd153    ;//soft_reset_pll
        data_memory1[3]   <= 16'd9      ;//soft_reset_cgen
        data_memory1[4]   <= 16'd2457   ;//soft_reset_analog
        data_memory1[5]   <= 16'd4      ;//pll_power_down
        data_memory1[6]   <= 16'd4      ;//Clock_Generator
        data_memory1[7]   <= 16'd0      ;//Clock Generator Configuration
        //stadby_state 
        data_memory1[8]   <= 16'd0      ;//Image Core Configuration
        data_memory1[9]   <= 16'd0      ;//AFE Configuration
        data_memory1[10]  <= 16'd0      ;//Bias Power Down Configuration
        data_memory1[11]  <= 16'd34955  ;//Bias Configuration
        data_memory1[12]  <= 16'd21448  ;//AFE Bias Configuration
        data_memory1[13]  <= 16'd34952  ;//Column Multiplexer Bias Configuration
        data_memory1[14]  <= 16'd136    ;//LVDS Bias Configuration
        data_memory1[15]  <= 16'd136    ;//LVDS Bias Configuration
        data_memory1[16]  <= 16'd8736   ;//Charge Pump Configuration
        data_memory1[17]  <= 16'd0      ;//Temperature Sensor Configuration
        data_memory1[18]  <= 16'd0      ;//LVDS Power Down Configuration
        
        data_memory1[19]  <= 16'd341    ;//Data Formating - Training Pattern
        data_memory1[20]  <= 16'd42     ;//LVDS Power Down Configuration
        data_memory1[21]  <= 16'd21     ;//Data Formating - BL Indication
        data_memory1[22]  <= 16'd53     ;//Data Formating - IMG Indication
        data_memory1[23]  <= 16'd37     ;//Data Formating - IMG Indication
        data_memory1[24]  <= 16'd42     ;//LVDS Power Down Configuration
        data_memory1[25]  <= 16'd21     ;//Data Formating - BL Indication
        data_memory1[26]  <= 16'd53     ;//Data Formating - IMG Indication
        data_memory1[27]  <= 16'd37     ;//Data Formating - IMG Indication
        data_memory1[28]  <= 16'd89     ;//Data Formating - CRC Indication
        data_memory1[29]  <= 16'd934    ;//Data Formating - TR Indication

        data_memory1[30]  <= 16'd16392  ;//Black Calibration Configuration
        data_memory1[31]  <= 16'd1      ;//Black Calibration and Data Formating Configuration
        data_memory1[32]  <= 16'd15     ;//Data Formating - Training Pattern
        data_memory1[33]  <= 16'd0      ;//Data Formating Test Configuration
        data_memory1[34]  <= 16'd256    ;//Data Formating Test Configuration
        data_memory1[35]  <= 16'd770    ;//Data Formating Test Configuration
        data_memory1[36]  <= 16'd0      ;//Data Formating Test Configuration
        data_memory1[37]  <= 16'd15     ;//AEC Configuration
        data_memory1[38]  <= 16'd24760  ;//AEC Configuration

        data_memory1[39]  <= 16'd128    ;//Red Scale Factor
        data_memory1[40]  <= 16'd128    ;//Green1 Scale Factor
        data_memory1[41]  <= 16'd128    ;//Green2 Scale Factor
        data_memory1[42]  <= 16'd128    ;//Blue Scale Factor

        data_memory1[43]  <= 16'd1      ;//Minimum Exposure Time
        data_memory1[44]  <= 16'd2048   ;//Minimum Gain
        data_memory1[45]  <= 16'd1023   ;//Maximum Exposure Time
        data_memory1[46]  <= 16'd4109   ;//Maximum Gain
        data_memory1[47]  <= 16'd0      ;//Sequencer General Configuration
        data_memory1[48]  <= 16'd0      ;//Sequencer Delay Configuration
        data_memory1[49]  <= 16'd228    ;//Integration Control
        data_memory1[50]  <= 16'd1      ;//Active ROI Selection
        data_memory1[51]  <= 16'd258    ;//Black Line Configuration
        
        data_memory1[52]  <= 16'd1      ;//Exposure/Frame Rate Configuration
        data_memory1[53]  <= 16'd0      ;//Exposure/Frame Rate Configuration
        data_memory1[54]  <= 16'd0      ;//Exposure/Frame Rate Configuration
        data_memory1[55]  <= 16'd0      ;//Exposure/Frame Rate Configuration
        data_memory1[56]  <= 16'd0      ;//Exposure/Frame Rate Configuration
        
        data_memory1[57]  <= 16'd483    ;//Gain Configuration
        data_memory1[58]  <= 16'd128    ;//Gain Configuration

        data_memory1[59]  <= 16'd895    ;//Synchronization Configuration
        data_memory1[60]  <= 16'd0      ;//Reference Line Configuration
        data_memory1[61]  <= 16'd12319  ;//Sequencer Program Configuration
        data_memory1[62]  <= 16'd1      ;//Active ROI Selection
        //AEC x
        data_memory1[63]  <= 16'd0      ;//AEC ROI Configuration
        //AEC y
        data_memory1[64]  <= 16'd0      ;//AEC y_start
        data_memory1[65]  <= 16'd0      ;//AEC y_end
        //x,y
        data_memory1[66]  <= 16'd40704  ;//ROI Configuration x0
        data_memory1[67]  <= 16'd0      ;//y0_start
        data_memory1[68]  <= 16'd1023   ;//y0_end

        data_memory1[69]  <= 16'd40704  ;//x1
        data_memory1[70]  <= 16'd0      ;//y1_start
        data_memory1[71]  <= 16'd1023   ;//y1_end

        data_memory1[72]  <= 16'd40704  ;//x2
        data_memory1[73]  <= 16'd0      ;//y2_start
        data_memory1[74]  <= 16'd1023   ;//y2_end

        data_memory1[75]  <= 16'd40704  ;//x3
        data_memory1[76]  <= 16'd0      ;//y3_start
        data_memory1[77]  <= 16'd1023   ;//y3_end

        data_memory1[78]  <= 16'd40704  ;//x4
        data_memory1[79]  <= 16'd0      ;//y4_start
        data_memory1[80]  <= 16'd1023   ;//y4_end

        data_memory1[81]  <= 16'd40704  ;//x5
        data_memory1[82]  <= 16'd0      ;//y5_start
        data_memory1[83]  <= 16'd1023   ;//y5_end

        data_memory1[84]  <= 16'd40704  ;//x6
        data_memory1[85]  <= 16'd0      ;//y6_start
        data_memory1[86]  <= 16'd1023   ;//y6_end

        data_memory1[87]  <= 16'd40704  ;//x7
        data_memory1[88]  <= 16'd0      ;//y7_start
        data_memory1[89]  <= 16'd1023   ;//y7_end

        data_memory1[90]  <= 16'd3657   ;

        data_memory1[91] <= data_memory[47] & 16'b0111_1111_1111_1111;

    end

    //数据初始华与数据读入，up
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin    
            data_memory[0]   <= 16'd0   ; 
            //
            // data_memory[1] <= 16'd0  ;//chip_configuration:黑白，LVDS模式 16'd3
            // data_memory[2] <= 16'd0  ;//soft_reset_pll，PLL_clock复位 16'd15
            // data_memory[3] <= 16'd1  ;//soft_reset_cgen,工作模式 16'd1
            // data_memory[4] <= 16'd0  ;//soft_reset_analog,工作模式 16'd0
            // data_memory[5] <= 16'd7  ;//pll_power_down，PLL使能 16'd0
            // data_memory[6] <= 16'd3  ;//Clock_Generator,10-bit,LVDS 16'd0
            // data_memory[7] <= 16'd1  ;//Clock Generator Configuration,使能配置 16'd0

            data_memory[1] <= 16'd3         ;//chip_configuration:黑白，LVDS模式 16'd3
            data_memory[2] <= 16'd15        ;//soft_reset_pll，PLL_clock复位 16'd15
            data_memory[3] <= 16'd1         ;//soft_reset_cgen,工作模式 16'd1
            data_memory[4] <= 16'd0         ;//soft_reset_analog,工作模式 16'd0
            data_memory[5] <= 16'd0         ;//pll_power_down，PLL使能 16'd0
            data_memory[6] <= 16'd0         ;//Clock_Generator,10-bit,LVDS 16'd0
            data_memory[7] <= 16'd0         ;//Clock Generator Configuration,使能配置 16'd0
            //stadby_state
            data_memory[8]  <= 16'd7        ;   //
            data_memory[9]  <= 16'd1        ;   //
            data_memory[10] <= 16'd1        ;   //
            data_memory[11] <= 16'd34955    ;//
            data_memory[12] <= 16'd21448    ;
            data_memory[13] <= 16'd34952    ;
            data_memory[14] <= 16'd136      ;
            data_memory[15] <= 16'd136      ;
            data_memory[16] <= 16'd8743     ;//0010 0010 0010 0111
            data_memory[17] <= 16'd0        ;   //1
            data_memory[18] <= 16'd7        ;   //111

            data_memory[19]  <= 16'd934     ;
            data_memory[20]  <= 16'd42      ;
            data_memory[21]  <= 16'd21      ;
            data_memory[22]  <= 16'd53      ;
            data_memory[23]  <= 16'd37      ;
            data_memory[24]  <= 16'd42      ;
            data_memory[25]  <= 16'd21      ;
            data_memory[26]  <= 16'd48      ;
            data_memory[27]  <= 16'd37      ;
            data_memory[28]  <= 16'd89      ;
            data_memory[29]  <= 16'd934     ;

            data_memory[30]  <= 16'd16392   ;
            data_memory[31]  <= 16'b0010_0000_0000_0001;  //???
            data_memory[32]  <= 16'd15      ;
            data_memory[33]  <= 16'd0       ;
            data_memory[34]  <= 16'd256     ;
            data_memory[35]  <= 16'd770     ;
            data_memory[36]  <= 16'd0       ;
            data_memory[37]  <= 16'd16      ;
            data_memory[38]  <= 16'd24760   ;

            data_memory[39]  <= 16'd128     ;//Red Scale Factor
            data_memory[40]  <= 16'd128     ;//Green1 Scale Factor
            data_memory[41]  <= 16'd128     ;//Green2 Scale Factor
            data_memory[42]  <= 16'd128     ;//Blue Scale Factor

            data_memory[43]  <= 16'd1       ;
            data_memory[44]  <= 16'd0       ;   //???
            data_memory[45]  <= 16'd65535   ;
            data_memory[46]  <= 16'd65535   ;//???
            data_memory[47]  <= 16'b0000_0000_0000_0001;//重点配置的寄存器
            data_memory[48]  <= 16'b0110_0100_0000_0000;//行行之间的延时
            data_memory[49]  <= 16'b0000_0000_1110_0000;//???  ???
            data_memory[50]  <= 16'd1       ; //显示窗口选择
            data_memory[51]  <= 16'd258     ;//黑电平设置，???128寄存器配合，
            //Exposure/Frame Rate Configuration
            data_memory[52]  <= 16'd72      ;
            data_memory[53]  <= 16'd0       ;//帧与帧之间的RESET ???
            data_memory[54]  <= 16'd200     ;//曝光时间
            data_memory[55]  <= 16'd10      ;//双坡度曝光时???
            data_memory[56]  <= 16'd10      ;//三坡度曝光时???
            //Gain Configuration
            data_memory[57]  <= 16'd483     ;   //
            data_memory[58]  <= 16'd32      ;//digital gain
            // ROI Selection
            data_memory[59]  <= 16'd895     ;
            data_memory[60]  <= 16'd0       ;
            data_memory[61]  <= 16'd12319   ;
            data_memory[62]  <= 16'd1       ;  //窗口选择

            data_memory[63]  <= {8'd81,8'd0};//{8'd47,8'd32};//AEC ROI Configuration// {x_end??x_start}
            data_memory[64]  <= 16'd0       ;//16'd176;//AEC y_start
            data_memory[65]  <= 16'd479     ;//16'd303;//AEC y_end

            data_memory[66]  <= {8'd81,8'd0};//16'd4352;//ROI Configuration x0
            data_memory[67]  <= 16'd0       ;//16'd0;//y0_start
            data_memory[68]  <= 16'd479     ;//16'd127;//y0_end

            data_memory[69]  <= 16'd25600   ;//x1
            data_memory[70]  <= 16'd0       ;//y1_start
            data_memory[71]  <= 16'd399     ;//y1_end

            data_memory[72]  <= 16'd25600   ;//x2
            data_memory[73]  <= 16'd0       ;//y2_start
            data_memory[74]  <= 16'd399     ;//y2_end

            data_memory[75]  <= 16'd25600   ;//x3
            data_memory[76]  <= 16'd0       ;//y3_start
            data_memory[77]  <= 16'd399     ;//y3_end

            data_memory[78]  <= 16'd25600   ;//x4
            data_memory[79]  <= 16'd0       ;//y4_start
            data_memory[80]  <= 16'd399     ;//y4_end

            data_memory[81]  <= 16'd25600   ;//x5
            data_memory[82]  <= 16'd0       ;//y5_start
            data_memory[83]  <= 16'd399     ;//y5_end

            data_memory[84]  <= 16'd25600   ;//x6
            data_memory[85]  <= 16'd0       ;//y6_start
            data_memory[86]  <= 16'd399     ;//y6_end

            data_memory[87]  <= 16'd25600   ;//x7
            data_memory[88]  <= 16'd0       ;//y7_start
            data_memory[89]  <= 16'd399     ;//y7_end
            data_memory[90]  <= 16'b0000_0000_0000_0001;//重点配置的寄存器
            //data_memory[90]  <= 16'b0000_0100_0111_0101;//重点配置的寄存器
        end else if(write_en)begin
            data_memory[addr[7:0]] <= data_in;
            data_memory[90] <= data_memory[47] | 16'b0000_0000_0000_0001;
        end
    end

    //数据读出
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            data_out <= 16'd0;
        end else if(read_en) begin
            if(up_down) begin
                data_out <= data_memory[addr[7:0]];
            end else begin
                data_out <= data_memory[addr[7:0]];
            end
        end else begin
            data_out <= data_out;
        end
    end

endmodule