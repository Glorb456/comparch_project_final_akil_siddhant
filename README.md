# comparch_project_final_akil_siddhant

Multicycle RV32I processor from Project 1 by Siddhant Kulkarni and Akil Pugalenthi. The FPGA target is the iceBlinkPico (iCE40UP5K-SG48) with its 12 MHz board clock.

## Build and program

Run `make` with Yosys, nextpnr-ice40, and icepack on your `PATH`. This builds `top.bin` using the included board pin file and test program. With the board in DFU mode, run `make prog` to write the bitstream to the user area of SPI flash and boot it. After the initial instruction tests, the program reads the millisecond timer to blink the user LED and alternate the RGB LED between red and green every 512 ms.

The processor uses rising edges throughout. At startup it holds the controller in Fetch and the PC at `0x1000` for 1,024 clocks. Fetch lets instruction memory read the current PC, and Decode latches the result for Execute. In Writeback, both the PC and register file sample their inputs on the same edge, so jump instructions save the old PC plus four.

## Simulate

```sh
iverilog -g2012 -o sim mp4_tb.sv
vvp sim
gtkwave mp4.vcd
```
