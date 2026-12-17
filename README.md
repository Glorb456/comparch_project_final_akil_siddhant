# Song Player on RV32I Processor

Siddhant Kulkarni, Akil Pugalenthi
Computer Architecture Final Project

- **Demo:** https://youtube.com/shorts/kGtzPUU9w9Y
- **Target:** iceBlinkPico (iCE40UP5K-SG48), 12 MHz board clock

## Project Overview

For our final project, we wanted to adapt the RV32I processor that we built from Computer Architecture project 1 to implement something physical to demo. This is because we wanted to learn how the processor interacts with an external component to accomplish a task. Thus, we decided to drive a speaker to play an 8 bit song with the processor where the song is stored in memory. We decided to play "Littleroot Town" from Pokemon since it is a relatively simple song without complex chords since the speaker can only play a single note at a time.

## System Architecture

Our song player utilizes the RV32I processor we implemented in Project 1 for Computer Architecture. The architecture is almost the same, only with a few tweaks to make it able to synthesize on the FPGA and adding the buzzer as a memory mapped peripheral, as well as a dedicated buzzer module that translates our custom note encoding.

### Fixes from Project 1

#### Timing issue

In our earlier version, the instruction register, program counter, and FSM state all changed on the falling edge of the clock. This was a problem because the memory reads synchronously, where it takes addresses on the rising edge and gives data after the clock. To fix this, everything now updates on the rising edge.

#### Instruction Register Write enable

We simply added a write enable to the instruction register. Before, it captured the previous instruction on the Fetch state.

#### Startup reset

Implements a startup reset in the processor. On initial startup, the processor is held for ~1000 clocks, to ensure that the block RAM returns valid data. At this time, the PC is forced to 0x1000 and FSM is held at Fetch.

#### FSM starting values

Starts the initial state at Fetch (F). This was not needed in the test bench, but is on a physical FPGA.

![System architecture diagram](docs/architecture.png)

### memory.sv

This file gives the processor 4 KB data memory for the song. We split up the song and store it in the memory using the four files from song0.txt to song3.txt. Each file is loaded into one byte of a 32-bit memory word. When the processor runs `lbu x2, 0(x3)`, it reads one song byte from data memory and puts it in register x2. Then this byte is sent to address 0xFFFFFFF0 which is used by the buzzer. buzzer_controller then reads this and converts the signal into a note. Finally, a buzzer register is added. This register decodes bits [31:2] for 0xFFFFFFF0 and latches bits [7:0]. The register then starts at 0x0D and holds the byte until the next write. The byte drives buzzer_controller.

### buzzer_controller.sv

buzzer_controller.sv turns an 8-bit note code into a digital square wave. This is done because the speaker operates when it is provided with a square wave. By tuning the frequency of the square wave, we control the speaker to play a certain note. This file takes in an 8-bit note byte from memory. Byte[6:4] encodes the octave at which we want to play the note, Byte[3:0] encodes which musical note to play, and byte[7] is a hold bit that marks whether the note extends into the next one. The hold bit is encoded in the song data but ignored by the hardware. We utilize half the period of the custom period set for each note to create a square wave for the speaker. Each note in each octave gets a different half period for its signal to vary the frequency of the square wave sent to the speaker. Finally, at every rising edge of the clock where the period counter for the note is reached, we flip the speaker_out signal to high if low and vice versa to create the square wave with the different frequencies.

### top.sv

Wires the new buzzer controller module to the memory module, and assigns the speaker_output signal from the buzzer controller to the physical `_48b` pin (package pin 36), which is then connected to the physical buzzer.

## Music Encoding

![8-bit note byte diagram](docs/note_byte.png)

We decided on a custom encoding structure for our 8 bit song. It is a simple fixed-step format, where each byte stores one note that plays for a fixed length of time. First is [3:0] which are the 4 note bits. Conventionally, music has 12 notes, which includes A-G plus sharps/flats (#). The remaining 4 numbers act as rest in our simple encoding, but some possibilities are a DONE signal, a REPEAT signal, or a NEXT_SONG signal. Our code simply loops through the song, so these are not necessary. Next is the octave [6:4]. Our encoding allows for up to 8 octaves, but the buzzer we are using itself has a very narrow (high) frequency range. For this reason, we only use octave codes 5 and 6, which is pitched up from the original Littleroot Town song which used octave codes 4 and 5. Finally is the hold bit [7], labeled "Repeat note (unused)" in the diagram. It is encoded in the song data but ignored by the hardware. We had originally wanted to be able to separate between two of the same notes played back to back, which we would have implemented by adding rests in between notes. However, that would have added extra complexity such as deciding how long a gap to cut from the end of each note.

## Assembly

We initially set x3 to 0 because it starts at byte 0, then we also initialize how many bytes there are in the song with x4 and establish the delay time with x5. We then load the next byte for the song which is then sent to the buzzer to be converted into a note. This is when we also start a timer and do not transition to the next byte until the delay time has passed. After the delay, we move to the next byte and the loop continues until all bytes of the song have been played. When the end is reached, it loops back to 0 and the cycle continues.

## Build and program

1. Assemble the player program into instruction memory files. This needs `binutils-riscv64-unknown-elf`:

   ```sh
   riscv64-unknown-elf-as -march=rv32i -mabi=ilp32 -o song_player.o song_player.s
   riscv64-unknown-elf-ld -m elf32lriscv -Ttext=0x1000 -o song_player.elf song_player.o
   riscv64-unknown-elf-objcopy -O binary -j .text song_player.elf song_player.bin
   od -An -v -tx4 -w4 song_player.bin | tr -d ' ' > song_player.txt
   python3 split_memhfile.py song_player.txt
   ```

2. Split the song into data memory files:

   ```sh
   python3 split_memhfile.py song.txt
   ```

3. Run `make` with Yosys, nextpnr-ice40, and icepack on your `PATH` to build `top.bin`. With the board in DFU mode, run `make prog` to write the bitstream to SPI flash and boot it.

4. Connect `_48b` (package pin 36) to the buzzer through a transistor.

## Simulate

```sh
iverilog -g2012 -o sim mp4_tb.sv
vvp sim
gtkwave mp4.vcd
```
