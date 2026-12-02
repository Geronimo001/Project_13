`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 14:23:16
// Design Name: 
// Module Name: microphone_reader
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


module microphone_reader (
    input wire clk,
    input wire mic_data,

    output reg mic_clk = 0,
    output wire mic_lrsel,
    output reg [7:0] mic_pcm_data = 8'd128
);

    assign mic_lrsel = 1'b0;

    reg [5:0] mic_clk_div = 0;
    reg [6:0] pdm_sample_cnt = 0;
    reg [7:0] pdm_accum = 0;

    always @(posedge clk) begin
        if (mic_clk_div >= 20) begin
            mic_clk_div <= 0;
            mic_clk <= ~mic_clk;
        end else begin
            mic_clk_div <= mic_clk_div + 1'b1;
        end
    end

    always @(posedge clk) begin
        if (mic_clk_div == 0 && mic_clk == 1'b0) begin

            if (pdm_sample_cnt == 7'd127) begin
                pdm_sample_cnt <= 0;
                mic_pcm_data <= pdm_accum << 1;
                pdm_accum <= 0;
            end else begin
                pdm_sample_cnt <= pdm_sample_cnt + 1'b1;
                pdm_accum <= pdm_accum + {7'd0, mic_data};
            end

        end
    end

endmodule

