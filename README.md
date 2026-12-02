# Project 13: PWM Audio Signal Processor
**Target Hardware:** Digilent Nexys 4 DDR (Artix-7 XC7A100T-1CSG324C) / Nexys A7-100T

## Build & Synthesis Guide (Xilinx Vivado)

Open Vivado and write the following in the Tcl Console:

    source PATH_TO_PROJECT/script/build.tcl

If it is succesful, then you can hit Generate Bitstream.
After finish, open Hardware Manager, Open Target and Program device.

**A speaker/headphone is needed! (wired, a Jack plug is needed and connect it to Mono Audio Output)**

## Architecture Overview

```
                      +-------------------+
                      |   100 MHz Clock   |
                      +---------+---------+
                                |
        +-----------------------+-----------------------+
        |                       |                       |
+-------v-------+       +-------v-------+       +-------v-------+
| Tone Gen 1    |       | Tone Gen 2    |       | PDM Mic Reader|
| Sine / Square |       | Sine / Square |       | Decimator/PCM |
+-------+-------+       +-------+-------+       +-------+-------+
        |                       |                       |
+-------v-------+       +-------v-------+               |
| Vol Control 1 |       | Vol Control 2 |               |
|  (Master Gate)|       | (Gated by Ch1)|               |
+-------+-------+       +-------+-------+               |
        |                       |                       |
        +-----------+-----------+                       |
                    |                                   |
            +-------v-------+                           |
            |  Audio Mixer  |                           |
            +-------+-------+                           |
                    |                                   |
                    +---------------+   +---------------+
                                    |   |
                                +---v---v---+
                                | Mux (Sel) |
                                +-----+-----+
                                      |
                      +---------------+---------------+
                      |                               |
              +-------v-------+               +-------v-------+
              | 8-bit PWM Gen |               | Mic VU-Meter  |
              +-------+-------+               | & LED Driver  |
                      | aud_pwm / aud_sd      +-------+-------+
                      v                               v
                 Audio Jack                    16-bit LED Bar
```

---

## Controls & Feedbacks


### 1. Slide Switches (`SW[10:0]`)

| Switch | Function | Values / Description |
|---|---|---|
| **SW[0]** | Ch 1 Waveform | `0` = Sine wave, `1` = Square wave |
| **SW[2:1]** | Ch 1 Volume (Master) | `00` = Mute, `01` = 25%, `10` = 50%, `11` = 100% |
| **SW[4:3]** | Ch 1 Frequency | `00` = 220 Hz (A3), `01` = 440 Hz (A4), `10` = 660 Hz (E5), `11` = 880 Hz (A5) |
| **SW[5]** | Ch 2 Waveform | `0` = Sine wave, `1` = Square wave |
| **SW[7:6]** | Ch 2 Volume (Gated) | `00` = Mute, `01` = 25%, `10` = 50%, `11` = 100% *(Only active when Ch 1 > 0)* |
| **SW[9:8]** | Ch 2 Frequency | `00` = 220 Hz (A3), `01` = 440 Hz (A4), `10` = 660 Hz (E5), `11` = 880 Hz (A5) |
| **SW[10]** | Audio Select | `0` = Dual Synthesizer, `1` = On-board PDM Microphone pass-through |

### 2. LED Indicators (`LED[15:0]`)

* **Synthesizer Mode (`sw_mic_sel = 0`)**:
  * Dual-channel active (`sw_v1 > 0` and `sw_v2 > 0`): `LED[7:0]` display Channel 1 volume level; `LED[15:8]` display Channel 2 volume level.
  * Single-channel / Channel 1 only: `LED[15:0]` display full-bar scale for Channel 1 volume.
* **Microphone Mode (`sw_mic_sel = 1`)**:
  * 16-level logarithmic/stepped VU-meter tracking ambient sound magnitude in real time.