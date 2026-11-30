/*
 * Copyright (c) 2026 Lucas Wendland
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_cursedrock17_adc (
    input  wire       VGND,
    input  wire       VDPWR,    // 1.8v power supply
//    input  wire       VAPWR,    // 3.3v power supply
    input  wire [7:0] ui_in,    // ui[0] START, ui[1] CONT
    output wire [7:0] uo_out,   // D[7:0] conversion result
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // uio[0] BUSY, uio[1] DONE
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    inout  wire [7:0] ua,       // ua[0] VIN, ua[1] VREF (only ua[5:0] can be used)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

endmodule
