`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 14:27:35
// Design Name: 
// Module Name: project_13_top_module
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


module project_13_top_module (
    input wire clk_100mhz,

    input wire [1:0] sw_f1,
    input wire [1:0] sw_v1,
    input wire [1:0] sw_f2,
    input wire [1:0] sw_v2,

    input wire sw_w1,
    input wire sw_w2,
    input wire sw_mic_sel,

    output wire [15:0] led,

    output wire aud_pwm,
    output wire aud_sd,

    output wire m_clk,
    input wire m_data,
    output wire m_lrsel
);

    // --------------------------------------------------
    // Internal signals
    // --------------------------------------------------

    wire [7:0] tone1;
    wire [7:0] tone2;

    wire [7:0] scaled1;
    wire [7:0] scaled2;

    wire [7:0] synth_out;
    wire [7:0] mic_pcm_data;
    wire [7:0] active_audio_sample;

    wire [7:0] mic_magnitude;

    // --------------------------------------------------
    // 1. Tone generators
    // --------------------------------------------------

    tone_generator tone_inst1 (
        .clk(clk_100mhz),
        .frequency(sw_f1),
        .square_select(sw_w1),
        .audio_sample(tone1)
    );

    tone_generator tone_inst2 (
        .clk(clk_100mhz),
        .frequency(sw_f2),
        .square_select(sw_w2),
        .audio_sample(tone2)
    );

    // --------------------------------------------------
    // 2. Volume controls
    // --------------------------------------------------

    volume_control volume_inst1 (
        .sample(tone1),
        .volume(sw_v1),
        .scaled_sample(scaled1)
    );
    
    // Gate volume 2: forced to 00 if sw_v1 is 0
    wire [1:0] effective_sw_v2;
    assign effective_sw_v2 = (sw_v1 != 2'b00) ? sw_v2 : 2'b00;

    volume_control volume_inst2 (
        .sample(tone2),
        .volume(effective_sw_v2),
        .scaled_sample(scaled2)
    );

    // --------------------------------------------------
    // 3. Audio mixer
    // --------------------------------------------------

    audio_mixer mixer_inst (
        .channel1(scaled1),
        .channel2(scaled2),
        .mixed_audio(synth_out)
    );

    // --------------------------------------------------
    // 4. Microphone reader
    // --------------------------------------------------

    microphone_reader mic_inst (
        .clk(clk_100mhz),
        .mic_data(m_data),
        .mic_clk(m_clk),
        .mic_lrsel(m_lrsel),
        .mic_pcm_data(mic_pcm_data)
    );

    // --------------------------------------------------
    // 5. Audio source selector
    // --------------------------------------------------

    assign active_audio_sample =
        sw_mic_sel ? mic_pcm_data : synth_out;

    // --------------------------------------------------
    // 6. PWM audio generator
    // --------------------------------------------------

    audio_pwm pwm_inst (
        .clk(clk_100mhz),
        .audio_sample(active_audio_sample),
        .pwm_out(aud_pwm)
    );

    assign aud_sd =
        sw_mic_sel ?
        1'b1 :
        (sw_v1 != 2'b00);

    // --------------------------------------------------
    // 7. Microphone VU meter
    // --------------------------------------------------

    microphone_vu_meter vu_inst (
        .clk(clk_100mhz),
        .mic_pcm_data(mic_pcm_data),
        .mic_magnitude(mic_magnitude)
    );

    // --------------------------------------------------
    // 8. LED controller
    // --------------------------------------------------

    led_controller led_inst (
        .volume1(sw_v1),
        .volume2(effective_sw_v2),
        .mic_mode(sw_mic_sel),
        .mic_magnitude(mic_magnitude),
        .led(led)
    );

endmodule

