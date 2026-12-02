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


module audio_pwm (
    input wire clk,
    input wire [7:0] audio_sample,
    output reg pwm_out = 0
);

    reg [7:0] pwm_counter = 0;

    always @(posedge clk) begin
        pwm_counter <= pwm_counter + 1'b1;
        pwm_out <= (pwm_counter < audio_sample);
    end

endmodule
