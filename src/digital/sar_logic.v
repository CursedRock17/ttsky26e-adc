/*
 * Copyright (c) 2026 Lucas Wendland
 * SPDX-License-Identifier: Apache-2.0
 *
 * Synchronous SAR control logic for an 8-bit charge-redistribution ADC.
 *
 * Conversion (8 bits, MSB first), 2 clk cycles per bit:
 *   SAMPLE : sample = 1 for SAMPLE_CYCLES clocks, dac = 0
 *   per bit: phase 0 -> dac = code | trial bit, comparator in reset (cmp_clk = 0)
 *            phase 1 -> cmp_clk = 1, decision read on the next rising edge
 *   cmp = 1 means the input is above the DAC level, so the trial bit is kept.
 *   After bit 0: result updates, done pulses high for one clock.
 * One conversion takes SAMPLE_CYCLES + 16 + 1 clocks (21 with the default
 * SAMPLE_CYCLES = 4, i.e. 2.1 us at 10 MHz).
 *
 * TODO(Lucas): this is a clocked starting point. Wulff's design is self-timed
 * (the comparator ready signal clocks the next bit). Swap in an async loop
 * here if you go that way, and keep the testbench interface.
 */

`default_nettype none

module sar_logic #(
    parameter SAMPLE_CYCLES = 4
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,    // rising edge starts one conversion
    input  wire       cont,     // high: convert back to back
    input  wire       cmp,      // comparator decision (1 = VIN above DAC)
    output reg        sample,   // S/H switch control (1 = track)
    output reg        cmp_clk,  // comparator latch strobe
    output reg  [7:0] dac,      // CDAC bottom-plate control, MSB = largest cap
    output reg  [7:0] result,
    output wire       busy,
    output reg        done
);

    localparam IDLE    = 2'd0;
    localparam SAMPLE  = 2'd1;
    localparam CONVERT = 2'd2;

    reg [1:0] state;
    reg [2:0] bit_idx;
    reg       phase;
    reg [7:0] code;
    reg [3:0] scount;
    reg [1:0] start_sync;

    wire start_edge = start_sync[0] & ~start_sync[1];

    assign busy = (state != IDLE);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= IDLE;
            bit_idx    <= 3'd7;
            phase      <= 1'b0;
            code       <= 8'd0;
            scount     <= 4'd0;
            start_sync <= 2'b00;
            sample     <= 1'b0;
            cmp_clk    <= 1'b0;
            dac        <= 8'd0;
            result     <= 8'd0;
            done       <= 1'b0;
        end else begin
            start_sync <= {start_sync[0], start};
            done       <= 1'b0;

            case (state)
                IDLE: begin
                    sample  <= 1'b0;
                    cmp_clk <= 1'b0;
                    if (start_edge || cont) begin
                        state  <= SAMPLE;
                        sample <= 1'b1;
                        dac    <= 8'd0;
                        scount <= SAMPLE_CYCLES - 1;
                    end
                end

                SAMPLE: begin
                    if (scount == 0) begin
                        sample  <= 1'b0;
                        state   <= CONVERT;
                        bit_idx <= 3'd7;
                        phase   <= 1'b0;
                        code    <= 8'd0;
                        dac     <= 8'b1000_0000;
                    end else begin
                        scount <= scount - 1'b1;
                    end
                end

                CONVERT: begin
                    if (!phase) begin
                        cmp_clk <= 1'b1;
                        phase   <= 1'b1;
                    end else begin
                        cmp_clk <= 1'b0;
                        phase   <= 1'b0;
                        if (bit_idx == 3'd0) begin
                            result <= cmp ? dac : (dac & ~8'd1);
                            done   <= 1'b1;
                            code   <= 8'd0;
                            dac    <= 8'd0;
                            if (cont) begin
                                state  <= SAMPLE;
                                sample <= 1'b1;
                                scount <= SAMPLE_CYCLES - 1;
                            end else begin
                                state <= IDLE;
                            end
                        end else begin
                            // keep or drop the bit under test, then try the next one
                            code    <= cmp ? dac : (dac & ~(8'd1 << bit_idx));
                            dac     <= (cmp ? dac : (dac & ~(8'd1 << bit_idx)))
                                       | (8'd1 << (bit_idx - 1'b1));
                            bit_idx <= bit_idx - 1'b1;
                        end
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
