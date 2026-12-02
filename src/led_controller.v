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


module led_controller (
    input wire [1:0] volume1,
    input wire [1:0] volume2,
    input wire mic_mode,
    input wire [7:0] mic_magnitude,
    output reg [15:0] led
);

    reg [15:0] led_vol1;
    reg [7:0] led_ch1;
    reg [7:0] led_ch2;
    reg [15:0] led_mic;

    always @(*) begin
        case (volume1)
            2'b00: led_vol1 = 16'h0000;
            2'b01: led_vol1 = 16'h000F;
            2'b10: led_vol1 = 16'h00FF;
            2'b11: led_vol1 = 16'hFFFF;
            default: led_vol1 = 16'h0000;
        endcase
    end

    always @(*) begin
        case (volume1)
            2'b00: led_ch1 = 8'h00;
            2'b01: led_ch1 = 8'h03;
            2'b10: led_ch1 = 8'h0F;
            2'b11: led_ch1 = 8'hFF;
            default: led_ch1 = 8'h00;
        endcase

        case (volume2)
            2'b00: led_ch2 = 8'h00;
            2'b01: led_ch2 = 8'hC0;
            2'b10: led_ch2 = 8'hF0;
            2'b11: led_ch2 = 8'hFF;
            default: led_ch2 = 8'h00;
        endcase
    end

    always @(*) begin
        if      (mic_magnitude > 60) led_mic = 16'hFFFF;
        else if (mic_magnitude > 52) led_mic = 16'h7FFF;
        else if (mic_magnitude > 44) led_mic = 16'h3FFF;
        else if (mic_magnitude > 38) led_mic = 16'h1FFF;
        else if (mic_magnitude > 32) led_mic = 16'h0FFF;
        else if (mic_magnitude > 28) led_mic = 16'h07FF;
        else if (mic_magnitude > 24) led_mic = 16'h03FF;
        else if (mic_magnitude > 20) led_mic = 16'h01FF;
        else if (mic_magnitude > 16) led_mic = 16'h00FF;
        else if (mic_magnitude > 12) led_mic = 16'h007F;
        else if (mic_magnitude > 9)  led_mic = 16'h003F;
        else if (mic_magnitude > 6)  led_mic = 16'h001F;
        else if (mic_magnitude > 4)  led_mic = 16'h000F;
        else if (mic_magnitude > 2)  led_mic = 16'h0007;
        else if (mic_magnitude > 1)  led_mic = 16'h0003;
        else if (mic_magnitude > 0)  led_mic = 16'h0001;
        else                         led_mic = 16'h0000;
    end

    always @(*) begin
        if (mic_mode)
            led = led_mic;
        else if ((volume2 != 0) && (volume1 != 0))
            led = {led_ch2, led_ch1};
        else
            led = led_vol1;
    end

endmodule
