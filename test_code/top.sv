module top (
    input  wire clk,
    output wire _48b,
    output wire LED
);

    test_setup #(
        .CLK_HZ(12_000_000)
    ) u_speaker (
        .clk     (clk),
        .enable  (1'b1),
        .spk_out (_48b)
    );

    assign LED = 1'b0;

endmodule