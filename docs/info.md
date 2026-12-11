<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This project implements a 24-hour digital clock in Verilog. It counts seconds, minutes, and hours based on an input clock signal. Seconds increment up to 59, then reset, minutes increase, and the same logic applies to hours, cycling back every 24 hours

## How to test

You can test it using a Verilog testbench by providing a clock signal and checking that seconds, minutes, and hours increment correctly.

## External hardware

program the design onto an FPGA and verify the time display on the 7-segment display.
