    # Song player. Buzzer = 0xFFFFFFF0 (-16), millis = 0xFFFFFFF8 (-8)
    addi x3, x0, 0          # x3 = index of the current song byte
    addi x4, x0, 400        # x4 = number of song bytes
    addi x5, x0, 136        # x5 = one 16th note in ms (110 BPM)

song_loop:
    lbu x2, 0(x3)           # read the next song byte from dmem
    sb x2, -16(x0)          # send it to the buzzer
    lw x1, -8(x0)           # x1 = start time in ms
wait:
    lw x6, -8(x0)           # x6 = current time in ms
    sub x6, x6, x1          # x6 = ms elapsed since the note started
    bltu x6, x5, wait       # keep waiting until 136 ms have passed
    addi x3, x3, 1          # move to the next byte
    bltu x3, x4, song_loop  # more bytes left: play the next one
    addi x3, x0, 0          # end of song: go back to byte 0
    jal x0, song_loop