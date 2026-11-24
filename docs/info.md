## How it works

8-bit successive-approximation (SAR) ADC in SKY130. Analog input on ua[0], reference on ua[1]; pulse START (ui_in[0]) to convert, and the result appears on uo_out[7:0].

## How to test

Apply a known voltage to VIN, pulse START, and read D0-D7.

## External hardware

Adjustable voltage source for VIN and VREF.
