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


module audio_mixer (
    input wire [7:0] channel1,
    input wire [7:0] channel2,
    output wire [7:0] mixed_audio
);

    wire [8:0] mixed_sum;

    assign mixed_sum = channel1 + channel2;
    assign mixed_audio = mixed_sum[8:1];

endmodule
