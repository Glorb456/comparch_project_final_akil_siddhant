module buzzer_controller(
    input logic clk,
    input logic [31:0] dmem_data_out, //determines frequency
    output logic speaker_out
);

    logic pwm_interval; //calculated frequency based on note

    logic [$clog2(pwm_interval) - 1:0] pwm_count = 0;

    logic [$clog2(pwm_interval) - 1:0] pwm_value;


    always_ff @(posedge clk) begin

    end 

    always_comb begin
        //calculates frequency based on note
    end 


    always_ff @(posedge clk) begin
        if (pwm_count == pwm_interval - 1) begin
            pwm_count <= 0;
        end
        else begin
            pwm_count <= pwm_count + 1;
        end
    end

    assign speaker_out = (pwm_count > pwm_value) ? 1'b0 : 1'b1;


endmodule