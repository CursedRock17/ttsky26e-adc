/*
 * Copyright (c) 2026 Lucas Wendland
 * SPDX-License-Identifier: Apache-2.0
 *
 * Digital macro for the SAR ADC: sar_logic plus the Tiny Tapeout pin map.
 *   ui_in[0]  START (rising edge starts one conversion)
 *   ui_in[1]  CONT  (high: convert back to back)
 *   uo_out    result D[7:0]
 *   uio_out   {6'b0, done, busy}, uio_oe = 8'b0000_0011
 * The analog side (sample, cmp_clk, dac, cmp) goes to the S/H switches,
 * the comparator and the CDAC bottom-plate drivers.
 */

`default_nettype none

module sar_digital (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [1:0] ui_in,
    output wire [7:0] uo_out,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    // analog side
    output wire       sample,
    output wire       cmp_clk,
    output wire [7:0] dac,
    input  wire       cmp
);

    wire busy;
    wire done;

    sar_logic #(
        .SAMPLE_CYCLES(4)
    ) u_sar (
        .clk    (clk),
        .rst_n  (rst_n),
        .start  (ui_in[0]),
        .cont   (ui_in[1]),
        .cmp    (cmp),
        .sample (sample),
        .cmp_clk(cmp_clk),
        .dac    (dac),
        .result (uo_out),
        .busy   (busy),
        .done   (done)
    );

    assign uio_out = {6'b0, done, busy};
    assign uio_oe  = 8'b0000_0011;

endmodule
