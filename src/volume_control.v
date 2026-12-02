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


module volume_control (
    input wire [7:0] sample,
    input wire [1:0] volume,
    output reg [7:0] scaled_sample
);

    always @(*) begin
        case (volume)
            2'b00: scaled_sample = 8'd128;
            2'b01: scaled_sample = (sample >> 2) + 8'd96;
            2'b10: scaled_sample = (sample >> 1) + 8'd64;
            2'b11: scaled_sample = sample;
            default: scaled_sample = 8'd128;
        endcase
    end

endmodule
