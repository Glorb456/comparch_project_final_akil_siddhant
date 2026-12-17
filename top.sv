`include "memory.sv"
`include "alu.sv"
`include "immed_gen.sv"
`include "controller.sv"
`include "register_file.sv"
`include "buzzer_controller.sv"
//orchestrates all other modules together to form RV32I processor

module top (
    input logic clk, 
    output logic LED, 
    output logic RGB_R, 
    output logic RGB_G, 
    output logic RGB_B,
    output logic _48b
);


    logic [2:0] funct3;
    logic dmem_wren;
    logic [31:0] dmem_address;
    logic [31:0] dmem_data_in;
    logic [31:0] dmem_data_out;
    logic [31:0] imem_address = 32'h1000;
    logic [31:0] imem_data_out;

    logic reset;
    logic led;
    logic red;
    logic green;
    logic blue;

    logic [31:0] instruction_in;
    logic [31:0] instruction_out;
    logic [31:0] last_instruction_addr;
    logic [31:0] pre_sel_addr;

    logic pc_sel;
    logic [1:0] rd_sel;
    logic sel_op1;
    logic sel_op2;
    logic reg_file_wren;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;
    logic [31:0] rdv;

    logic pc_wren;
    logic instruction_wren;

    logic [31:0] immed_val;
    logic [31:0] rs1v;
    logic [31:0] rs2v;
    logic [2:0] alu_funct3;

    logic [31:0] op1;
    logic [31:0] op2;
    logic [31:0] alu_result;
    logic funct7_control;

    logic rst;
    logic [10:0] startup_count = '0;
    logic branch_taken;

    logic [7:0] note_byte;    

    assign instruction_in = imem_data_out;
    assign dmem_data_in = rs2v;
    assign funct3 = instruction_out[14:12];
    assign dmem_address = alu_result;
    assign rs1 = instruction_out[19:15];
    assign rs2 = instruction_out[24:20];
    assign rd = instruction_out[11:7];
    // Hold the processor in Fetch while the FPGA memories start up.
    assign rst = ~startup_count[10];

    logic speaker_out;
    assign _48b = speaker_out;

    always_ff @(posedge clk) begin
        if (rst) begin
            startup_count <= startup_count + 1'b1;
        end
    end

    // Writeback uses the old PC before the new PC takes effect.
    always_ff @(posedge clk) begin
        if (rst) begin
            imem_address <= 32'h1000;
        end else if (pc_wren) begin
            imem_address <= last_instruction_addr;
        end 
    end

    // Fetch reads synchronous instruction memory. Decode captures its output.
    always_ff @(posedge clk) begin
        if (instruction_wren) begin
            instruction_out <= instruction_in;
        end
    end 

    //adder and selector logic
    always_comb begin
        pre_sel_addr = imem_address + 32'd4;
        if (pc_sel) begin
            last_instruction_addr = dmem_address & 32'hFFFFFFFE;
        end 
        else begin
            last_instruction_addr = pre_sel_addr;
        end 
    end 

    //ALU and immediate gen output logic
    always_comb begin
        if (sel_op1) begin
            op1 = imem_address;
        end
        else begin
            op1 = rs1v;
        end
        if (sel_op2) begin
            op2 = immed_val;
        end 
        else begin
            op2 = rs2v;
        end 
    end 

    //rdv mux
    always_comb begin
        case (rd_sel)
            0: begin
                rdv = dmem_address;
            end 
            1: begin
                rdv = dmem_data_out;
            end 
            2: begin
                rdv = pre_sel_addr;
            end 
            3: begin
                rdv = immed_val;
            end 
        endcase
    end 

    //branch comparison mux
    always_comb begin
        case (funct3)
                3'b000: begin
                if (rs1v == rs2v) begin
                    branch_taken = 1'b1;
                end 
                else begin
                    branch_taken = 1'b0;
                end
            end
            3'b001: begin
                if (rs1v != rs2v) begin
                    branch_taken = 1'b1;
                end 
                else begin
                    branch_taken = 1'b0;
                end
            end 
            3'b100: begin
                if ($signed(rs1v) < $signed(rs2v)) begin
                    branch_taken = 1'b1;
                end 
                else begin
                    branch_taken = 1'b0;
                end
            end
            3'b110: begin
                if (rs1v < rs2v) begin
                    branch_taken = 1'b1;
                end 
                else begin
                    branch_taken = 1'b0;
                end
            end
            3'b101: begin
                if ($signed(rs1v) >= $signed(rs2v)) begin
                    branch_taken = 1'b1;
                end 
                else begin
                    branch_taken = 1'b0;
                end
            end
            3'b111: begin
                if (rs1v >= rs2v) begin
                    branch_taken = 1'b1;
                end 
                else begin
                    branch_taken = 1'b0;
                end
            end
            default: begin
                branch_taken = 1'b0;
            end 
        endcase
    end 

    immed_gen # (
    ) ui (
        .instruction (instruction_out),
        .immed_val (immed_val)
    );

    register_file #(
        
    ) ur (
        .clk (clk),
        .reg_file_wren (reg_file_wren),
        .rs1 (rs1),
        .rs2 (rs2),
        .rd (rd),
        .rdv (rdv),
        .rs1v (rs1v),
        .rs2v (rs2v)
    );
 
    controller #(

    ) u2 (
        .clk (clk),
        .instruction (instruction_out),
        .pc_sel (pc_sel),
        .rd_sel (rd_sel),
        .sel_op1 (sel_op1),
        .sel_op2 (sel_op2),
        .reg_file_wren (reg_file_wren),
        .dmem_wren (dmem_wren),
        .pc_wren (pc_wren),
        .instruction_wren (instruction_wren),
        .alu_funct3 (alu_funct3),
        .funct3 (funct3),
        .funct7_control (funct7_control),
        .rst (rst),
        .branch_taken (branch_taken)
    );


    memory #(
        .IMEM_INIT_FILE_PREFIX  ("song_player"),
        .DMEM_INIT_FILE_PREFIX  ("song")
    ) u1 (
        .clk            (clk), 
        .funct3         (funct3), 
        .dmem_wren      (dmem_wren), 
        .dmem_address   (dmem_address), 
        .dmem_data_in   (dmem_data_in), 
        .imem_address   (imem_address), 
        .imem_data_out  (imem_data_out), 
        .dmem_data_out  (dmem_data_out), 
        .reset          (reset), 
        .led            (led), 
        .red            (red), 
        .green          (green), 
        .blue           (blue),
        .buzzer         (note_byte)
    );

    alu #(

    )ua(
        .alu_funct3 (alu_funct3),
        .funct7_control (funct7_control),
        .op1 (op1),
        .op2 (op2),
        .result (alu_result)
    );

    buzzer_controller #(

    )ub(
        .clk (clk),
        .note_byte (note_byte),
        .speaker_out (speaker_out)
    );

    assign LED = ~led;
    assign RGB_R = ~red;
    assign RGB_G = ~green;
    assign RGB_B = ~blue;

endmodule
