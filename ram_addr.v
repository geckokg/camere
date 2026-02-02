`timescale 1ns / 1ps
/*
次模块为储存寄存器地址RAM，
只有输出功能

*/


module ram_addr(
        input sys_clk,
        input sys_rst_n,

        input [7:0]addr, //输入地址

        input read_en,      //输入使能，高电平有效

        output reg[8:0]reg_addr //输出需要配置的寄存器地址
    );

    //初始化地址
    reg [8:0]addr_memory[100:0];
    always @(posedge sys_clk) begin
        //low_power
        addr_memory[0]   <= 9'd0;     //chip_id

        addr_memory[1]   <= 9'd16;     //chip_configuration
        addr_memory[2]   <= 9'd32;     //soft_reset_pll
        addr_memory[3]   <= 9'd34;     //soft_reset_cgen
        addr_memory[4]   <= 9'd2;    //soft_reset_analog
        addr_memory[5]   <= 9'd8;    //pll_power_down
        addr_memory[6]   <= 9'd9;    //Clock_Generator
        addr_memory[7]   <= 9'd10;    //Clock Generator Configuration
        //stadby_state  
        addr_memory[8]   <= 9'd40;    //Image Core Configuration
        addr_memory[9]   <= 9'd48;    //AFE Configuration
        addr_memory[10]  <= 9'd64;    //Bias Power Down Configuration
        addr_memory[11]  <= 9'd65;    //Bias Configuration
        addr_memory[12]  <= 9'd66;    //AFE Bias Configuration
        addr_memory[13]  <= 9'd67;    //Column Multiplexer Bias Configuration
        addr_memory[14]  <= 9'd68;    //LVDS Bias Configuration
        addr_memory[15]  <= 9'd69;    //LVDS Bias Configuration
        addr_memory[16]  <= 9'd72;    //Charge Pump Configuration
        addr_memory[17]  <= 9'd96;    //Temperature Sensor Configuration
        addr_memory[18]  <= 9'd112;   //LVDS Power Down Configuration

        addr_memory[19]  <= 9'd116;   //Data Formating - Training Pattern
        addr_memory[20]  <= 9'd117;   //LVDS Power Down Configuration
        addr_memory[21]  <= 9'd118;   //Data Formating - BL Indication
        addr_memory[22]  <= 9'd119;   //Data Formating - IMG Indication
        addr_memory[23]  <= 9'd120;   //Data Formating - IMG Indication
        addr_memory[24]  <= 9'd121;   //LVDS Power Down Configuration
        addr_memory[25]  <= 9'd122;   //Data Formating - BL Indication
        addr_memory[26]  <= 9'd123;   //Data Formating - IMG Indication
        addr_memory[27]  <= 9'd124;   //Data Formating - IMG Indication
        addr_memory[28]  <= 9'd125;   //Data Formating - CRC Indication
        addr_memory[29]  <= 9'd126;   //Data Formating - TR Indication
        
        addr_memory[30]  <= 9'd128;   //Black Calibration Configuration
        addr_memory[31]  <= 9'd129;   //Black Calibration and Data Formating Configuration
        addr_memory[32]  <= 9'd130;   //Data Formating - Training Pattern
        addr_memory[33]  <= 9'd144;   //Data Formating Test Configuration
        addr_memory[34]  <= 9'd146;   //Data Formating Test Configuration
        addr_memory[35]  <= 9'd147;   //Data Formating Test Configuration
        addr_memory[36]  <= 9'd150;   //Data Formating Test Configuration
        addr_memory[37]  <= 9'd160;   //AEC Configuration
        addr_memory[38]  <= 9'd161;   //AEC Configuration

        addr_memory[39]  <= 9'd162;   //Red Scale Factor
        addr_memory[40]  <= 9'd163;   //Green1 Scale Factor
        addr_memory[41]  <= 9'd164;   //Green2 Scale Factor
        addr_memory[42]  <= 9'd165;   //Blue Scale Factor

        addr_memory[43]  <= 9'd168;   //Minimum Exposure Time
        addr_memory[44]  <= 9'd169;   //Minimum Gain
        addr_memory[45]  <= 9'd170;   //Maximum Exposure Time
        addr_memory[46]  <= 9'd171;   //Maximum Gain
        addr_memory[47]  <= 9'd192;   //Sequencer General Configuration
        addr_memory[48]  <= 9'd193;   //Sequencer Delay Configuration
        addr_memory[49]  <= 9'd194;   //Integration Control
        addr_memory[50]  <= 9'd195;   //Active ROI Selection
        addr_memory[51]  <= 9'd197;   //Black Line Configuration
        
        addr_memory[52]  <= 9'd199;   //Exposure/Frame Rate Configuration
        addr_memory[53]  <= 9'd200;   //Exposure/Frame Rate Configuration
        addr_memory[54]  <= 9'd201;   //Exposure/Frame Rate Configuration
        addr_memory[55]  <= 9'd202;   //Exposure/Frame Rate Configuration
        addr_memory[56]  <= 9'd203;   //Exposure/Frame Rate Configuration
        
        addr_memory[57]  <= 9'd204;   //Gain Configuration
        addr_memory[58]  <= 9'd205;   //Gain Configuration

        addr_memory[59]  <= 9'd206;   //Synchronization Configuration
        addr_memory[60]  <= 9'd207;   //Reference Line Configuration
        addr_memory[61]  <= 9'd220;   //Sequencer Program Configuration
        addr_memory[62]  <= 9'd228;   //Active ROI Selection
        //AEC x
        addr_memory[63]  <= 9'd253;   //AEC ROI Configuration
        //AEC y
        addr_memory[64]  <= 9'd254;   //AEC y_start
        addr_memory[65]  <= 9'd255;   //AEC y_end
        //x,y
        addr_memory[66]  <= 9'd256;   //x0
        addr_memory[67]  <= 9'd257;   //y0_start
        addr_memory[68]  <= 9'd258;   //y0_end

        addr_memory[69]  <= 9'd259;   //x1
        addr_memory[70]  <= 9'd260;   //y1_start
        addr_memory[71]  <= 9'd261;   //y1_end

        addr_memory[72]  <= 9'd262;   //x2
        addr_memory[73]  <= 9'd263;   //y2_start
        addr_memory[74]  <= 9'd264;   //y2_end

        addr_memory[75]  <= 9'd265;   //x3
        addr_memory[76]  <= 9'd266;   //y3_start
        addr_memory[77]  <= 9'd267;   //y3_end

        addr_memory[78]  <= 9'd268;   //x4
        addr_memory[79]  <= 9'd269;   //y4_start
        addr_memory[80]  <= 9'd270;   //y4_end

        addr_memory[81]  <= 9'd271;   //x5
        addr_memory[82]  <= 9'd272;   //y5_start
        addr_memory[83]  <= 9'd273;   //y5_end

        addr_memory[84]  <= 9'd274;   //x6
        addr_memory[85]  <= 9'd275;   //y6_start
        addr_memory[86]  <= 9'd276;   //y6_end

        addr_memory[87]  <= 9'd277;   //x7
        addr_memory[88]  <= 9'd278;   //y7_start
        addr_memory[89]  <= 9'd279;   //y7_end

        addr_memory[90]  <= 9'd192;

    end
    //输出地址
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            reg_addr <= 9'd0;
        end
        else if(read_en)begin
            reg_addr <= addr_memory[addr];
        end
        else begin
            reg_addr <= reg_addr;
        end
    end



endmodule
