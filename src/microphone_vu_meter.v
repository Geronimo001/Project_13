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


module microphone_vu_meter (
    input wire clk,
    input wire [7:0] mic_pcm_data,
    output reg [7:0] mic_magnitude = 0
);

    reg [19:0] decay_timer = 0;

    wire [7:0] abs_amp =
        (mic_pcm_data >= 8'd128) ?
        (mic_pcm_data - 8'd128) :
        (8'd128 - mic_pcm_data);

    always @(posedge clk) begin
        if (abs_amp > mic_magnitude) begin
            mic_magnitude <= abs_amp;
        end else begin
            if (decay_timer >= 20'd500000) begin
                decay_timer <= 0;
                if (mic_magnitude > 0)
                    mic_magnitude <= mic_magnitude - 1'b1;
            end else begin
                decay_timer <= decay_timer + 1'b1;
            end
        end
    end

endmodule
