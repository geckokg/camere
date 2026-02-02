`timescale 1ns / 1ps

module tri_module#(
    parameter fre = 200,
    parameter duty = 10
)
(   
    input sys_clk,
    input sys_rst_n,

    output reg tri_0
    );

    parameter fre_cnt_end = 50_000_000/fre;
    parameter duty_cnt_end = 50*duty;
    // assign duty_cnt_end = 100; //20us

    //计数器
    reg [31:0]fre_cnt;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            fre_cnt <= 32'd0;
        end
        else if(fre_cnt > fre_cnt_end) begin
            fre_cnt <= 32'd0;
        end
        else begin
            fre_cnt <= fre_cnt + 1'b1;
        end
    end
    //产生触发信号
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            tri_0 <= 1'b0;
        end
        else if(fre_cnt < duty_cnt_end) begin
            tri_0 <= 1'b1;
        end
        else begin
            tri_0 <= 1'b0;
        end
    end


endmodule
