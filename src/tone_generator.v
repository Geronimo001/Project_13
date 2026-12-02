`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 11:52:18
// Design Name: 
// Module Name: square_wave_220hz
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


module tone_generator (
    input wire clk,
    input wire [1:0] frequency,
    input wire square_select,
    output wire [7:0] audio_sample
);

    function [10:0] get_step_limit(input [1:0] sel);
        case (sel)
            2'b00: get_step_limit = 11'd1776;
            2'b01: get_step_limit = 11'd888;
            2'b10: get_step_limit = 11'd592;
            2'b11: get_step_limit = 11'd444;
        endcase
    endfunction

    reg [10:0] step_cnt = 0;
    reg [7:0] addr = 0;

    always @(posedge clk) begin
        if (step_cnt >= get_step_limit(frequency) - 1'b1) begin
            step_cnt <= 0;
            addr <= addr + 1'b1;
        end else begin
            step_cnt <= step_cnt + 1'b1;
        end
    end

    wire [7:0] sine_sample;

    sine_rom rom_inst (
        .clka(clk),
        .addra(addr),
        .douta(sine_sample)
    );

    assign audio_sample = square_select ?
                          (addr[7] ? 8'd0 : 8'd255) :
                          sine_sample;

endmodule
