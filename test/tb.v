`default_nettype none
`timescale 1ns / 1ps

/* Testbench for the SAR logic with an ideal comparator.
 * cocotb drives vin_code (the input level in LSBs, 0..255) and checks result.
 */
module tb ();

  initial begin
    $dumpfile("tb.vcd");
    $dumpvars(0, tb);
    #1;
  end

  reg        clk;
  reg        rst_n;
  reg        start;
  reg        cont;
  reg  [7:0] vin_code;

  wire       sample;
  wire       cmp_clk;
  wire [7:0] dac;
  wire [7:0] result;
  wire       busy;
  wire       done;

  // ideal comparator: input at or above the DAC level keeps the trial bit
  wire cmp = (vin_code >= dac);

  sar_logic dut (
      .clk    (clk),
      .rst_n  (rst_n),
      .start  (start),
      .cont   (cont),
      .cmp    (cmp),
      .sample (sample),
      .cmp_clk(cmp_clk),
      .dac    (dac),
      .result (result),
      .busy   (busy),
      .done   (done)
  );

  // wrapper with the TT pin map, driven by the same stimulus
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;
  wire       d_sample;
  wire       d_cmp_clk;
  wire [7:0] d_dac;
  wire       d_cmp = (vin_code >= d_dac);

  sar_digital dig (
      .clk    (clk),
      .rst_n  (rst_n),
      .ui_in  ({cont, start}),
      .uo_out (uo_out),
      .uio_out(uio_out),
      .uio_oe (uio_oe),
      .sample (d_sample),
      .cmp_clk(d_cmp_clk),
      .dac    (d_dac),
      .cmp    (d_cmp)
  );

endmodule
