module buzzer_controller(
    input logic clk,
    input logic [7:0] note_byte, //determines frequency
    output logic speaker_out
);
    logic [2:0] oct;
    logic [17:0] half_period_clocks;
    logic [17:0] pwm_count = 0;
    
    initial begin
        speaker_out = 1'b0;
    end 

    assign oct = note_byte[6:4]; // Octave 1 uses code 0.

    always_comb begin
        case (note_byte[3:0])
            4'd0: begin
                // C
                case (oct)
                    3'd0: half_period_clocks = 18'd183_468;
                    3'd1: half_period_clocks = 18'd91_734;
                    3'd2: half_period_clocks = 18'd45_867;
                    3'd3: half_period_clocks = 18'd22_934;
                    3'd4: half_period_clocks = 18'd11_467;
                    3'd5: half_period_clocks = 18'd5_733;
                    3'd6: half_period_clocks = 18'd2_867;
                    3'd7: half_period_clocks = 18'd1_433;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd1: begin
                // C#
                case (oct)
                    3'd0: half_period_clocks = 18'd173_171;
                    3'd1: half_period_clocks = 18'd86_586;
                    3'd2: half_period_clocks = 18'd43_293;
                    3'd3: half_period_clocks = 18'd21_646;
                    3'd4: half_period_clocks = 18'd10_823;
                    3'd5: half_period_clocks = 18'd5_412;
                    3'd6: half_period_clocks = 18'd2_706;
                    3'd7: half_period_clocks = 18'd1_353;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd2: begin
                // D
                case (oct)
                    3'd0: half_period_clocks = 18'd163_452;
                    3'd1: half_period_clocks = 18'd81_726;
                    3'd2: half_period_clocks = 18'd40_863;
                    3'd3: half_period_clocks = 18'd20_431;
                    3'd4: half_period_clocks = 18'd10_216;
                    3'd5: half_period_clocks = 18'd5_108;
                    3'd6: half_period_clocks = 18'd2_554;
                    3'd7: half_period_clocks = 18'd1_277;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd3: begin
                // D#
                case (oct)
                    3'd0: half_period_clocks = 18'd154_278;
                    3'd1: half_period_clocks = 18'd77_139;
                    3'd2: half_period_clocks = 18'd38_569;
                    3'd3: half_period_clocks = 18'd19_285;
                    3'd4: half_period_clocks = 18'd9_642;
                    3'd5: half_period_clocks = 18'd4_821;
                    3'd6: half_period_clocks = 18'd2_411;
                    3'd7: half_period_clocks = 18'd1_205;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd4: begin
                // E
                case (oct)
                    3'd0: half_period_clocks = 18'd145_619;
                    3'd1: half_period_clocks = 18'd72_809;
                    3'd2: half_period_clocks = 18'd36_405;
                    3'd3: half_period_clocks = 18'd18_202;
                    3'd4: half_period_clocks = 18'd9_101;
                    3'd5: half_period_clocks = 18'd4_551;
                    3'd6: half_period_clocks = 18'd2_275;
                    3'd7: half_period_clocks = 18'd1_138;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd5: begin
                // F
                case (oct)
                    3'd0: half_period_clocks = 18'd137_446;
                    3'd1: half_period_clocks = 18'd68_723;
                    3'd2: half_period_clocks = 18'd34_361;
                    3'd3: half_period_clocks = 18'd17_181;
                    3'd4: half_period_clocks = 18'd8_590;
                    3'd5: half_period_clocks = 18'd4_295;
                    3'd6: half_period_clocks = 18'd2_148;
                    3'd7: half_period_clocks = 18'd1_074;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd6: begin
                // F#
                case (oct)
                    3'd0: half_period_clocks = 18'd129_732;
                    3'd1: half_period_clocks = 18'd64_866;
                    3'd2: half_period_clocks = 18'd32_433;
                    3'd3: half_period_clocks = 18'd16_216;
                    3'd4: half_period_clocks = 18'd8_108;
                    3'd5: half_period_clocks = 18'd4_054;
                    3'd6: half_period_clocks = 18'd2_027;
                    3'd7: half_period_clocks = 18'd1_014;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd7: begin
                // G
                case (oct)
                    3'd0: half_period_clocks = 18'd122_450;
                    3'd1: half_period_clocks = 18'd61_225;
                    3'd2: half_period_clocks = 18'd30_613;
                    3'd3: half_period_clocks = 18'd15_306;
                    3'd4: half_period_clocks = 18'd7_653;
                    3'd5: half_period_clocks = 18'd3_827;
                    3'd6: half_period_clocks = 18'd1_913;
                    3'd7: half_period_clocks = 18'd957;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd8: begin
                // G#
                case (oct)
                    3'd0: half_period_clocks = 18'd115_578;
                    3'd1: half_period_clocks = 18'd57_789;
                    3'd2: half_period_clocks = 18'd28_894;
                    3'd3: half_period_clocks = 18'd14_447;
                    3'd4: half_period_clocks = 18'd7_224;
                    3'd5: half_period_clocks = 18'd3_612;
                    3'd6: half_period_clocks = 18'd1_806;
                    3'd7: half_period_clocks = 18'd903;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd9: begin
                // A
                case (oct)
                    3'd0: half_period_clocks = 18'd109_091;
                    3'd1: half_period_clocks = 18'd54_545;
                    3'd2: half_period_clocks = 18'd27_273;
                    3'd3: half_period_clocks = 18'd13_636;
                    3'd4: half_period_clocks = 18'd6_818;
                    3'd5: half_period_clocks = 18'd3_409;
                    3'd6: half_period_clocks = 18'd1_705;
                    3'd7: half_period_clocks = 18'd852;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd10: begin
                // A#
                case (oct)
                    3'd0: half_period_clocks = 18'd102_968;
                    3'd1: half_period_clocks = 18'd51_484;
                    3'd2: half_period_clocks = 18'd25_742;
                    3'd3: half_period_clocks = 18'd12_871;
                    3'd4: half_period_clocks = 18'd6_436;
                    3'd5: half_period_clocks = 18'd3_218;
                    3'd6: half_period_clocks = 18'd1_609;
                    3'd7: half_period_clocks = 18'd804;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            4'd11: begin
                // B
                case (oct)
                    3'd0: half_period_clocks = 18'd97_189;
                    3'd1: half_period_clocks = 18'd48_594;
                    3'd2: half_period_clocks = 18'd24_297;
                    3'd3: half_period_clocks = 18'd12_149;
                    3'd4: half_period_clocks = 18'd6_074;
                    3'd5: half_period_clocks = 18'd3_037;
                    3'd6: half_period_clocks = 18'd1_519;
                    3'd7: half_period_clocks = 18'd759;
                    default: half_period_clocks = 18'd0;
                endcase
            end
            default: half_period_clocks = 18'd0;
        endcase
    end





    always_ff @(posedge clk) begin
        if (note_byte[3:0] == 4'd13) begin
            speaker_out <= 1'b0;
        end 
        else begin
            if (pwm_count >= half_period_clocks -1) begin
                pwm_count <= 0;
                speaker_out <= 1'b0;
            end 
            else begin
                pwm_count <= pwm_count + 1;
                speaker_out <= ~speaker_out;
            end 

        end 

    end 
endmodule





