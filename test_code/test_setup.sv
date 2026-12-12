// Plays a repeating C7..C8 scale on a PUI Audio AST-030C0MR-R (passive speaker).
// spk_out must drive a transistor/MOSFET, NOT the speaker directly.
// AI generated for testing speaker

module test_setup #(
    parameter integer CLK_HZ      = 12000000,  // set to your board clock
    parameter integer NOTE_CYCLES = CLK_HZ / 4    // 250 ms per note
)(
    input  wire clk,
    input  wire enable,   // switch: 1 = play, 0 = silent
    output reg  spk_out = 1'b0
);
    // Synchronize the asynchronous switch
    reg [1:0] en_sync = 2'b00;
    always @(posedge clk) en_sync <= {en_sync[0], enable};

    reg [31:0] note_cnt = 0;
    reg [31:0] tone_cnt = 0;
    reg [2:0]  note     = 0;
    reg [31:0] half_period;

    // Clock cycles per half period = CLK_HZ / (2 * frequency)
    always @(*) begin
        case (note)
            3'd0: half_period = CLK_HZ / (2 * 2093);  // C7
            3'd1: half_period = CLK_HZ / (2 * 2349);  // D7
            3'd2: half_period = CLK_HZ / (2 * 2637);  // E7
            3'd3: half_period = CLK_HZ / (2 * 2794);  // F7
            3'd4: half_period = CLK_HZ / (2 * 3136);  // G7
            3'd5: half_period = CLK_HZ / (2 * 3520);  // A7
            3'd6: half_period = CLK_HZ / (2 * 3951);  // B7
            default: half_period = CLK_HZ / (2 * 4186);  // C8
        endcase
    end

    always @(posedge clk) begin
        if (!en_sync[1]) begin
            // Idle low so no DC current flows through the speaker
            spk_out  <= 1'b0;
            tone_cnt <= 0;
            note_cnt <= 0;
            note     <= 0;
        end else begin
            if (tone_cnt >= half_period - 1) begin
                tone_cnt <= 0;
                spk_out  <= ~spk_out;
            end else
                tone_cnt <= tone_cnt + 1;

            if (note_cnt >= NOTE_CYCLES - 1) begin
                note_cnt <= 0;
                note     <= note + 1;   // wraps 7 -> 0
            end else
                note_cnt <= note_cnt + 1;
        end
    end
endmodule