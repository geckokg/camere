`timescale 1ns / 1ps

module state_change(

    input sys_clk,
    input sys_rst_n,

    input state_end,

    input  [2:0]state_target,
    output reg [2:0]state_now
    );

    //获取状态结束标志
    reg state_end_temp0;
    reg state_end_temp1;
    wire state_end_mark;
    assign state_end_mark = state_end_temp0 && (!state_end_temp1);
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            state_end_temp0 <= 1'b0;
            state_end_temp1 <= 1'b0;
        end
        else begin
            state_end_temp0 <= state_end;
            state_end_temp1 <= state_end_temp0;
        end
    end 
    //状态切换
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if(!sys_rst_n) begin
            state_now <= `state_power_off;
        end
        else if(state_now < state_target) begin
            case (state_now)
                `state_power_off : begin
                    if(state_end_mark) begin
                        state_now <= `state_low_power;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                `state_low_power : begin
                    if(state_end_mark) begin
                        state_now <= `state_standby;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                `state_standby : begin
                    if(state_end_mark) begin
                        state_now <= `state_ldle;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                `state_ldle : begin
                    if(state_end_mark) begin
                        state_now <= `stste_running;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                default: state_now <= state_now;
            endcase
        end
        else if(state_now > state_target)begin
            case (state_now)
                `state_low_power : begin
                    if(state_end_mark) begin
                        state_now <= `state_power_off;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                `state_standby : begin
                    if(state_end_mark) begin
                        state_now <= `state_low_power;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                `state_ldle : begin
                    if(state_end_mark) begin
                        state_now <= `state_standby;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                `stste_running : begin
                    if(state_end_mark) begin
                        state_now <= `state_ldle;
                    end
                    else begin
                        state_now <= state_now;
                    end
                end
                default: state_now <= state_now;
            endcase
        end
        else begin
            state_now <= state_now;
        end
    end



endmodule
